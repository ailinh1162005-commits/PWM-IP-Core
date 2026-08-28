integer low_cnt_d100, total_cnt_d100;

// ====================================
// TEST 8: PWM DUTY 100
// ====================================
	task run;
	repeat (10)
	begin
	#10;
		$display("\n[TEST8] PWM duty 100%%");
		CPU.MOVT(3'b000, 8'b00000000);
		CPU.MOVT(3'b011, 8'b00000011);
		data_write = $urandom_range(10, 50);
		CPU.MOVT(3'b001, data_write);
		CPU.MOVT(3'b010, data_write);
		CPU.MOVT(3'b000, 8'b10010000);
		repeat (50) @(posedge PCLK);
		low_cnt_d100 = 0;
		total_cnt_d100 = 0;
		repeat (500) begin
			@(posedge PCLK);
			if (!pwm_out) low_cnt_d100 = low_cnt_d100 + 1;
			total_cnt_d100 = total_cnt_d100 + 1;
		end
		if (low_cnt_d100 !== 0) begin
			$display("FAILED: PWM LOW");
			error_count = error_count + 1;
		end else
			$display("PASSED: PWM always HIGH");
	end
	endtask
