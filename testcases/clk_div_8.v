integer timeout_div8;
reg [7:0] rand_tdra_d8;

// ====================================
// TEST 18: CLOCK DIV 8
// ====================================
	task run;
	repeat (5)
	begin
	#10;
		$display("\n[TEST18] Clock div 8");
		CPU.MOVT(3'b000, 8'b00000000);
		CPU.MOVT(3'b011, 8'b00000011);
		rand_tdra_d8 = $urandom_range(3, 10);
		CPU.MOVT(3'b001, rand_tdra_d8);
		CPU.MOVT(3'b000, 8'b00010010); // PCLK/8
		timeout_div8 = 0;
		while (!DUT.TSR[0] && timeout_div8 < 10000) begin
			@(posedge PCLK);
			timeout_div8 = timeout_div8 + 1;
		end
		if (timeout_div8 >= 10000) begin
			$display("FAILED: Timeout (TDRA=%0d)", rand_tdra_d8);
			error_count = error_count + 1;
		end else
			$display("PASSED: OVF detected (TDRA=%0d)", rand_tdra_d8);
	end
	endtask
