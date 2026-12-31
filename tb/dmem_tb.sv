`timescale 1ns/1ns

module dmem_tb;
    localparam int SIZE = 4;
    logic rst_n;
    logic clk;
    logic [1:0] addr;//0-3
    logic dmem_write;
    logic [7:0] dmem_input;
    logic [7:0] dmem_out;
    logic [7:0] m0;
    logic [7:0] m1;
    logic [7:0] m2;
    logic [7:0] m3;
    logic [7:0] score [0:SIZE -1];
    logic [SIZE-1:0] writ_bit = 0;
    dmem #(
        .SIZE(SIZE)
    )
    dut(
        .rst_n(rst_n),
        .clk(clk),
        .addr(addr),
        .dmem_write(dmem_write),
        .dmem_input(dmem_input),
        .dmem_out(dmem_out),
        .m0(m0),
        .m1(m1),
        .m2(m2),
        .m3(m3)
    );
    //dump file
    initial begin
        $dumpfile("dmem_tbdump.vcd");
        $dumpvars(0,dmem_tb);
    end

    //setup clock
    initial begin
        clk = 1'b0;
        forever #10 clk = ~clk;
    end
    
    //stimulus
    initial begin
        rst_n = 0;
        addr = 0;
        dmem_write = 0;
        dmem_input = 0;
        repeat(1) @(negedge clk);
        //nothing should happen
        dmem_input <= 1;
        dmem_write <= 1;
        repeat(1) @(negedge clk);
        //again nothing should happen
        dmem_write <= 0;
        rst_n <= 1;
        repeat(1) @(negedge clk);
        dmem_write <= 1; // m0 should have a 1 now
        for(int i = 1; i < SIZE; i++) begin
            repeat(1) @(negedge clk);
            addr <= i;
            dmem_input <= i + 1;
        end
        //memory should be full
        repeat(1) @(negedge clk);
        dmem_write <= 0;
        repeat(1) @(negedge clk);
        
        //read back memory against a scoreboard
        for(int i = 0; i < SIZE ; i++) begin
            addr <= i;
            repeat(1) @(negedge clk);
        end
        rst_n <= 0;
        repeat(1) @(negedge clk);
        rst_n <= 1;
        
        repeat(20) @(negedge clk);
        $finish;
        
    end

    //reset check
    
    property resetCheck;
        logic [1:0] a;
        logic [7:0] d;
        @(posedge clk) (rst_n == 0, a = addr, d = dut.memory[addr]) |=> dut.memory[a] === d;
    endproperty
    
    assert property(resetCheck)
        else $error("Changed value during active reset at time %0t, at %h address.", $time, $past(addr));
    

    //write enable check
    property writeCheck;
        logic [1:0] a;
        logic [7:0] d;
        @(posedge clk) (dmem_write == 0, a = addr, d = dut.memory[addr]) |=> dut.memory[a] === d;
    endproperty

    assert property(writeCheck)
        else $error("changed value during write disable at time %0t, at %h address.", $time, $past(addr));

    
    //scoreboard
    always @(posedge clk) begin
        if(dmem_write && rst_n) begin
            score[addr] <= dmem_input;
            writ_bit[addr] <= 1;
        end
    end

    always @(posedge clk) begin
        if(rst_n && writ_bit[addr]) begin
            assert(dmem_out === score[addr])
                else $error("Scoreboard mismatch at address %h, at time %0t.", addr, $time);
        end
    end
        
endmodule
    
