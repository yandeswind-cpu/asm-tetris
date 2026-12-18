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
    bl update_highscore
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
    bl update_highscore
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
str_high: .asciz "High: "
str_lines: .asciz "  Lines: "
str_level: .asciz "  Level: "
str_nl: .asciz "\n"
str_go: .asciz "*** GAME OVER *** (r=restart, q=quit)\n"
str_paused: .asciz "*** PAUSED ***\n"
str_top: .asciz "+----------+\n"
str_bottom: .asciz "+----------+\n"
str_help: .asciz "a/d move  w rotate  s soft drop  space hard drop  p pause  r restart  q quit\n"
str_next: .asciz "Next:\n"
str_bye: .asciz "Bye.\n"
hs_name: .asciz "highscore.dat"
