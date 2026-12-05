
module main(
  inout [14:0] DDR_addr,
  inout [2:0]  DDR_ba,
  inout        DDR_cas_n,
  inout        DDR_ck_n,
  inout        DDR_ck_p,
  inout        DDR_cke,
  inout        DDR_cs_n,
  inout [3:0]  DDR_dm,
  inout [31:0] DDR_dq,
  inout [3:0]  DDR_dqs_n,
  inout [3:0]  DDR_dqs_p,
  inout        DDR_odt,
  inout        DDR_ras_n,
  inout        DDR_reset_n,
  inout        DDR_we_n,
  inout        FIXED_IO_ddr_vrn,
  inout        FIXED_IO_ddr_vrp,
  inout [53:0] FIXED_IO_mio,
  inout        FIXED_IO_ps_clk,
  inout        FIXED_IO_ps_porb,
  inout        FIXED_IO_ps_srstb,

  input        clk, // connected to H16
  input        btn0, // connected to D20

  output       led0_r,
  output       led0_g,
  output       led0_b,
  output       led1_r,
  output       led1_g,
  output       led1_b
);

  assign led0_r = 0;
  assign led0_g = 0;
  assign led0_b = 0;
  //assign led1_r = 0;
  //assign led1_g = 0;
  //assign led1_b = 0;

  wire aclk;
  wire proc_clk;

  wire [255:0] regs_in;
  wire [255:0] regs_out;
  wire [2:0] rgb_sel;

  assign rgb_sel = regs_out[34:32];

  // clock wizard magic
  clk_wiz_1 clk_wiz_inst(
    .clk_in1 (clk),
    .clk_out1(proc_clk)
  );

  wire rst_n;

  (* MARK_DEBUG = "TRUE" *)
  wire [31:0] word;
  (* MARK_DEBUG = "TRUE" *)
  wire [31:0] trip_count;
  (* MARK_DEBUG = "TRUE" *)
  wire [31:0] trials;
  (* MARK_DEBUG = "TRUE" *)
  wire [31:0] over;

  wire word_valid;

  rng rng(
    .clk(proc_clk),
    .rst_n(rst_n),
    .out_word(word),
    .out_valid(word_valid),
    .trip_count(trip_count)
  );

  mc_pi mc_pi(
    .clk(proc_clk),
    .rst_n(rst_n),
    .in_word(word),
    .in_valid(word_valid),
    .trials(trials),
    .over(over)
  );

  (* MARK_DEBUG = "TRUE" *)
  wire arun, areq, aack, arst_n;
  (* MARK_DEBUG = "TRUE" *)
  wire [31:0] aover;
  (* MARK_DEBUG = "TRUE" *)
  wire [31:0] atrials;

  assign arun = regs_out[0];
  assign areq = regs_out[1];

  assign regs_in[31:0]    = {30'b0, areq, arun}; // 0x0-0x04   cntrl
  assign regs_in[63:32]   = {29'b0, rgb_sel};    // 0x04-0x08  led readback
  assign regs_in[95:64]   = atrials;             // 0x08-0x0c  trials
  assign regs_in[127:96]  = aover;               // 0x0c-0x10  over
  assign regs_in[159:128] = {31'b0, aack};       // 0x10-0x14  status
  assign regs_in[191:160] = 32'b0;               // 0x14-0x1c
  assign regs_in[255:192] = 0;

  (* MARK_DEBUG = "TRUE" *)
  wire run;
  assign rst_n = run;

  pi_cdc pi_cdc(
    .aclk(aclk),
    .clk(proc_clk),
    .arst_n(arst_n),
    .arun(arun),
    .areq(areq),
    .trials(trials),
    .over(over),
    .run(run),
    .atrials(atrials),
    .aover(aover),
    .aack(aack)
  );

  // Put some load on the sucker.
  assign led1_r = trials ^ over;

  // duty50 duty50_inst(
  //   .clk(clk_50MHz),
  //   .sig_in(rgb_sel),
  //   .sig_out({led1_r, led1_g, led1_b})
  // );

  design_main design_main_inst(
    .DDR_addr(DDR_addr),
    .DDR_ba(DDR_ba),
    .DDR_cas_n(DDR_cas_n),
    .DDR_ck_n(DDR_ck_n),
    .DDR_ck_p(DDR_ck_p),
    .DDR_cke(DDR_cke),
    .DDR_cs_n(DDR_cs_n),
    .DDR_dm(DDR_dm),
    .DDR_dq(DDR_dq),
    .DDR_dqs_n(DDR_dqs_n),
    .DDR_dqs_p(DDR_dqs_p),
    .DDR_odt(DDR_odt),
    .DDR_ras_n(DDR_ras_n),
    .DDR_reset_n(DDR_reset_n),
    .DDR_we_n(DDR_we_n),
    .FIXED_IO_ddr_vrn(FIXED_IO_ddr_vrn),
    .FIXED_IO_ddr_vrp(FIXED_IO_ddr_vrp),
    .FIXED_IO_mio(FIXED_IO_mio),
    .FIXED_IO_ps_clk(FIXED_IO_ps_clk),
    .FIXED_IO_ps_porb(FIXED_IO_ps_porb),
    .FIXED_IO_ps_srstb(FIXED_IO_ps_srstb),

    .clk_50MHz(aclk),
    .rstn_50MHz(arst_n),

    .regs_out(regs_out),
    .regs_in(regs_in)
  );

endmodule
