module DataMemory (
    input clk,
    input mem_write,           // Señal de control: 1 = Escribir, 0 = No hacer nada
    input mem_read,            // Señal de control: 1 = Leer, 0 = No hacer nada
    input  [31:0] address,     // La dirección calculada por tu ALU
    input  [31:0] write_data,  // El dato que queremos guardar (viene del Banco de Registros)
    output reg [31:0] read_data // El dato que leemos (va hacia el Banco de Registros)
);

    // Creamos la RAM: 1024 cajones de 32 bits (4 KB)
    reg [31:0] ram_array [0:65535];

    // ESCRITURA SÍNCRONA: Solo guardamos datos cuando el reloj da un latido
    always @(posedge clk) begin
        if (mem_write) begin
            // Guardamos el dato en la dirección (usamos [31:2] por la misma razón del PC)
            ram_array[address[31:2]] <= write_data;
        end
    end

    // LECTURA ASÍNCRONA: Leemos casi instantáneamente
    always @(*) begin
        if (mem_read) begin
            read_data = ram_array[address[31:2]];
        end else begin
            read_data = 32'd0; // Si no estamos leyendo, mandamos ceros por seguridad
        end
    end

endmodule
