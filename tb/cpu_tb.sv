`timescale 1ns/1ns

module cpu_tb;

logic clk;
logic sclk;
logic rst_n;
logic mosi;
logic cs_n;
logic miso;
logic [7:0] rx_byte;


cpu dut (
    .rst_n(rst_n),
    .clk(clk),
    .sclk(sclk),
    .mosi(mosi),
    .cs_n(cs_n),
    .miso(miso)
);

always #5 clk = ~clk;
always #67 sclk = ~sclk;

task automatic send_byte(input logic [7:0] tx, output logic [7:0] rx);
    for (int i = 7; i >= 0; i--) begin
        mosi = tx[i];
        @(posedge sclk) rx[i] = miso;
        @(negedge sclk);
    end
endtask

initial begin
    $dumpfile("vcd/cpu_tb.vcd");
    $dumpvars(0,cpu_tb);

    rst_n = 0;
    clk = 0;
    sclk = 0;
    cs_n = 1;
    mosi = 0;
    #10;
    rst_n = 1;
    #10;
    @(negedge sclk) cs_n = 0;
    send_byte(8'hAA, rx_byte);
    send_byte(8'h64, rx_byte);
    send_byte(8'h75, rx_byte);
    send_byte(8'hA7, rx_byte);
    @(negedge sclk) cs_n = 1;

    @(negedge sclk) cs_n = 0;
    send_byte(8'hBB,rx_byte);
    @(negedge sclk) cs_n = 1;

    #1000;

    @(negedge sclk) cs_n = 0;
    send_byte(8'hCC,rx_byte);
    @(negedge sclk) cs_n = 1;
    $finish;
end


endmodule