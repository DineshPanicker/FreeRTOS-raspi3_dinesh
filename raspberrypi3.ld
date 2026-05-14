/* RPi3 FreeRTOS linker script
 * FreeRTOS lives at 0x37000000 - 0x37FFFFFF (last 16 MB of usable RAM)
 * Linux gets restricted to mem=880M to avoid the region
 */

ENTRY(_boot)

MEMORY
{
    FREERTOS_RAM (rwx) : ORIGIN = 0x37000000, LENGTH = 16M
}

SECTIONS
{
    . = ORIGIN(FREERTOS_RAM);

    __start      = .;
    __text_start = .;

    .text : ALIGN(16)
    {
        KEEP(*(.vectors))
        KEEP(*(.text.boot))
        *(.text*)
    } > FREERTOS_RAM
    __text_end = .;

    .rodata : ALIGN(16)
    {
        *(.rodata*)
        *(.gnu.linkonce.r*)
    } > FREERTOS_RAM

    .data : ALIGN(16)
    {
        __data_start = .;
        *(.data*)
        *(.gnu.linkonce.d*)
        __data_end = .;
    } > FREERTOS_RAM

    .bss (NOLOAD) : ALIGN(16)
    {
        __bss_start = .;
        *(.bss*)
        *(COMMON)
        . = ALIGN(8);          /* keep BSS a multiple of 8 bytes */
        __bss_end = .;
    } > FREERTOS_RAM

    __end = .;

    . = ALIGN(4096);
    __pt_start = .;
    .pt (NOLOAD) : { *(.pt) } > FREERTOS_RAM
    . = ALIGN(4096);
    __pt_end = .;

    _freertos_region_end = ORIGIN(FREERTOS_RAM) + LENGTH(FREERTOS_RAM);
    . = _freertos_region_end;
    stack_top = .;
}

/* BSS size in 8-byte units (matches "str xzr, [x1], #8 ; sub w2, w2, #1" in startup.S) */
__bss_size = (__bss_end - __bss_start) >> 3;
