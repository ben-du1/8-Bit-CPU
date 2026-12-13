module spi_slave(
    input logic rst_n,
    input logic clk,
    input logic mosi,
    input logic sclk,
    input logic cs_n,
    input logic [7:0] tx_byte,

    output logic miso,
    output logic miso_enable,
    output logic [7:0] rx_byte,
    output logic rx_valid
);

logic sclk_sync, sclk_falling, sclk_rising;
logic cs_sync, cs_falling, cs_rising;
logic mosi_sync;

assign miso_enable = !cs_sync;

spi_sync spi_sync_unit(
    .rst_n(rst_n),
    .clk(clk),
    .cs_n(cs_n),
    .mosi(mosi),
    .sclk(sclk),

    .cs_sync(cs_sync),
    .mosi_sync(mosi_sync),
    .sclk_sync(sclk_sync),
    .cs_rising(cs_rising),
    .cs_falling(cs_falling),
    .sclk_rising(sclk_rising),
    .sclk_falling(sclk_falling)
);

spi_shift spi_shift_unit(
    .rst_n(rst_n),
    .clk(clk),
    .cs_sync(cs_sync),
    .mosi_sync(mosi_sync),
    .sclk_sync(sclk_sync),
    .cs_rising(cs_rising),
    .cs_falling(cs_falling),
    .sclk_rising(sclk_rising),
    .sclk_falling(sclk_falling),
    .tx_byte(tx_byte),

    .rx_valid(rx_valid),
    .rx_byte(rx_byte),
    .miso(miso)
);


endmodule