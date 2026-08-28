reg [7:0] tcnt_snapshot1, tcnt_snapshot2;

// ====================================
// TEST 6: COUNTER PAUSE
// ====================================
	task run;
	repeat (10)
	begin
	#10;
		$display("\n[TEST6] Counter pause");
		CPU.MOVT(3'b000, 8'b00000000);
		CPU.MOVT(3'b011, 8'b00000011);
		data_write = ($urandom % 71) + 30;
		CPU.MOVT(3'b001, data_write);
		CPU.MOVT(3'b000, 8'b00010000);
		#200;
		CPU.MOVT(3'b000, 8'b00000000);
		#20;
		tcnt_snapshot1 = DUT.TCNT;
		#500;
		tcnt_snapshot2 = DUT.TCNT;
		if (tcnt_snapshot1 !== tcnt_snapshot2) begin
			$display("FAILED: TCNT changed while disabled");
			error_count = error_count + 1;
		end else
			$display("PASSED: TCNT held value");
	end
	endtask
