module lfsr(
  input wire clk,
  input wire rst_n,
  output reg [31:0] q
);
// when reset, reset to 32'h0000_0001
  always @(posedge clk) begin
    if (!rst_n) begin
      q <= 32'h0000_0001;
    end else begin
      q <= {q[30:0], q[31] ^ q[21] ^ q[1] ^ q[0]};
    end
  end
endmodule

// set: ft=verilog :
