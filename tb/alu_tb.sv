`timescale 1ns/1ns

module alu_tb;

    import cpu_pkg::*;
    logic [2:0] alu_op;
    logic [7:0] a;
    logic [7:0] b;
    logic [7:0] result;
    logic [7:0] exp_r;
    logic c;
    logic exp_c;
    logic z;

    alu dut(
        .alu_op(alu_op),
        .a(a),
        .b(b),
        .result(result),
        .c(c),
        .z(z)
    );
	initial begin
		dumpfile("alutb_dump.vcd");
		dumpvars(0,alu_tb);
	end

    initial begin
        for(int i = 0; i < (1 << 19); i++) begin
            {alu_op, a, b} = 19'(i);
            #1;
            exp_r = 0;
            exp_c = 0;
            case(alu_op)
                ADD: {exp_c,exp_r} = a + b;
                SUB, CMP: begin
                    exp_r = a - b;
                    exp_c = (a >= b);
                end
                AND: exp_r = a & b;
                OR : exp_r = a | b;
                XOR: exp_r = a ^ b;
                SR : exp_r = a >> b;
                default: ;
            endcase

            if({c,result,z} !== {exp_c,exp_r, exp_r == 0}) begin
                $error("Error for operation %0d, a = %b, b = %b.", alu_op, a , b);
            end
        end
    end

endmodule
    
                

    
