
`timescale 1ns / 1ps

module tb_cpu();
    reg clk;
    reg reset;

    // Instanciamos el módulo principal de tu CPU
    // Asegúrate de que en tu Datapath el módulo se llame "cpu"
    cpu mi_procesador (
        .clk(clk),
        .reset(reset)
    );

    // Generador de Reloj: 100 MHz (ciclo de 10ns)
    always begin
        #5 clk = ~clk;
    end

    initial begin
        // Archivos para ver las ondas en GTKWave
        $dumpfile("simulacion.vcd");
        $dumpvars(0, tb_cpu);

        // 1. Inicialización
        clk = 0;
        reset = 1; 

        // 2. Soltamos el reset después de un breve tiempo
        #15;
        reset = 0;

        // 3. Tiempo de ejecución
        // Le damos 20ms para que al CPU le dé tiempo de procesar toda la imagen
        #20000000; 

        $display("========================================");
        $display("Simulacion terminada. Generando archivo de imagen...");

        // 4. BLOQUE DE GENERACIÓN DE IMAGEN (PPM)
        begin : GENERAR_PANTALLA
            integer file, i;
            integer pixel_val;
            integer r, g, b;

            // Creamos o sobreescribimos el archivo
            file = $fopen("pantalla.ppm", "w");
            
            // Cabecera del formato PPM (P3 = Texto, 320x200 resolution, 255 color max)
            $fwrite(file, "P3\n320 200\n255\n");
            
            // Leemos los 64,000 píxeles desde el inicio de la RAM (índice 0)
            for (i = 0; i < 64000; i = i + 1) begin
                pixel_val = mi_procesador.my_data_mem.ram_array[i];
                
                // Extraemos los componentes de color (Formato 0x00RRGGBB)
                r = (pixel_val >> 16) & 8'hFF;
                g = (pixel_val >> 8)  & 8'hFF;
                b = pixel_val & 8'hFF;
                
                // Escribimos los valores RGB en el archivo
                $fwrite(file, "%d %d %d\n", r, g, b);
            end
            $fclose(file);
        end

        $display("Imagen 'pantalla.ppm' creada exitosamente.");
        $display("Valor final en RAM[0]: %d", mi_procesador.my_data_mem.ram_array[0]);
        $display("========================================");

        $finish;
    end
endmodule