integer timeout_cnt_12;

// ====================================
// TEST 12: OVF INTERRUPT ENABLED
// ====================================
	task run;
	repeat (10)
	begin
	#10;
		$display("\n[TEST12] OVF interrupt enabled");
		CPU.MOVT(3'b000, 8'b00000000);
		CPU.MOVT(3'b011, 8'b00000011);
		data_write = $urandom_range(3, 20);
		CPU.MOVT(3'b001, data_write);
		CPU.MOVT(3'b100, 8'b00000001); // TIER[0]=1
		CPU.MOVT(3'b000, 8'b00010000); // Timer ON
		
		timeout_cnt_12 = 0;
		while (!DUT.TSR[0] && timeout_cnt_12 < 5000) begin
			@(posedge PCLK);
			timeout_cnt_12 = timeout_cnt_12 + 1;
		end
		
		CPU.MOVF(3'b011, data_read);
		if (data_read[0] !== 1'b1) begin
			$display("FAILED: OVF flag not set");
			error_count = error_count + 1;
		end else
			$display("PASSED: OVF flag set");
		if (irq_ovf !== 1'b1) begin
			$display("FAILED: irq_ovf not asserted");
			error_count = error_count + 1;
		end else
			$display("PASSED: irq_ovf asserted");
		// Stop timer to prevent a second OVF from interfering with our clear operation
		CPU.MOVT(3'b000, 8'b00000000);
			
		CPU.MOVT(3'b011, 8'b00000001);
		#20;
		if (irq_ovf !== 1'b0) begin
			$display("FAILED: irq_ovf not deasserted");
			error_count = error_count + 1;
		end else
			$display("PASSED: irq_ovf deasserted");
	end
	endtask
