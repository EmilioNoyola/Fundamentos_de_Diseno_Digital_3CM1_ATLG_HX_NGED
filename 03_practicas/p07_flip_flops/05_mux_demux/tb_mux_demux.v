`timescale 1ns/1ns

module tb_mux_demux;
    reg  [3:0] i   = 4'b0000;
    reg  [1:0] sel = 2'b00;
    wire       y;
    wire [3:0] yd;

    mux4   u1 (.i(i), .sel(sel), .y(y));
    demux4 u2 (.d(y), .sel(sel), .y(yd));

    initial begin
        i = 4'b0110;
        #10 sel = 2'b01;
        #10 sel = 2'b10;
        #10 sel = 2'b11;
        #10 i = 4'b1001; sel = 2'b00;
        #10 sel = 2'b01;
        #10 sel = 2'b10;
        #10 sel = 2'b11;
    end
endmodule
