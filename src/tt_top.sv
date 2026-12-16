/*
 * Tiny Tapeout Top Module
 */

`default_nettype none

module tt_um_wengus_8_bit (
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);
  wire miso;

  // All output pins must be assigned. If not used, assign to 0.
  assign uio_out = 8'b0;
  assign uo_out = {miso,7'b0};
  assign uio_oe = 8'b0;

  // List all unused inputs to prevent warnings
  wire _unused = &{ena, uio_in, ui_in[7:3]};

  cpu cpu_unit (
    .rst_n(rst_n),
    .clk(clk),
    .miso(miso),
    .mosi(ui_in[0]),
    .cs_n(ui_in[1]),
    .sclk(ui_in[2])
  );

endmodule
