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
    ldr x0, =str_high
    bl uart_puts
    ldr x9, =highscore
    ldr w0, [x9]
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
