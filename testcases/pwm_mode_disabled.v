integer high_cnt_md, total_cnt_md;
reg [7:0] rand_tdra_md, rand_tdrb_md;

// ====================================
// TEST 10: PWM MODE DISABLED
// ====================================
	task run;
	repeat (10)
	begin
	#10;
		$display("\n[TEST10] PWM mode disabled");
		CPU.MOVT(3'b000, 8'b00000000);
		CPU.MOVT(3'b011, 8'b00000011);
		rand_tdra_md = $urandom_range(10, 50);
		rand_tdrb_md = $urandom_range(1, rand_tdra_md - 1);
		CPU.MOVT(3'b001, rand_tdra_md);
		CPU.MOVT(3'b010, rand_tdrb_md);
		CPU.MOVT(3'b000, 8'b00010000); // Timer ON, PWM OFF
		repeat (20) @(posedge PCLK);
		high_cnt_md = 0;
		total_cnt_md = 0;
		repeat (500) begin
			@(posedge PCLK);
			if (pwm_out) high_cnt_md = high_cnt_md + 1;
			total_cnt_md = total_cnt_md + 1;
		end
		if (high_cnt_md !== 0) begin
			$display("FAILED: PWM HIGH");
			error_count = error_count + 1;
		end else
			$display("PASSED: PWM always LOW");
	end
	endtask
