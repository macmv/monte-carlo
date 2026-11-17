`timescale 1ns/1ps

module ro_trng #(
  parameter integer N_RO       = 16,
  parameter integer FOLD       = 64,
  parameter integer RCT_CUTOFF = 41,
  parameter integer HOLD_CYC   = 8,
  parameter integer SETTLE_CYC = 16
)(
  input  wire        clk,
  input  wire        rst_n,
  input  wire        en,
  output reg  [31:0] word,
  output reg         word_valid,
  output reg  [31:0] word_count,
  output reg  [31:0] trip_count,
  output wire        busy,
  output reg         error
);

  reg  [N_RO-1:0] ro_en;
  wire [N_RO-1:0] ro_out;

  genvar k;
  generate
    for (k = 0; k < N_RO; k = k + 1) begin : g_ro
      localparam integer S = (k % 4 == 0) ? 5  :
                             (k % 4 == 1) ? 7  :
                             (k % 4 == 2) ? 11 : 13;
      ro_cell #(.STAGES(S)) u_ro (.en(ro_en[k]), .out(ro_out[k]));
    end
  endgenerate

  (* ASYNC_REG = "TRUE" *) reg [N_RO-1:0] s1;
  (* ASYNC_REG = "TRUE" *) reg [N_RO-1:0] s2;

  always @(posedge clk) begin
    s1 <= ro_out;
    s2 <= s1;
  end

  wire raw_bit = ^s2;

  localparam [2:0] S_OFF    = 3'd0;
  localparam [2:0] S_HOLD   = 3'd1;
  localparam [2:0] S_REL    = 3'd2;
  localparam [2:0] S_SETTLE = 3'd3;
  localparam [2:0] S_RUN    = 3'd4;

  reg [2:0] state;
  reg [7:0] cnt;
  reg [7:0] rel_base;
  reg       rct_trip;

  wire running = (state == S_RUN);
  assign busy  = en && !running;

  always @(posedge clk) begin
    if (!rst_n || !en) begin
      state    <= S_OFF;
      ro_en    <= {N_RO{1'b0}};
      cnt      <= 8'd0;
      rel_base <= 8'd0;
    end else begin
      case (state)
        S_OFF: begin
          ro_en <= {N_RO{1'b0}};
          cnt   <= 8'd0;
          state <= S_HOLD;
        end
        S_HOLD: begin
          ro_en <= {N_RO{1'b0}};
          if (cnt == HOLD_CYC - 1) begin
            cnt      <= 8'd0;
            rel_base <= (rel_base + 8'd1) % N_RO;
            state    <= S_REL;
          end else
            cnt <= cnt + 8'd1;
        end
        S_REL: begin
          ro_en[(rel_base + cnt) % N_RO] <= 1'b1;
          if (cnt == N_RO - 1) begin
            cnt   <= 8'd0;
            state <= S_SETTLE;
          end else
            cnt <= cnt + 8'd1;
        end
        S_SETTLE: begin
          if (cnt == SETTLE_CYC - 1) begin
            cnt   <= 8'd0;
            state <= S_RUN;
          end else
            cnt <= cnt + 8'd1;
        end
        S_RUN: begin
          if (rct_trip) begin
            ro_en <= {N_RO{1'b0}};
            cnt   <= 8'd0;
            state <= S_HOLD;
          end
        end
        default: state <= S_OFF;
      endcase
    end
  end

  reg       prev;
  reg [7:0] run;

  always @(posedge clk) begin
    if (!rst_n || !running) begin
      prev     <= 1'b0;
      run      <= 8'd0;
      rct_trip <= 1'b0;
    end else begin
      rct_trip <= 1'b0;
      if (run != 8'd0 && raw_bit == prev) begin
        if (run >= RCT_CUTOFF - 1) begin
          rct_trip <= 1'b1;
          run      <= 8'd1;
        end else
          run <= run + 8'd1;
      end else
        run <= 8'd1;
      prev <= raw_bit;
    end
  end

  always @(posedge clk) begin
    if (!rst_n)
      trip_count <= 32'd0;
    else if (rct_trip)
      trip_count <= trip_count + 32'd1;
  end

  always @(posedge clk) begin
    if (!rst_n || !en)
      error <= 1'b0;
    else if (rct_trip)
      error <= 1'b1;
  end

  reg [15:0] fold_cnt;
  reg        acc;
  reg [4:0]  bit_cnt;
  reg [31:0] shreg;

  wire out_bit = acc ^ raw_bit;

  always @(posedge clk) begin
    if (!rst_n || !running || rct_trip) begin
      fold_cnt <= 16'd0;
      acc      <= 1'b0;
      bit_cnt  <= 5'd0;
      shreg    <= 32'd0;
    end else if (fold_cnt == FOLD - 1) begin
      fold_cnt <= 16'd0;
      acc      <= 1'b0;
      shreg    <= {shreg[30:0], out_bit};
      bit_cnt  <= bit_cnt + 5'd1;
    end else begin
      fold_cnt <= fold_cnt + 16'd1;
      acc      <= acc ^ raw_bit;
    end
  end

  wire word_done = running && !rct_trip && (fold_cnt == FOLD - 1) && (bit_cnt == 5'd31);

  always @(posedge clk) begin
    if (!rst_n) begin
      word       <= 32'd0;
      word_valid <= 1'b0;
      word_count <= 32'd0;
    end else begin
      word_valid <= word_done;
      if (word_done) begin
        word       <= {shreg[30:0], out_bit};
        word_count <= word_count + 32'd1;
      end
    end
  end

endmodule

module ro_cell #(
  parameter integer STAGES = 5
)(
  input  wire en,
  output wire out
);

`ifdef RO_SIM_MODEL

  reg  r;
  real d;
  initial r = 1'b1;

  always @(en) if (!en) r = 1'b1;

  always begin
    wait (en === 1'b1);
    d = 0.35 * STAGES + ($random % 100) * 0.002;
    #(d);
    if (en) r = ~r;
  end

  assign out = r;
`else
  (* DONT_TOUCH = "TRUE" *) wire [STAGES-1:0] n;

  (* DONT_TOUCH = "TRUE" *)
  LUT2 #(.INIT(4'b0111)) u_nand (.O(n[0]), .I0(n[STAGES-1]), .I1(en));

  genvar i;
  generate
    for (i = 1; i < STAGES; i = i + 1) begin : g_buf
      (* DONT_TOUCH = "TRUE" *)
      LUT1 #(.INIT(2'b10)) u_buf (.O(n[i]), .I0(n[i-1]));
    end
  endgenerate

  assign out = n[STAGES-1];
`endif

endmodule
