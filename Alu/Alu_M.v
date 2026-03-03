module Alu (
    input [31:0] a,
    input [31:0] b,
    input [3:0] alu_control,
    output reg [31:0] result,
    output zero
);

    always @(*) begin
        case (alu_control)
            // AND, OR, XOR perform bitwise logical operations
            4'b0000: result = a & b;       // AND
            4'b0001: result = a | b;       // OR
            4'b0011: result = a ^ b;       // XOR

            // ADD performs addition... SUB performs subtraction
            4'b0010: result = a + b;       // ADD (y ADDI)
            4'b0110: result = a - b;       // SUB

            // SLL, SRL, SRA perform logical left, logical right, arithmetic right shifts
            4'b0100: result = a << b[4:0];           // SLL
            4'b0101: result = a >> b[4:0];           // SRL
            4'b1001: result = $signed(a) >>> b[4:0]; // SRA (Arithmetic = conserva signo)

            // SLT and SLTU perform signed and unsigned compares respectively
            // SLT = Signed (Con signo)
            4'b0111: result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0; 
            // SLTU = Unsigned (Sin signo)
            4'b1000: result = (a < b) ? 32'd1 : 32'd0; 
            
            // --- EXTENSIÓN M ---
            // MUL: Multiplicación de 32 bits (parte baja)
            4'b1010: result = a * b;

            // DIV: División con signo
            // Nota: En hardware real se debe manejar la división por cero
            4'b1011: result = (b == 0) ? 32'hFFFFFFFF : $signed(a) / $signed(b);

            // REM: Resto con signo
            4'h1100: result = (b == 0) ? a : $signed(a) % $signed(b);

            default: result = 32'd0;
        endcase
    end

    assign zero = (result == 32'd0);

endmodule