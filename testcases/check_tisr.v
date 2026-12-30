task run_test();
	begin 
	fail_num = 0;
	$display("======================================================");
	$display("============== Pat name: check_tisr ==================");
	$display("======================================================");
	
	test_bench.sys_rst_n = 0;
	#10;
	test_bench.sys_rst_n = 1;

	master_read(12'h018);
	compare(32'h0000_0000, 1);

	$display("-----------------------------------");
	if (fail_num != 0) begin 
		$display(" Test_result FAILED");
	end 
	else begin 
		$display(" Test_result PASSED");
	end
	$display("-----------------------------------");
end 
endtask
































