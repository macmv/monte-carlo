`timescale 1us/1ps
module tb;
  reg clk = 0;
  reg rst_n = 0;
  reg [31:0] in_word = 0;
  reg in_valid = 0;
  reg [31:0] trials;
  reg [31:0] over;

  reg [31:0] errors = 0;

  mc_pi mc_pi_inst(
    .clk(clk),
    .rst_n(rst_n),
    .in_word(in_word),
    .in_valid(in_valid),
    .trials(trials),
    .over(over)
  );

  // Present one word for one clock with in_valid high.
  task automatic push(input [31:0] w);
    reg [31:0] t0;

    begin
      t0 = trials;

      in_word  <= w;
      in_valid <= 1;
      @(posedge clk);
      in_valid <= 0;

      while (trials == t0) begin
        @(posedge clk);
      end
    end
  endtask

  // Push `word`, then flush it through with zeros (always inside),
  // then check that `over` went up by exactly exp_over.
  task automatic check(input [31:0] word, input exp_over);
    reg [31:0] t0, o0;
    begin
      t0 = trials;
      o0 = over;
      push(word);
      if (over - o0 !== exp_over || trials - t0 !== 1) begin
        $display("FAIL %h: over +%0d (want +%0d), trials +%0d (want +%0d)",
                 word, over - o0, exp_over, trials - t0, 1);
        errors = errors + 1;
      end
    end
  endtask

  always #5 clk = ~clk;

  initial begin
    $dumpfile("out/mc_pi_tb.vcd");
    $dumpvars(0, mc_pi_inst);

    rst_n <= 1'b0;
    @(posedge clk);
    rst_n <= 1'b1;
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);

    check(32'h0000_0000, 0); // sum should be 0_0000_0000
    check(32'hffff_0000, 0); // sum should be 0_FFFE_0001
    check(32'h8000_8000, 0); // sum should be 0_8000_0000
    check(32'hB504_B504, 0); // sum should be 0_FFFD_5020
    check(32'hB505_B505, 1); // sum should be 1_0000_2432
    check(32'hFFFF_FFFF, 1); // sum should be 1_FFFC_0002

    if (errors != 0) $fatal(1, "%0d check(s) failed", errors);
    $display("PASS");
    $finish;
  end
endmodule
