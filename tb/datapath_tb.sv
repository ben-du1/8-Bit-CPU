`timescale 1ns/1ns

module datapath_tb;

  logic clk = 0;
  logic rst_n = 0;
  logic cpu_clear = 1;
  logic exec_en = 0;
  logic [2:0] imem_write_addr = 0;
  logic [7:0] imem_write_data = 0;
  logic imem_write_en = 0;
  logic halt;
  logic [7:0] a, b, c, d, m0, m1, m2, m3;

  datapath dut (
    .rst_n(rst_n), .clk(clk), .cpu_clear(cpu_clear), .exec_en(exec_en),
    .imem_write_addr(imem_write_addr),
    .imem_write_data(imem_write_data),
    .imem_write_en(imem_write_en),
    .halt(halt),
    .a_reg(a), .b_reg(b), .c_reg(c), .d_reg(d),
    .m0(m0), .m1(m1), .m2(m2), .m3(m3)
  );

  // clock period is 10
  always #5 clk = ~clk;

  //insn memory
  logic [7:0] prog [0:7];

  int errors = 0;
  int checks = 0;

  task automatic check(input string name, input logic [7:0] result, input logic [7:0] target);
    checks++;
    if (result !== target) begin
      errors++;
      $display("FAILED %s: result %h, target %h", name, result, target);
    end
  endtask

  // can load 8 isns at once, unused slots are HALT (A7)
  task automatic set_prog(input logic [7:0] p0,
                          input logic [7:0] p1 = 8'hA7, input logic [7:0] p2 = 8'hA7,
                          input logic [7:0] p3 = 8'hA7, input logic [7:0] p4 = 8'hA7,
                          input logic [7:0] p5 = 8'hA7, input logic [7:0] p6 = 8'hA7,
                          input logic [7:0] p7 = 8'hA7);
    prog[0] = p0;  prog[1] = p1;  prog[2] = p2;  prog[3] = p3;
    prog[4] = p4;  prog[5] = p5;  prog[6] = p6;  prog[7] = p7;
  endtask

  task automatic load();
    exec_en = 0;
    cpu_clear = 1;
    imem_write_en = 1;
    for (int i = 0; i < 8; i++) begin
      imem_write_addr = i;
      imem_write_data = prog[i];
      @(negedge clk); //to avoid race condition
    end
    imem_write_en = 0;
  endtask

  // shortcut names
  localparam A = 2'd0, B = 2'd1, C = 2'd2, D = 2'd3;
  localparam ADD = 3'd1, SUB = 3'd2, AND = 3'd3, OR = 3'd4, XOR = 3'd5, SR = 3'd6, CMP = 3'd7;
  localparam BEQ = 3'd0, BNE = 3'd1, BGE = 3'd2, BLT = 3'd3, BGT = 3'd4, BLE = 3'd5, ALWAYS = 3'd6;
  localparam HALT = 8'hA7;

  //not needed but shortcut names for ease of reading
  function automatic logic [7:0] alu(input logic [2:0] op, input logic [1:0] src);
    return {3'b001, src, op};
  endfunction
  function automatic logic [7:0] load_mem(input logic [1:0] addr, input logic [1:0] dst);
    return {3'b010, addr, dst, 1'b0};
  endfunction
  function automatic logic [7:0] store_mem(input logic [1:0] addr, input logic [1:0] src);
    return {3'b010, addr, src, 1'b1};
  endfunction
  function automatic logic [7:0] set_hi(input logic [3:0] value);
    return {3'b011, 1'b0, value};
  endfunction
  function automatic logic [7:0] set_lo(input logic [3:0] value);
    return {3'b011, 1'b1, value};
  endfunction
  function automatic logic [7:0] copy(input logic [1:0] src, input logic [1:0] dst);
    return {3'b100, src, dst, 1'b0};
  endfunction
  function automatic logic [7:0] swap(input logic [1:0] r1, input logic [1:0] r2);
    return {3'b100, r1, r2, 1'b1};
  endfunction
  function automatic logic [7:0] branch(input logic [2:0] cond, input logic [1:0] target);
    return {3'b101, target, cond};
  endfunction

  // -----------------------------REFERENCE MODEL FOR SELF CHECKING---------------------------------
  logic [7:0] reg_m [0:3];
  logic [7:0] mem_m [0:3];
  logic [2:0] pc_m;
  logic carry_m, zero_m;

	// for coverage
  int seen_alu [0:7];
  int seen_taken [0:7];
  int seen_not_taken [0:7];
  int seen_load, seen_store, seen_set_hi, seen_set_lo, seen_copy, seen_swap;

  task automatic model_clear();
    for (int i = 0; i < 4; i++) reg_m[i] = 0;
    pc_m = 0;
    carry_m = 0;
    zero_m = 0;
  endtask

  task automatic model_step();
    logic [7:0] insn, x, y, result;
    logic [1:0] r1, r2;
    logic take;

    insn = prog[pc_m];
    r1 = insn[4:3];
    r2 = insn[2:1];

    if (insn[7:5] == 3'b101 && insn[2:0] == 3'd7) begin
      // HALT: nothing changes
    end
    else case (insn[7:5])
      3'b001: begin                                         // ALU
        x = reg_m[A];
        y = reg_m[r1];
        case (insn[2:0])
          ADD: begin result = x + y; carry_m = (x + y > 255); end
          SUB: begin result = x - y; carry_m = (x >= y); end
          AND: result = x & y;
          OR:  result = x | y;
          XOR: result = x ^ y;
          SR:  result = x >> y;                             // README says x >> 1
          CMP: begin result = x - y; carry_m = (x >= y); end
        endcase
        zero_m = (result == 0);
        if (insn[2:0] != CMP) reg_m[A] = result;
        pc_m++;
        seen_alu[insn[2:0]]++;
      end

      3'b010: begin                                         // LOAD STORE
        y = reg_m[r1];
        if (insn[0]) begin mem_m[y[1:0]] = reg_m[r2]; seen_store++; end
        else         begin reg_m[r2] = mem_m[y[1:0]]; seen_load++;  end
        pc_m++;
      end

      3'b011: begin                                         // set B
        if (insn[4]) begin reg_m[B][3:0] = insn[3:0]; seen_set_lo++; end
        else         begin reg_m[B][7:4] = insn[3:0]; seen_set_hi++; end
        pc_m++;
      end

      3'b100: begin                                         // COPY SWAP
        x = reg_m[r1];
        y = reg_m[r2];
        reg_m[r2] = x;
        if (insn[0]) begin reg_m[r1] = y; seen_swap++; end
        else         seen_copy++;
        pc_m++;
      end

      3'b101: begin                                         // BRANCH
        case (insn[2:0])
          BEQ: take = zero_m;
          BNE: take = !zero_m;
          BGE: take = carry_m;
          BLT: take = !carry_m;
          BGT: take = carry_m && !zero_m;
          BLE: take = !carry_m || zero_m;
          default: take = 1;                                // ALWAYS JUMP
        endcase
        if (take) seen_taken[insn[2:0]]++;
        else      seen_not_taken[insn[2:0]]++;
        y = reg_m[r1];
        pc_m = take ? y[2:0] : pc_m + 1;
      end
    endcase
  endtask

  task automatic compare();
    check("model A", a, reg_m[A]);
    check("model B", b, reg_m[B]);
    check("model C", c, reg_m[C]);
    check("model D", d, reg_m[D]);
    check("model M0", m0, mem_m[0]);
    check("model M1", m1, mem_m[1]);
    check("model M2", m2, mem_m[2]);
    check("model M3", m3, mem_m[3]);
  endtask

  task automatic run(); // FOR SINGLE PROG RUN
    load();
    model_clear();
    cpu_clear = 0;
    exec_en = 1;
    repeat (12) begin
      @(negedge clk);
      model_step();
      compare();
    end
    exec_en = 0;
  endtask

  // ---------------------------------DIRECTED TESTS-----------------------------
  task automatic test_memory();
    set_prog(store_mem(B, A), set_lo(1), store_mem(B, A), set_lo(2),
             store_mem(B, A), set_lo(3), store_mem(B, A));
    run();
    check("M0 zeroed", m0, 0);
    check("M3 zeroed", m3, 0); // all dmem should be 0

    // set B to 02, copy B to A, store A value in dmem[02] or M2, load M2 into D, rando check that M1 is untouched
    set_prog(set_lo(2), copy(B, A), store_mem(B, A), load_mem(B, D));
    run();
    check("store M2", m2, 2);
    check("load D", d, 2);
    check("M1 unchanged", m1, 0);
  endtask

task automatic test_freeze_and_clear();
    // tests exec_en 

    set_prog(set_lo(3), alu(ADD, B), alu(ADD, B), alu(ADD, B),
             alu(ADD, B), alu(ADD, B), alu(ADD, B), alu(ADD, B));
    load();
    cpu_clear = 0;
    exec_en = 1;
    repeat (3) @(negedge clk);       // first 3 insn: set B, add, add
    check("before freeze", a, 6);
    exec_en = 0;
    repeat (5) @(negedge clk);
    check("frozen", a, 6);
    exec_en = 1;
    @(negedge clk);
    check("resumed", a, 9);
    cpu_clear = 1;
    @(negedge clk);
    check("cleared A", a, 0);
    check("cleared B", b, 0);
    exec_en = 0;
  endtask

  task automatic test_set_and_move(); // set B to A5, copy B to C -> A5, set B to 35, swap B and D so B = 00, D = 35
    set_prog(set_hi(4'hA), set_lo(4'h5), copy(B, C), set_hi(4'h3),
             swap(B, D));
    run();
    check("copy to C", c, 8'hA5);
    check("swap to D", d, 8'h35);
    check("swap to B", b, 8'h00);
  endtask

  // ALU tests
  task automatic test_alu(input logic [2:0] op, input logic [7:0] x,
                          input logic [7:0] y, input logic [7:0] want);
    set_prog(set_hi(x[7:4]), set_lo(x[3:0]), copy(B, A),
             set_hi(y[7:4]), set_lo(y[3:0]), alu(op, B));
    run();
    check($sformatf("alu op %0d: %h, %h", op, x, y), a, want);
  endtask

  // if branched, C is 0
  task automatic test_branch_cmp(input logic [2:0] cond, input logic [3:0] x,
                             input logic [3:0] y, input logic taken);
    set_prog(set_lo(x), copy(B, A), set_lo(y), alu(CMP, B),
             set_lo(7), branch(cond, B), copy(B, C));
    run();
    check($sformatf("branch %0d after CMP: %0d vs %0d", cond, x, y), c, taken ? 0 : 7);
  endtask

task automatic test_branch_sub(input logic [2:0] cond, input logic [3:0] x,
                             input logic [3:0] y, input logic taken);
    set_prog(set_lo(x), copy(B, A), set_lo(y), alu(SUB, B),
             set_lo(7), branch(cond, B), copy(B, C));
    run();
    check($sformatf("branch %0d after SUB: %0d vs %0d", cond, x, y), c, taken ? 0 : 7);
  endtask


  // random self-check tests
  task automatic test_random();
    logic [2:0] op, cond;
    logic [1:0] r1, r2;
    logic [3:0] value;

    // use first 2 insn to get A and B nonzero vals
    value = $urandom_range(1, 15);
    prog[0] = $urandom_range(0, 1) ? set_hi(value) : set_lo(value);
    prog[1] = copy(B, A);

    for (int i = 2; i < 8; i++) begin
      op    = $urandom_range(1, 7);
      cond  = $urandom_range(0, 6);
      r1    = $urandom_range(0, 3);
      r2    = $urandom_range(0, 3);
      value = $urandom_range(0, 15);
      case ($urandom_range(0, 7))
        0: prog[i] = alu(op, r1);
        1: prog[i] = alu(CMP, r1);
        2: prog[i] = load_mem(r1, r2);
        3: prog[i] = store_mem(r1, r2);
        4: prog[i] = set_hi(value);
        5: prog[i] = set_lo(value);
        6: prog[i] = $urandom_range(0, 1) ? copy(r1, r2) : swap(r1, r2);
        7: prog[i] = branch(cond, r1);
      endcase
    end
    run();
  endtask

  // missing a CPU function is counted as an error
  task automatic need(input string name, input int count);
    if (count == 0) begin
      errors++;
      $display("DID NOT TEST: %s", name);
    end
  endtask

  task automatic check_coverage();
    for (int i = 1; i <= 7; i++) need($sformatf("alu op %0d", i), seen_alu[i]);
    for (int i = 0; i <= 6; i++) need($sformatf("branch %0d taken", i), seen_taken[i]);
    for (int i = 0; i <= 5; i++) need($sformatf("branch %0d not taken", i), seen_not_taken[i]);
    need("load", seen_load);
    need("store", seen_store);
    need("set_hi", seen_set_hi);
    need("set_lo", seen_set_lo);
    need("copy", seen_copy);
    need("swap", seen_swap);
  endtask

  // main sequence
  initial begin
    @(negedge clk);
    rst_n = 1;

    test_memory();
    test_set_and_move();

    // hardcoded tests
    test_alu(ADD, 8'h05, 8'h03, 8'h08);
    test_alu(ADD, 8'hFF, 8'h01, 8'h00);
    test_alu(SUB, 8'h05, 8'h03, 8'h02);
    test_alu(SUB, 8'h01, 8'h02, 8'hFF);
    test_alu(AND, 8'hA5, 8'h0F, 8'h05);
    test_alu(OR,  8'hA5, 8'h0F, 8'hAF);
    test_alu(XOR, 8'hA5, 8'hFF, 8'h5A);
    test_alu(SR,  8'h08, 8'h01, 8'h04);
    test_alu(CMP, 8'h42, 8'h11, 8'h42);

    //          cond    x  y  taken
    test_branch_cmp(BEQ,    5, 5, 1);
    test_branch_cmp(BEQ,    5, 3, 0);
    test_branch_cmp(BNE,    5, 3, 1);
    test_branch_cmp(BNE,    5, 5, 0);
    test_branch_cmp(BGE,    5, 5, 1);
    test_branch_cmp(BGE,    3, 5, 0);
    test_branch_cmp(BLT,    3, 5, 1);
    test_branch_cmp(BLT,    5, 5, 0);
    test_branch_cmp(BGT,    5, 3, 1);
    test_branch_cmp(BGT,    5, 5, 0);
    test_branch_cmp(BLE,    5, 5, 1);
    test_branch_cmp(BLE,    5, 3, 0);
    test_branch_cmp(ALWAYS, 3, 5, 1);

    test_branch_sub(BEQ,    5, 5, 1);
    test_branch_sub(BEQ,    5, 5, 1);
    test_branch_sub(BEQ,    5, 3, 0);
    test_branch_sub(BNE,    5, 3, 1);
    test_branch_sub(BNE,    5, 5, 0);
    test_branch_sub(BGE,    5, 5, 1);
    test_branch_sub(BGE,    3, 5, 0);
    test_branch_sub(BLT,    3, 5, 1);
    test_branch_sub(BLT,    5, 5, 0);
    test_branch_sub(BGT,    5, 3, 1);
    test_branch_sub(BGT,    5, 5, 0);
    test_branch_sub(BLE,    5, 5, 1);
    test_branch_sub(BLE,    5, 3, 0);
    test_branch_sub(ALWAYS, 3, 5, 1);

    test_freeze_and_clear();
	
    // 1000 random tests for coverage
    repeat (1000) test_random();
    check_coverage();

    if (errors == 0) $display("PASS: %0d checks", checks);
    else             $display("FAIL: %0d of %0d checks", errors, checks);
    $finish;
  end
endmodule
