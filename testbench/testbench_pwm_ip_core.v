

module testbench_pwm_ip_core;

    // Clock, Reset
    reg PCLK, PRESETn;

    // APB signals
    wire PSEL, PWRITE, PENABLE;
    wire [7:0] PWDATA, PRDATA;
    wire PREADY, PSLVERR;
	wire [2:0] PADDR;
	wire pwm_out;

    // Timer signals
    wire irq_ovf,irq_cmpb;
    reg [3:0] clk_counter;

    // Read data storage
    reg [7:0] data_read,data_write;
	integer error_count=0;
    // Instantiate CPU
    cpu CPU (
        .clk(PCLK),
        .rst_n(PRESETn),
        .psel(PSEL),
        .pwrite(PWRITE),
        .penable(PENABLE),
        .pwdata(PWDATA),
        .paddr(PADDR),
        .prdata(PRDATA),
        .pready(PREADY),
        .pslverr(PSLVERR)
    );

    // Instantiate Timer DUT
    pwm_ip_core DUT (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .PSEL(PSEL),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PADDR(PADDR),
        .PWDATA(PWDATA),
        .PRDATA(PRDATA),
        .PREADY(PREADY),
        .PSLVERR(PSLVERR),
        .clk_counter(clk_counter),
		.pwm_out(pwm_out),
        .irq_ovf(irq_ovf),
		.irq_cmpb(irq_cmpb)
		
    );

    // Clock generation
    initial begin
        PCLK = 0;
        forever #5 PCLK = ~PCLK;
    end

    // Reset task
    task reset;
    begin
        PRESETn = 1;
        #5;
        PRESETn = 0;
        #20;
        PRESETn = 1;
    end
    endtask

    // Clock divider simulation
    initial begin
        clk_counter = 4'b0000;
        forever #10 clk_counter = clk_counter + 1;
    end

	task report;
	input integer error_count;
	begin
		if(error_count==0) begin
		$display("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~");
		$display("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ TEST PASSED ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~");
		$display("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~");
		end
		else begin
		$display("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~");
		$display("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ TEST FAILED ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~");
		$display("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~");
		end
	end
	endtask


    // ============================
    // Main test runner
    // ============================
	
	
    initial begin
        reset();
        run();
		#1000;
		report(error_count);
        $finish;
    end
	
`include "test_case.v"

endmodule
