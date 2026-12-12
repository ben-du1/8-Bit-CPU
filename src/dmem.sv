module dmem #(
    parameter int SIZE = 4,
    localparam int SIZE_BITS = $clog2(SIZE)
) (
    input logic rst_n,
    input logic clk,
    input logic ls_select,
    input logic [7:0] addr,
    input logic dmem_write,
    input logic [7:0] dmem_input,
    output logic [7:0] dmem_out
);

logic [7:0] memory [0:SIZE-1];
assign dmem_out = memory[addr[SIZE_BITS-1:0]];

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        
    end else begin
        if (dmem_write) begin
            memory[addr[SIZE_BITS-1:0]] <= dmem_input;
        end
    end
end

endmodule