integer timeout_cnt_14;
reg [7:0] rand_tdra_ofni;

// ====================================
// TEST 14: OVF FLAG NO IRQ
// ====================================
	task run;
	repeat (10)
	begin
	#10;
		$display("\n[TEST14] OVF flag no irq");
		CPU.MOVT(3'b000, 8'b00000000);
		CPU.MOVT(3'b011, 8'b00000011);
		rand_tdra_ofni = $urandom_range(3, 20);
		CPU.MOVT(3'b001, rand_tdra_ofni);
		CPU.MOVT(3'b100, 8'b00000000); // TIER=0
		CPU.MOVT(3'b000, 8'b00010000); // Timer ON
		
		timeout_cnt_14 = 0;
		while (!DUT.TSR[0] && timeout_cnt_14 < 5000) begin
			@(posedge PCLK);
			timeout_cnt_14 = timeout_cnt_14 + 1;
		end
		
		// Stop timer to prevent a second OVF from interfering
		CPU.MOVT(3'b000, 8'b00000000);
		
		CPU.MOVF(3'b011, data_read);
		if (data_read[0] !== 1'b1) begin
			$display("FAILED: OVF flag not set");
			error_count = error_count + 1;
		end else
			$display("PASSED: OVF flag set");
		if (irq_ovf !== 1'b0) begin
			$display("FAILED: irq_ovf asserted");
			error_count = error_count + 1;
		end else
			$display("PASSED: irq_ovf not asserted");
	end
	endtask
