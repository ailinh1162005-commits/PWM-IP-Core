integer high_cnt_d0, total_cnt_d0;

// ====================================
// TEST 7: PWM DUTY 0
// ====================================
	task run;
	repeat (10)
	begin
	#10;
		$display("\n[TEST7] PWM duty 0%%");
		CPU.MOVT(3'b000, 8'b00000000);
		CPU.MOVT(3'b011, 8'b00000011);
		data_write = $urandom_range(10, 50);
		CPU.MOVT(3'b001, data_write);
		CPU.MOVT(3'b010, 8'd0);
		CPU.MOVT(3'b000, 8'b10010000);
		repeat (20) @(posedge PCLK);
		high_cnt_d0 = 0;
		total_cnt_d0 = 0;
		repeat (500) begin
			@(posedge PCLK);
			if (pwm_out) high_cnt_d0 = high_cnt_d0 + 1;
			total_cnt_d0 = total_cnt_d0 + 1;
		end
		if (high_cnt_d0 !== 0) begin
			$display("FAILED: PWM HIGH");
			error_count = error_count + 1;
		end else
			$display("PASSED: PWM always LOW");
	end
	endtask
