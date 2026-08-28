// ====================================
// TEST 3: TDRA WRITE/READ
// ====================================
	task run;
		repeat (10)
		begin
		#10;
		$display("\n[TEST3] TDRB write - read ");
		data_write = $random();
		CPU.MOVT(3'b010, data_write);
		CPU.MOVF(3'b010, data_read);
		
		if(data_read !== data_write)
		begin
			$display("FAILED: TDRB mismatch ");
			error_count = error_count + 1;
		end
		else 
			$display("PASSED: TDRB correct ");
		end
	endtask
		