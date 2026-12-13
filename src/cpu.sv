import cpu_pkg::*;

module cpu (
    input logic rst_n,
    input logic clk,
    input logic sclk,
    input logic mosi,
    input logic cs_n,

    output logic miso
);

logic [7:0] tx_byte;
logic miso_enable;
logic [7:0] rx_byte;
logic rx_valid;

datapath datapath_unit (
    .rst_n(rst_n),
    .clk(clk)
)

spi_slave spi_slave_unit (
    .rst_n(rst_n),
    .clk(clk),
    .sclk(sclk),
    .mosi(mosi),
    .cs_n(cs_n),
    .tx_byte(tx_byte),

    .miso(miso),
    .miso_enable(mis_enable),
    .rx_byte(rx_byte),
    .rx_valid(rx_valid)

)

logic [2:0] cpu_state;

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        cpu_state = IDLE;
        tx_byte = '0;

    end else begin
        case (cpu_state)
            IDLE: begin
                if (rx_valid && rx_byte == START_LOAD) 
            end
            LOAD:
            RUN:
            DONE:
        endcase
    end
    
end

endmodule