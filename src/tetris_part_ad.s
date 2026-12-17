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
