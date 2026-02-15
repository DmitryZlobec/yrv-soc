OUTPUT_ARCH( "riscv" )
ENTRY(_start)
MEMORY
{
  RAM     (rx) : ORIGIN = 0x00000000, LENGTH = 16K
  ROM     (rx) : ORIGIN = 0x01000000, LENGTH = 64K

}
_TRAP_ACK = 0x040;
_NMI_VECT = 0x100;
_DBG_VEC =  0x140;
_DEX_VEC =  0x1c0;
_RST_BASE = 0x200;

 SECTIONS
 {

 PROVIDE(__stack_top = ORIGIN(RAM) + LENGTH(RAM));

 .text :
 {
    *(.text.eset_led)
    . = _TRAP_ACK;
    *(.text.trap_ack)
    . = _NMI_VECT;
    *(.text.nmi_vec)
    . = _DBG_VEC;
    *(.text.dbg_vec)
    . = _DEX_VEC;
    *(.text.dex_vec)
    . = _RST_BASE;
    *(.text.init)
    *(.text)
 }>ROM

 .rodata :
 {
    . = ALIGN(4);
    *(.rodata)
 }> ROM

 .data :
 {
    *(.data)
    _edata = .;
 }> ROM

 .sdata :
 {
    . = ALIGN(4);
    PROVIDE( __global_pointer$ = . + 0x800);
    *(.sdata)
 }> ROM

.srodata :
 {
    . = ALIGN(4);
    PROVIDE( __global_pointer$ = . + 0x800);
    *(.sdata)
 }> ROM

 .bss :
 {
    . = ALIGN(4);
    *(.bss)
 }> RAM

 .sbss :
 {
    . = ALIGN(4);
    *(.sbss)
 }> RAM



  /DISCARD/ :
  {
    *(.note.gnu.build-id)
    *(.riscv.attributes)
    *(.comment)
  }


_end = .;
 }