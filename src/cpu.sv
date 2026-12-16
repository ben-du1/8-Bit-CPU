module cpu 
import cpu_pkg::*;
(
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
logic cpu_clear;
logic exec_en;
logic [2:0] imem_write_addr;
logic [7:0] imem_write_data;
logic imem_write_en;
logic halt;
logic stream;
logic [2:0] stream_data_src;
logic [7:0] a;
logic [7:0] b;
logic [7:0] c;
logic [7:0] d;
logic [7:0] m0;
logic [7:0] m1;
logic [7:0] m2;
logic [7:0] m3;

datapath datapath_unit (
    .rst_n(rst_n),
    .clk(clk),
    .cpu_clear(cpu_clear),
    .exec_en(exec_en),
    .imem_write_addr(imem_write_addr),
    .imem_write_data(imem_write_data),
    .imem_write_en(imem_write_en),

    .halt(halt),
    .a_reg(a),
    .b_reg(b),
    .c_reg(c),
    .d_reg(d),
    .m0(m0),
    .m1(m1),
    .m2(m2),
    .m3(m3)
);

spi_slave spi_slave_unit (
    .rst_n(rst_n),
    .clk(clk),
    .sclk(sclk),
    .mosi(mosi),
    .cs_n(cs_n),
    .tx_byte(tx_byte),

    .miso(miso),
    .miso_enable(miso_enable),
    .rx_byte(rx_byte),
    .rx_valid(rx_valid)

);

logic [2:0] state,next_state;

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        state <= IDLE;
        stream <= 0;
        stream_data_src <= 0;
        imem_write_addr <= 0;

    end else begin
        state <= next_state;

        if (!miso_enable) stream <= 0;

        if (state != LOAD) imem_write_addr <= 0;
        else if (rx_valid) begin
            imem_write_addr <= imem_write_addr + 1;
        end

        if (rx_valid && state != LOAD) begin
            if (rx_byte == GET_DATA) begin
                stream <= 1;
                stream_data_src <= 0;
            end else stream_data_src <= stream_data_src + 1;
        end
    end
    
end

always_comb begin
    tx_byte = '0;
    next_state = state;
    cpu_clear = 0;
    exec_en = 0;
    imem_write_en = 0;
    imem_write_data = '0;

    case (state)
        IDLE: begin
            cpu_clear = 1;
            exec_en = 0;
            if (rx_valid) begin
                case (rx_byte)
                    START_LOAD: next_state = LOAD;
                    START_RUN: next_state = RUN;
                    default: ;
                endcase
            end
            
        end
        LOAD: begin
            if (!miso_enable) next_state = IDLE;
            cpu_clear = 1;
            exec_en = 0;
            if (rx_valid) begin
                imem_write_en = 1;
                imem_write_data = rx_byte;
            end
        end
        RUN: begin
            cpu_clear = 0;
            exec_en = 1;
            if (halt) next_state = DONE;
        end
        DONE: begin
            cpu_clear = 0;
            exec_en = 0;

            if (rx_valid) begin
                case (rx_byte) 
                    START_LOAD: next_state = LOAD;
                    default:;
                endcase
            end
        end

        default: ;

    endcase
    
    if (stream) begin
        case (stream_data_src)
            0: tx_byte = a;
            1: tx_byte = b;
            2: tx_byte = c;
            3: tx_byte = d;
            4: tx_byte = m0;
            5: tx_byte = m1;
            6: tx_byte = m2;
            7: tx_byte = m3;
            default: ;
        endcase
    end else tx_byte = {5'b0,state};

end

endmodule
