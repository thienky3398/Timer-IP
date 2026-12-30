task run_test();
	begin 
	fail_num = 0;
	$display("===============================================================");
	$display("================== Pat name: check_tcmp0 ======================");
	$display("===============================================================");

	test_bench.sys_rst_n = 0;
	#10;
	test_bench.sys_rst_n = 1;

	master_read(12'h00C);
	compare( 32'hFFFF_FFFF, 1); //check reset 


	master_write(12'h00C, 32'h0000_0000);
	master_read(12'h00C);
	compare( 32'h0000_0000, 2);

	master_write(12'h00C, 32'h5555_5555);
	master_read(12'h00C);
	compare( 32'h5555_5555, 3);

	master_write(12'h00C, 32'hA5A5_A5A5);
	master_read(12'h00C);
	compare( 32'ha5a5_a5a5, 4);

	master_write(12'h00C, 32'hAAAA_AAAA);
	master_read(12'h00C);
	compare( 32'hAAAA_AAAA, 5);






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




















