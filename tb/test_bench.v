module test_bench;
	reg sys_clk;
	reg sys_rst_n;
	reg tim_psel;
	reg tim_penable;
	reg tim_pwrite;
	reg [11:0] tim_paddr;
	reg [31:0] tim_pwdata;
	wire [31:0] tim_prdata;
	wire tim_pslverr;
	wire tim_pready;
	wire tim_int;
	reg [3:0] tim_pstrb;
	reg dbg_mode;
	integer fail_num;
	
	timer_top dut(.*);
	`include "run_test.v"

	initial begin 
		sys_clk = 0;
		forever #25 sys_clk = ~sys_clk;
	end 

	task compare;
		input [31:0] expected_data;
		input integer test_num;
		begin 
			if (tim_prdata === expected_data) begin 
				$display("========================================================");
				$display("================= TEST %0d PASSED ======================", test_num);
				$display("========================================================");
				$display(" Expected: 32'h%h, Actual: 32'h%h", expected_data, tim_prdata);
			end 
			else begin 
				$display("========================================================");
				$display("================= TEST %0d FAILED ======================", test_num);
				$display("========================================================");
				$display(" Expected: 32'h%h, Actual: 32'h%h", expected_data, tim_prdata);
				fail_num = 1;
			end 
		end 
endtask
		
	task master_write;
		input [11:0] w_addr;
		input [31:0] w_data;
		begin 
		@(posedge sys_clk);
		tim_psel = 1'b1;
		tim_pwrite = 1'b1;
		tim_penable = 1'b0;
		tim_paddr = w_addr;
		tim_pwdata = w_data;
		
		@(posedge sys_clk);
		tim_penable = 1'b1;

		@(posedge sys_clk); 
		tim_psel = 1'b0;
		tim_pwrite = 1'b0;
		tim_penable = 1'b0;
end 
endtask

	task master_read;
		input [11:0] r_addr;
		begin
		@(posedge sys_clk);
		tim_psel = 1'b1;
		tim_pwrite = 1'b0;
		tim_penable = 1'b0;
		tim_paddr = r_addr;
		
		@(posedge sys_clk);
		tim_penable = 1'b1;

		@(posedge sys_clk); 
		tim_penable = 1'b0;
		tim_psel = 1'b0;
	end 
endtask

	initial begin 
		run_test();
		#100;
		$finish;
	end 
	endmodule 

