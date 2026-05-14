.section ".text.boot"
.globl _boot

_boot:
    // Filter to core 0 only — other cores park
    mrs   x1, mpidr_el1
    and   x1, x1, #3
    cmp   x1, #0
    bne   hang

    // Initial stack pointer base (stack grows down from _boot)
    ldr   x1, =_boot

    // Detect current EL and branch accordingly
    mrs   x0, CurrentEL
    lsr   x0, x0, #2          // CurrentEL[3:2] holds the EL number
    cmp   x0, #3
    b.eq  start_el3
    cmp   x0, #2
    b.eq  start_el2
    cmp   x0, #1
    b.eq  start_el1
    b     hang                // EL0 — shouldn't happen

start_el3:
    // EL3 -> EL2 transition (original code path, kept for GPU-direct boot)
    mov   x2, #0x5b1          // RW=1, HCE=1, SMD=1, RES=1, NS=1
    msr   scr_el3, x2
    mov   x2, #0x3c9          // D=1, A=1, I=1, F=1, M=EL2h
    msr   spsr_el3, x2
    adr   x2, start_el2
    msr   elr_el3, x2
    eret

start_el2:
    // SP for EL1 (in case we drop down)
    msr   sp_el1, x1
    // Allow AArch64 at EL1
    mov   x0, #(1 << 31)      // RW=1, AArch64 at EL1
    orr   x0, x0, #(1 << 1)   // SWIO hardwired on Pi3
    msr   hcr_el2, x0
    // EL2 -> EL1
    mov   x2, #0x3c5          // D=1, A=1, I=1, F=1, M=EL1h
    msr   spsr_el2, x2
    adr   x2, start_el1
    msr   elr_el2, x2
    eret

start_el1:
    mov   sp, x1

    // Clear BSS — note __bss_size is in 8-byte units (see linker script)
    ldr   x1, =__bss_start
    ldr   w2, =__bss_size
1:  cbz   w2, 2f
    str   xzr, [x1], #8
    sub   w2, w2, #1
    cbnz  w2, 1b

2:  bl    main

hang:
    wfi
    b     hang