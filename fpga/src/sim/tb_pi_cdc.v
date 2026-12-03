`timescale 1us/1ps

module tb;
  reg clk = 0;
  reg rst_n = 0;
  wire [31:0] q;

  reg [31:0] errors = 0;

  reg aclk, arst_n, arun, areq;
  wire aack;
  reg [31:0] atrials;
  reg [31:0] aover;

  reg run;
  reg [31:0] trials;
  reg [31:0] over;

  pi_cdc pi_cdc_inst(
    .aclk(aclk),
    .clk(clk),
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

  always #5 clk = ~clk;
  always #13 aclk = ~aclk;

  integer i = 0;

  always @(posedge aclk) begin
    // TODO
    // It drives arst n, arun, and areq directly in the aclk domain
  end

  always @(posedge clk) begin
    // TODO
    // A behavioral model in the clk domain stands in for pi Monte Carlo:
    // it is held at 0 while run = 0, and while run = 1 it advances trials every clk cycle and
    // sets over to a fixed function of trials (for example, over = ~trials), so a torn pair is
    // detectable
    // timeout of 500 ns
    if (run == 0) begin
      trials <= 0;
      over <= 0;
    end
    else begin
      over <= trials - 4;  // this captures trials before the +1, so this is trials -5
      trials <= trials + 1;
    end
  end

  task automatic request();
    int count;
    begin
      areq <= 1;
      count = 0;
      while (!aack && count < 500) begin
        @(posedge aclk);
        count++;
      end

      if (count >= 500) begin
        $error("No ack after 500 cycles");
      end
  
      #1;
  
      if (trials != over - 5) begin
        $error("Torn pair, got trials: %h, over: %h", trials, over);
      end
    end
  endtask


  initial begin
    $dumpfile("out/pi_cdc.vcd");
    $dumpvars(0, pi_cdc_inst);

    // test it!

    arun <= 0;
    request();

    arun <= 1;
    request();

    $finish;
  end
endmodule
