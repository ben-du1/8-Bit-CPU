`timescale 1ns/1ns

module pc_tb;

logic clk;
logic rst_n;
logic branch;
logic [7:0] target;
logic [7:0] pc_val;

pc #(.WIDTH(8)) dut (
    .rst_n(rst_n),
    .clk(clk),
    .branch(branch),
    .target(target),
    .pc_val(pc_val)
);

always #5 clk = ~clk;

initial begin
    $dumpfile("vcd/pc_tb.vcd");
    $dumpvars(0,pc_tb);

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

    #100;
    $finish;
end


endmodule