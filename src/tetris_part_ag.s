    ldp x29, x30, [sp], #16
    ret

update_highscore:
    stp x29, x30, [sp, #-16]!
    ldr x9, =score
    ldr w0, [x9]
    ldr x9, =highscore
    ldr w1, [x9]
    cmp w0, w1
    b.le uh_done
    str w0, [x9]
    bl hs_save
uh_done:
    ldp x29, x30, [sp], #16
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
    cbz x0, ml_soft_done
    ldr x9, =score
    ldr w0, [x9]
    add w0, w0, #1
    str w0, [x9]
    bl update_highscore
ml_soft_done:
    b ml_noin
ml_rot:
    bl try_rotate
    b ml_noin
ml_hard:
    mov x26, #0
ml_hardloop:
    mov x0, #0
    mov x1, #1
    bl try_move
    cbz x0, ml_harddone
    add x26, x26, #1
    b ml_hardloop
ml_harddone:
    lsl x26, x26, #1
    ldr x9, =score
    ldr w0, [x9]
    add w0, w0, w26
    str w0, [x9]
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
