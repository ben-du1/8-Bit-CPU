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

    output logic [7:0] dmem_out,

    output logic [7:0] m0,
    output logic [7:0] m1,
    output logic [7:0] m2,
    output logic [7:0] m3
);


logic [7:0] memory [0:SIZE-1];
assign dmem_out = memory[addr[SIZE_BITS-1:0]];
assign m0 = memory[0];
assign m1 = memory[1];
assign m2 = memory[2];
assign m3 = memory[3];

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        
    end else begin
        if (dmem_write) begin
            memory[addr[SIZE_BITS-1:0]] <= dmem_input;
        end
    end
end

endmodule