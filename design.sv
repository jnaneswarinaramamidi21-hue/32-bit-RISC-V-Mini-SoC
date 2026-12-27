module alu (
    input  logic [31:0] a, b,
    input  logic [3:0] alu_control,
    output logic [31:0] result,
    output logic zero
);
    always @(*) begin
        case (alu_control)
            4'b0000: result = a + b;
            4'b0001: result = a - b;
            4'b0010: result = a & b;
            4'b0011: result = a | b;
            4'b0100: result = a ^ b;
            4'b0101: result = a << b[4:0];
            4'b0110: result = a >> b[4:0];
            4'b0111: result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
            default: result = 32'd0;
        endcase
    end

    assign zero = (result == 0);
endmodule


module register_file (
    input  logic clk, rst, we,
    input  logic [4:0] ra1, ra2, wa,
    input  logic [31:0] wd,
    output logic [31:0] rd1, rd2
);
    logic [31:0] registers [0:31];
    integer i;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 32; i = i + 1)
                registers[i] <= 32'd0;
        end
        else if (we && wa != 0) begin
            registers[wa] <= wd;
        end
    end

    always @(*) begin
        rd1 = (ra1 == 0) ? 32'd0 : registers[ra1];
        rd2 = (ra2 == 0) ? 32'd0 : registers[ra2];
    end
endmodule


module control_unit (
    input  logic [6:0] opcode,
    input  logic [2:0] funct3,
    input  logic [6:0] funct7,
    output logic RegWrite,
    output logic ALUSrc,
    output logic MemRead,
    output logic MemWrite,
    output logic MemToReg,
    output logic Branch,
    output logic [3:0] ALUControl
);
    localparam ADD = 4'b0000;
    localparam SUB = 4'b0001;
    localparam AND_OP = 4'b0010;
    localparam OR_OP = 4'b0011;
    localparam XOR_OP = 4'b0100;
    localparam SLL = 4'b0101;
    localparam SRL = 4'b0110;
    localparam SLT = 4'b0111;

    always @(*) begin
        RegWrite = 0;
        ALUSrc = 0;
        MemRead = 0;
        MemWrite = 0;
        MemToReg = 0;
        Branch = 0;
        ALUControl = ADD;

        case (opcode)
            7'b0110011: begin
                case (funct3)
                    3'b000: begin
                        if (funct7 == 7'b0100000) begin
                            ALUControl = SUB;
                            RegWrite = 1;
                        end
                        else if (funct7 == 7'b0000000) begin
                            ALUControl = ADD;
                            RegWrite = 1;
                        end
                    end
                    3'b111: begin
                        ALUControl = AND_OP;
                        RegWrite = 1;
                    end
                    3'b110: begin
                        ALUControl = OR_OP;
                        RegWrite = 1;
                    end
                    3'b100: begin
                        ALUControl = XOR_OP;
                        RegWrite = 1;
                    end
                    3'b001: begin
                        ALUControl = SLL;
                        RegWrite = 1;
                    end
                    3'b101: begin
                        ALUControl = SRL;
                        RegWrite = 1;
                    end
                    3'b010: begin
                        ALUControl = SLT;
                        RegWrite = 1;
                    end
                    default: begin end
                endcase
            end

            7'b0010011: begin
                ALUSrc = 1;
                RegWrite = 1;
                case (funct3)
                    3'b000: ALUControl = ADD;
                    3'b111: ALUControl = AND_OP;
                    3'b110: ALUControl = OR_OP;
                    3'b100: ALUControl = XOR_OP;
                    3'b010: ALUControl = SLT;
                    default: begin
                        RegWrite = 0;
                        ALUControl = ADD;
                    end
                endcase
            end

            7'b0000011: begin
                RegWrite = 1;
                ALUSrc = 1;
                MemRead = 1;
                MemToReg = 1;
                ALUControl = ADD;
            end

            7'b0100011: begin
                ALUSrc = 1;
                MemWrite = 1;
                ALUControl = ADD;
            end

            7'b1100011: begin
                Branch = 1;
                ALUControl = SUB;
            end

            default: begin end
        endcase
    end
endmodule


module program_counter (
    input logic clk, rst, branch,
    input logic [31:0] branch_addr,
    output logic [31:0] pc
);
    always @(posedge clk or posedge rst) begin
        if (rst)
            pc <= 32'd0;
        else if (branch)
            pc <= branch_addr;
        else
            pc <= pc + 32'd4;
    end
endmodule


module instruction_memory (
    input  logic [31:0] address,
    output logic [31:0] instruction
);
    logic [31:0] memory [0:15];
    integer i;

    initial begin
        for (i = 0; i < 16; i = i + 1)
            memory[i] = 32'h00000013; // NOP

        memory[0] = 32'h00500093; // ADDI x1,x0,5
        memory[1] = 32'h00700113; // ADDI x2,x0,7
        memory[2] = 32'h002081B3; // ADD  x3,x1,x2
        memory[3] = 32'h00302023; // SW   x3,0(x0)
        memory[4] = 32'h00002203; // LW   x4,0(x0)
        memory[5] = 32'h00C00293; // ADDI x5,x0,12
        memory[6] = 32'h00518463; // BEQ  x3,x5,+8
        memory[7] = 32'h06300313; // ADDI x6,x0,99 (skipped)
        memory[8] = 32'h00100393; // ADDI x7,x0,1
    end

    always @(*) begin
        if ((address[1:0] == 2'b00) && (address < 64))
            instruction = memory[address[5:2]];
        else
            instruction = 32'h00000013;
    end
endmodule


module riscv_cpu (
    input logic clk, rst,
    output logic [31:0] pc_out,
    output logic [31:0] instruction_out
);
    logic [31:0] pc, instruction;
    logic [31:0] rd1, rd2;
    logic [31:0] immediate;
    logic [31:0] alu_input_b, alu_result;
    logic [31:0] write_back_data;
    logic [31:0] data_read;
    logic [31:0] branch_immediate;
    logic [31:0] branch_address;
    logic zero;

    logic RegWrite, ALUSrc, MemRead;
    logic MemWrite, MemToReg, Branch;
    logic [3:0] ALUControl;

    logic [31:0] data_mem [0:63];
    integer i;

    assign pc_out = pc;
    assign instruction_out = instruction;

    program_counter pc_unit (
        .clk(clk),
        .rst(rst),
        .branch(Branch && zero),
        .branch_addr(branch_address),
        .pc(pc)
    );

    instruction_memory imem (
        .address(pc),
        .instruction(instruction)
    );

    control_unit control (
        .opcode(instruction[6:0]),
        .funct3(instruction[14:12]),
        .funct7(instruction[31:25]),
        .RegWrite(RegWrite),
        .ALUSrc(ALUSrc),
        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .MemToReg(MemToReg),
        .Branch(Branch),
        .ALUControl(ALUControl)
    );

    register_file rf (
        .clk(clk),
        .rst(rst),
        .we(RegWrite),
        .ra1(instruction[19:15]),
        .ra2(instruction[24:20]),
        .wa(instruction[11:7]),
        .wd(write_back_data),
        .rd1(rd1),
        .rd2(rd2)
    );

    always @(*) begin
        case (instruction[6:0])
            7'b0010011, 7'b0000011:
                immediate = {{20{instruction[31]}}, instruction[31:20]};

            7'b0100011:
                immediate = {{20{instruction[31]}},
                              instruction[31:25], instruction[11:7]};

            default:
                immediate = 32'd0;
        endcase
    end

    assign branch_immediate =
        {{19{instruction[31]}}, instruction[31],
         instruction[7], instruction[30:25],
         instruction[11:8], 1'b0};

    assign branch_address = pc + branch_immediate;
    assign alu_input_b = ALUSrc ? immediate : rd2;

    alu alu_unit (
        .a(rd1),
        .b(alu_input_b),
        .alu_control(ALUControl),
        .result(alu_result),
        .zero(zero)
    );

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 64; i = i + 1)
                data_mem[i] <= 32'd0;
        end
        else if (MemWrite && alu_result[1:0] == 2'b00 &&
                 alu_result < 256) begin
            data_mem[alu_result[7:2]] <= rd2;
        end
    end

    always @(*) begin
        if (MemRead && alu_result[1:0] == 2'b00 &&
            alu_result < 256)
            data_read = data_mem[alu_result[7:2]];
        else
            data_read = 32'd0;
    end

    assign write_back_data = MemToReg ? data_read : alu_result;

endmodule
