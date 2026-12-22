`timescale 1ns/1ns

module datapath_tb;

logic clk;
logic rst_n;
logic [7:0] reg_a, reg_b, reg_c, reg_d;
logic [7:0] mem_0, mem_1, mem_2, mem_3;

assign reg_a = dut.registers_unit.rf[0];
assign reg_b = dut.registers_unit.rf[1];
assign reg_c = dut.registers_unit.rf[2];
assign reg_d = dut.registers_unit.rf[3];

assign mem_0 = dut.dmem_unit.memory[0];
assign mem_1 = dut.dmem_unit.memory[1];
assign mem_2 = dut.dmem_unit.memory[2];
assign mem_3 = dut.dmem_unit.memory[3];

datapath dut (
    .rst_n(rst_n),
    .clk(clk)
);

always #5 clk = ~clk;

initial begin
    $dumpfile("vcd/datapath_tb.vcd");
    $dumpvars(0,datapath_tb);

    rst_n = 0;
    clk = 0;
    #10
    rst_n = 1;

    #1000;
    $finish;
end


endmodule