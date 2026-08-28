integer high_cnt, total_cnt;
reg [7:0] rand_TDRA, rand_TDRB;
real expected_duty, measured_duty;

// ====================================
// TEST 9: PWM NORMAL DUTY
// ====================================
	task run;
	repeat (1)
	begin
	#10;
		$display("\n[TEST9] PWM NORMAL DUTY");
		rand_TDRA = $urandom_range(20, 50);
		rand_TDRB = $urandom_range(1, rand_TDRA-1);
		CPU.MOVT(3'b001, rand_TDRA);
		CPU.MOVT(3'b010, rand_TDRB);
		CPU.MOVT(3'b000, 8'b10010000);
		high_cnt = 0;
		total_cnt = 0;
		repeat (20) @(posedge PCLK);
		repeat (2000) begin
			@(posedge PCLK);
			if (pwm_out) high_cnt = high_cnt + 1;
			total_cnt = total_cnt + 1;
		end
		expected_duty = rand_TDRB * 1.0 / (rand_TDRA + 1);
		measured_duty = high_cnt * 1.0 / total_cnt;
		if ((measured_duty < expected_duty - 0.01) || (measured_duty > expected_duty + 0.01)) begin
			$display("FAILED: PWM duty incorrect");
			error_count = error_count + 1;
		end else
			$display("PASSED: PWM duty correct");
	end
	endtask