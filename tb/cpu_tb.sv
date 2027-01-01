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
logic [7:0] status;

int count = 0;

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

task automatic load_program();
    @(negedge sclk) cs_n = 0;
    send_byte(START_LOAD, rx_byte);
    for (int i = 0; i < 8; i++) begin
        if ($isunknown(prog[i])) break;
        send_byte(prog[i], rx_byte);
    end
    
    @(negedge sclk) cs_n = 1;
endtask

task automatic read_back();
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
endtask

task automatic run_program();
    @(negedge sclk) cs_n = 0;
    send_byte(START_RUN,rx_byte);
    @(negedge sclk) cs_n = 1;
    count = 0;
    do begin
        @(negedge sclk) cs_n = 0;
        send_byte(8'h00,status);
        @(negedge sclk) cs_n = 1;
        count++;
    end while (status[2:0] != DONE && count < 20);

    assert (status == DONE) else begin
        $error("Error: exited status loop without completion. time %t", $time);
        $finish;
    end
endtask
    

initial begin
    $dumpfile("vcd/cpu_tb_dump.vcd");
    $dumpvars(0,cpu_tb);

    rst_n = 0;
    clk = 0;
    sclk = 0;
    cs_n = 1;
    mosi = 0;
    repeat(1) @(negedge clk);
    rst_n = 1;
    repeat(1) @(negedge clk);

    $readmemb("programs/test4.txt", prog);
    load_program();
    run_program();
    read_back();


    //test 1
    assert ( a == 8'h05)
        else $error("Error: Test 1 register mismatch at register a at time %t", $time);
    
    assert ( b == 8'h01)
        else $error("Error: Test 1 register mismatch at register b at time %t", $time);

    assert (c == 8'h07)
        else $error("Error: Test 1 register mismatch at register c at time %t", $time);

    assert (d == 8'h00)
        else $error("Error: Test 1 register mismatch at register d at time %t", $time);

    assert (m1 == 8'h05)
        else $error("Error: Test 1 memory mismatch at m1 at time %t", $time);

    $display("Test 1");
    $display("A=%0d B=%0d C=%0d D=%0d", a, b, c, d);
    $display("M0=%0d M1=%0d M2=%0d M3=%0d", m0, m1, m2, m3);

    
    $readmemb("programs/test3.txt", prog);
    
    load_program();
    run_program();
    read_back();


    //test 2
    assert (a == 8'h00)
        else $error("Error: Test 2 register mismatch at register a at time %t", $time);

    assert (b == 8'h03)
        else $error("Error: Test 2 Register mismatch at register b at time %t", $time);

    assert (c == 8'h05)
        else $error("Error: Test 2 Register mismatch at register c at time %t", $time);

    assert (d == 8'h08)
        else $error("Error: Test 2 Register mismatch at register d at time %t", $time);

    assert (m3 == 8'h08)
        else $error("error: Test 2 Register mismatch at dmem3 at time %t", $time);
    
    $display("Test 2");
    $display("A=%0d B=%0d C=%0d D=%0d", a, b, c, d);
    $display("M0=%0d M1=%0d M2=%0d M3=%0d", m0, m1, m2, m3);


     //test 3
    @(negedge sclk) cs_n = 0;
    send_byte(START_RUN,rx_byte);
    @(negedge sclk) cs_n = 1;
    @(negedge sclk) cs_n = 0;
    send_byte(8'h00, status);
    @(negedge sclk) cs_n = 1;
    assert (status == DONE)
        else $error("Error: Status should be done. t = %t", $time);
    read_back();

    
     assert (a == 8'h00)
        else $error("Error: Test 3 register mismatch at register a at time %t", $time);

    assert (b == 8'h03)
        else $error("Error: Test 3 Register mismatch at register b at time %t", $time);

    assert (c == 8'h05)
        else $error("Error: Test 3 Register mismatch at register c at time %t", $time);

    assert (d == 8'h08)
        else $error("Error: Test 3 Register mismatch at register d at time %t", $time);

    assert (m3 == 8'h08)
        else $error("error: Test 3 Register mismatch at dmem3 at time %t", $time);
    

    $display("Test 3");
    $display("A=%0d B=%0d C=%0d D=%0d", a, b, c, d);
    $display("M0=%0d M1=%0d M2=%0d M3=%0d", m0, m1, m2, m3);

    //test 4
    $readmemb("programs/test5.txt",prog);
    load_program();
    @(negedge sclk) cs_n = 0;
    send_byte(START_RUN, rx_byte);
    @(negedge sclk) cs_n = 1;
    count = 0;
    do begin
        @(negedge sclk) cs_n = 0;
        send_byte(8'h00,status);
        @(negedge sclk) cs_n = 1;
        count++;
        assert (status == RUN)
            else $error("Error: Test 4 Status should be RUN at t = %t", $time);
    end while (status[2:0] != DONE && count < 20);
    
    $display("Test 4 finish.");

    //test 5
    rst_n = 0;
    repeat(3) @(negedge clk);
    rst_n = 1;
    repeat(3) @(negedge clk);
    @(negedge sclk) cs_n = 0;
    send_byte(8'h00, status);
    @(negedge sclk) cs_n = 1;
    read_back();

    assert (a == 0)
        else $error("Error: Test 5, register a mismatch at time %t, exp = 0, a = %b", $time, a);

    assert (b == 0)
        else $error("Error: Test 5, register b mismatch at time %t, exp = 0, b = %b", $time, b);

    assert (c == 0)
        else $error("Error: Test 5, register c mismatch at time %t, exp = 0, c = %b", $time, c);

    assert (d == 0)
        else $error("Error: Test 5, register d mismatch at time %t, exp = 0, d = %b", $time, d);

    assert (status == IDLE)
        else $error("Error: Test 5, status should be idle at time %t, exp = IDLE, status = %b",$time, status);

    $readmemb("programs/test4.txt",prog);
    load_program();
    run_program();
    read_back();

    assert ( a == 8'h05)
        else $error("Error: recovery register mismatch at register a at time %t", $time);
    
    assert ( b == 8'h01)
        else $error("Error: recovery register mismatch at register b at time %t", $time);

    assert (c == 8'h07)
        else $error("Error: recovery register mismatch at register c at time %t", $time);

    assert (d == 8'h00)
        else $error("Error: recovery register mismatch at register d at time %t", $time);

    $display("Test 5 complete");

    $finish;
end



endmodule