`timescale 1ns/1ns


//declare necessary variables
module imem_tb;
    localparam int SIZE = 8;
    logic rst_n;
    logic clk;
    logic [2:0] addr;
    logic [2:0] write_addr;
    logic [7:0] write_data;
    logic write_en;
    logic [7:0]insn;
    logic [7:0] score [0:SIZE -1];
    
    
    imem #(.SIZE(SIZE)) dut(
        .rst_n(rst_n),
        .clk(clk),
        .addr(addr),
        .write_addr(write_addr),
        .write_data(write_data),
        .write_en(write_en),
        .insn(insn)
        );
    
    //dumpfile
    initial begin
        $dumpfile("imemtb_dump.vcd");
        $dumpvars(0, imem_tb);
    end


    //stimulus
    initial begin
        clk = 1'b0;
        forever #10 clk = ~clk;
    end

    initial begin
        rst_n = 0;
        write_en = 0;
        write_addr = 0;
        write_data = 0;
        addr = 0;
        repeat(2) @(negedge clk);
        //reset check, write_data should remain stable
        write_addr <= 5;
        write_en <= 1;
        write_data <= 1;
        repeat(2) @(negedge clk);
        
        //write check, write should happen when rst_n rises to write_data
        rst_n <= 1;
        repeat(2) @(negedge clk);

        //instruction retrieve check
        addr <= 5;
        for(int i = 0; i< 8; i++) begin
            repeat(1) @(negedge clk);
            write_addr <= i;
            write_data <= i;
        end
            
        
        repeat(10) @(negedge clk);
        $finish;
    end

    property rstCheck;
        @(posedge clk) rst_n == 0 |=> $stable(dut.memory[write_addr]);
    endproperty

    assert property(rstCheck)
        else $error("Reset failed to bar memory write at time %0t.", $time);
    

    property writeCheck;
        @(posedge clk) disable iff (rst_n == 0) write_en == 1 |=> dut.memory[$past(write_addr)] === $past(write_data);
    endproperty

    assert property(writeCheck)
        else $error("Failed to write to memory at time %0t.", $time);
    

    //instruction fetch check
    always_comb begin
        assert final(insn === dut.memory[addr])
            else $error("Instruction could not be fetched from memory at %0d, got %h at time %0t.", addr, insn, $time);
    end

    //scoreboard check
    always @(posedge clk) begin
        if (rst_n == 1 && write_en == 1) begin
            score[write_addr] <= write_data;
        end
    end



    always_comb begin
        for(int i = 0; i < 8 ; i++) begin
            assert final(dut.memory[i] === score[i])
                else $error("Instruction in memory did not match scoreboard.");
        end
    end

    always @(negedge clk) begin
        assert(insn === score[addr])
            else $error("Output instruction did not match instruction in scoreboard at corresponding location %0d. At time %0t.", addr,     $time);
    end
    

endmodule

