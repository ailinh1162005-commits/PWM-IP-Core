integer timeout_cnt_13;
reg [7:0] rand_tdra_irqc, rand_tdrb_irqc;

// ====================================
// TEST 13: CMPB INTERRUPT ENABLED
// ====================================
	task run;
	repeat (10)
	begin
	#10;
		$display("\n[TEST13] CMPB interrupt enabled");
		CPU.MOVT(3'b000, 8'b00000000);
		CPU.MOVT(3'b011, 8'b00000011);
		rand_tdra_irqc = $urandom_range(10, 30);
		rand_tdrb_irqc = $urandom_range(1, rand_tdra_irqc - 1);
		CPU.MOVT(3'b001, rand_tdra_irqc);
		CPU.MOVT(3'b010, rand_tdrb_irqc);
		CPU.MOVT(3'b100, 8'b00000010); // TIER[1]=1
		CPU.MOVT(3'b000, 8'b00010000); // Timer ON
		
		timeout_cnt_13 = 0;
		while (!DUT.TSR[1] && timeout_cnt_13 < 5000) begin
			@(posedge PCLK);
			timeout_cnt_13 = timeout_cnt_13 + 1;
		end
		
		// Stop timer to prevent a second CMPB from interfering with our clear operation
		CPU.MOVT(3'b000, 8'b00000000);
		
		CPU.MOVF(3'b011, data_read);
		if (data_read[1] !== 1'b1) begin
			$display("FAILED: CMPB flag not set");
			error_count = error_count + 1;
		end else
			$display("PASSED: CMPB flag set");
		if (irq_cmpb !== 1'b1) begin
			$display("FAILED: irq_cmpb not asserted");
			error_count = error_count + 1;
		end else
			$display("PASSED: irq_cmpb asserted");
			
		CPU.MOVT(3'b011, 8'b00000010);
		#20;
		if (irq_cmpb !== 1'b0) begin
			$display("FAILED: irq_cmpb not deasserted");
			error_count = error_count + 1;
		end else
			$display("PASSED: irq_cmpb deasserted");
	end
	endtask
