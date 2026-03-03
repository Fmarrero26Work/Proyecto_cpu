void _start() {
    int a = 15;
    int b = 10;
    int res = a * b; // Esto ahora se traducirá a una sola instrucción 'mul'
    
    volatile int *ram = (int *)0;
    *ram = res; // Debería guardar 150 (0x96)
    while(1);
}