module control_sb;
	import cpu_pkg::*;
	logic [7:0] insn;
	logic c;
	logic z;
	logic [1:0] r1;
	logic [1:0] r2;
	logic ul_select;
	logic [3:0] imm;
	logic cs_select;
	logic [2:0] alu_op;
	logic dmem_write;
	logic reg_write;
	logic move;
	logic set;
	logic reg_write_src;
	logic branch;
	logic halt;
	logic c_en;
	logic z_en;
	control dut(
		.insn(insn),
		.c(c),
		.z(z),
		.r1(r1),
		.r2(r2),
		.ul_select(ul_select),
		.imm(imm),
		.cs_select(cs_select),
		.alu_op(alu_op),
		.dmem_write(dmem_write),
		.reg_write(reg_write),
		.move(move),
		.set(set),
		.reg_write_src,
		.branch(branch),
		.halt(halt),
		.c_en(c_en),
		.z_en(z_en)
	);
	//the inputs available in the controller are insn, c, and z
	initial begin
		for(int i = 0; i < 1024; i++) begin
			{c,z,insn} = i;
			#3;
			if(insn[7:5] == 3'b001) begin
				//check alu_op match
				assert alu_op == insn[2:0]
					else $error("ALU_OP Error: alu_op mismatch at time %t, for op %b.", $time, insn[2:0]);

				//check r1 match
				assert r1 == insn[4:3]
					else $error("ALU_OP Error: register mismatch during ALU_OP at time %t, for op %b.", $time, insn[2:0]);

				if(insn[2:0] == CMP) begin
					assert reg_write != 1
						else $error("ALU_OP Error: reg_write is not enable, at time %t.", $time);
				end else begin
					assert reg_write == 1
						else $error("ALU_OP Error: reg_write should be enable at time %t, for insn %b.", $time, insn);
				
				end
			end
			
			//dmem operations checks
			if(insn[7:5] == 3'b010) begin
				assert r1 == insn[4:3]
					else $error("DMEM_OP Error: DMEM_OP did not correctly assign address register, at time %t.Initial value %b. Final value %b.", $time, insn[4:3], r1);
				
				assert r2 == insn[2:1]
					else $error("DMEM_OP Error: DMEM_OP did not correctly assign data register, at time %t.Initial value %b. Final value %b.", $time, insn[2:1], r2);
				if(insn[0] == 0) begin
					assert (reg_write == 1 && reg_write_src == 1 && dmem_write == 0)
						else $error("DMEM_OP Error: DMEM_OP did not correctly enable writin to registers at time %t.", $time);
				end else begin
					assert (dmem_write == 1 && reg_write == 0)
						else $error("DMEM_OP Error: DMEM_OP did not correctly enable dmem_write at time %t.", $time);
				end
			end

			//set immediate checks
			if(insn[7:5] == 3'b011) begin
				assert ul_select == insn[4]
					else $error("SETI_OP Error: ul_select does not match instruction %b at time %t.", insn[4], $time);
			
				assert imm == insn[3:0]
					else $error("SETI_OP Error: imm (%b) mismatch (%b) at time %t.", imm , insn[3:0], $time);

				assert (set == 1 && reg_write == 1 && dmem_write == 0)
    				else $error("SETI_OP Error: write signals wrong for insn %b at time %t.", insn, $time);

			end

			//move checks
			if(insn[7:5] == 3'b100)begin
				assert cs_select == insn[0]
					else $error("MOVE_OP Error: cs_select (%b) does not match insn[0] (%b) at time %t for insn %b.", cs_select, insn[0], $time, insn);

				assert reg_write == 1 	
					else $error("MOVE_OP Error: reg_write is not enabled at time %t for insn %b.", $time, insn);

				assert r1 == insn[4:3]
					else $error("MOVE_OP Error: register instruction mismatch for register 1 at time %t for insn %b.", $time, insn);

				assert r2 == insn[2:1]
					else $error("MOVE_OP Error: register instruction mismatch for register 2 at time %t for insn %b.", $time, insn);

				assert move == 1
					else $error("MOVE_OP Error: move is not enabled at time %t for insn %b.", $time, insn);

				assert dmem_write == 0
					else $error("MOVE_OP Error: should not write to memory, time %t, insn %b.", $time, insn);

			end			

			//branch checks
			if(insn[7:5] == 3'b101) begin
				
				if(insn[2:0] == BEQ) begin
					assert branch == z
						else $error("BRANCH_OP Error: branch evaluation mismatch at time %t for insn %b.", $time, insn);
				end
			
				if(insn[2:0] == BNE) begin
					assert branch != z
						else $error("BRANCH_OP Error: branch evaluation mismatch at time %t for insn %b.", $time, insn);
				end

				if(insn[2:0] == BGE) begin
					assert branch == c
						else $error("BRANCH_OP Error: branch evaluation mismatch at time %t for insn %b.", $time, insn);

				end

				if(insn[2:0] == BLT) begin
					assert branch != c
						else $error("BRANCH_OP Error: branch evaluation mismatch at time %t for insn %b.", $time, insn);
				end
					
				if(insn[2:0] == BGT) begin
					assert branch == (c && !z)
						else $error("BRANCH_OP Error: branch evaluation mismatch at time %t for insn %b.", $time, insn);
				end

				if(insn[2:0] == BLE) begin
					assert branch == (!c || z)
						else $error("BRANCH_OP Error: branch evaluation mismatch at time %t for insn %b.", $time, insn);
				end

				if(insn[2:0] == ALWAYS) begin
					assert branch
						else $error("BRANCH_OP Error: branch evaluation mismatch at time %t for insn %b.", $time, insn);
				end

				if(insn[2:0] == HALT) begin
					assert halt
						else $error("BRANCH_OP Error: Halt evaluation mismatch at time %t for insn %b.", $time, insn);
				end

				assert halt == (insn[2:0] == HALT)
    				else $error("BRANCH_OP Error: halt wrong for insn %b. At time %t.", insn, $time);

				assert (reg_write == 0 && dmem_write == 0)
    				else $error("BRANCH_OP Error: branch wrote something, insn %b. At time %t.", insn, $time);

			end
		end
		$display("All tests complete.");
	end

endmodule