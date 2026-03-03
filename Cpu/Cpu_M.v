module control_unit (
    input [6:0] opcode,       // Instruccion [6:0]
    input [2:0] funct3,       // Instruccion [14:12]
    input [6:0] funct7,       // Instruccion [31:25]
    output reg reg_write,     // Habilitar escritura en registros
    output reg alu_src,       // 0: Registro, 1: Inmediato
    output reg mem_to_reg,    // 0: Resultado ALU, 1: Memoria
    output reg mem_read,
    output reg mem_write,
    output reg [3:0] alu_op   // Código para el módulo alu.v
);

    always @(*) begin
        // Valores por defecto para evitar "latches"
        reg_write = 0; alu_src = 0; mem_to_reg = 0;
        mem_read = 0;  mem_write = 0; alu_op = 4'b0000;

        case (opcode)
            // Tipo-R 
            7'b0110011: begin
                reg_write = 1;
                alu_src   = 0;
                case (funct3)
                    // SUMA (ADD) vs RESTA (SUB)
                    3'b000: alu_op = (funct7[5]) ? 4'b0110 : 4'b0010; //SUB /ADD
                    3'b100: alu_op = 4'b0011; //XOR
                    3'b110: alu_op = 4'b0001; //OR                    
                    3'b111: alu_op = 4'b0000; // AND
                    3'b001: alu_op = 4'b0100; //SLL
                    3'b101: alu_op = (funct7[5]) ? 4'b1001 : 4'b0101; // SRA / SRL
                    3'b010: alu_op = 4'b0111; //SLT 
                    3'b011: alu_op = 4'b1000; //SLTU                   
                endcase
            end
            

            // Tipo-I (ADDI - Sumar una constante)
            7'b0010011: begin
                reg_write = 1;
                alu_src   = 1;
                case (funct3)
                    3'b000: alu_op = 4'b0010; //ADDI
                    3'b100: alu_op = 4'b0011; //XORI
                    3'b110: alu_op = 4'b0001; //ORI                    
                    3'b111: alu_op = 4'b0000; // ANDI
                    3'b001: alu_op = 4'b0100; //SLLI
                    3'b101: alu_op = (funct7[5]) ? 4'b1001 : 4'b0101; // SRAI /SRLI
                    3'b010: alu_op = 4'b0111; //SLTI 
                    3'b011: alu_op = 4'b1000; //SLTUI      
                endcase

            end

            // Loads (LW - Cargar de memoria)
            7'b0000011: begin
                reg_write = 1;
                alu_src   = 1;
                mem_read  = 1;
                mem_to_reg = 1;
                alu_op    = 4'b0010; // Suma dirección base + offset
            end

            // Stores (SW - Guardar en memoria)
            7'b0100011: begin
                reg_write = 0;
                alu_src   = 1;
                mem_write = 1;
                alu_op    = 4'b0010; // Suma dirección base + offset
            end

            //Tipo B
            7'b1100011: begin
                alu_src = 0;
                reg_write = 0;
                case (funct3):
                    // Para == y != hacemos una RESTA. 
                    // Si rs1 == rs2, la resta da 0 y tu ALU encenderá la señal 'zero'.
                    3'b000: alu_op = 4'b0110; // BEQ (Resta) 
                    3'b001: alu_op = 4'b0110; // BNE (Resta) 
                    
                    // Para < y >= con signo, usamos SLT
                    3'b100: alu_op = 4'b0111; // BLT (SLT con signo) 
                    3'b101: alu_op = 4'b0111; // BGE (SLT con signo) 
                    
                    // Para < y >= sin signo, usamos SLTU
                    3'b110: alu_op = 4'b1000; // BLTU (SLTU sin signo)
                    3'b111: alu_op = 4'b1000; // BGEU (SLTU sin signo)
                    
                    default: alu_op = 4'b0000;
                endcase
            end

            //Tipo U 
            //LUI
            7'b0110111: begin
                reg_write = 1;
                alu_src   = 1;
                alu_op    = 4'b0010; // ADD
            end
            //AUIPC
            7'b0010111: begin
                reg_write = 1;
                alu_src   = 1;
                alu_op    = 4'b0010; // ADD
            end
            
            //Tipo J 
            //JAL
            7'b1101111: begin
                reg_write = 1;
                alu_src   = 1;
                alu_op    = 4'b0010; // ADD
            end
            //JALR
            7'b1100111: begin
                reg_write = 1;
                alu_src   = 1;
                alu_op    = 4'b0010; // ADD
            end

            // Tipo-System (ECALL, EBREAK) - Actúan como NOP
            7'b1110011: begin
                reg_write = 0;
                alu_src   = 0;
                alu_op    = 4'b0000;
            end

            // Tipo-Memory (FENCE) - Actúa como NOP
            7'b0001111: begin
                reg_write = 0;
                alu_src   = 0;
                alu_op    = 4'b0000;
            end
            
            // Tipo-R (Aritméticas y Lógicas + Extensión M)
            7'b0110011: begin
                reg_write = 1;
                alu_src   = 0;
                
                if (funct7 == 7'b0000001) begin
                    // BLOQUE EXTENSIÓN M
                    case (funct3)
                        3'b000: alu_op = 4'b1010; // MUL (Multiplicación)
                        3'b100: alu_op = 4'b1011; // DIV (División con signo)
                        3'b110: alu_op = 4'b1100; // REM (Resto con signo)
                        default: alu_op = 4'b0000;
                    endcase
                end else begin
                    // BLOQUE TIPO-R ESTÁNDAR (ADD, SUB, AND, etc.)
                    case (funct3)
                        3'b000: alu_op = (funct7[5]) ? 4'b0110 : 4'b0010; // SUB / ADD
                        3'b100: alu_op = 4'b0011; // XOR
                        3'b110: alu_op = 4'b0001; // OR                    
                        3'b111: alu_op = 4'b0000; // AND
                        3'b001: alu_op = 4'b0100; // SLL
                        3'b101: alu_op = (funct7[5]) ? 4'b1001 : 4'b0101; // SRA / SRL
                        3'b010: alu_op = 4'b0111; // SLT 
                        3'b011: alu_op = 4'b1000; // SLTU                   
                    endcase
                end
            end
            



        endcase
    end
endmodule