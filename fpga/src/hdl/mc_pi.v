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
  reg s1_valid, s2_valid, s3_valid;
  always @(posedge clk) begin
    // stage 1
    x <= in_word[15:0];
    y <= in_word[31:16];
    s1_valid <= in_valid;
    // stage 2
    x_sq <= x * x;
    y_sq <= y * y;
    s2_valid <= s1_valid;
    // stage 3
    value <= x_sq + y_sq;
    s3_valid <= s2_valid;

    if (!rst_n) begin
      x <= '0;
      y <= '0;
      s1_valid <= '0;
      x_sq <= '0;
      y_sq <= '0;
      s2_valid <= '0;
      value <= '0;
      s3_valid <= '0;
      over <= '0;
      trials <= '0;
    end

    if (s3_valid) begin
      over <= over + value[32]; // if value[32] == 1, then increment over
      trials <= trials + 1;
    end
  end
endmodule

// set: ft=verilog :
