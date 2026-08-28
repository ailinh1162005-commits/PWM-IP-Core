// ====================================
// TEST 1: TCR WRITE/READ
// ====================================
	task run;
		repeat (10)
		begin
		#10;
		$display("\n[TEST1] TCR write - read ");
		data_write = $random();
		CPU.MOVT(3'b000, data_write);
		CPU.MOVF(3'b000, data_read);
		
		if(data_read !== data_write)
		begin
			$display("FAILED: TCR mismatch ");
			error_count = error_count + 1;
		end
		else 
			$display("PASSED: TCR correct ");
		end
	endtask
		