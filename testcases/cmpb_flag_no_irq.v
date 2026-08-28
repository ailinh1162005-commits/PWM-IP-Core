integer timeout_cnt_15;
reg [7:0] rand_tdra_cfni, rand_tdrb_cfni;

// ====================================
// TEST 15: CMPB FLAG NO IRQ
// ====================================
	task run;
	repeat (10)
	begin
	#10;
		$display("\n[TEST15] CMPB flag no irq");
		CPU.MOVT(3'b000, 8'b00000000);
		CPU.MOVT(3'b011, 8'b00000011);
		rand_tdra_cfni = $urandom_range(10, 30);
		rand_tdrb_cfni = $urandom_range(1, rand_tdra_cfni - 1);
		CPU.MOVT(3'b001, rand_tdra_cfni);
		CPU.MOVT(3'b010, rand_tdrb_cfni);
		CPU.MOVT(3'b100, 8'b00000000); // TIER=0
		CPU.MOVT(3'b000, 8'b00010000); // Timer ON
		
		timeout_cnt_15 = 0;
		while (!DUT.TSR[1] && timeout_cnt_15 < 5000) begin
			@(posedge PCLK);
			timeout_cnt_15 = timeout_cnt_15 + 1;
		end
		
		// Stop timer to prevent a second CMPB from interfering
		CPU.MOVT(3'b000, 8'b00000000);
		
		CPU.MOVF(3'b011, data_read);
		if (data_read[1] !== 1'b1) begin
			$display("FAILED: CMPB flag not set");
			error_count = error_count + 1;
		end else
			$display("PASSED: CMPB flag set");
		if (irq_cmpb !== 1'b0) begin
			$display("FAILED: irq_cmpb asserted");
			error_count = error_count + 1;
		end else
			$display("PASSED: irq_cmpb not asserted");
	end
	endtask
