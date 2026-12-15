`timescale 1ns/1ps

module spi_slave_tb;

    localparam time CLK_PERIOD = 10ns;
    localparam time SCLK_HLF_PERIOD = 100ns; // 10 system clock periods

    logic clk;
    logic rst_n;
    logic mosi;
    logic sclk;
    logic cs_n;
    logic [7:0] tx_byte;
    logic miso;
    logic miso_enable;
    logic [7:0] rx_byte;
    logic rx_valid;

    logic [7:0] expected_rx [0:255];

    integer expected_count;
    integer received_count;
    integer error_count;

    spi_slave dut (
        .rst_n (rst_n),
        .clk (clk),
        .mosi (mosi),
        .sclk (sclk),
        .cs_n (cs_n),
        .tx_byte (tx_byte),
        .miso (miso),
        .miso_enable (miso_enable),
        .rx_byte (rx_byte),
        .rx_valid (rx_valid)
    );

    initial begin
        clk = 0;

        forever #(CLK_PERIOD / 2)
            clk = ~clk;
    end

    // Scoreboard
    always @(posedge clk) begin
        if (rst_n && rx_valid) begin
            if (received_count >= expected_count) begin
                $error("Unexpected receive byte: 0x%02h", rx_byte);
                error_count = error_count + 1;
            end
        else if (rx_byte !== expected_rx[received_count]) begin
            $error("RX mismatch at byte %0d: expected 0x%02h, got 0x%02h", received_count, expected_rx[received_count], rx_byte);
            error_count = error_count + 1;
        end
        else begin
            $display("[%0t] RX byte %0d passed: %b", $time, received_count, rx_byte);
        end
        
        received_count = received_count + 1;
        end
    end

    task automatic spi_transfer_byte (input logic [7:0] master_tx, output logic [7:0] master_rx);
        integer bit_index;

        begin
            master_rx = 8'b0;

            for (bit_index = 7; bit_index >= 0; bit_index = bit_index - 1) begin
                mosi = master_tx[bit_index]; // send this when sclk = 0
                #(SCLK_HLF_PERIOD);
                master_rx[bit_index] = miso;
                sclk = 1;
                #(SCLK_HLF_PERIOD);
                sclk = 0;
            end
        end
    endtask

    task automatic run_transaction (
        input integer     num_bytes,
        input logic [7:0] seed,
        input logic [7:0] slave_tx
    );

        logic [7:0] master_tx;
        logic [7:0] master_rx;

        integer i;

        begin
            $display("\n[%0t] Starting transaction: %0d byte(s), slave TX = %b", $time, num_bytes, slave_tx);

            // Register expected bytes before the transaction starts.
            for (i = 0; i < num_bytes; i = i + 1) begin
                expected_rx[expected_count] = seed + i;
                expected_count = expected_count + 1;
            end

            // Provide the outgoing slave byte before selecting it.
            tx_byte = slave_tx;
            sclk    = 1'b0;
            cs_n    = 1'b0;

            // Allow CS to pass through the synchronizer and allow
            // the slave to load tx_byte before the first SCLK edge.
            #(SCLK_HLF_PERIOD);

            if (miso_enable !== 1) begin // miso_enable should go high when cs goes low (spi_slave.sv)
                $error("MISO enable did not assert after CS went low");
                error_count = error_count + 1;
            end

            for (i = 0; i < num_bytes; i = i + 1) begin

                master_tx = seed + i;

                spi_transfer_byte(master_tx, master_rx);

                if (master_rx !== slave_tx) begin
                    $error("MISO mismatch at transaction byte %0d: expected %b, got %b", i, slave_tx, master_rx);
                    error_count = error_count + 1;
                end

                else begin
                    $display("[%0t] MISO byte %0d passed: %b", $time, i, master_rx);
                end
            end

            #(SCLK_HLF_PERIOD);

            cs_n = 1; // slave deselect

            // Allow CS to pass through the synchronizer.
            #(SCLK_HLF_PERIOD);

            if (miso_enable !== 1'b0) begin
                $error("MISO enable did not deassert after CS went high");
                error_count = error_count + 1;
            end
        end

    endtask

    initial begin

        $dumpfile("vcd/spi_slave_tb.vcd");
        $dumpvars(0,spi_slave_tb);

        rst_n = 1'b0;

        mosi = 1'b0;
        sclk = 1'b0;
        cs_n = 1'b1;

        tx_byte = 8'h00;

        expected_count = 0;
        received_count = 0;
        error_count    = 0;

        // Hold reset for several system clock cycles.
        repeat (5) @(negedge clk);
        rst_n = 1'b1;

        // Allow the synchronizers to settle.
        repeat (5) @(negedge clk);

        // Single-byte transactions with different bit patterns.
        run_transaction(1, 8'h01, 8'h02);
        run_transaction(1, 8'h03, 8'h04);
        run_transaction(1, 8'h05, 8'h06);
        run_transaction(1, 8'h07, 8'h08);

        // Multiple bytes while CS remains low.
        // MOSI: 0x10, 0x11, 0x12, 0x13
        // MISO: 0xD2 for each byte.
        run_transaction(4, 8'h10, 8'hD2);

        // Let any remaining rx_valid pulse reach the scoreboard.
        repeat (10) @(negedge clk);

        if (received_count != expected_count) begin
            $error("Received %0d bytes, but expected %0d", received_count, expected_count);
            error_count = error_count + 1;
        end

        if (error_count == 0) begin
            $display("\nPASS: All %0d received bytes and all MISO checks passed.", received_count);
            $finish;
        end

        else begin
            $fatal(1, "\nFAIL: %0d error(s) detected.", error_count);
        end
    end

    // Prevent the simulation from running forever.
    initial begin
        #1ms;
        $fatal(1, "Simulation timed out");
    end

endmodule