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
    ldr x0, =str_next
    bl uart_puts
    ldr x9, =next_type
    ldrb w22, [x9]
    sxtb x22, w22
    mov x0, x22
    mov x1, #0
    bl piece_ptr
    mov x23, x0
    mov x19, #0
np_yloop:
    cmp x19, #4
    b.ge np_done
    mov x20, #0
np_xloop:
    cmp x20, #4
    b.ge np_rowend
    mov x8, #0
    mov x11, #0
np_check:
    cmp x8, #4
    b.ge np_checked
    lsl x0, x8, #1
    add x0, x23, x0
    ldrb w9, [x0]
    ldrb w10, [x0, #1]
    cmp w9, w20
    b.ne np_cnext
    cmp w10, w19
    b.ne np_cnext
    mov x11, #1
    b np_checked
np_cnext:
    add x8, x8, #1
    b np_check
np_checked:
    cmp x11, #1
    b.ne np_empty
    mov w0, w22
    add w0, w0, #'A'
    bl uart_putc
    b np_xnext
np_empty:
    mov w0, #' '
    bl uart_putc
np_xnext:
    add x20, x20, #1
    b np_xloop
np_rowend:
    ldr x0, =str_nl
    bl uart_puts
    add x19, x19, #1
    b np_yloop
np_done:
    ldp x19, x20, [sp, #16]
    ldp x29, x30, [sp], #32
    ret


hs_load:
    stp x29, x30, [sp, #-16]!
    sub sp, sp, #64
    adr x0, hs_name
    str x0, [sp, #0]
    mov x0, #0
    str x0, [sp, #8]
    mov x0, #HS_NAME_LEN
    str x0, [sp, #16]
    mov x0, #1
    mov x1, sp
    hlt #0xF000
    cmp x0, #0
    b.lt hl_done
    str x0, [sp, #24]
    ldr x1, =highscore
    str x1, [sp, #32]
    mov x1, #4
    str x1, [sp, #40]
    mov x0, #6
    add x1, sp, #24
    hlt #0xF000
    ldr x0, [sp, #24]
    str x0, [sp, #48]
    mov x0, #2
    add x1, sp, #48
    hlt #0xF000
hl_done:
    add sp, sp, #64
    ldp x29, x30, [sp], #16
    ret

hs_save:
    stp x29, x30, [sp, #-16]!
    sub sp, sp, #64
    adr x0, hs_name
    str x0, [sp, #0]
    mov x0, #4
    str x0, [sp, #8]
    mov x0, #HS_NAME_LEN
    str x0, [sp, #16]
    mov x0, #1
    mov x1, sp
    hlt #0xF000
    cmp x0, #0
    b.lt hs_done
    str x0, [sp, #24]
    ldr x1, =highscore
    str x1, [sp, #32]
    mov x1, #4
    str x1, [sp, #40]
    mov x0, #5
    add x1, sp, #24
    hlt #0xF000
    ldr x0, [sp, #24]
    str x0, [sp, #48]
    mov x0, #2
    add x1, sp, #48
    hlt #0xF000
hs_done:
    add sp, sp, #64
