task run_test ();
	begin 
	fail_num = 0;
	$display("==========================================================");
	$display("=============== Pat name: check_rst_tcr ==================");
	$display("==========================================================");

	test_bench.sys_rst_n = 0;
	#10;
	test_bench.sys_rst_n = 1;

	test_bench.tim_paddr = 12'h000;
	test_bench.tim_psel = 1;
	test_bench.tim_pwrite = 0;
	test_bench.tim_penable = 0;
	#10;
	test_bench.tim_penable = 1;
	#10;
	test_bench.tim_psel = 0;
	test_bench.tim_penable = 1;

	if ( test_bench.tim_prdata === 32'h0000_0100) begin 
		$display("=================================================");
		$display("================== TEST PASSED ==================");
		$display("=================================================");
	end 
	else begin 
		$display("=================================================");
		$display("================== TEST FAILED ==================");
		$display("=================================================");
		fail_num = 1;
	end 
	$display(" Expected: 32'h0000_0100, Actual: 32'h%h", test_bench.tim_prdata);

	$display("---------------------------------------------------------");
	if (fail_num != 0) begin 
		$display(" Test_result FAILED ");
	end 
	else begin 
		$display(" Test_result PASSED");
	end 
	$display("---------------------------------------------------------");
	end 
endtask 







