module datapath 
    import cpu_pkg::*;
#() (
    input logic rst_n,
    input logic clk
);

logic [7:0] pc_val;
logic [7:0] insn;
logic [1:0] r1;
logic [1:0] r2;
logic [7:0] acc;
logic ls_select;
logic ul_select;
logic [3:0] imm;
logic cs_select;
logic [2:0] alu_op;
logic dmem_write;
logic [7:0] alu_result;
logic [7:0] r1_val;
logic [7:0] r2_val;
logic c;
logic z;
logic move;
logic set;
logic reg_write;
logic [7:0] dmem_out;
logic reg_write_src;
logic [7:0] reg_write_data;
logic branch;
logic halt;

logic c_flop;
logic z_flop;
logic c_en;
logic z_en;

pc pc_unit(
    .rst_n(rst_n),
    .clk(clk),
    .branch(branch),
    .target(r1_val),
    .halt(halt),

    .pc_val(pc_val)
);

imem imem_unit(
    .addr(pc_val),

    .insn(insn)
);

control control_unit(
    .insn(insn),
    .c(c_flop),
    .z(z_flop),

    .r1(r1),
    .r2(r2),
    .ls_select(ls_select),
    .ul_select(ul_select),
    .imm(imm),
    .cs_select(cs_select),
    .alu_op(alu_op),
    .dmem_write(dmem_write),
    .move(move),
    .set(set),
    .reg_write(reg_write),
    .reg_write_src(reg_write_src),
    .branch(branch),
    .halt(halt),
    .z_en(z_en),
    .c_en(c_en)
);

alu alu_unit(
    .alu_op(alu_op),
    .a(acc),
    .b(r1_val),

    .result(alu_result),
    .c(c),
    .z(z)
);

registers registers_unit(
    .rst_n(rst_n),
    .clk(clk),
    .r1(r1),
    .r2(r2),
    .write_data(reg_write_data),
    .write_src(reg_write_src),
    .reg_write(reg_write),
    .ul_select(ul_select),
    .cs_select(cs_select),
    .move(move),
    .imm(imm),
    .set(set),
    
    .r1_val(r1_val),
    .r2_val(r2_val),
    .acc(acc)
);

dmem dmem_unit(
    .rst_n(rst_n),
    .clk(clk),
    .ls_select(ls_select),
    .addr(r1_val),
    .dmem_write(dmem_write),
    .dmem_input(r2_val),

    .dmem_out(dmem_out)
);

assign reg_write_data = reg_write_src ? dmem_out : alu_result;

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        c_flop <= '0;
        z_flop <= '0;
    end else begin
        if (c_en) c_flop <= c;
        if (z_en) z_flop <= z;
    end
end

endmodule