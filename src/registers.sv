import cpu_pkg::*;

module registers #(
    parameter int N_REGS = 4,
    localparam int REG_BITS = $clog2(N_REGS)
)(
    input logic rst_n,
    input logic clk,
    input logic [1:0] r1,
    input logic [1:0] r2,
    input logic [7:0] write_data,
    input logic reg_write,
    input logic write_src,
    input logic ul_select,
    input logic cs_select,
    input logic move,
    input logic [3:0] imm,
    input logic set,
    input logic cpu_clear,
    output logic [7:0] r1_val,
    output logic [7:0] r2_val,
    output logic [7:0] acc,

    output logic [7:0] a,
    output logic [7:0] b,
    output logic [7:0] c,
    output logic [7:0] d
);

logic [7:0] rf [0:N_REGS-1];

assign a = rf[0];
assign b = rf[1];
assign c = rf[2];
assign d = rf[3];

assign r1_val = rf[r1];
assign r2_val = rf[r2];
assign acc = rf[A];

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        for (int i = 0; i < N_REGS; i++)
            rf[i] <= '0;
    end else if (cpu_clear) begin 
        for (int i = 0; i < N_REGS; i++)
            rf[i] <= '0;
    end else begin
        if (reg_write) begin
            if (set) begin
                if (ul_select == 1'b0) rf[B][7:4] <= imm;
                else if (ul_select == 1'b1) rf[B][3:0] <= imm;
            end
            else if (move) begin
                if (cs_select == 1'b0) rf[r2] <= rf[r1]; 
                else if (cs_select == 1'b1) begin 
                    rf[r2] <= rf[r1];
                    rf[r1] <= rf[r2];
                end
            end else begin
                if (write_src) rf[r2] <= write_data;
                else rf[A] <= write_data;
            end
        end
    end
end


endmodule