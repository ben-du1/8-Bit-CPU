module registers 
import cpu_pkg::*;
#(
    parameter int N_REGS = 4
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
logic [1:0] wa;
logic [7:0] wd;
logic [3:0] en1, en2;

assign a = rf[0];
assign b = rf[1];
assign c = rf[2];
assign d = rf[3];

assign r1_val = rf[r1];
assign r2_val = rf[r2];
assign acc = rf[A];

always_comb begin
    wd = '0;
    wa = '0;
    if (set) begin
        wa = B;
        wd = ul_select ? {rf[B][7:4],imm} : {imm,rf[B][3:0]};
    end else if (move) begin
        wa = r2;
        wd = r1_val;
    end else begin
        wa = write_src ? r2 : A;
        wd = write_data;
    end

    for (int i = 0; i<4; i++) begin
        en1[i] = reg_write && (i[1:0] == wa);
        en2[i] = reg_write && cs_select && move && (i[1:0]==r1);
    end
end

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        for (int i = 0; i < N_REGS; i++)
            rf[i] <= '0;
    end else if (cpu_clear) begin 
        for (int i = 0; i < N_REGS; i++)
            rf[i] <= '0;
    end else begin
        for (int i = 0; i<4; i++) begin
            if (en1[i]) rf[i] <= wd;
            else if (en2[i]) rf[i] <= r2_val;
        end
    end
end


endmodule
