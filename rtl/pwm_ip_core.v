module pwm_ip_core (
    input  wire        PCLK,
    input  wire        PRESETn,
    input  wire        PSEL,
    input  wire        PENABLE,
    input  wire        PWRITE,
    input  wire [2:0]  PADDR,        
    input  wire [7:0]  PWDATA,
    input  wire [3:0]  clk_counter,

    output reg  [7:0]  PRDATA,
    output reg         pwm_out,
    output wire        irq_ovf,      //  interrupt overflow
    output wire        irq_cmpb,     //  interrupt compare B
    output reg         PREADY,
    output wire        PSLVERR
);

// ==================================================
// INTERNAL REGISTERS
// ==================================================
	reg [7:0] TCR;
	reg [7:0] TDRA;
	reg [7:0] TDRB;
	reg [7:0] TCNT;
	reg [1:0] TSR;
	reg [1:0] TIER;   

	reg [4:0] psel_reg;
	reg clk_in, clk_in_delay;
	wire temp;

// ==================================================
// ADDRESS DECODE
// ==================================================
	always @(PSEL or PADDR) begin
		if (!PSEL)
			psel_reg <= 5'b00000;
		else begin
			case (PADDR)
				3'b000: psel_reg <= 5'b00001; // TCR
				3'b001: psel_reg <= 5'b00010; // TDRA
				3'b010: psel_reg <= 5'b00100; // TDRB
				3'b011: psel_reg <= 5'b01000; // TSR
				3'b100: psel_reg <= 5'b10000; // TIER
				default: psel_reg <= 5'b00000;
			endcase
		end
	end

// ==================================================
//						 TCR
// ==================================================
	always @(posedge PCLK or negedge PRESETn) begin
		if (!PRESETn)
			TCR <= 8'h00;
		else if (psel_reg[0] && PENABLE && PWRITE && PREADY)
			TCR <= PWDATA;
		else
			TCR <= TCR;
	end

// ==================================================
// 						TDRA
// ==================================================
	always @(posedge PCLK or negedge PRESETn) begin
		if (!PRESETn)
			TDRA <= 8'hFF;
		else if (psel_reg[1] && PENABLE && PWRITE && PREADY)
			TDRA <= PWDATA;
		else
			TDRA <= TDRA;
	end

// ==================================================
// 						TDRB
// ==================================================
	always @(posedge PCLK or negedge PRESETn) begin
		if (!PRESETn)
			TDRB <= 8'h00;
		else if (psel_reg[2] && PENABLE && PWRITE && PREADY)
			TDRB <= PWDATA;
		else
			TDRB <= TDRB;
	end

// ==================================================
// 				TIER (INT ENABLE)
// ==================================================
	always @(posedge PCLK or negedge PRESETn) begin
		if (!PRESETn)
			TIER <= 2'h00;
		else if (psel_reg[4] && PENABLE && PWRITE && PREADY)
			TIER <= PWDATA[1:0];
		else
			TIER <= TIER;
	end

// ==================================================
// 						clk select
// ==================================================
	always @(*) begin
        case (TCR[1:0])
	      2'b00: clk_in = clk_counter[0];
          2'b01: clk_in = clk_counter[1];
          2'b10: clk_in = clk_counter[2];
          2'b11: clk_in = clk_counter[3];
          default: clk_in = clk_counter[0]; 
        endcase
    end
// ==================================================
// 						Generate temp
// ==================================================
	always @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn)
            clk_in_delay <= 1'b0;
        else
            clk_in_delay <= clk_in ;
			
    end

    // Logic phát hiện cạnh lên
    assign temp = clk_in& ~clk_in_delay;


// ==================================================
// 					TCNT 
// ==================================================
	always @(posedge PCLK or negedge PRESETn) begin
		if (!PRESETn)
			TCNT <= 8'h00;
		else if (TCR[4]==1'b1 && temp==1'b1) 
			begin
				if (TCNT == TDRA)
					TCNT <= 8'h00;
				else
					TCNT <= TCNT + 1;
			end

		else
			TCNT <= TCNT;
	end

// ==================================================
// 							TSR
// ==================================================
//  Status of Hardware: Only HW to set this bit. 
//  SW only clear this bit to 0, can not set this bit to 1 
// HW must have higher priory than SW  
// ==================================================
// 				TSR[0] - OVF
// ==================================================
	always @(posedge PCLK or negedge PRESETn) begin
		if (!PRESETn)
			TSR[0] <= 1'b0;
		else if (TCR[4] && temp && (TCNT == TDRA))
			TSR[0] <= 1'b1;  // set
		else if (psel_reg[3] && PENABLE && PWRITE && PREADY && PWDATA[0])
			TSR[0] <= 1'b0;  // clear
		else
			  TSR[0] <= TSR[0];
	end

// ==================================================
// 				TSR[1] - CMPB
// ==================================================
	always @(posedge PCLK or negedge PRESETn) begin
		if (!PRESETn)
			TSR[1] <= 1'b0;
		else if (TCR[4] && temp && (TCNT == TDRB)) //HW set
			TSR[1] <= 1'b1;  // set	
		else if (psel_reg[3] && PENABLE && PWRITE && PWDATA[1]) //SW clear
			TSR[1] <= 1'b0;  // clear
		else
			TSR[1] <= TSR[1];
	end

// ==================================================
// 					PWM OUTPUT 
// ==================================================

	always @(posedge PCLK or negedge PRESETn) begin
		if (!PRESETn)
			pwm_out <= 1'b0;

		// timer disable → tắt PWM luôn
		else if (!TCR[4])
			pwm_out <= 1'b0;

		// không bật PWM mode → tắt
		else if (!TCR[7])
			pwm_out <= 1'b0;

		// PWM hoạt động
		else if (temp) 
			begin
				if (TDRB == 8'd0)
					pwm_out <= 1'b0;

				else if (TDRB == TDRA)
					pwm_out <= 1'b1;

				else begin
					if (TCNT == 8'd0)
						pwm_out <= 1'b1;
					else if (TCNT == TDRB)
						pwm_out <= 1'b0;
				end
			end
		else pwm_out <= pwm_out;
	end

// ==================================================
// 				INTERRUPT OUTPUT
// ==================================================
	assign irq_ovf  = TSR[0] & TIER[0];
	assign irq_cmpb = TSR[1] & TIER[1];

// ==================================================
// 					READ LOGIC
// ==================================================
always @(*) begin
    if (PSEL && PENABLE && !PWRITE && PREADY) begin
        case (PADDR)
            3'b000: PRDATA = TCR;
            3'b001: PRDATA = TDRA;
            3'b010: PRDATA = TDRB;
            3'b011: PRDATA = {6'b0, TSR};
            3'b100: PRDATA = {6'b0, TIER};
            default: PRDATA = 8'h00;
        endcase
    end
    else begin
        PRDATA = 8'h00;
    end
end

// ==================================================
// 						APB
// ==================================================
	`ifdef SYNTHESIS
	always @(*) PREADY = 1'b1;
	`else
	always @(posedge PCLK or negedge PRESETn) begin
		if (!PRESETn) begin
		  PREADY <= 1'b1;
	    end else begin
	      PREADY <= $random();
	    end
	`endif
	end
	assign PSLVERR = 1'b0;

endmodule
