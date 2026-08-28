// ====================================
// TEST 2: TDRA WRITE/READ
// ====================================
	task run;
		repeat (10)
		begin
		#10;
		$display("\n[TEST2] TDRA write - read ");
		data_write = $random();
		CPU.MOVT(3'b001, data_write);
		CPU.MOVF(3'b001, data_read);
		
		if(data_read !== data_write)
		begin
			$display("FAILED: TDRA mismatch ");
			error_count = error_count + 1;
		end
		else 
			$display("PASSED: TDRA correct ");
		end
	endtask
		