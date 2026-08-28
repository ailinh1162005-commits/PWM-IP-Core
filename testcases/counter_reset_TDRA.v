integer timeout_t1;

// ====================================
// TEST 5: COUNTER RESET TDRA
// ====================================
	task run;
	repeat (10)
	begin
	#10;
		$display("\n[TEST5] Counter reset TDRA");
		CPU.MOVT(3'b000, 8'b00000000); // Stop
		CPU.MOVT(3'b011, 8'b00000011); // Clear flags
		data_write = $urandom_range(3, 20);
		CPU.MOVT(3'b001, data_write);
		CPU.MOVT(3'b000, 8'b00010000); // Start
		
		timeout_t1 = 0;
		while (!DUT.TSR[0] && timeout_t1 < 5000) begin
			@(posedge PCLK);
			timeout_t1 = timeout_t1 + 1;
		end
		if (timeout_t1 >= 5000) begin
			$display("FAILED: 1st OVF not set");
			error_count = error_count + 1;
		end else
			$display("PASSED: 1st OVF detected");
			
		CPU.MOVT(3'b000, 8'b00000000); // Stop before clear
		CPU.MOVT(3'b011, 8'b00000001); // Clear OVF
		
		timeout_t1 = 0;
		CPU.MOVT(3'b000, 8'b00010000); // Start again
		while (!DUT.TSR[0] && timeout_t1 < 5000) begin
			@(posedge PCLK);
			timeout_t1 = timeout_t1 + 1;
		end
		if (timeout_t1 >= 5000) begin
			$display("FAILED: 2nd OVF not set");
			error_count = error_count + 1;
		end else
			$display("PASSED: 2nd OVF detected");
	end
	endtask
