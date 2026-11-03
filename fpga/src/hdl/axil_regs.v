`timescale 1ns/1ps
// ============================================================================
// axil_regs -- AXI4-Lite slave with 8 x 32-bit registers (Cora Z7)
//
//   WRITE to byte address 4*k -> regs_out[32*k +: 32]  (honors WSTRB, reset 0)
//   READ  of byte address 4*k <- regs_in [32*k +: 32]  (sampled at AR handshake)
//   aresetn is active-low and synchronous to aclk.
//   BRESP / RRESP are always OKAY (2'b00).
//
// AW and W channels are buffered independently, so they may arrive in either
// order or on the same cycle. BVALID is raised only after both handshakes.
// ============================================================================
module axil_regs (
    input  wire         aclk,
    input  wire         aresetn,

    // write address channel
    input  wire [4:0]   s_axi_awaddr,
    input  wire [2:0]   s_axi_awprot,   // unused
    input  wire         s_axi_awvalid,
    output wire         s_axi_awready,

    // write data channel
    input  wire [31:0]  s_axi_wdata,
    input  wire [3:0]   s_axi_wstrb,
    input  wire         s_axi_wvalid,
    output wire         s_axi_wready,

    // write response channel
    output wire [1:0]   s_axi_bresp,
    output reg          s_axi_bvalid,
    input  wire         s_axi_bready,

    // read address channel
    input  wire [4:0]   s_axi_araddr,
    input  wire [2:0]   s_axi_arprot,   // unused
    input  wire         s_axi_arvalid,
    output wire         s_axi_arready,

    // read data channel
    output reg  [31:0]  s_axi_rdata,
    output wire [1:0]   s_axi_rresp,
    output reg          s_axi_rvalid,
    input  wire         s_axi_rready,

    // register interface
    output wire [255:0] regs_out,
    input  wire [255:0] regs_in
);

    // ------------------------------------------------------------------
    // register storage
    // ------------------------------------------------------------------
    reg [31:0] regs [0:7];

    genvar g;
    generate
        for (g = 0; g < 8; g = g + 1) begin : g_regs_out
            assign regs_out[32*g +: 32] = regs[g];
        end
    endgenerate

    assign s_axi_bresp = 2'b00;
    assign s_axi_rresp = 2'b00;

    // ------------------------------------------------------------------
    // write path
    // ------------------------------------------------------------------
    reg        aw_full;
    reg [2:0]  aw_idx;
    reg        w_full;
    reg [31:0] w_data;
    reg [3:0]  w_strb;

    assign s_axi_awready = ~aw_full;
    assign s_axi_wready  = ~w_full;

    wire aw_hs   = s_axi_awvalid & s_axi_awready;
    wire w_hs    = s_axi_wvalid  & s_axi_wready;
    // commit once both halves are buffered and no response is outstanding
    wire do_write = aw_full & w_full & ~s_axi_bvalid;

    integer i, b;
    always @(posedge aclk) begin
        if (!aresetn) begin
            aw_full      <= 1'b0;
            aw_idx       <= 3'd0;
            w_full       <= 1'b0;
            w_data       <= 32'd0;
            w_strb       <= 4'd0;
            s_axi_bvalid <= 1'b0;
            for (i = 0; i < 8; i = i + 1)
                regs[i] <= 32'd0;
        end else begin
            if (aw_hs) begin
                aw_full <= 1'b1;
                aw_idx  <= s_axi_awaddr[4:2];
            end
            if (w_hs) begin
                w_full <= 1'b1;
                w_data <= s_axi_wdata;
                w_strb <= s_axi_wstrb;
            end

            if (do_write) begin
                for (b = 0; b < 4; b = b + 1)
                    if (w_strb[b])
                        regs[aw_idx][8*b +: 8] <= w_data[8*b +: 8];
                aw_full      <= 1'b0;
                w_full       <= 1'b0;
                s_axi_bvalid <= 1'b1;
            end else if (s_axi_bvalid && s_axi_bready) begin
                s_axi_bvalid <= 1'b0;
            end
        end
    end

    // ------------------------------------------------------------------
    // read path
    // ------------------------------------------------------------------
    assign s_axi_arready = ~s_axi_rvalid;

    always @(posedge aclk) begin
        if (!aresetn) begin
            s_axi_rvalid <= 1'b0;
            s_axi_rdata  <= 32'd0;
        end else if (s_axi_arvalid && s_axi_arready) begin
            s_axi_rvalid <= 1'b1;
            s_axi_rdata  <= regs_in[32*s_axi_araddr[4:2] +: 32];
        end else if (s_axi_rvalid && s_axi_rready) begin
            s_axi_rvalid <= 1'b0;
        end
    end

endmodule
