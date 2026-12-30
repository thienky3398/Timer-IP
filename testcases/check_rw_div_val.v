task run_test();
	begin 
	fail_num = 0;
	$display("========================================================");
	$display("============= Pat name: check_rw_div_val ===============");
	$display("========================================================");

	master_write(12'h000, 32'h0000_0600);
	master_read(12'h000);
	compare( 32'h0000_0600, 1);

	master_write(12'h000, 32'h0000_0700);
	master_read(12'h000);
	compare( 32'h0000_0700, 2);

	master_write(12'h000, 32'h0000_0800);
	master_read(12'h000);
	compare( 32'h0000_0800, 3);

	master_write(12'h000, 32'h0000_0900);
	master_read(12'h000);
	compare( 32'h0000_0800, 4);

	$display("-----------------------------------------");
	if (fail_num != 0) begin 
		$display(" Test_result FAILED");
	end 
	else begin 
		$display(" Test_result PASSED");
	end 
	$display("-----------------------------------------");
end 
endtask

