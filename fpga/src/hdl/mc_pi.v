module mc_pi (
  input wire        clk, 
  input wire        rst_n,
  input wire [31:0] in_word,
  input wire        in_valid,
  output reg [31:0] trials,
  output reg [31:0] over
);

  reg [15:0] x;
  reg [15:0] y;
  reg [31:0] x_sq;
  reg [31:0] y_sq;
  reg [32:0] value; // this is 33 bits!!!
  always @(posedge clk) begin
    if (in_valid) begin
      x <= in_word[15:0]; 
      y <= in_word[31:16]; 
      x_sq <= x * x;
      y_sq <= y * y;
      value <= x_sq + y_sq;
      if (value[32] == 1) begin
        over <= over + 1;
      end
      trials <= trials + 1;
    end
  end
endmodule

// set: ft=verilog :
