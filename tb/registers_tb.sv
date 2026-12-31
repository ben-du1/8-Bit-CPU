`timescale 1ns/1ns

module registers_tb;
    import cpu_pkg::*;
    localparam int N_REGS = 4;
    logic rst_n;    //zeroes all 4 regs instantly
    logic clk;
    logic [1:0] r1;
    logic [1:0] r2;
    logic [7:0] write_data; //data being written to registers
    logic reg_write;        //reg write enable for any reg
    logic write_src;        //0 writes to A, 1 to r2
    logic ul_select;        //upper lower select for reg B
    logic cs_select;        //copy swap select
    logic move;             //copy or swap indication
    logic [3:0] imm;        //constant
    logic set;              //indicate to load constant into half of B
    logic cpu_clear;        //zeroes registers on next rising edge
    logic [7:0] r1_val;
    logic [7:0] r2_val;
    logic [7:0] acc;

    logic [7:0] a;
    logic [7:0] b;
    logic [7:0] c;
    logic [7:0] d;

    //variables for tb
    logic [7:0] wscore [0:1];   //scoreboard for write select
    logic [7:0] bscore;         //scoreboard for b 
    logic [3:0] wcheck;         //checks if scoreboard evaluation is valid, 2 is B, 1 is r2 or C, 0 is A, r1/C is 3
    logic [7:0] dscore;

    registers #(.N_REGS(N_REGS)) dut (
        .rst_n(rst_n),
        .clk(clk),
        .r1(r1),
        .r2(r2),
        .write_data(write_data),
        .reg_write(reg_write),
        .write_src(write_src),
        .ul_select(ul_select),
        .cs_select(cs_select),
        .move(move),
        .imm(imm),
        .set(set),
        .cpu_clear(cpu_clear),
        .r1_val(r1_val),
        .r2_val(r2_val),
        .acc(acc),
        .a(a),
        .b(b),
        .c(c),
        .d(d)
    );

    //clock
    initial begin
        clk = '0;
        forever #10 clk = ~clk;
    end

    //dump file
    initial begin
        $dumpfile("regtb_dump.vcd");
        $dumpvars(0, registers_tb);
    end


    //stimulus
    initial begin
        wcheck = 4'b0000;
        rst_n = 0;  
        r1 = 3; //D
        r2 = 2; //C
        write_data = 0;
        reg_write = 0; 
        write_src = 0; 
        ul_select = 0; 
        cs_select = 0; 
        move = 0;   
        imm = 0;    
        set = 0;    
        cpu_clear = 0;
        repeat(1) @(negedge clk);
        //should write to A
        rst_n = 1;
        reg_write = 1;
        write_src = 0;
        write_data = 1;
        repeat(2) @(negedge clk);
        //should write to r2
        write_src = 1;
        write_data = 2;
        repeat(2) @(negedge clk);
        set = 1;
        ul_select = 1;  //should load the lower half of B 
        imm = 4'd5;
        repeat(2) @(negedge clk);
        ul_select = 0;
        imm = 4'd10;
        repeat(2) @(negedge clk);
        set = 0;
        move = 1; //copy D into C, C should be holding a 2 write now, cs_select = 0 rn
        repeat(2) @(negedge clk);
        move = 0;
        write_src = 1;
        write_data = 5;
        repeat(2) @(negedge clk);
        write_data = 7; //A should remain the same
        write_src = 0;
        move = 1;       //should swap D and C
        cs_select = 1;
        repeat(1) @(negedge clk);
        move = 0;
        cs_select = 0;
        reg_write = 0;
        write_data = 2; // attempts to write to A
        repeat(2) @(negedge clk);
        cpu_clear = 1;
        repeat(20) @(negedge clk);
        //end stimulus        



        $display("A = %d, B = %d, C = %d, D = %d.", a,b,c,d);
        $finish;
    end
    
    //scoreboard assignments

    
    always @(posedge clk) begin
        if(cpu_clear == 0 && rst_n == 1 && reg_write == 1) begin
            if(write_src == 1 && set == 0 && move == 0)begin //r2, defined as C in this tb
                    wscore[1] <= write_data;
                    wcheck[1] <= 1;
            end else if(set == 0 && move == 0) begin //A
                wscore[0] <= write_data;
                wcheck[0] <= 1;
            end
            if(ul_select && set && !move) begin  //lower half of B
                bscore[3:0] <= imm; 
                wcheck[2] <= 1;
            end else if(set && !move) begin  //top half of B
                bscore[7:4] <= imm; 
                wcheck[2] <= 1; 
            end 
            if(move && !set) begin  //copy or swap using D and C
				wcheck[1] <= 1;
				wcheck[3] <= 1;
                if(cs_select) begin //swap
                    wscore[1] <= dscore;
                    dscore <= wscore[1];
                end else if(!set) begin //copy D into C
                    wscore[1] <= dscore;
                end
           	end        
        end else if(cpu_clear == 1 || rst_n == 0) begin
            //scoreboard clear
            wscore [0] <= 0;
            wscore [1] <= 0;
            bscore <= 0;
			dscore <= 0;
            end
    end
    

    //reset check
    property resetCheck;
        @(posedge clk) rst_n == 0 |=> (a | b | c | d) == 0;
    endproperty
    
    assert property(resetCheck)
        else $error ("Error: reset did not clear all registers at time %0t. A = %d, B = %d, C = %d, D = %d", $time, a, b, c, d);
    

    //cpu clear check
    property clearCheck;
        @(posedge clk) cpu_clear == 1 |=> (a| b | c | d) == 0;
    endproperty
    
    assert property(clearCheck)
        else $error("Error: cpu clear did not clear all registers at time %0t. A = %d, B = %d, C = %d, D = %d", $time, a, b, c, d);

    //scoreboard checks
    always @(posedge clk) begin
        if(wcheck[0]) begin
            assert (wscore[0] == a)
                else $error("Error: Scoreboard mismatch at time %0t with register A.", $time);
        end
        if(wcheck[1]) begin
            assert (wscore[1] == r2_val) //equivalent to a cscore check
                else $error("Error: Scoreboard mismatch at time %0t with register r2.", $time);
        end
        if(wcheck[2]) begin
            assert (bscore == b)
                else $error("Error: Scoreboard mismatch at time %0t with register B.", $time);
        end
        if(wcheck[3]) begin
            assert (dscore == r1_val)
                else $error("Error: Scoreboard mismatch at time %0t with register D.", $time);
        end
    end

    



endmodule
