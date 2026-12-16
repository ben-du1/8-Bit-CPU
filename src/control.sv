module control 
import cpu_pkg::*;
(
    input logic [7:0] insn,
    input logic c,
    input logic z,

    output logic [1:0] r1,
    output logic [1:0] r2,
    output logic ul_select,
    output logic [3:0] imm,
    output logic cs_select,

    output logic [2:0] alu_op,

    output logic dmem_write,
    
    output logic reg_write,
    output logic move,
    output logic set,
    output logic reg_write_src,
    output logic branch,
    output logic halt,
    output logic c_en,
    output logic z_en
);

logic [2:0] opcode;
logic [2:0] subop;
assign opcode = insn[7:5];
assign subop = insn[2:0];
assign r1 = insn[4:3];
assign r2 = insn[2:1];


always_comb begin
    alu_op = '0;
    reg_write_src = '0;
    reg_write = '0;
    dmem_write = '0;
    ul_select = '0;
    imm = '0;
    set = '0;
    cs_select = '0;
    move = '0;
    branch = '0;
    halt = '0;
    z_en = '0;
    c_en = '0;
    case (opcode)
        ALU_OP: begin
            alu_op = subop;
            reg_write_src = 0;
            reg_write = (subop == CMP) ? 1'b0 : 1'b1;
            z_en = 1;
            c_en = (subop == CMP || subop == ADD || subop == SUB);
        end
        DMEM_OP: begin
            if (insn[0] == 1'b0) begin
                reg_write = 1;
                reg_write_src = 1;
            end else dmem_write = 1;
        end
        SETI_OP: begin
            ul_select = insn[4];
            imm = insn[3:0];
            set = 1;
            reg_write = 1;
        end
        MOVE_OP: begin
            cs_select = insn[0];
            move = 1;
            reg_write = 1;
        end
        BRANCH_OP: begin
            case (subop)
                BEQ: branch = z;
                BNE: branch = !z;
                BGE: branch = c;
                BLT: branch = !c;
                BGT: branch = c && !z; // comparison of equal values gives c = 1 as well
                BLE: branch = !c || z;
                ALWAYS: branch = 1;
                HALT: halt = 1;
                default:;
            endcase
        end

        default: ;
    endcase
end

endmodule
