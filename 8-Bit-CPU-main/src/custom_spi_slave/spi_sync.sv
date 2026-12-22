module spi_sync(
    input logic rst_n,
    input logic clk,
    input logic cs_n,
    input logic mosi,
    input logic sclk,

    output logic cs_sync,
    output logic mosi_sync,
    output logic cs_rising,
    output logic cs_falling,
    output logic sclk_rising,
    output logic sclk_falling
);

logic [1:0] cs_ff;
logic [1:0] mosi_ff;
logic [1:0] sclk_ff;
logic cs_last;
logic sclk_last;
logic sclk_sync;

assign cs_sync = cs_ff[1];
assign mosi_sync = mosi_ff[1];
assign sclk_sync = sclk_ff[1];

assign cs_rising = cs_sync && !cs_last;
assign cs_falling = !cs_sync && cs_last;
assign sclk_rising = sclk_sync && !sclk_last;
assign sclk_falling = !sclk_sync && sclk_last;

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        cs_ff <= 2'b11;
        mosi_ff <= '0;
        sclk_ff <= '0;
        cs_last <= 1;
        sclk_last <= 0;
    end else begin
        cs_ff <= {cs_ff[0],cs_n};
        mosi_ff <= {mosi_ff[0],mosi};
        sclk_ff <= {sclk_ff[0],sclk};
        cs_last <= cs_ff[1];
        sclk_last <= sclk_ff[1];
    end
end

endmodule
