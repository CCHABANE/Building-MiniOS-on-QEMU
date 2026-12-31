
[BITS 16]

; ==========================================
; SE1 - Splash Screen
; VGA Mode 13h - 320x200 - 256 Colors
; ==========================================

VIDEO_SEGMENT equ 0A000h

SCREEN_WIDTH  equ 320
SCREEN_HEIGHT equ 200

COLOR_BACKGROUND equ 0
COLOR_BLUE       equ 1
COLOR_CYAN       equ 2

SECTION .text

; ==========================================
; Splash Screen Entry Point
; ==========================================

splash_start:

    ; Enable VGA Mode 13h
    mov ax, 0013h
    int 10h

    ; Initialize VGA Palette
    call initialize_palette

    ; Draw background
    call draw_background

    ; Draw SE Logo
    call draw_logo_s
    call draw_logo_e

    ret


; ==========================================
; Initialize VGA Palette
; ==========================================

initialize_palette:

    ; Background: dark blue-black
    mov al, COLOR_BACKGROUND
    mov bh, 2
    mov bl, 4
    mov ch, 12
    call set_palette_color

    ; Main electric blue
    mov al, COLOR_BLUE
    mov bh, 0
    mov bl, 20
    mov ch, 63
    call set_palette_color

    ; Cyan
    mov al, COLOR_CYAN
    mov bh, 0
    mov bl, 55
    mov ch, 63
    call set_palette_color

    ret


; ==========================================
; Set VGA Palette Color
;
; AL = Color Index
; BH = Red   (0-63)
; BL = Green (0-63)
; CH = Blue  (0-63)
; ==========================================

set_palette_color:

    push ax
    push bx
    push cx
    push dx

    mov dx, 03C8h
    out dx, al

    inc dx

    mov al, bh
    out dx, al

    mov al, bl
    out dx, al

    mov al, ch
    out dx, al

    pop dx
    pop cx
    pop bx
    pop ax

    ret


; ==========================================
; Draw Pixel
;
; CX = X
; DX = Y
; AL = Color
; ==========================================

draw_pixel:

    push ax
    push bx
    push dx
    push di
    push es

    mov bl, al

    ; Calculate Y * 320
    mov ax, dx
    mov dx, SCREEN_WIDTH
    mul dx

    ; Add X
    add ax, cx
    mov di, ax

    ; Video memory
    mov ax, VIDEO_SEGMENT
    mov es, ax

    ; Write pixel
    mov [es:di], bl

    pop es
    pop di
    pop dx
    pop bx
    pop ax

    ret


; ==========================================
; Draw Filled Rectangle
;
; CX = X
; DX = Y
; SI = Width
; DI = Height
; AL = Color
;
; Requires:
; Width > 0
; Height > 0
; Rectangle inside screen
; ==========================================

draw_rectangle:

    ; Reject zero dimensions
    test si, si
    jz .done

    test di, di
    jz .done

    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push bp
    push es

    ; Preserve color and height
    mov bl, al
    mov bp, di

    ; Calculate Y * 320 + X
    mov ax, dx
    mov dx, SCREEN_WIDTH
    mul dx

    add ax, cx
    mov di, ax

    ; Video memory segment
    mov ax, VIDEO_SEGMENT
    mov es, ax

    ; Next row offset
    mov ax, SCREEN_WIDTH
    sub ax, si
    mov dx, ax

    cld

.row:

    mov cx, si
    mov al, bl

    rep stosb

    add di, dx

    dec bp
    jnz .row

    pop es
    pop bp
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax

.done:
    ret


; ==========================================
; Draw Background
; ==========================================

draw_background:

    mov cx, 0
    mov dx, 0
    mov si, SCREEN_WIDTH
    mov di, SCREEN_HEIGHT
    mov al, COLOR_BACKGROUND

    call draw_rectangle

    ret


; ==========================================
; Draw Logo - Letter S
; ==========================================

draw_logo_s:

    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push bp

    ; 1. Top horizontal bar
    mov cx, 65
    mov dx, 55
    mov si, 90
    mov di, 12
    mov al, COLOR_BLUE
    call draw_rectangle

    ; 2. Upper-right vertical bar
    mov cx, 143
    mov dx, 67
    mov si, 12
    mov di, 29
    mov al, COLOR_BLUE
    call draw_rectangle

    ; 3. Middle horizontal bar
    mov cx, 65
    mov dx, 96
    mov si, 90
    mov di, 12
    mov al, COLOR_BLUE
    call draw_rectangle

    ; 4. Lower-left vertical bar
    mov cx, 65
    mov dx, 108
    mov si, 12
    mov di, 29
    mov al, COLOR_BLUE
    call draw_rectangle

    ; 5. Bottom horizontal bar
    mov cx, 65
    mov dx, 137
    mov si, 90
    mov di, 12
    mov al, COLOR_BLUE
    call draw_rectangle

    pop bp
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax

    ret


; ==========================================
; Draw Logo - Letter E
; ==========================================

draw_logo_e:

    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push bp

    ; 1. Left vertical bar
    mov cx, 165
    mov dx, 55
    mov si, 12
    mov di, 94
    mov al, COLOR_BLUE
    call draw_rectangle

    ; 2. Top horizontal bar
    mov cx, 165
    mov dx, 55
    mov si, 90
    mov di, 12
    mov al, COLOR_BLUE
    call draw_rectangle

    ; 3. Middle horizontal bar
    mov cx, 165
    mov dx, 96
    mov si, 65
    mov di, 12
    mov al, COLOR_BLUE
    call draw_rectangle

    ; 4. Bottom horizontal bar
    mov cx, 165
    mov dx, 137
    mov si, 90
    mov di, 12
    mov al, COLOR_BLUE
    call draw_rectangle

    pop bp
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax

    ret
