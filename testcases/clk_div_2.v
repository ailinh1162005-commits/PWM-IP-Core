integer timeout_div2;
reg [7:0] rand_tdra_d2;

// ====================================
// TEST 16: CLOCK DIV 2
// ====================================
	task run;
	repeat (5)
	begin
	#10;
		$display("\n[TEST16] Clock div 2");
		CPU.MOVT(3'b000, 8'b00000000);
		CPU.MOVT(3'b011, 8'b00000011);
		rand_tdra_d2 = $urandom_range(3, 10);
		CPU.MOVT(3'b001, rand_tdra_d2);
		CPU.MOVT(3'b000, 8'b00010000); // PCLK/2
		timeout_div2 = 0;
		while (!DUT.TSR[0] && timeout_div2 < 5000) begin
			@(posedge PCLK);
			timeout_div2 = timeout_div2 + 1;
		end
		if (timeout_div2 >= 5000) begin
			$display("FAILED: Timeout (TDRA=%0d)", rand_tdra_d2);
			error_count = error_count + 1;
		end else
			$display("PASSED: OVF detected (TDRA=%0d)", rand_tdra_d2);
	end
	endtask
