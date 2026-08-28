integer timeout_cnt_4;

// ====================================
// TEST 4: COUNTER UP
// ====================================
	task run;
	repeat (10)
    begin
	#10;
        $display("\n[TEST4] Check COUNTER UP");
		CPU.MOVT(3'b000, 8'b00000000); // Disable timer
		CPU.MOVT(3'b011, 8'b00000001); // Clear OVF
		
		data_write = $urandom_range(3, 30);
		CPU.MOVT(3'b001, data_write);  // TDRA
		CPU.MOVT(3'b000, 8'b00010000); // Enable timer
		
		timeout_cnt_4 = 0;
		while (!DUT.TSR[0] && timeout_cnt_4 < 5000) begin
			@(posedge PCLK);
			timeout_cnt_4 = timeout_cnt_4 + 1;
		end
		
		CPU.MOVF(3'b011, data_read);
		if (data_read[0] !== 1'b1) begin
			$display("FAILED: Counter not running (TDRA=%0d)", data_write);
			error_count = error_count + 1;
		end else
			$display("PASSED: Counter running (TDRA=%0d)", data_write);
			
		CPU.MOVT(3'b000, 8'b00000000); // Stop timer
		CPU.MOVT(3'b011, 8'b00000001); // clear OVF
	end
	endtask