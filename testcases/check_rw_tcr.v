task run_test();
	begin
	fail_num = 0;	
	$display("=======================================================");
	$display("============== Pat name: check_rw_tcr =================");
       	$display("=======================================================");
	
	master_write(12'h000, 32'h0000_0000);
	master_read(12'h000);
	compare(32'h0000_0000, 1);

	master_write(12'h000, 32'hFFFF_FFFF);
	master_read(12'h000);
	compare(32'h0000_0003, 2);

	master_write(12'h000, 32'h5555_5555);
	master_read(12'h000);
	compare(32'h0000_0501, 3);

	master_write(12'h000, 32'hA5A5_A5A5);
	master_read(12'h000);
	compare(32'h0000_0501, 4);

	master_write(12'h000, 32'hAAAA_AAAA);
	master_read(12'h000);
	compare(32'h0000_0502, 5);

	$display("------------------------------------------------------");
	if ( fail_num != 0) begin 
		$display(" Test_result FAILED");
	end 
	else begin 
		$display(" Test_result PASSED");
	end 
	$display("------------------------------------------------------");
	end 
endtask 
