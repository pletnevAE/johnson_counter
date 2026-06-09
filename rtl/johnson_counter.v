//=====================================================================================
//			Johnson Counter Module
//
//			Parameters:
//				WIDTH - output data width
//
//			Control Signals:
//				clk - clock signal
//				rst_n – reset (Active-Low)
//				clk_enable - clock enable signal
//
//			Data:
//				data_out - output data				
//=====================================================================================

module johnson_counter
#(
	parameter WIDTH = 4
)
(
	input clk, // Clock
	input rst_n, // Reset
	input clk_enable, // Clock Enable
	output reg [WIDTH - 1:0] data_out // Output data
);

//=====================================================================================
// Checking the correct operation on the counter
//=====================================================================================
function automatic is_state_valid (input [WIDTH - 1:0] val);
	reg [WIDTH - 1:0] expected_state;
	integer i;
	begin
		is_state_valid = 1'b0;
		expected_state = {WIDTH{1'b0}};
		
		for (i = 0; i < 2 * WIDTH; i = i + 1) begin
			if (val == expected_state) begin
				is_state_valid = 1'b1;
			end
			expected_state = {~expected_state[0], expected_state[WIDTH - 1:1]};
		end
	end
endfunction

//=====================================================================================
// Counter with self-correction
//=====================================================================================
always @ (posedge clk, negedge rst_n) begin
	if (!rst_n) begin
		data_out <= {WIDTH{1'b0}};
	end
	else begin
		if (clk_enable) begin
			if (is_state_valid(data_out)) begin
				data_out <= {~data_out[0], data_out[WIDTH - 1:1]};
			end
			else begin
				data_out <= {WIDTH{1'b0}};
			end
		end
	end
end

endmodule