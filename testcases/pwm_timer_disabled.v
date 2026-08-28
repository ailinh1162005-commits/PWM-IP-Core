integer high_cnt_td, total_cnt_td;
reg [7:0] rand_tdra_td, rand_tdrb_td;

// ====================================
// TEST 11: PWM TIMER DISABLED
// ====================================
	task run;
	repeat (10)
	begin
	#10;
		$display("\n[TEST11] PWM timer disabled");
		CPU.MOVT(3'b000, 8'b00000000);
		CPU.MOVT(3'b011, 8'b00000011);
		rand_tdra_td = ($urandom % 41) + 10;
		rand_tdrb_td = ($urandom % (rand_tdra_td - 1)) + 1;
		CPU.MOVT(3'b001, rand_tdra_td);
		CPU.MOVT(3'b010, rand_tdrb_td);
		CPU.MOVT(3'b000, 8'b10000000); // PWM ON, Timer OFF
		repeat (20) @(posedge PCLK);
		high_cnt_td = 0;
		total_cnt_td = 0;
		repeat (500) begin
			@(posedge PCLK);
			if (pwm_out) high_cnt_td = high_cnt_td + 1;
			total_cnt_td = total_cnt_td + 1;
		end
		if (high_cnt_td !== 0) begin
			$display("FAILED: PWM HIGH");
			error_count = error_count + 1;
		end else
			$display("PASSED: PWM always LOW");
	end
	endtask
