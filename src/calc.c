volatile int a = 7;
volatile int b = 3;
volatile int c = 0;

__attribute__((naked, used, section(".text")))
void _start() {
    c = a - b;

    asm volatile("j .");  
}
