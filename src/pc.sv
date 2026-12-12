module pc #(
    parameter int WIDTH = 8
) (
    input logic rst_n,
    input logic clk,
    input logic branch,
    input logic [WIDTH-1:0] target,
    output logic [WIDTH-1:0] pc_val
);

logic [WIDTH-1:0] pc_reg;
assign pc_val = pc_reg;

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        pc_reg <= '0;
    end else begin
        if (branch) begin
            pc_reg <= target;
        end else begin
            pc_reg <= pc_reg + 1;
        end
    end
end

endmodule