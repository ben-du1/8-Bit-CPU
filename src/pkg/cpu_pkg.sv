package cpu_pkg;
    typedef enum logic [2:0] { 
        ALU_OP = 3'b001,
        DMEM_OP = 3'b010,
        SETI_OP = 3'b011,
        MOVE_OP = 3'b100,
        BRANCH_OP = 3'b101
     } opcode_t;

     typedef enum logic [2:0] {
        ADD = 3'b001,
        SUB = 3'b010,
        AND = 3'b011,
        OR = 3'b100,
        XOR = 3'b101,
        SR = 3'b110,
        CMP = 3'b111
     } alu_op_t;
endpackage