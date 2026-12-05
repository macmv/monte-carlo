// We removed out_valid, as it doesn't seem to do anything. The output from
// this module is always valid.
module rng(
  input wire clk,
  input wire rst_n,
  output [31:0] out_word,
  output        out_valid,
  output [31:0] trip_count
);
  wire en;

  assign en = 1;

  wire [31:0] trng_word;
  wire [31:0] lfsr_word;
  wire        trng_valid;

  ro_trng u_trng(
    .clk(clk),
    .rst_n(rst_n),
    .en(en),
    .word(trng_word),
    .word_valid(trng_valid),
    .word_count(),
    .trip_count(trip_count),
    .busy(),
    .error()
  );

  lfsr lfsr_inst(
    .clk(clk),
    .rst_n(rst_n),
    .q(lfsr_word)
  );

  reg [31:0] prev_trng_word;

  always @(posedge clk) begin
    if (!rst_n) begin
      prev_trng_word <= 32'h0;
    end else if (trng_valid) begin
      prev_trng_word <= trng_word;
    end
  end

  assign out_word = lfsr_word ^ prev_trng_word;
  assign out_valid = trng_valid;
endmodule

// set: ft=verilog :
