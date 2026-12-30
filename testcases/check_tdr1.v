task run_test();
	begin 
	fail_num = 0;
	$display("===================================================");
	$display("============== Pat name: check_tdr1 ===============");
	$display("===================================================");

	//rst
	//RW
	
	test_bench.sys_rst_n = 0;
	repeat (2) @(posedge sys_clk);
	test_bench.sys_rst_n = 1;

	test_bench.tim_paddr = 12'h008;
	test_bench.tim_psel = 1;
	test_bench.tim_penable = 0;
	test_bench.tim_pwrite = 0;
	repeat (1) @(posedge sys_clk);
	test_bench.tim_penable = 1;
	repeat (1) @(posedge sys_clk);
	test_bench.tim_psel = 0;
	test_bench.tim_penable = 0;

	$display("=========== check_rst_tdr1 ================");
	if (test_bench.tim_prdata === 32'h0000_0000) begin 
		$display("==============================================");
		$display("================ TEST PASESS =================");
		$display("==============================================");
	end 
	else begin 
		$display("==============================================");
		$display("================ TEST FAILED =================");
		$display("==============================================");
	end 
	$display(" Expected: 32'h0000_0000, Actual: 32'h%h", test_bench.tim_prdata);

	$display("============ check_RW_tdr1 =================");
	master_write(12'h008, 32'h0000_0000);
	master_read(12'h008);
	compare( 32'h0000_0000, 2);

	master_write(12'h008, 32'hFFFF_FFFF);
	master_read(12'h008);
	compare( 32'hFFFF_FFFF, 3);

	master_write(12'h008, 32'ha5a5_a5a5);
	master_read(12'h008);
	compare( 32'ha5a5_a5a5, 4);

	master_write(12'h008, 32'hAAAA_AAAA);
	master_read(12'h008);
	compare(32'hAAAA_AAAA, 5);

	



	$display("---------------------------------------");
	if (fail_num != 0) begin 
		$display(" Test_result FAILED ");
	end 
	else begin 
		$display(" Test_result PASSED ");
	end 
	$display("---------------------------------------");
end 
endtask


































