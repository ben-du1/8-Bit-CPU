`timescale 1ns/1ns


//top module for test
module pc_tb;

    logic clk;
    logic rst_n;
    logic cpu_clear;
    logic halt;
    logic branch;
    logic [7:0] target;
    logic [7:0] pc_val;

    pc #(.WIDTH(8)) dut (
    .rst_n(rst_n),
    .clk(clk),
    .branch(branch),
    .target(target),
    .pc_val(pc_val),
    .cpu_clear(cpu_clear),
    .halt(halt)
    );

    always #5 clk = ~clk;

    //stimulus
    initial begin
        $dumpfile("vcd/pc_tb.vcd");
        $dumpvars(0,pc_tb);
        
        halt = 0;
        cpu_clear = 0;
        rst_n = 0;
        clk = 0;
        branch = 0;
        target = '0;
        #5;
        rst_n = 1;
        #5;
        branch = 1;
        target = 67; // bruh
        #10
        branch = 0;
        repeat(2) @(posedge clk);
        cpu_clear = 1;
        repeat(1) @(posedge clk);
        cpu_clear = 0;
        repeat(1) @(posedge clk);
        halt = 1;
        repeat(1) @(posedge clk);
        halt = 0;
        

        #100; //10 more clock cycles
        $finish;
    end
    

    //reset check
    property rstCheck;
        @(posedge clk) $fell(rst_n) |=> pc_val == 0;
    endproperty

    assert property(rstCheck)
        else $error("Error: Reset did not set counter to 0.");

    //cpu clear check
    property cpuClearCheck;
        @(posedge clk) $rose(cpu_clear) |=> pc_val == 0;
    endproperty

    assert property(cpuClearCheck)
        else $error("Error: Cpu Clear did not set counter to 0.");

    //branch check
    property branchCheck;
        @(posedge clk) disable iff (!rst_n || cpu_clear)  branch == 1 |=> pc_val == $past(target);
    endproperty

    assert property(branchCheck)
        else $error("Error: Branch did not branch to target.");

    //halt check
    property haltCheck;
        @(posedge clk) disable iff(!rst_n || cpu_clear) halt == 1 |=> $stable(pc_val);
    endproperty

    assert property(haltCheck)
        else $error("Error: Halt did not maintain counter value.");

    //normal activity check
    property (normalCheck)
        @(posedge clk) disable iff(!rst_n || cpu_clear) $rose(clk) |=> pc_val == $past(pc_val) + 1;
    
    assert property(normalCheck)
        else $error("Error: Counter did not increment as intended.");


endmodule
