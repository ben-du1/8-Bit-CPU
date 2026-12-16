`timescale 1ns/1ns
import cpu_pkg::*;
module cpu_tb;

logic clk;
logic sclk;
logic rst_n;
logic mosi;
logic cs_n;
logic miso;
logic [7:0] rx_byte;
logic [7:0] a,b,c,d,m0,m1,m2,m3;
logic [7:0] prog [0:15];
logic [2:0] status;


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

initial $readmemb("programs/test3.txt",prog);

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
    send_byte(START_LOAD, rx_byte);
    for (int i = 0; i < 16; i++) begin
        if ($isunknown(prog[i])) break;
        send_byte(prog[i], rx_byte);
    end
    @(negedge sclk) cs_n = 1;

    @(negedge sclk) cs_n = 0;
    send_byte(START_RUN,rx_byte);
    @(negedge sclk) cs_n = 1;

    do begin
        @(negedge sclk) cs_n = 0;
        send_byte(8'h00,status);
        @(negedge sclk) cs_n = 1;
    end while (status[2:0] != DONE);

    @(negedge sclk) cs_n = 0;
    send_byte(GET_DATA,rx_byte);
    send_byte(8'h00,a);
    send_byte(8'h00,b);
    send_byte(8'h00,c);
    send_byte(8'h00,d);
    send_byte(8'h00,m0);
    send_byte(8'h00,m1);
    send_byte(8'h00,m2);
    send_byte(8'h00,m3);
    @(negedge sclk) cs_n = 1;

    $display("A=%0d B=%0d C=%0d D=%0d", a, b, c, d);
    $display("M0=%0d M1=%0d M2=%0d M3=%0d", m0, m1, m2, m3);
    $finish;
end


endmodule