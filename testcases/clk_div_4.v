integer timeout_div4;
reg [7:0] rand_tdra_d4;

// ====================================
// TEST 17: CLOCK DIV 4
// ====================================
	task run;
	repeat (5)
	begin
	#10;
		$display("\n[TEST17] Clock div 4");
		CPU.MOVT(3'b000, 8'b00000000);
		CPU.MOVT(3'b011, 8'b00000011);
		rand_tdra_d4 = $urandom_range(3, 10);
		CPU.MOVT(3'b001, rand_tdra_d4);
		CPU.MOVT(3'b000, 8'b00010001); // PCLK/4
		timeout_div4 = 0;
		while (!DUT.TSR[0] && timeout_div4 < 5000) begin
			@(posedge PCLK);
			timeout_div4 = timeout_div4 + 1;
		end
		if (timeout_div4 >= 5000) begin
			$display("FAILED: Timeout (TDRA=%0d)", rand_tdra_d4);
			error_count = error_count + 1;
		end else
			$display("PASSED: OVF detected (TDRA=%0d)", rand_tdra_d4);
	end
	endtask
