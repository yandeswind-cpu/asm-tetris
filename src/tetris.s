/* Tetris firmware for QEMU ARM (mach-virt), AArch64, bare-metal. */
    .equ UART_BASE, 0x09000000
    .equ UART_DR,    0x00
    .equ UART_FR,    0x18
    .equ BOARD_W,    10
    .equ BOARD_H,    20
    .equ BOARD_SZ,   (BOARD_W*BOARD_H)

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
lines:    .space 4
level:    .space 1
    .align 3
last_tick:.space 8
    .align 3
_stack: .space 0x10000
    .align 3
_bss_end:
    .section .text

piece_ptr:
    lsl x2, x0, #2
    add x2, x2, x1
    lsl x2, x2, #3
    ldr x3, =pieces
    add x0, x3, x2
    ret

collision:
    stp x29, x30, [sp, #-32]!
    mov x29, sp
    stp x19, x20, [sp, #16]
    mov x19, x0
    mov x20, x1
    mov x21, x2
    mov x22, x3
    mov x0, x22
    mov x1, x21
    bl piece_ptr
    mov x23, x0
    mov x24, #0
col_loop:
    cmp x24, #4
    b.ge col_ok
    lsl x0, x24, #1
    add x0, x23, x0
    ldrb w25, [x0]
    ldrb w26, [x0, #1]
    add x27, x19, x25
    add x28, x20, x26
    cmp x27, #0
    b.lt col_hit
    cmp x27, #BOARD_W
    b.ge col_hit
    cmp x28, #BOARD_H
    b.ge col_hit
    cmp x28, #0
    b.lt col_next
    mov x0, #BOARD_W
    mul x0, x28, x0
    add x0, x0, x27
    ldr x1, =board
    add x0, x1, x0
    ldrb w0, [x0]
    cbnz w0, col_hit
col_next:
    add x24, x24, #1
    b col_loop
col_hit:
    mov x0, #1
    b col_done
col_ok:
    mov x0, #0
col_done:
    ldp x19, x20, [sp, #16]
    ldp x29, x30, [sp], #32
    ret

try_move:
    stp x29, x30, [sp, #-32]!
    mov x29, sp
    ldr x9, =cur_x
    ldrb w2, [x9]
    ldr x9, =cur_y
    ldrb w3, [x9]
    sxtb x2, w2
    sxtb x3, w3
    add x4, x2, x0
    add x5, x3, x1
    ldr x9, =cur_rot
    ldrb w6, [x9]
    ldr x9, =cur_type
    ldrb w7, [x9]
    sxtb x6, w6
    sxtb x7, w7
    mov x0, x4
    mov x1, x5
    mov x2, x6
    mov x3, x7
    bl collision
    cbnz x0, tm_fail
    ldr x9, =cur_x
    strb w4, [x9]
    ldr x9, =cur_y
    strb w5, [x9]
    mov x0, #1
    b tm_done
tm_fail:
    mov x0, #0
tm_done:
    ldp x29, x30, [sp], #32
    ret

try_rotate:
    stp x29, x30, [sp, #-48]!
    mov x29, sp
    stp x19, x20, [sp, #16]
    ldr x9, =cur_rot
    ldrb w0, [x9]
    sxtb x0, w0
    add x19, x0, #1
    and x19, x19, #3
    ldr x9, =cur_x
    ldrb w20, [x9]
    sxtb x20, w20
    ldr x9, =cur_y
    ldrb w1, [x9]
    sxtb x1, w1
    ldr x9, =cur_type
    ldrb w3, [x9]
    sxtb x3, w3
    mov x0, x20
    mov x2, x19
    bl collision
    cbnz x0, tr_kick1
    ldr x9, =cur_rot
    strb w19, [x9]
    mov x0, #1
    b tr_done
tr_kick1:
    sub x0, x20, #1
    ldr x9, =cur_y
    ldrb w1, [x9]
    sxtb x1, w1
    mov x2, x19
    ldr x9, =cur_type
    ldrb w3, [x9]
    sxtb x3, w3
    bl collision
    cbnz x0, tr_kick2
    ldr x9, =cur_x
    ldrb w0, [x9]
    sxtb x0, w0
    sub x0, x0, #1
    strb w0, [x9]
    ldr x9, =cur_rot
    strb w19, [x9]
    mov x0, #1
    b tr_done
tr_kick2:
    ldr x9, =cur_x
    ldrb w0, [x9]
    sxtb x0, w0
    add x0, x0, #1
    ldr x9, =cur_y
    ldrb w1, [x9]
    sxtb x1, w1
    mov x2, x19
    ldr x9, =cur_type
    ldrb w3, [x9]
    sxtb x3, w3
    bl collision
    cbnz x0, tr_fail
    ldr x9, =cur_x
    ldrb w0, [x9]
    sxtb x0, w0
    add x0, x0, #1
    strb w0, [x9]
    ldr x9, =cur_rot
    strb w19, [x9]
    mov x0, #1
    b tr_done
tr_fail:
    mov x0, #0
tr_done:
    ldp x19, x20, [sp, #16]
    ldp x29, x30, [sp], #48
    ret

lock_piece:
    stp x29, x30, [sp, #-32]!
    mov x29, sp
    ldr x9, =cur_type
    ldrb w22, [x9]
    sxtb x22, w22
    ldr x9, =cur_rot
    ldrb w21, [x9]
    sxtb x21, w21
    ldr x9, =cur_x
    ldrb w19, [x9]
    sxtb x19, w19
    ldr x9, =cur_y
    ldrb w20, [x9]
    sxtb x20, w20
    mov x0, x22
    mov x1, x21
    bl piece_ptr
    mov x23, x0
    mov x24, #0
lp_loop:
    cmp x24, #4
    b.ge lp_done
    lsl x0, x24, #1
    add x0, x23, x0
    ldrb w25, [x0]
    ldrb w26, [x0, #1]
    add x27, x19, x25
    add x28, x20, x26
    cmp x28, #0
    b.lt lp_next
    cmp x28, #BOARD_H
    b.ge lp_next
    mov x0, #BOARD_W
    mul x0, x28, x0
    add x0, x0, x27
    ldr x1, =board
    add x0, x1, x0
    add w2, w22, #1
    strb w2, [x0]
lp_next:
    add x24, x24, #1
    b lp_loop
lp_done:
    ldp x29, x30, [sp], #32
    ret

clear_lines:
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    mov x24, #0
    mov x19, #BOARD_H
    sub x19, x19, #1
cl_row:
    cmp x19, #0
    b.lt cl_done
    mov x20, #0
    mov x21, #0
cl_check:
    cmp x20, #BOARD_W
    b.ge cl_checkdone
    mov x0, #BOARD_W
    mul x0, x19, x0
    add x0, x0, x20
    ldr x1, =board
    add x0, x1, x0
    ldrb w0, [x0]
    cbz w0, cl_notfull
    add x21, x21, #1
    add x20, x20, #1
    b cl_check
cl_notfull:
    b cl_nextrow
cl_checkdone:
    cmp x21, #BOARD_W
    b.ne cl_nextrow
    mov x22, x19
cl_shift:
    cmp x22, #0
    b.le cl_clear_top
    sub x23, x22, #1
    mov x20, #0
cl_copy:
    cmp x20, #BOARD_W
    b.ge cl_copydone
    mov x0, #BOARD_W
    mul x0, x23, x0
    add x0, x0, x20
    ldr x1, =board
    add x0, x1, x0
    ldrb w2, [x0]
    mov x0, #BOARD_W
    mul x0, x22, x0
    add x0, x0, x20
    ldr x1, =board
    add x0, x1, x0
    strb w2, [x0]
    add x20, x20, #1
    b cl_copy
cl_copydone:
    sub x22, x22, #1
    b cl_shift
cl_clear_top:
    mov x20, #0
cl_cleartop:
    cmp x20, #BOARD_W
    b.ge cl_cleardone
    ldr x1, =board
    add x0, x1, x20
    strb wzr, [x0]
    add x20, x20, #1
    b cl_cleartop
cl_cleardone:
    add x24, x24, #1
    b cl_row
cl_nextrow:
    sub x19, x19, #1
    b cl_row
cl_done:
    mov x0, x24
    ldp x29, x30, [sp], #16
    ret

spawn_piece:
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    ldr x9, =next_type
    ldrb w0, [x9]
    ldr x9, =cur_type
    strb w0, [x9]
    bl rng_next
    and w0, w0, #7
    cmp w0, #7
    b.ne sp_ok
    mov w0, #0
sp_ok:
    ldr x9, =next_type
    strb w0, [x9]
    ldr x9, =cur_rot
    strb wzr, [x9]
    mov w0, #3
    ldr x9, =cur_x
    strb w0, [x9]
    mov w0, #-2
    ldr x9, =cur_y
    strb w0, [x9]
    ldr x9, =cur_x
    ldrb w0, [x9]
    sxtb x0, w0
    ldr x9, =cur_y
    ldrb w1, [x9]
    sxtb x1, w1
    ldr x9, =cur_rot
    ldrb w2, [x9]
    sxtb x2, w2
    ldr x9, =cur_type
    ldrb w3, [x9]
    sxtb x3, w3
    bl collision
    cbz x0, sp_done
    mov w0, #1
    ldr x9, =game_over
    strb w0, [x9]
sp_done:
    ldp x29, x30, [sp], #16
    ret

game_init:
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    ldr x0, =board
    mov x1, #BOARD_SZ
gi_clear:
    cbz x1, gi_clear_done
    strb wzr, [x0], #1
    sub x1, x1, #1
    b gi_clear
gi_clear_done:
    ldr x9, =score
    str wzr, [x9]
    ldr x9, =lines
    str wzr, [x9]
    ldr x9, =level
    strb wzr, [x9]
    ldr x9, =game_over
    strb wzr, [x9]
    ldr x9, =paused
    strb wzr, [x9]
    bl rng_next
    and w0, w0, #7
    cmp w0, #7
    b.ne gi_nt
    mov w0, #0
gi_nt:
    ldr x9, =next_type
    strb w0, [x9]
    bl spawn_piece
    mrs x0, cntpct_el0
    ldr x9, =last_tick
    str x0, [x9]
    ldp x29, x30, [sp], #16
    ret

gravity_interval:
    ldr x9, =level
    ldrb w0, [x9]
    mov w1, #600
    mov w2, #50
    mul w2, w2, w0
    sub w1, w1, w2
    cmp w1, #100
    b.ge gi_ok
    mov w1, #100
gi_ok:
    mrs x0, cntfrq_el0
    cbz x0, gi_fb
    mul x0, x0, x1
    mov x2, #1000
    udiv x0, x0, x2
    ret
gi_fb:
    ldr x0, =62500000
    mul x0, x0, x1
    mov x2, #1000
    udiv x0, x0, x2
    ret

print_uint:
    stp x29, x30, [sp, #-32]!
    mov x29, sp
    mov x1, #10
    sub sp, sp, #32
    add x2, sp, #31
    strb wzr, [x2]
    cbnz x0, pu_loop
    mov w0, #'0'
    bl uart_putc
    b pu_done
pu_loop:
    cbz x0, pu_print
    udiv x3, x0, x1
    msub x4, x3, x1, x0
    add w4, w4, #'0'
    sub x2, x2, #1
    strb w4, [x2]
    mov x0, x3
    b pu_loop
pu_print:
    mov x0, x2
    bl uart_puts
pu_done:
    add sp, sp, #32
    ldp x29, x30, [sp], #32
    ret

render:
    stp x29, x30, [sp, #-32]!
    mov x29, sp
    stp x19, x20, [sp, #16]
    ldr x0, =str_clear
    bl uart_puts
    ldr x0, =str_header
    bl uart_puts
    ldr x0, =str_score
    bl uart_puts
    ldr x9, =score
    ldr w0, [x9]
    bl print_uint
    ldr x0, =str_lines
    bl uart_puts
    ldr x9, =lines
    ldr w0, [x9]
    bl print_uint
    ldr x0, =str_level
    bl uart_puts
    ldr x9, =level
    ldrb w0, [x9]
    bl print_uint
    ldr x0, =str_nl
    bl uart_puts
    ldr x9, =game_over
    ldrb w0, [x9]
    cbz w0, r_paused
    ldr x0, =str_go
    bl uart_puts
r_paused:
    ldr x9, =paused
    ldrb w0, [x9]
    cbz w0, r_board
    ldr x0, =str_paused
    bl uart_puts
r_board:
    ldr x0, =str_top
    bl uart_puts
    mov x19, #0
r_yloop:
    cmp x19, #BOARD_H
    b.ge r_bottom
    mov w0, #'|'
    bl uart_putc
    mov x20, #0
r_xloop:
    cmp x20, #BOARD_W
    b.ge r_rowend
    ldr x9, =cur_type
    ldrb w2, [x9]
    sxtb x2, w2
    ldr x9, =cur_rot
    ldrb w3, [x9]
    sxtb x3, w3
    ldr x9, =cur_x
    ldrb w4, [x9]
    sxtb x4, w4
    ldr x9, =cur_y
    ldrb w5, [x9]
    sxtb x5, w5
    lsl x6, x2, #2
    add x6, x6, x3
    lsl x6, x6, #3
    ldr x7, =pieces
    add x6, x7, x6
    mov x8, #0
    mov x11, #0
r_piececheck:
    cmp x8, #4
    b.ge r_piecechecked
    lsl x0, x8, #1
    add x0, x6, x0
    ldrb w9, [x0]
    ldrb w10, [x0, #1]
    add x9, x4, x9
    add x10, x5, x10
    cmp x9, x20
    b.ne r_pcnext
    cmp x10, x19
    b.ne r_pcnext
    mov x11, #1
    b r_piecechecked
r_pcnext:
    add x8, x8, #1
    b r_piececheck
r_piecechecked:
    cmp x11, #1
    b.ne r_notcovered
    ldr x9, =cur_type
    ldrb w0, [x9]
    add w0, w0, #'A'
    bl uart_putc
    b r_xnext
r_notcovered:
    mov x0, #BOARD_W
    mul x0, x19, x0
    add x0, x0, x20
    ldr x1, =board
    add x0, x1, x0
    ldrb w0, [x0]
    cbz w0, r_empty
    mov w0, #'#'
    bl uart_putc
    b r_xnext
r_empty:
    mov w0, #' '
    bl uart_putc
r_xnext:
    add x20, x20, #1
    b r_xloop
r_rowend:
    mov w0, #'|'
    bl uart_putc
    ldr x0, =str_nl
    bl uart_puts
    add x19, x19, #1
    b r_yloop
r_bottom:
    ldr x0, =str_bottom
    bl uart_puts
    ldr x0, =str_help
    bl uart_puts
    ldp x19, x20, [sp, #16]
    ldp x29, x30, [sp], #32
    ret

main_loop:
ml_loop:
    ldr x9, =game_over
    ldrb w0, [x9]
    cbz w0, ml_notover
    bl uart_getc_nb
    cmp x0, #-1
    b.eq ml_delay
    cmp w0, #'r'
    b.eq ml_restart
    cmp w0, #'R'
    b.eq ml_restart
    cmp w0, #'q'
    b.eq ml_hang
    b ml_delay
ml_restart:
    bl game_init
    b ml_render
ml_notover:
    bl uart_getc_nb
    cmp x0, #-1
    b.eq ml_noin
    cmp w0, #'a'
    b.eq ml_left
    cmp w0, #'A'
    b.eq ml_left
    cmp w0, #'4'
    b.eq ml_left
    cmp w0, #'d'
    b.eq ml_right
    cmp w0, #'D'
    b.eq ml_right
    cmp w0, #'6'
    b.eq ml_right
    cmp w0, #'s'
    b.eq ml_soft
    cmp w0, #'S'
    b.eq ml_soft
    cmp w0, #'2'
    b.eq ml_soft
    cmp w0, #'w'
    b.eq ml_rot
    cmp w0, #'W'
    b.eq ml_rot
    cmp w0, #'8'
    b.eq ml_rot
    cmp w0, #' '
    b.eq ml_hard
    cmp w0, #'p'
    b.eq ml_pause
    cmp w0, #'P'
    b.eq ml_pause
    cmp w0, #'q'
    b.eq ml_hang
    b ml_noin
ml_left:
    mov x0, #-1
    mov x1, #0
    bl try_move
    b ml_noin
ml_right:
    mov x0, #1
    mov x1, #0
    bl try_move
    b ml_noin
ml_soft:
    mov x0, #0
    mov x1, #1
    bl try_move
    b ml_noin
ml_rot:
    bl try_rotate
    b ml_noin
ml_hard:
ml_hardloop:
    mov x0, #0
    mov x1, #1
    bl try_move
    cbnz x0, ml_hardloop
    bl lock_piece
    bl clear_lines
    mov x24, x0
    ldr x9, =lines
    ldr w0, [x9]
    add w0, w0, w24
    str w0, [x9]
    ldr x9, =level
    ldrb w1, [x9]
    add w1, w1, #1
    mov w2, #100
    mul w2, w2, w1
    mul w2, w2, w24
    ldr x9, =score
    ldr w0, [x9]
    add w0, w0, w2
    str w0, [x9]
    ldr x9, =lines
    ldr w0, [x9]
    mov w1, #10
    udiv w0, w0, w1
    ldr x9, =level
    strb w0, [x9]
    bl spawn_piece
    b ml_noin
ml_pause:
    ldr x9, =paused
    ldrb w0, [x9]
    eor w0, w0, #1
    strb w0, [x9]
    b ml_noin
ml_noin:
    ldr x9, =paused
    ldrb w0, [x9]
    cbnz w0, ml_delay
    ldr x9, =game_over
    ldrb w0, [x9]
    cbnz w0, ml_delay
    bl gravity_interval
    mov x25, x0
    mrs x0, cntpct_el0
    ldr x9, =last_tick
    ldr x1, [x9]
    sub x2, x0, x1
    cmp x2, x25
    b.lt ml_delay
    ldr x9, =last_tick
    str x0, [x9]
    mov x0, #0
    mov x1, #1
    bl try_move
    cbnz x0, ml_render
    bl lock_piece
    bl clear_lines
    mov x24, x0
    ldr x9, =lines
    ldr w0, [x9]
    add w0, w0, w24
    str w0, [x9]
    ldr x9, =level
    ldrb w1, [x9]
    add w1, w1, #1
    mov w2, #100
    mul w2, w2, w1
    mul w2, w2, w24
    ldr x9, =score
    ldr w0, [x9]
    add w0, w0, w2
    str w0, [x9]
    ldr x9, =lines
    ldr w0, [x9]
    mov w1, #10
    udiv w0, w0, w1
    ldr x9, =level
    strb w0, [x9]
    bl spawn_piece
ml_render:
    bl render
ml_delay:
    mov x0, #16
    bl delay_ms
    b ml_loop
ml_hang:
    ldr x0, =str_bye
    bl uart_puts
1:  wfe
    b 1b

    .section .rodata
pieces:
    .byte 0,1, 1,1, 2,1, 3,1
    .byte 2,0, 2,1, 2,2, 2,3
    .byte 0,2, 1,2, 2,2, 3,2
    .byte 1,0, 1,1, 1,2, 1,3
    .byte 1,0, 2,0, 1,1, 2,1
    .byte 1,0, 2,0, 1,1, 2,1
    .byte 1,0, 2,0, 1,1, 2,1
    .byte 1,0, 2,0, 1,1, 2,1
    .byte 1,0, 0,1, 1,1, 2,1
    .byte 1,0, 1,1, 2,1, 1,2
    .byte 0,1, 1,1, 2,1, 1,2
    .byte 1,0, 0,1, 1,1, 1,2
    .byte 1,0, 2,0, 0,1, 1,1
    .byte 1,0, 1,1, 2,1, 2,2
    .byte 1,1, 2,1, 0,2, 1,2
    .byte 0,0, 0,1, 1,1, 1,2
    .byte 0,0, 1,0, 1,1, 2,1
    .byte 2,0, 1,1, 2,1, 1,2
    .byte 0,1, 1,1, 1,2, 2,2
    .byte 1,0, 0,1, 1,1, 0,2
    .byte 0,0, 0,1, 1,1, 2,1
    .byte 1,0, 2,0, 1,1, 1,2
    .byte 0,1, 1,1, 2,1, 2,2
    .byte 1,0, 1,1, 0,2, 1,2
    .byte 2,0, 0,1, 1,1, 2,1
    .byte 1,0, 1,1, 1,2, 2,2
    .byte 0,1, 1,1, 2,1, 0,2
    .byte 0,0, 1,0, 1,1, 1,2

str_clear: .asciz "\033[2J\033[H"
str_header: .asciz "=== TETRIS (AArch64 ASM firmware) ===\n"
str_score: .asciz "Score: "
str_lines: .asciz "  Lines: "
str_level: .asciz "  Level: "
str_nl: .asciz "\n"
str_go: .asciz "*** GAME OVER *** (r=restart, q=quit)\n"
str_paused: .asciz "*** PAUSED ***\n"
str_top: .asciz "+----------+\n"
str_bottom: .asciz "+----------+\n"
str_help: .asciz "a/d move  w rotate  s soft drop  space hard drop  p pause  r restart  q quit\n"
str_bye: .asciz "Bye.\n"
