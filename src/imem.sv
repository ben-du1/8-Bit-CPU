module imem #(
    parameter int SIZE = 16,
    localparam int SIZE_BITS = $clog2(SIZE)
) (
    input logic rst_n,
    input logic clk,
    input logic [7:0] addr,
    input logic [7:0] write_addr,
    input logic [7:0] write_data,
    input logic write_en,
    output logic [7:0] insn
);

logic [7:0] memory [0:SIZE-1];
// initial $readmemb("programs/test2.txt",memory);

always_comb begin
    insn = memory[addr[SIZE_BITS-1:0]];
end

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
    end else begin
        if (write_en) memory[write_addr[SIZE_BITS-1:0]] <= write_data;
    end
end

endmodule