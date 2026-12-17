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
