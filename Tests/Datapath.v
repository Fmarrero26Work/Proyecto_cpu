module cpu (
    input clk,
    input reset
);

    // =========================================================================
    // 1. DECLARACIÓN DE CABLES (WIRES) - Las pistas de tu placa base
    // =========================================================================

    // Cables del PC
    wire [31:0] pc_actual;
    wire [31:0] pc_siguiente;
    wire [31:0] pc_mas_4;
    wire [31:0] pc_salto;

    // Cables de Instrucción
    wire [31:0] instruction;
    wire [6:0]  opcode = instruction[6:0];
    wire [2:0]  funct3 = instruction[14:12];
    wire [6:0]  funct7 = instruction[31:25];

    // Cables de Control
    wire reg_write, alu_src, mem_to_reg, mem_read, mem_write;
    wire [3:0] alu_op;
    
    // Señales de Control Adicionales (Extraídas del opcode para los MUX de salto)
    wire is_branch = (opcode == 7'b1100011);
    wire is_jal    = (opcode == 7'b1101111);
    wire is_jalr   = (opcode == 7'b1100111);

    // Cables del Banco de Registros
    wire [31:0] reg_read_data1;
    wire [31:0] reg_read_data2;
    wire [31:0] reg_write_data;

    // Cables del Inmediato y ALU
    wire [31:0] imm_out;
    wire [31:0] alu_in2; // La entrada B de la ALU (viene del registro o del inmediato)
    wire [31:0] alu_result;
    wire alu_zero;

    // Cables de Memoria de Datos
    wire [31:0] mem_read_data;


    // =========================================================================
    // 2. LÓGICA COMBINACIONAL (ADDERS Y MULTIPLEXORES)
    // =========================================================================

    // Sumadores del PC
    assign pc_mas_4 = pc_actual + 32'd4;
    
    // El destino del salto normal (Branch o JAL) es PC + Inmediato
    // Para JALR, el destino es Registro1 + Inmediato (alineado a 0)
    assign pc_salto = is_jalr ? (reg_read_data1 + imm_out) & ~32'd1 : (pc_actual + imm_out);

    // Lógica básica de salto (Branch). Nota: Aquí asumimos BEQ usando alu_zero.
    // Para un procesador completo, necesitarás evaluar BNE, BLT, etc., basándote en funct3.
    wire branch_taken = is_branch & alu_zero; 

    // MUX del PC (El que decide pc_siguiente)
    // Si hay un JAL, JALR o un Branch exitoso, toma pc_salto. Si no, pc_mas_4.
    assign pc_siguiente = (is_jal | is_jalr | branch_taken) ? pc_salto : pc_mas_4;

    // MUX de la ALU (Entrada B)
    // Si alu_src es 1, entra el Inmediato. Si es 0, entra el dato del Registro 2.
    assign alu_in2 = (alu_src) ? imm_out : reg_read_data2;

    // MUX de Escritura en Registro (Write Back)
    // Para JAL/JALR, guardamos pc_mas_4 en el registro. Si no, elegimos entre Memoria o ALU.
    assign reg_write_data = (is_jal | is_jalr) ? pc_mas_4 : 
                            (mem_to_reg)       ? mem_read_data : alu_result;


    // =========================================================================
    // 3. INSTANCIACIÓN DE MÓDULOS (Conectando los chips)
    // =========================================================================

    // 3.1. Program Counter
    pc my_pc (
        .clk(clk),
        .reset(reset),
        .next_pc(pc_siguiente),
        .pc_out(pc_actual)
    );

    // 3.2. Memoria de Instrucciones
    InstructionMemory my_inst_mem (
        .pc(pc_actual),
        .instruction(instruction)
    );

    // 3.3. Unidad de Control
    control_unit my_control (
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),
        .reg_write(reg_write),
        .alu_src(alu_src),
        .mem_to_reg(mem_to_reg),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .alu_op(alu_op)
    );

    // 3.4. Banco de Registros
    reg_file my_reg_file (
        .clk(clk),
        .rst(reset),
        .read_in_reg1(instruction[19:15]), // rs1
        .read_in_reg2(instruction[24:20]), // rs2
        .write_reg(instruction[11:7]),     // rd
        .write_data(reg_write_data),
        .write_enable(reg_write),
        .read_ou_data1(reg_read_data1),
        .read_ou_data2(reg_read_data2)
    );

    // 3.5. Generador de Inmediatos
    ImmGen my_imm_gen (
        .instruction(instruction),
        .imm_out(imm_out)
    );

    // 3.6. ALU
    Alu my_alu (
        .a(reg_read_data1),
        .b(alu_in2),            // Viene del MUX de la ALU
        .alu_control(alu_op),
        .result(alu_result),
        .zero(alu_zero)
    );

    // 3.7. Memoria de Datos
    DataMemory my_data_mem (
        .clk(clk),
        .mem_write(mem_write),
        .mem_read(mem_read),
        .address(alu_result),   // La ALU calcula la dirección de memoria
        .write_data(reg_read_data2), // Guardamos el valor de rs2
        .read_data(mem_read_data)
    );

endmodule