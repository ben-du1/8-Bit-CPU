module alu 
import cpu_pkg::*;
(
    input logic [2:0] alu_op,
    input logic [7:0] a,
    input logic [7:0] b,
    output logic [7:0] result,
    output logic c,
    output logic z
);

logic [8:0] diff;
assign z = (result == '0);

always_comb begin
    result = '0;
    c = '0;
    diff = '0;
    case (alu_op)
        ADD:
            {c,result} = a + b;
        SUB, CMP: begin
            diff = a + {1'b0,~b} + 1;
            result = diff[7:0];
            c = diff[8];
        end
        AND:
            result = a & b;
        OR:
            result = a | b;
        XOR:
            result = a ^ b;
        SR:
            result = a >> b;
        default: ;
    endcase
end

endmodule
