integer cycle_cnt_t1, timeout_t1;

// ====================================
// TEST 21: BOUNDARY TDRA = 1
// ====================================
	task run;
	repeat (5)
	begin
	#10;
		$display("\n[TEST21] Boundary TDRA = 1");
		CPU.MOVT(3'b000, 8'b00000000);
		CPU.MOVT(3'b011, 8'b00000011);
		CPU.MOVT(3'b001, 8'b00000001); // TDRA = 1
		CPU.MOVT(3'b000, 8'b00010000); // Enable timer, PCLK/2
		
		timeout_t1 = 0;
		while (!DUT.TSR[0] && timeout_t1 < 100) begin
			@(posedge PCLK);
			timeout_t1 = timeout_t1 + 1;
		end
		if (timeout_t1 >= 100) begin
			$display("FAILED: 1st OVF not set when TDRA=1");
			error_count = error_count + 1;
		end else
			$display("PASSED: 1st OVF set when TDRA=1");
			
		// Stop timer before clearing OVF
		CPU.MOVT(3'b000, 8'b00000000);
		CPU.MOVT(3'b011, 8'b00000001); // Clear OVF
		
		cycle_cnt_t1 = 0;
		CPU.MOVT(3'b000, 8'b00010000); // Resume timer
		
		while (!DUT.TSR[0] && cycle_cnt_t1 < 100) begin
			@(posedge PCLK);
			cycle_cnt_t1 = cycle_cnt_t1 + 1;
		end
		if (cycle_cnt_t1 >= 100) begin
			$display("FAILED: 2nd OVF not set when TDRA=1");
			error_count = error_count + 1;
		end else
			$display("PASSED: 2nd OVF set, cycles=%0d", cycle_cnt_t1);
	end
	endtask
