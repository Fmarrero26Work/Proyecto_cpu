module pc (
    input clk,
    input reset,
    input [31:0] next_pc,    // La dirección de la siguiente instrucción
    output reg [31:0] pc_out // La dirección de la instrucción actual
);

    // Este bloque se ejecuta solo cuando el reloj da un "latido" (flanco de subida)
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            // Si apretamos el botón de reinicio, el programa vuelve a la línea 0
            pc_out <= 32'd0; 
        end else begin
            // En cada latido del reloj, actualizamos a la siguiente línea
            pc_out <= next_pc; 
        end
    end

endmodule