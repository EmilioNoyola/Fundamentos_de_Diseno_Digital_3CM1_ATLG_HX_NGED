`timescale 1ms/1ms
module tb_flipflops;
    reg  SJ = 0, RK = 0, DT = 0, RESET = 0, CLK = 0;
    wire Q_SR, Qn_SR, Q_D, Qn_D, Q_T, Qn_T, Q_JK, Qn_JK;

    ff_top_555 dut (
        .clk_555(CLK), .sw_sj(SJ), .sw_rk(RK), .sw_dt(DT), .sw_rst(RESET),
        .q_sr(Q_SR), .qn_sr(Qn_SR), .q_d(Q_D), .qn_d(Qn_D),
        .q_t(Q_T), .qn_t(Qn_T), .q_jk(Q_JK), .qn_jk(Qn_JK)
    );

    always #1500 CLK = ~CLK;              // reloj de 3 s

    // ---- modelo de referencia: copia directa de las tablas ----
    reg [1:0] e_sr = 2'bxx, e_d = 2'bxx, e_t = 2'bxx, e_jk = 2'bxx;  // {Q, Q'}
    always @(posedge RESET) begin e_sr = 2'b01; e_d = 2'b01; e_t = 2'b01; e_jk = 2'b01; end
    always @(posedge CLK) if (!RESET) begin
        case ({SJ, RK})
            2'b00: e_sr = e_sr;          // memoria
            2'b01: e_sr = 2'b01;         // reset
            2'b10: e_sr = 2'b10;         // set
            2'b11: e_sr = 2'b00;         // prohibido: Q = Q' = 0
        endcase
        e_d = DT ? 2'b10 : 2'b01;
        if (DT) e_t = {e_t[0], e_t[1]};  // intercambia Q y Q'
    end
    always @(negedge CLK) if (!RESET)
        case ({SJ, RK})
            2'b00: e_jk = e_jk;
            2'b01: e_jk = 2'b01;
            2'b10: e_jk = 2'b10;
            2'b11: e_jk = {e_jk[0], e_jk[1]};
        endcase

    integer errores = 0, revisiones = 0;
    task revisa;
        begin
            revisiones = revisiones + 1;
            if ({Q_SR, Qn_SR} !== e_sr || {Q_D, Qn_D} !== e_d ||
                {Q_T, Qn_T}   !== e_t  || {Q_JK, Qn_JK} !== e_jk) begin
                errores = errores + 1;
                $display("ERROR t=%t  SR=%b%b(esp %b)  D=%b%b(esp %b)  T=%b%b(esp %b)  JK=%b%b(esp %b)",
                         $time, Q_SR, Qn_SR, e_sr, Q_D, Qn_D, e_d, Q_T, Qn_T, e_t, Q_JK, Qn_JK, e_jk);
            end
        end
    endtask
    initial #1 revisa;
    always @(CLK or RESET or SJ or RK or DT) if ($time > 0) #1 revisa;   // 1 ms despues de cada cambio

    // ---- estimulos (S=J, R=K, D=T, reset) ----------------------
    initial begin
        $timeformat(-3, 0, " ms", 9);
        $dumpfile("flipflops.vcd");
        $dumpvars(1, tb_flipflops);
        $monitor("%t  CLK=%b RESET=%b S/J=%b R/K=%b D/T=%b | SR %b%b  D %b%b  T %b%b  JK %b%b",
                 $time, CLK, RESET, SJ, RK, DT, Q_SR, Qn_SR, Q_D, Qn_D, Q_T, Qn_T, Q_JK, Qn_JK);
        #400   RESET = 1;                       //  0.40 s  reset: todos Q = 0, Q' = 1
        #800   RESET = 0;                       //  1.20 s
        #1050  SJ = 1; RK = 0; DT = 1;        //  2.25 s  sube 4.5: SR set, D=1, T cambia
                                              //          baja 3.0 (antes): JK set
        #3000  SJ = 0; RK = 0; DT = 0;        //  5.25 s  memoria en todos; D = 0
        #3000  SJ = 0; RK = 1; DT = 1;        //  8.25 s  SR reset, JK reset, D=1, T cambia
        #3000  SJ = 1; RK = 1;                // 11.25 s  SR prohibido (Q=Q'=0), JK cambia
        #3000  SJ = 1; RK = 1; DT = 0;        // 14.25 s  JK sigue cambiando; T se queda
        #3000  SJ = 1; RK = 0;                // 17.25 s  JK set (baja 18); SR sale de 00 a set (sube 19.5)
        #3000  RESET = 1;                       // 20.25 s  reset con CLK = 1: borra al instante, sin flanco
        #1500  RESET = 0;                       // 21.75 s  (el flanco de bajada de 21 s se ignoro)
        #3000;                                // 24.75 s  sube 22.5: SR set otra vez; baja 24: JK set
        $display("Revisiones: %0d   Errores: %0d", revisiones, errores);
        if (errores == 0) $display("PASA: los cuatro flip-flops cumplen sus tablas");
        else $fatal(1, "La verificacion fallo");
        #250 $finish; // 25000 ms: misma ventana que en Questa
    end
endmodule
