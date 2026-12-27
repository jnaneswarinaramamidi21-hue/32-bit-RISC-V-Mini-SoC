module testbench;

    logic clk;
    logic rst;

    logic [31:0] pc_out;
    logic [31:0] instruction_out;

    riscv_cpu dut (
        .clk(clk),
        .rst(rst),
        .pc_out(pc_out),
        .instruction_out(instruction_out)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // CPU integration testing
    initial begin
        $dumpfile("riscv_cpu.vcd");
        $dumpvars(0, testbench);

        rst = 1;
        #12;
        rst = 0;

        repeat (10) @(posedge clk);
        #1;

        $display("--------------------------------------");
        $display("RISC-V CPU INTEGRATION TEST RESULTS");
        $display("--------------------------------------");

        if (dut.rf.registers[1] == 5)
            $display("ADDI x1 TEST : PASS");
        else
            $fatal(1, "ADDI x1 TEST FAILED");

        if (dut.rf.registers[2] == 7)
            $display("ADDI x2 TEST : PASS");
        else
            $fatal(1, "ADDI x2 TEST FAILED");

        if (dut.rf.registers[3] == 12)
            $display("ALU ADD TEST : PASS");
        else
            $fatal(1, "ALU ADD TEST FAILED");

        if (dut.data_mem[0] == 12)
            $display("STORE WORD TEST : PASS");
        else
            $fatal(1, "STORE WORD TEST FAILED");

        if (dut.rf.registers[4] == 12)
            $display("LOAD WORD TEST : PASS");
        else
            $fatal(1, "LOAD WORD TEST FAILED");

        if (dut.rf.registers[5] == 12)
            $display("BRANCH OPERAND TEST : PASS");
        else
            $fatal(1, "BRANCH OPERAND TEST FAILED");

        if (dut.rf.registers[6] == 0)
            $display("BRANCH SKIP TEST : PASS");
        else
            $fatal(1, "BRANCH SKIP TEST FAILED");

        if (dut.rf.registers[7] == 1)
            $display("POST-BRANCH EXECUTION TEST : PASS");
        else
            $fatal(1, "POST-BRANCH EXECUTION TEST FAILED");

        if (dut.rf.registers[0] == 0)
            $display("ZERO REGISTER TEST : PASS");
        else
            $fatal(1, "ZERO REGISTER TEST FAILED");

        $display("--------------------------------------");
        $display("ALL RISC-V CPU INTEGRATION TESTS PASSED");
        $display("--------------------------------------");

        $finish;
    end

endmodule
