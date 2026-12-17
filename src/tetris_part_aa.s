/* Tetris firmware for QEMU ARM (mach-virt), AArch64, bare-metal. */
    .equ UART_BASE, 0x09000000
    .equ UART_DR,    0x00
    .equ UART_FR,    0x18
    .equ BOARD_W,    10
    .equ BOARD_H,    20
    .equ BOARD_SZ,   (BOARD_W*BOARD_H)
    .equ HS_NAME_LEN, 13

    .section .text
    .global _start

_start:
    ldr x0, =_stack_top
    mov sp, x0
    ldr x0, =_bss_start
    ldr x1, =_bss_end
1:  cmp x0, x1
    b.ge 2f
    str xzr, [x0], #8
    b 1b
2:
    bl uart_init
    bl hs_load
    bl game_init
    bl render
    b main_loop

uart_init:
    movz x0, #0x0900, lsl #16
    mov w1, #0
    str w1, [x0, #0x30]
    mov w1, #13
    str w1, [x0, #0x24]
    mov w1, #1
    str w1, [x0, #0x28]
    mov w1, #0x70
    str w1, [x0, #0x2C]
    mov w1, #0x301
    str w1, [x0, #0x30]
    ret

uart_putc:
    movz x1, #0x0900, lsl #16
1:  ldr w3, [x1, #UART_FR]
    and w3, w3, #0x20
    cbnz w3, 1b
    str w0, [x1, #UART_DR]
    ret

uart_puts:
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    mov x2, x0
1:  ldrb w0, [x2], #1
    cbz w0, 2f
    bl uart_putc
    b 1b
2:  ldp x29, x30, [sp], #16
    ret

uart_getc_nb:
    movz x1, #0x0900, lsl #16
    ldr w2, [x1, #UART_FR]
    and w2, w2, #0x10
    cbnz w2, 1f
    ldr w0, [x1, #UART_DR]
    and w0, w0, #0xff
    ret
1:  mov x0, #-1
    ret

delay_ms:
    mrs x1, cntfrq_el0
    cbz x1, dm_fallback
    mul x1, x1, x0
    mov x2, #1000
    udiv x1, x1, x2
    mrs x2, cntpct_el0
    add x1, x1, x2
    b dm_loop
dm_fallback:
    /* fallback ~1ms busy loop */
    ldr x1, =100000
    mrs x2, cntpct_el0
    add x1, x1, x2
dm_loop:
    mrs x2, cntpct_el0
    cmp x2, x1
    b.lt dm_loop
    ret

rng_state: .word 0x12345678

rng_next:
    ldr w0, rng_state
    mov w1, #11035
    mul w0, w0, w1
    mov w1, #12345
    add w0, w0, w1
    ldr x9, =rng_state
    str w0, [x9]
    ret

    .section .bss
    .align 3
_bss_start:
board: .space BOARD_SZ
cur_type: .space 1
cur_rot:  .space 1
cur_x:    .space 1
cur_y:    .space 1
next_type:.space 1
game_over:.space 1
paused:   .space 1
    .align 2
score:    .space 4
    .align 2
highscore:.space 4
    .align 2
lines:    .space 4
level:    .space 1
    .align 3
last_tick:.space 8
    .align 3
