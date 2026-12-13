module imem #(
    parameter int SIZE = 16,
    localparam int SIZE_BITS = $clog2(SIZE)
) (
    input logic [7:0] addr,
    output logic [7:0] insn
);

logic [7:0] memory [0:SIZE-1];
initial $readmemb("programs/test2.txt",memory);

always_comb begin
    insn = memory[addr[SIZE_BITS-1:0]];
end

endmodule