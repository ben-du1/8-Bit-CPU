module pc #(
) (
    input logic rst_n,
    input logic clk,
    input logic branch,
    input logic [7:0] target,
    input logic halt,
    input logic cpu_clear,
    output logic [7:0] pc_val
);

logic [7:0] pc_reg;
assign pc_val = pc_reg;

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        pc_reg <= '0;
    end else if (cpu_clear) begin
        pc_reg <= '0;
    end else begin
        if (halt) begin 
            // do nothing
        end else if (branch) begin
            pc_reg <= target;
        end else begin
            pc_reg <= pc_reg + 1;
        end
    end
end

endmodule