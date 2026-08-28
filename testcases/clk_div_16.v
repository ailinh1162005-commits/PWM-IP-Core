integer timeout_div16;
reg [7:0] rand_tdra_d16;

// ====================================
// TEST 19: CLOCK DIV 16
// ====================================
	task run;
	repeat (5)
	begin
	#10;
		$display("\n[TEST19] Clock div 16");
		CPU.MOVT(3'b000, 8'b00000000);
		CPU.MOVT(3'b011, 8'b00000011);
		rand_tdra_d16 = $urandom_range(3, 10);
		CPU.MOVT(3'b001, rand_tdra_d16);
		CPU.MOVT(3'b000, 8'b00010011); // PCLK/16
		timeout_div16 = 0;
		while (!DUT.TSR[0] && timeout_div16 < 20000) begin
			@(posedge PCLK);
			timeout_div16 = timeout_div16 + 1;
		end
		if (timeout_div16 >= 20000) begin
			$display("FAILED: Timeout (TDRA=%0d)", rand_tdra_d16);
			error_count = error_count + 1;
		end else
			$display("PASSED: OVF detected (TDRA=%0d)", rand_tdra_d16);
	end
	endtask
