integer timeout_cov;

// ====================================
// TEST 22: COVERAGE HOLES
// ====================================
	task run;
	begin
	#10;
		$display("\n[TEST22] Covering edge cases");
		
		// 1. Invalid Address Read/Write (Cover 'default' branches)
		$display("Testing Invalid Address (PADDR=5,6,7)...");
		CPU.MOVT(3'b101, 8'b11111111); // Write to address 5
		CPU.MOVF(3'b110, data_read);   // Read from address 6
		CPU.MOVF(3'b111, data_read);   // Read from address 7
		
		// Read from TIER (addr 4) to hit PWRITE=0 when psel_reg[4]=1
		CPU.MOVF(3'b100, data_read);
		
		// 2. Clear TSR with PWDATA=0 (Cover FEC Condition for PWDATA[0] and PWDATA[1] == 0)
		$display("Testing TSR write with 0...");
		CPU.MOVT(3'b000, 8'b00000000); // Stop timer
		CPU.MOVT(3'b011, 8'b00000011); // Clean slate
		CPU.MOVT(3'b001, 8'b00000010); // TDRA = 2
		CPU.MOVT(3'b010, 8'b00000001); // TDRB = 1
		CPU.MOVT(3'b000, 8'b00010000); // Timer ON
		
		timeout_cov = 0;
		while (!DUT.TSR[0] && timeout_cov < 500) begin
			@(posedge PCLK);
			timeout_cov = timeout_cov + 1;
		end
		
		CPU.MOVT(3'b000, 8'b00000000); // Stop timer
		
		// At this point both TSR[0] and TSR[1] should be 1
		// Write 0 to them (should NOT clear them)
		CPU.MOVT(3'b011, 8'b00000000); 
		
		CPU.MOVF(3'b011, data_read);
		if (data_read !== 8'b00000011) begin
			$display("FAILED: TSR was incorrectly cleared by writing 0");
			error_count = error_count + 1;
		end else begin
			$display("PASSED: TSR unaffected by writing 0");
		end
		
		// Finally clean up
		CPU.MOVT(3'b011, 8'b00000011);
	end
	endtask
