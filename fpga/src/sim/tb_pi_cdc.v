`timescale 1ns/1ps

module tb;
  reg clk = 0;
  reg rst_n = 0;
  wire [31:0] q;

  reg [31:0] errors = 0;

  reg aclk = 0, arst_n = 0, arun = 0, areq = 0;
  wire aack;
  wire [31:0] atrials;
  wire [31:0] aover;

  wire run;
  reg [31:0] trials = 0;
  reg [31:0] over = 0;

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

  task automatic assert_eq(int a, int b);
    begin
      if (a != b) begin
        $error("expected %h, got %h", b, a);
      end
    end
  endtask

  task automatic request();
    int count;
    begin
      @(posedge aclk);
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

      if (run) begin
        if (aover != atrials - 5) begin
          $error("Torn pair, got trials: %h, over: %h", atrials, aover);
        end
      end else begin
        if (aover != 0 || atrials != 0) begin
          $error("Expected trials = over = 0, got trials: %h, over: %h", atrials, aover);
        end
      end

      @(posedge aclk);
      areq <= 0;

      count = 0;
      while (aack && count < 500) begin
        @(posedge aclk);
        count++;
      end

      if (count >= 500) begin
        $error("ack was not reset after 500 cycles");
      end
    end
  endtask


  initial begin
    $dumpfile("out/pi_cdc.vcd");
    $dumpvars(0, pi_cdc_inst);

    // test it!

    arst_n <= 1;

    arun <= 0;
    #50;

    request();
    assert_eq(atrials, 0);
    assert_eq(aover, 0);

    arun <= 1;
    #100; // let it run for a little while

    request();
    assert_eq(atrials, 10);
    assert_eq(aover, 5);

    $finish;
  end
endmodule
