`default_nettype none
`timescale 1ns / 1ps

module tb ();

  // Wire up the inputs and outputs:
  reg clk;
  reg rst_n;
  reg ena;
  reg [7:0] ui_in;
  reg [7:0] uio_in;
  wire [7:0] uo_out;
  wire [7:0] uio_out;
  wire [7:0] uio_oe;

  // Alias útil para ver la salida PWM directamente en GTKWave
  wire pwm_out = uo_out[0];

`ifdef GL_TEST
  wire VPWR = 1'b1;
  wire VGND = 1'b0;
`endif

  // Instancia del módulo principal
  tt_um_pwm_8bit user_project (
`ifdef GL_TEST
      .VPWR(VPWR),
      .VGND(VGND),
`endif
      .ui_in  (ui_in),    // Dedicated inputs
      .uo_out (uo_out),   // Dedicated outputs
      .uio_in (uio_in),   // IOs: Input path
      .uio_out(uio_out),  // IOs: Output path
      .uio_oe (uio_oe),   // IOs: Enable path (active high: 0=input, 1=output)
      .ena    (ena),      // enable - goes high when design is selected
      .clk    (clk),      // clock
      .rst_n  (rst_n)     // not reset
  );

  // Reloj de 50 MHz (periodo de 20 ns)
  initial clk = 1'b0;
  always #10 clk = ~clk;

  // Estímulos y volcado de ondas
  initial begin
    // Generar archivo de ondas para GTKWave o Surfer
    $dumpfile("tb.fst");
    $dumpvars(0, tb);

    // 1. Inicialización y reset
    ena    = 1'b1;   // Siempre en 1 cuando el diseño está activo
    rst_n  = 1'b0;
    ui_in  = 8'd0;
    uio_in = 8'd0;
    #40;
    rst_n  = 1'b1;

    // 2. Probar 0% (0/256)
    ui_in = 8'd0;
    repeat (256) @(posedge clk);

    // 3. Probar 25% (64/256)
    ui_in = 8'd64;
    repeat (512) @(posedge clk);

    // 4. Probar 50% (128/256)
    ui_in = 8'd128;
    repeat (512) @(posedge clk);

    // 5. Probar 75% (192/256)
    ui_in = 8'd192;
    repeat (512) @(posedge clk);

    // 6. Probar ~100% (255/256)
    ui_in = 8'd255;
    repeat (512) @(posedge clk);

    $display("Simulación de Tiny Tapeout completada.");
    $finish;
  end

endmodule
