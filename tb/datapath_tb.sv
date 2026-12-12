`timescale 1ns/1ns

module datapath_tb;

logic clk;
logic rst_n;

datapath dut (
    .rst_n(rst_n),
    .clk(clk)
);

always #5 clk = ~clk;

initial begin
    $dumpfile("vcd/datapath_tb.vcd");
    $dumpvars(0,datapath_tb);
    $dumpvars(0, dut.registers_unit.rf[0]);
    $dumpvars(0, dut.registers_unit.rf[1]);
    $dumpvars(0, dut.registers_unit.rf[2]);
    $dumpvars(0, dut.registers_unit.rf[3]);


    rst_n = 0;
    clk = 0;
    #5
    rst_n = 1;

    #1000;
    $finish;
end


endmodule