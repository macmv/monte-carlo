`timescale 1ns/1ps
module tb;
  reg clk = 0;
  reg rst_n = 0;
  wire [31:0] q;

  reg [31:0] errors = 0;

  rng rng_inst(
    .clk(clk),
    .rst_n(rst_n),
    .out_word(q)
  );

  always #5 clk = ~clk;

  integer i = 0;

  initial begin
    $dumpfile("out/rng_tb.vcd");
    $dumpvars(0, rng_inst);

    rst_n <= 1'b0;
    @(posedge clk); #1;
    rst_n <= 1'b1;
    @(posedge clk); #1;

    // The first few numbers aren't great, just because it starts as 1.
    while (i < 30) begin
      @(posedge clk); #1;
      i = i + 1;
    end

    while (i < 500) begin
      @(posedge clk); #1000;
      $display("%0h", q);
      i = i + 1;
    end

    $finish;
  end
endmodule
