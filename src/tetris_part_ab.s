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
