task run_test();
	begin 
	fail_num = 0;
	$display("=========================================================");
	$display("============== Pat name: check_tdr0 =====================");
	$display("=========================================================");

	$display("================== check_rst_tdr0 =======================");

	test_bench.sys_rst_n = 0;
	#10;
	test_bench.sys_rst_n = 1;

	master_read(12'h004);
	compare( 32'h0000_0000, 1); //check reset 


	master_write(12'h004, 32'h0000_0000);
	master_read(12'h004);
	compare(32'h0000_0000, 2);

	master_write(12'h004, 32'hFFFF_FFFF);
	master_read(12'h004);
	compare( 32'hFFFF_FFFF, 3);

	master_write(12'h004, 32'hA5A5_A5A5);
	master_read(12'h004);
	compare( 32'ha5a5_a5a5, 4);

	master_write(12'h004, 32'haaaa_aaaa);
	master_read(12'h004);
	compare( 32'haaaa_aaaa, 5);







	$display("------------------------------------");
	if (fail_num != 0 ) begin 
		$display(" Test_result FAILED");
	end 
	else begin 
		$display(" Test_result PASSED");
	end 
	$display("------------------------------------");

end 
endtask






































