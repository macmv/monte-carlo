`timescale 1us/1ps
module tb;
  reg clk = 0;
  reg rst_n = 0;
  wire [31:0] q;

  reg [31:0] errors = 0;

  lfsr lfsr_inst(
    .clk(clk),
    .rst_n(rst_n),
    .q(q)
  );

  task automatic compute(input [31:0] w);
    begin
      @(negedge clk);
      lfsr_inst.q <= w;
      @(posedge clk);
      #1;
    end
  endtask

  task automatic assert_q(input [31:0] exp);
    begin
      if (q !== exp) begin
        $display("FAIL out +%0h (want +%0h)", q, exp);
        errors = errors + 1;
      end
    end
  endtask

  task automatic check(input [31:0] word, input [31:0] exp);
    begin
      compute(word);
      assert_q(exp);
    end
  endtask

  always #5 clk = ~clk;

  initial begin
    $dumpfile("out/lfsr_tb.vcd");
    $dumpvars(0, lfsr_inst);

    rst_n <= 1'b0;
    @(posedge clk); #1;
    assert_q(32'h0000_0001);
    rst_n <= 1'b1;
    @(posedge clk); #1;
    assert_q(32'h0000_0003);

    check(32'hdead_beef, 32'hbd5b_7dde);
    check(32'hbd5b_7dde, 32'h7ab6_fbbc);
    check(32'h7ab6_fbbc, 32'hf56d_f779);
    check(32'hf56d_f779, 32'headb_eef3);
    check(32'headb_eef3, 32'hd5b7_dde7);
    check(32'hd5b7_dde7, 32'hab6f_bbce);
    check(32'hab6f_bbce, 32'h56df_779d);
    check(32'h56df_779d, 32'hadbe_ef3b);
    check(32'hadbe_ef3b, 32'h5b7d_de76);
    check(32'h5b7d_de76, 32'hb6fb_bcec);
    check(32'hb6fb_bcec, 32'h6df7_79d8);
    check(32'h6df7_79d8, 32'hdbee_f3b1);
    check(32'hdbee_f3b1, 32'hb7dd_e763);
    check(32'hb7dd_e763, 32'h6fbb_cec7);
    check(32'h6fbb_cec7, 32'hdf77_9d8f);
    check(32'hdf77_9d8f, 32'hbeef_3b1e);

    check(32'h0000_0001, 32'h0000_0003);
    check(32'h0000_0003, 32'h0000_0006);
    check(32'h0000_0006, 32'h0000_000d);
    check(32'h0000_000d, 32'h0000_001b);
    check(32'h0000_001b, 32'h0000_0036);
    check(32'h0000_0036, 32'h0000_006d);
    check(32'h0000_006d, 32'h0000_00db);
    check(32'h0000_00db, 32'h0000_01b6);
    check(32'h0000_01b6, 32'h0000_036d);
    check(32'h0000_036d, 32'h0000_06db);
    check(32'h0000_06db, 32'h0000_0db6);
    check(32'h0000_0db6, 32'h0000_1b6d);
    check(32'h0000_1b6d, 32'h0000_36db);
    check(32'h0000_36db, 32'h0000_6db6);
    check(32'h0000_6db6, 32'h0000_db6d);
    check(32'h0000_db6d, 32'h0001_b6db);
    check(32'h0001_b6db, 32'h0003_6db6);
    check(32'h0003_6db6, 32'h0006_db6d);

    if (errors != 0) $fatal(1, "%0d check(s) failed", errors);
    $display("PASS");
    $finish;
  end
endmodule
