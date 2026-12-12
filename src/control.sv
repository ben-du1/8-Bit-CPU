module control 
    import cpu_pkg::*;
(
    input logic [7:0] insn,
    output logic [1:0] r1,
    output logic [1:0] r2,
    output logic ls_select,
    output logic ul_select,
    output logic [3:0] imm,
    output logic cs_select,

    output logic alu_en;
    output logic [2:0] alu_op;

    output logic dmem_en;
);

logic [2:0] opcode = insn[7:5];
logic [2:0] subop = insn[2:0];
assign rs1 = insn[4:3];
assign rs2 = insn[3:2];


always_comb begin
    case (opcode)
        ALU_OP: begin
            alu_en = 1;
            alu_op = subop;
        end
        DMEM_OP: begin
            dmem_en = 1;
            ls_select = insn[0];
        end
        SETI_OP: begin
            ul_select = insn[4];
            imm = insn[3:0];
        end
        MOVE_OP: begin
            cs_select = insn[0]
        end
        BRANCH_OP: begin
        end
    endcase
end

endmodule;