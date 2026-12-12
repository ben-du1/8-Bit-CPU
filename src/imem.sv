module imem #(
    parameter int SIZE = 16,
    localparam int addr_bits = $clog2(SIZE)
) (
    input logic [7:0] addr,
    output logic [7:0] insn
);

logic [7:0] memory [0:SIZE-1];

always_comb begin
    insn = memory[addr[addr_bits-1:0]];
end

endmodule