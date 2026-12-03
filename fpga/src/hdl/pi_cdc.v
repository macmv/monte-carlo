module pi_cdc(
  input wire        aclk,    // axil regs clock (FCLK0)
  input wire        clk,     // PI clock
  input wire        arst_n,  // PS reset, active low, aclk domain
  input wire        arun,    // from regs out, aclk domain
  input wire        areq,    // from regs out, aclk domain
  input wire [31:0] trials,  // from pi Monte Carlo, clk domain
  input wire [31:0] over,    // from pi Monte Carlo, clk domain
  output reg        run,     // high only while arst n = 1 and arun = 1; clk domain
  output reg [31:0] atrials, // copy of trials taken at the last request; to regs in
  output reg [31:0] aover,   // copy of over from the same cycle; to regs in
  output reg        aack     // to regs in, aclk domain
);
  reg req_rising; //  in the clk domain

  (* ASYNC_REG = "TRUE" *) reg arst_n0 = 0, arst_n1 = 0;
  (* ASYNC_REG = "TRUE" *) reg arun0 = 0, arun1 = 0;
  always @(posedge clk) begin
    arst_n0 <= arst_n;
    arst_n1 <= arst_n0;

    arun0 <= arun;
    arun1 <= arun0;

    run <= arun1 && arst_n1;
  end

  (* ASYNC_REG = "TRUE" *) reg areq0 = 0, areq1 = 0;
  reg areq2;
  always @(posedge clk) begin
    areq0 <= areq;
    areq1 <= areq0;
    areq2 <= areq1;
    req_rising <= areq1 && !areq2;
  end

  (* ASYNC_REG = "TRUE" *) reg aack0 = 0, aack1 = 0;
  always @(posedge clk) begin
    if (req_rising) begin
      // elsewhere, we set `assign regs_out[??] = atrials`
      atrials <= trials;
      aover <= over;
      aack0 <= 1;
    end

    if (!areq1) begin
      aack0 <= 0;
    end
  end

  always @(posedge aclk) begin
    aack1 <= aack0;
    aack <= aack1;
  end
endmodule
