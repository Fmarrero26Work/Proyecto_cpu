module ImmGen (
    input  [31:0] instruction,
    output reg [31:0] imm_out
);

    // Extraemos el Opcode para saber qué formato usar
    wire [6:0] opcode = instruction[6:0];

    always @(*) begin
        case (opcode)
            // Tipo-I (ADDI, LW, JALR, etc.)
            // Inmediato de 12 bits: inst[31:20]
            7'b0010011, 7'b0000011, 7'b1100111: begin
                imm_out = { {20{instruction[31]}}, instruction[31:20] };
            end

            // Tipo-S (SW, SH, SB)
            // Inmediato de 12 bits partido en dos: inst[31:25] y inst[11:7]
            7'b0100011: begin
                imm_out = { {20{instruction[31]}}, instruction[31:25], instruction[11:7] };
            end

            // Tipo-B (BEQ, BNE, BLT, etc.)
            // Inmediato de 13 bits. OJO: El bit 0 siempre es 0 (porque las instrucciones saltan de 2 en 2 bytes)
            7'b1100011: begin
                imm_out = { {19{instruction[31]}}, instruction[31], instruction[7], instruction[30:25], instruction[11:8], 1'b0 };
            end

            // Tipo-U (LUI, AUIPC)
            // Inmediato de 20 bits en la parte alta. Rellenamos con 12 ceros abajo.
            7'b0110111, 7'b0010111: begin
                imm_out = { instruction[31:12], 12'b0 };
            end

            // Tipo-J (JAL)
            // Inmediato de 21 bits. El bit 0 también es 0. Súper desordenado.
            7'b1101111: begin
                imm_out = { {11{instruction[31]}}, instruction[31], instruction[19:12], instruction[20], instruction[30:21], 1'b0 };
            end

            // Por seguridad, si llega algo raro, mandamos un 0
            default: imm_out = 32'b0;
        endcase
    end

endmodule