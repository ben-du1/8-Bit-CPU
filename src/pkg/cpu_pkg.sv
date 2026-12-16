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

     typedef enum logic [1:0] {
        A = 2'b00,
        B = 2'b01,
        C = 2'b10,
        D = 2'b11
     } reg_t;

     typedef enum logic [2:0] {
        BEQ = 3'b000,
        BNE = 3'b001,
        BGE = 3'b010,
        BLT = 3'b011,
        BGT = 3'b100,
        BLE = 3'b101,
        ALWAYS = 3'b110,
        HALT = 3'b111
     } branch_t;

     typedef enum logic [2:0] {
         IDLE = 3'b000,
         LOAD = 3'b001,
         RUN = 3'b010,
         DONE = 3'b011
     } cpu_state_t;

     typedef enum logic [7:0] {
         START_LOAD = 8'hAA,
         START_RUN = 8'hBB,
         GET_DATA = 8'hCC
     } spi_code_t;
endpackage
