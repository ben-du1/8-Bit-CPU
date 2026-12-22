module pc #(
) (
    input logic rst_n,
    input logic clk,
    input logic branch,
    input logic [2:0] target,
    input logic halt,
    input logic cpu_clear,
    output logic [2:0] pc_val
);


always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        pc_val <= '0;
    end else if (cpu_clear) begin
        pc_val <= '0;
    end else begin
        if (halt) begin 
            // do nothing
        end else if (branch) begin
            pc_val <= target;
        end else begin
            pc_val <= pc_val + 1;
        end
    end
end

endmodule
