module cpu (clk, rst_n, psel, pwrite, penable,paddr,prdata, pwdata, pready, pslverr);
	input clk,rst_n;
	input pready, pslverr;
	input [7:0] prdata;
	output reg pwrite,penable,psel;
	output reg [7:0] pwdata;
	output reg [2:0] paddr;
	
//-----------------------------
task MOVT;
	input [2:0] address;
	input [7:0] data;
	begin 
	$display("=================================================================================================");
	$display("MOVT is starting writing to register address: %h at time: %t",address,$time);
	  @(posedge clk);
	  #1;
	    psel = 1'b1; pwrite = 1'b1; penable =1'b0; pwdata = data; paddr= address;
	  @(posedge clk);
	  #1;
        penable = 1'b1;
	  @(posedge clk);
      while (pready !=1) @(posedge clk); // check pready = 1? Neu it is 0, wait until it is 1
      #1;
	    psel =1'b0; pwrite = 1'b0; penable = 1'b0; pwdata = 8'h00; paddr = 3'b000;
	$display("MOVT finished writing to register address: %h with read_data: %h at time: %t",address,data,$time);
	$display("=================================================================================================\n");
    end
endtask
//-----------------------------
task MOVF;
	input [2:0] address;
	output reg [7:0] data;
	begin 
	$display("=================================================================================================");
	  $display("MOVF is starting reading to register address: %h at time: %t",address,$time);
	  @(posedge clk);//T1
	  #1;
	    psel = 1'b1; pwrite = 1'b0; penable =1'b0; paddr= address;data=8'h0;
	  @(posedge clk);//T2
	  #1;
        penable = 1'b1;
	  @(posedge clk);//T3
      while(pready !=1) @(posedge clk); // check pready = 1 Neu it is 0, wait until it is 1
		data=prdata;
	  #1;
	    psel =1'b0; pwrite = 1'b0; penable = 1'b0;paddr = 3'b000;

	  $display("MOVF finished reading to register address: %h with read_data: %h at time: %t",address,data,$time);
	  $display("=================================================================================================\n");
    end
endtask

endmodule