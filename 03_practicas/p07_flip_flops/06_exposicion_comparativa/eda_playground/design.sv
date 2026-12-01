`timescale 1ms/1ms

module ff_top_555 (
    input  wire clk_555,
    input  wire sw_sj, sw_rk, sw_dt, sw_rst,
    output wire q_sr, qn_sr,
    output wire q_d,  qn_d,
    output wire q_t,  qn_t,
    output wire q_jk, qn_jk
);

    sr_ffp u1 (.s(sw_sj), .r(sw_rk), .reset(sw_rst), .clk(clk_555), .qsr(q_sr), .nqsr(qn_sr));
    d_ffp  u2 (.d(sw_dt),            .reset(sw_rst), .clk(clk_555), .qd(q_d),   .nqd(qn_d));
    t_ffp  u3 (.t(sw_dt),            .reset(sw_rst), .clk(clk_555), .qt(q_t),   .nqt(qn_t));
    jk_ffn u4 (.j(sw_sj), .k(sw_rk), .reset(sw_rst), .clk(clk_555), .qjk(q_jk), .nqjk(qn_jk));
endmodule


module sr_ffp (
    input  wire s,
    input  wire r,
    input  wire reset,
    input  wire clk,
    output reg  qsr,
    output reg  nqsr
);
    always @(posedge clk or posedge reset)
        if (reset) begin
            qsr  <= 1'b0;
            nqsr <= 1'b1;
        end
        else begin
            qsr  <= ~r & (s | qsr);
            nqsr <= ~s & (r | nqsr);
        end
endmodule


module d_ffp (
    input  wire d,
    input  wire reset,
    input  wire clk,
    output reg  qd,
    output reg  nqd
);
    always @(posedge clk or posedge reset)
        if (reset) begin
            qd  <= 1'b0;
            nqd <= 1'b1;
        end
        else begin
            qd  <= d;
            nqd <= ~d;
        end
endmodule


module t_ffp (
    input  wire t,
    input  wire reset,
    input  wire clk,
    output reg  qt,
    output reg  nqt
);
    always @(posedge clk or posedge reset)
        if (reset) begin
            qt  <= 1'b0;
            nqt <= 1'b1;
        end
        else if (t) begin
            qt  <= ~qt;
            nqt <= ~nqt;
        end
endmodule


module jk_ffn (
    input  wire j,
    input  wire k,
    input  wire reset,
    input  wire clk,
    output reg  qjk,
    output reg  nqjk
);
    always @(negedge clk or posedge reset)
        if (reset) begin
            qjk  <= 1'b0;
            nqjk <= 1'b1;
        end
        else
            case ({j, k})
                2'b00: begin qjk <= qjk;  nqjk <= nqjk;  end
                2'b01: begin qjk <= 1'b0; nqjk <= 1'b1;  end
                2'b10: begin qjk <= 1'b1; nqjk <= 1'b0;  end
                2'b11: begin qjk <= ~qjk; nqjk <= ~nqjk; end
            endcase
endmodule
