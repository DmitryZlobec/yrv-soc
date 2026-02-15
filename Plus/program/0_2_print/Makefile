AS=/c/opt/riscv/bin/riscv-none-elf-as
LD=/c/opt/riscv/bin/riscv-none-elf-gcc
GCC=/c/opt/riscv/bin/riscv-none-elf-gcc
OBJ =/c/opt/riscv/bin/riscv-none-elf-objcopy


B2H = ../common/bin2hex
export objcopy := $(OBJ)
export bin2hex := $(B2H)

CFLAGS=  -I./barebones -I. -c -march=rv32i -mabi=ilp32  -ffreestanding -O0 -nostartfiles 
CIFLAGS=  -I./barebones -I. -c -march=rv32i -mabi=ilp32 -ffreestanding -O0 -nostartfiles 

LDFLAGS=-nostdlib -Tyrv.ld

all:code_demo.mem16

crt0.o:crt0.s
	$(GCC) $(CFLAGS) -o $@ $^

main.o:main.c
	$(GCC) $(CFLAGS) -o $@ $^

final.elf:crt0.o main.o 
	$(LD) $(LDFLAGS)  -o $@ $^ 

final:final.elf
	$(OBJ) -O binary final.elf final

code_demo.mem16: final
	python ../common/freedom-bin2hex.py  -w16  final > code_demo.mem16

clean:
	rm -rf *.o *.elf final code_demo.mem16