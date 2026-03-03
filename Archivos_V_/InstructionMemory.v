module InstructionMemory (
    input  [31:0] pc,           // La dirección que viene del Program Counter
    output [31:0] instruction   // La instrucción de 32 bits que sale hacia el CPU
);

    // Creamos un arreglo de 1024 "cajones" de 32 bits (4 KB de memoria)
    // Si DOOM necesita más espacio, simplemente cambias el 1023 por un número más grande
    reg [31:0] rom_array [0:65535]; 

    // MAGIA DE FPGA: Este bloque carga tu código compilado al encender la placa
    initial begin
        // Aquí le dices a Verilog que lea un archivo hexadecimal con tu código de DOOM
        $readmemh("programa.hex", rom_array); 
    end

    // TRUCO DE RISC-V: pc[31:2]
    // Como RISC-V cuenta las direcciones de 4 en 4 bytes (0, 4, 8, 12...),
    // ignoramos los 2 últimos bits para acceder al cajón correcto (0, 1, 2, 3...)
    assign instruction = rom_array[pc[31:2]];

endmodule