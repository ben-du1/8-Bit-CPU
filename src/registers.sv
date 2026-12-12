module registers #(
    parameter int N_REGS = 4;
    localparam int REG_BITS = $clog2(N_REGS)
)(
    input logic rst_n,
    input logic clk,
    input logic [1:0] r1,
    input logic [1:0] r2,
    input logic alu_result,
    input logic reg_write,
    output logic [7:0] output
);

logic [7:0] rf [0:REG_BITS-1];

assign output = rf[r1];

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        for (int i = 0; i < N_REGS; i++)
            rf[i] <= '0;
    end else begin
        output 
    end
end


endmodule