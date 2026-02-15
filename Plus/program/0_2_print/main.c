#include "memory_mapped_registers.h"
#include <stdint.h>
#include <coremark.h>


  const char  * const   message = "HELLO WORLD\n";

void print() {
	int i=0;
	
	while(message[i] != 0 ) {
		port0 = message[i];
		port1 = 0;
		port1 = 1;
		i++;
	}	
}


void L() {
	print();
	print();
}


void main() {
	L();
	L();
}


