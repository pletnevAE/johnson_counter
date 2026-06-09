//=====================================================================================
//		Johnson Counter Testbench Module
//
//		The module is used to test the Johnson Counter.
//		The test was conducted in ModelSim 10.6d.
//		To verify the correct operation of the Johnson Counter module, it's necessary to display signal waveforms.
//		The console displays messages about the start of test and errors;
//		Finally, a success/failure message is displayed, along with the number of errors, if any.
//
//=====================================================================================

`timescale 1 ns / 1 ps

module testbench;

//=====================================================================================
// Testbench parameters
//=====================================================================================
parameter CLK_PERIOD = 20;
parameter RESET_CYCLES = 10;
parameter COUNT_CYCLES = 100;
parameter WIDTH = 4;

localparam SEQ_LEN = 2 * WIDTH;

logic clk;
logic rst_n;
logic clk_enable;
logic [WIDTH - 1:0] data_out;

integer error_count = 0;
integer i = 0;
logic [WIDTH - 1:0] expected_sequence[SEQ_LEN];

//=====================================================================================
// Johnson Counter Instantiation
//=====================================================================================
johnson_counter #(.WIDTH(WIDTH)) dut
(
	.clk(clk),
	.rst_n(rst_n),
	.clk_enable(clk_enable),
	.data_out(data_out)
);

//=====================================================================================
// Clock signal generation
//=====================================================================================
initial begin
	clk = 0;
	forever clk = #(CLK_PERIOD/2) ~clk;
end

//=====================================================================================
// Reference Model Initialization
//=====================================================================================
task automatic expected_init ();
	logic [WIDTH - 1:0] temp_state = '0;
	
	for (int i = 0; i < SEQ_LEN; i++) begin
		expected_sequence[i] = temp_state;
		temp_state = {~temp_state[0], temp_state[WIDTH - 1:1]};
	end
endtask

//=====================================================================================
// Checking the correct operation of the Clock Enable
//=====================================================================================
task automatic clk_enable_check ();
	repeat (10) begin
		@(posedge clk);
	end
	#1;
	if (data_out != {WIDTH{1'b0}}) begin
		$error("[FAIL] Counter advanced while Clock Enable was disabled. Got: %b.", data_out);
		error_count++;
	end
	else begin
		$display("[PASS] Clock Enable behave correctly.");
	end
endtask

//=====================================================================================
// Checking the normal operation mode of the counter
//=====================================================================================
task automatic sequence_check ();
	repeat (COUNT_CYCLES) begin
		@(posedge clk);
		#1;
		
		if (data_out != expected_sequence[(i + 1) % SEQ_LEN]) begin
			$error("[FAIL] Sequence Cycle: %0d, Expected: %b, Got: %b.", i, expected_sequence[(i + 1) % SEQ_LEN], data_out);
			error_count++;
		end
		else begin
			$display("[PASS] Sequence Cycle: %0d, Expected: %b, Got: %b.", i, expected_sequence[(i + 1) % SEQ_LEN], data_out);
		end
		i++;
	end
endtask

//=====================================================================================
// Injection of a knowingly incorrect value
//=====================================================================================
task automatic invalid_inject ();
	if (WIDTH > 2) begin
		static logic [WIDTH - 1:0] invalid_state = (1 << (WIDTH - 1)) | 1'b1;
		$display("Injecting invalid state (%b) to test self-correction.", invalid_state);
		force dut.data_out = invalid_state;
		@(negedge clk);
		release dut.data_out;
		@(posedge clk);
		#1;
		if (data_out != {WIDTH{1'b0}}) begin
			$error("[FAIL] Counter did nor recover to zeros. Got: %b.", data_out);
			error_count++;
		end
		else begin
			$display("[PASS] Self-correction successful.");
		end
	end
	else begin
		$display("Skipping self-correction test, for WIDTH <= 2 all states are valid.");
	end
endtask

//=====================================================================================
// Main initial block
//=====================================================================================
initial begin
	$display("\n\nSTARTING TESTBENCH FOR johnson_counter (WIDTH = %0d)", WIDTH);
	
	expected_init();
	clk_enable = 0;
	rst_n = 0;
	
	repeat (RESET_CYCLES) begin
		@(posedge clk);
	end
	rst_n = 1'b1;
	
	clk_enable_check();
	clk_enable = 1;
	sequence_check();
	invalid_inject();
	
	if (error_count == 0) begin
		$display("[PASS] JOHNSON COUNTER MODULE TESTS PASSED!");
	end
	else begin
		$display("[FAIL] TESTS FAILED! %0d errors detected!", error_count);
	end
	$stop;
end

endmodule