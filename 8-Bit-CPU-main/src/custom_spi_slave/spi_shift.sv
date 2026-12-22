module spi_shift(
    input logic rst_n,
    input logic clk,
    input logic cs_sync,
    input logic mosi_sync,
    input logic cs_rising,
    input logic cs_falling,
    input logic sclk_rising,
    input logic sclk_falling,
    input logic [7:0] tx_byte,

    output logic rx_valid,
    output logic [7:0] rx_byte,
    output logic miso
);

logic [7:0] tx_reg;
logic [2:0] counter;

assign miso = tx_reg[7];

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        rx_valid <= 0;
        counter <= '0;
        rx_byte <= '0;
        tx_reg <= '0;
    end else begin
        rx_valid <= 0;

        if (!cs_sync && sclk_rising) begin
            rx_byte <= {rx_byte[6:0],mosi_sync};
            if (counter == 7) begin
                rx_valid <= 1;
                counter <= 0;
            end else begin
                counter <= counter + 1;
            end
        end else if ((!cs_sync && sclk_falling) || cs_falling) begin
            if (counter == 0) begin
                tx_reg <= tx_byte;
            end else begin
                tx_reg <= {tx_reg[6:0],1'b0};
            end
        end

        if (cs_rising) counter <= 0;
    end
end

endmodule
