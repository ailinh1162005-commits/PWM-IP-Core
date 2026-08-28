integer cycle_cnt_t0, timeout_t0;

// ====================================
// TEST 20: BOUNDARY TDRA = 0
// ====================================
	task run;
	repeat (5)
	begin
	#10;
		$display("\n[TEST20] Boundary TDRA = 0");
		CPU.MOVT(3'b000, 8'b00000000);
		CPU.MOVT(3'b011, 8'b00000011);
		CPU.MOVT(3'b001, 8'b00000000); // TDRA = 0
		CPU.MOVT(3'b000, 8'b00010000); // Enable timer, PCLK/2
		timeout_t0 = 0;
		while (!DUT.TSR[0] && timeout_t0 < 100) begin
			@(posedge PCLK);
			timeout_t0 = timeout_t0 + 1;
		end
		if (timeout_t0 >= 100) begin
			$display("FAILED: OVF not set when TDRA=0");
			error_count = error_count + 1;
		end else
			$display("PASSED: OVF set when TDRA=0");
		
		// Check if TCNT stays 0
		#500;
		if (DUT.TCNT !== 8'd0) begin
			$display("FAILED: TCNT is not 0 (TCNT=%0d)", DUT.TCNT);
			error_count = error_count + 1;
		end else
			$display("PASSED: TCNT remains 0");
	end
	endtask
