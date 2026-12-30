module timer_top
(
	input wire sys_clk,
	input wire sys_rst_n,
	input wire tim_psel,
	input wire tim_penable,
	input wire tim_pwrite,
	input wire [31:0] tim_pwdata,
	input wire [11:0] tim_paddr,
	output reg [31:0] tim_prdata,
	input wire [3:0] tim_pstrb,
	output wire tim_pready,
	output wire tim_pslverr,
	output wire tim_int,
	input wire dbg_mode
	);

	wire wr_en;
	wire rd_en; 

	assign wr_en = tim_penable & tim_pwrite & tim_psel;
	assign rd_en = tim_penable & ~(tim_pwrite) & tim_psel;

	wire wr_tcr = wr_en & (tim_paddr == 12'h000);
	wire wr_tdr0 = wr_en & (tim_paddr == 12'h004);
	wire wr_tdr1 = wr_en & (tim_paddr == 12'h008);
	wire wr_tcmp0 = wr_en & (tim_paddr == 12'h00C);
	wire wr_tcmp1 = wr_en & (tim_paddr == 12'h010);
	wire wr_tier = wr_en & (tim_paddr == 12'h014);
	wire wr_tisr = wr_en & (tim_paddr == 12'h018);
	wire wr_thcsr = wr_en & (tim_paddr == 12'h01C);

	assign tim_pready = 1'b1;
	assign tim_pslverr = 1'b0;

	//tcr
	reg [3:0] div_val;
	reg timer_en ;
	reg div_en;

	always @(posedge sys_clk or negedge sys_rst_n) begin 
		if (!sys_rst_n) begin 
			div_val <= 4'b0001;
			timer_en <= 1'b0;
			div_en <= 1'b0;
		end 
		else if (wr_tcr) begin 
			timer_en <= tim_pwdata[0];
			div_en <= tim_pwdata[1];
			if (tim_pwdata[11:8] <= 4'd8) begin 
				div_val <= tim_pwdata[11:8];
			end 
		end 
	end 
	
	//tdr0 
	reg [31:0] tdr0;
	reg [31:0] tdr1;
	wire [63:0] cnt_next = {tdr1, tdr0} + 1'b1;
	wire cnt_en;
	
	always @(posedge sys_clk or negedge sys_rst_n) begin 
		if (!sys_rst_n) begin 
			tdr0 <= 32'h0000_0000;
		end 
		else if (wr_tdr0) begin 
			tdr0 <= tim_pwdata;
		end 
		else if (cnt_en) begin 
			tdr0 <= cnt_next[31:0];
		end
	end 

	//tdr1
	
	always @(posedge sys_clk or negedge sys_rst_n) begin 
		if (!sys_rst_n) begin 
			tdr1 <= 32'h0000_0000;
		end 
		else if (wr_tdr1) begin 
			tdr1 <= tim_pwdata;
		end 
		else if (cnt_en) begin 
			tdr1 <= cnt_next[63:32];
		end 
	end 
	
	//tcmp0
	reg [31:0] tcmp0;
	
	always @(posedge sys_clk or sys_rst_n) begin 
		if (!sys_rst_n) begin 
			tcmp0 <= 32'hFFFF_FFFF;
		end 
		else if (wr_tcmp0) begin
			tcmp0 <= tim_pwdata;
		end 
	end 
	
	//tcmp1
	reg [31:0] tcmp1;
	
	always @(posedge sys_clk or negedge sys_rst_n) begin 
		if (!sys_clk) begin 
			tcmp1 <= 32'hFFFF_FFFF;
		end 
		else if (wr_tcmp1) begin 
			tcmp1 <= tim_pwdata;
		end 
	end 
	
	//tier 
	reg int_en;
	
	always @(posedge sys_clk or negedge sys_rst_n) begin 
		if (!sys_rst_n) begin 
			int_en <= 1'b0;
		end 
		else if (wr_tier) begin 
			int_en <= tim_pwdata[0];
		end 
	end 

	//tisr
	reg int_st;
	wire int_set = ( {tdr1, tdr0} == {tcmp1, tcmp0} );
	wire int_clr =  wr_tisr & tim_pwdata[1] ;
	
	always @(posedge sys_clk or negedge sys_rst_n) begin 
		if (!sys_rst_n) begin 
			int_st <= 1'b0;
		end 
		else if (int_clr) begin 
			int_st <= 1'b0;
		end 
		else if (int_set) begin 
			int_st <= 1'b1;
		end 
	end 

	//thcsr
	reg halt_req;

	always @(posedge sys_clk or negedge sys_rst_n) begin 
		if (!sys_rst_n) begin 
			halt_req <= 1'b0;
		end 
		else if (wr_thcsr) begin 
			halt_req <= tim_pwdata[0];
		end 
	end 

	//counter 
	reg [63:0] cnt;

	always @(posedge sys_clk or negedge sys_rst_n) begin 
		if (!sys_rst_n) begin 
			cnt <= 64'h0;    
		end 
		else begin 
			if (wr_tdr0) begin 
				cnt[31:0] <= tim_pwdata;
			end 
			else if (wr_tdr1) begin 
				cnt[63:32] <= tim_pwdata;
			end 
			else if (cnt_en) begin 
				cnt <= cnt + 1'b1;
			end 
		end 
	end 

	//counter control
	wire [8:0] limit;
	reg [8:0] int_cnt;
	wire en_count_up;

	wire cnt_rst = !timer_en | !div_en | (int_cnt == limit);
	assign en_count_up = timer_en & div_en & (div_val != 4'b0);
	assign limit = (8'd1 << div_val) - 8'd1;

	always @(posedge sys_clk or negedge sys_rst_n) begin 
		if (!sys_rst_n) begin 
			cnt <= 8'h0;
		end 
		else begin 
			if (cnt_rst) begin 
				int_cnt <= 8'h0;
			end 
			else if (en_count_up) begin 
				int_cnt <= int_cnt + 1'b1;
			end 
		end 
	end 
	
	wire and_gate_1 = (!div_en) & timer_en;
	wire and_gate_2 = (div_val != 4'h0) & div_en & timer_en & (int_cnt == limit) ;
	wire and_gate_3 = (div_val == 4'h0) & div_en & timer_en;

	assign count_en = and_gate_1 | and_gate_2 | and_gate_3;
	
	always @(*) begin 
		if (rd_en) begin 
			case (tim_paddr) 
				12'h000: tim_prdata = {20'h0, div_val, 6'b0, div_en, timer_en};
				12'h004: tim_prdata = tdr0;
				12'h008: tim_prdata = tdr1;
				12'h00C: tim_prdata = tcmp0;
				12'h010: tim_prdata = tcmp1;
				12'h014: tim_prdata = {31'h0, int_en};
				12'h018: tim_prdata = {31'h0, int_st};
				12'h01C: tim_prdata = {31'h0, halt_req};
				default: tim_prdata = 32'h0000_0000;
			endcase 
		end 
	end 

endmodule 
	 











