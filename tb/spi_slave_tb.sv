`timescale 1ns/1ps

module spi_slave_tb;

    localparam time CLK_PERIOD = 20ns; // 50 MHz
    // localparam time SCLK_HLF_PERIOD = 100ns; // 10 system clock periods
	time sclk_half_period;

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
	
	task automatic expect_rx_byte(input logic [7:0] value);
		begin
			if (expected_count >= 256) begin
				$fatal(1, "Expected RX array is full");
			end
			
			expected_rx[expected_count] = value;
			expected_count = expected_count + 1;
		end
	endtask
	
	task automatic check_rx_count;
		begin
			if (received_count != expected_count) begin
				$error("[%0t] Expected %0d RX bytes, received %0d", $time, expected_count, received_count);
				error_count = error_count+1;
			end
		end
	endtask
	
	task automatic select_slave;
		begin
			sclk = 0;			
			cs_n = 0;
			
	        // Allow CS to pass through the synchronizer and allow
            // the slave to load tx_byte before the first SCLK edge.		
			#200ns;
			
           if (miso_enable !== 1) begin // miso_enable should go high when cs goes low (spi_slave.sv)
                $error("MISO enable did not assert after CS went low");
                error_count = error_count + 1;
           end
		end
	endtask
		
	task automatic deselect_slave;
		begin
			#200ns;
			
			cs_n = 1;
			
			#200ns;
			
           if (miso_enable !== 0) begin // miso_enable should go high when cs goes low (spi_slave.sv)
                $error("MISO enable did not deassert after CS went high");
                error_count = error_count + 1;
           end
		end
	endtask
			
			

    task automatic transfer_byte (input logic [7:0] master_tx, input logic [7:0] expected_miso, input logic [7:0] next_slave_tx);
	
		logic [7:0] master_rx;
        integer bit_index;

        begin
            master_rx = 8'h00;

            for (bit_index = 7; bit_index >= 0; bit_index = bit_index - 1) begin
                mosi = master_tx[bit_index]; // send this when sclk = 0
                #(sclk_half_period);
                master_rx[bit_index] = miso;
                sclk = 1;
				if (bit_index == 0) begin
					tx_byte = next_slave_tx;
				end
                #(sclk_half_period);
                sclk = 0;
            end
			
            if (master_rx !== expected_miso) begin
                $error("MISO mismatch: expected %b, got %b", expected_miso, master_rx);
                error_count = error_count + 1;
            end
			

			else begin
				$display("[%0t] MISO byte passed: %b", $time, master_rx);
			end
        end
    endtask

	task automatic send_partial_byte (input logic [7:0] value, input integer num_bits);
		integer bit_index;
		
		begin
			for (bit_index = 7; bit_index > 7-num_bits; bit_index = bit_index - 1) begin
				mosi = value[bit_index];
				#(sclk_half_period);
				sclk = 1;
				#(sclk_half_period);
				sclk = 0;
			end
		end
	endtask
	
	// Test different TX bytes while CS stays low
	
	task automatic test_multiple_tx_bytes (input time half_period);
	
		begin
		    $display("\n--- Test: changing TX bytes, SCLK half-period = %0t ---", half_period);
			
			sclk_half_period = half_period;
			tx_byte = 8'hA5;
			expect_rx_byte(8'h12);
			expect_rx_byte(8'h34);
			expect_rx_byte(8'h56);
			select_slave();
			transfer_byte(8'h12, 8'hA5, 8'h3C);
			transfer_byte(8'h34, 8'h3C, 8'h81);
			transfer_byte(8'h56, 8'h81, 8'h00);
			deselect_slave();
			
			#100ns;
			check_rx_count();
		end
	endtask
	
	// Test interrupting a byte and start a fresh transaction
	
	task automatic test_interrupted_byte;
		integer count_before;
		begin
			$display("\n--- Test: interrupted byte ---");
			
			sclk_half_period = 200ns;
			tx_byte = 8'h55;
			count_before = received_count;
			select_slave();		
			send_partial_byte(8'hE0, 3);
			deselect_slave();
			
			#100ns;
			
			if (received_count != count_before) begin
                $error("[%0t] A partial byte unexpectedly produced rx_valid",$time);
				error_count = error_count + 1;
			end
			
			tx_byte = 8'hC3;
			expect_rx_byte(8'h96);
			select_slave();
			transfer_byte(8'h96, 8'hC3, 8'h00);
			deselect_slave();
			
			#100ns;
			check_rx_count();
		end
	endtask

task automatic test_deselected_clocking;
        integer i;
        integer count_before;

        begin
            $display("\n--- Test: SCLK while deselected ---");

            cs_n = 1'b1;
            sclk = 1'b0;
            sclk_half_period = 200ns;

            #200ns;

            count_before = received_count;

            for (i = 0; i < 8; i = i + 1) begin
                mosi = ~mosi;

                #(sclk_half_period);
                sclk = 1'b1;

                #(sclk_half_period);
                sclk = 1'b0;
            end

            #200ns;

            if (received_count != count_before) begin
                $error("[%0t] Received a byte while CS was high", $time);
                error_count = error_count + 1;
            end

            if (miso_enable !== 1'b0) begin
                $error("[%0t] MISO enable was high while deselected",$time);
                error_count = error_count + 1;
            end

            $display("[%0t] Test passed. No bytes were received while CS was high and MISO enable was low while deselected", $time);
        end
    endtask

    task automatic test_reset_during_transaction;

        integer count_before;

        begin
            $display("\n--- Test: reset during partial transaction ---");

            sclk_half_period = 200ns;
            tx_byte = 8'hAA;

            count_before = received_count;

            select_slave();
            send_partial_byte(8'hE0, 3);

            // Deassert CS and assert reset away from posedge clk.
            @(negedge clk);
            cs_n = 1'b1;
            sclk = 1'b0;
            rst_n = 1'b0;

            #1ns;

            if (rx_valid !== 1'b0 || rx_byte !== 8'h00) begin
                $error("[%0t] RX outputs did not reset correctly",$time);
                error_count = error_count + 1;
            end

            repeat (5) @(negedge clk);
            rst_n = 1'b1;

            // Let synchronizers settle after reset.
            repeat (5) @(negedge clk);

            if (received_count != count_before) begin
                $error("[%0t] Partial byte produced an unexpected RX result", $time);
				error_count = error_count + 1;
            end

            if (miso_enable !== 1'b0) begin
                $error("[%0t] MISO enable should be low after reset", $time);
                error_count = error_count + 1;
            end

            // Verify a complete transfer still works after reset.
            tx_byte = 8'h5A;
            expect_rx_byte(8'hA6);

            select_slave();

            transfer_byte(8'hA6, 8'h5A, 8'h00);

            deselect_slave();

            #100ns;
            check_rx_count();
        end
    endtask

    // ============================================================
    // Main test sequence
    // ============================================================

    initial begin
        $dumpfile("vcd/spi_slave_tb.vcd");
        $dumpvars(0, spi_slave_tb);

        rst_n = 1'b0;

        mosi = 1'b0;
        sclk = 1'b0;
        cs_n = 1'b1;

        tx_byte = 8'h00;

        sclk_half_period = 200ns;

        expected_count = 0;
        received_count = 0;
        error_count = 0;

        // Initial reset.
        repeat (5) @(negedge clk);
        rst_n = 1'b1;

        repeat (5) @(negedge clk);

        // Test: SCLK should be ignored while CS is high.
        test_deselected_clocking();

        // Test: Partial transfer followed by a full transfer.
        test_interrupted_byte();

        // Test: Reset during a partial transfer.
        test_reset_during_transaction();

        // Test: changing MISO bytes at different speeds
        // SCLK period = 2 * half-period.
        test_multiple_tx_bytes(200ns);  // 2.5 MHz
        test_multiple_tx_bytes(125ns);  // 4 MHz
        test_multiple_tx_bytes(80ns);  // 6.25 MHz

        // Allow any final scoreboard update.
        #200ns;
        check_rx_count();

        if (error_count == 0) begin
            $display("\nPASS: All tests completed. Checked %0d RX bytes.", received_count);
            $finish;
        end
		
        else begin
            $fatal(1, "\nFAIL: %0d error(s) detected.", error_count);
        end
    end

    // Timeout in case the simulation gets stuck.
    initial begin
        #1ms;
        $fatal(1, "Simulation timed out");
    end

endmodule