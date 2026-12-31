
[BITS 16]
ORG 0000h

jmp start

; ==========================================
; SE1 - User Selection Interface
; NASM - 16-bit Real Mode
; VGA Mode 13h - 320x200
; ==========================================

; ---------- Constants ----------

SCREEN_WIDTH  equ 320
SCREEN_HEIGHT equ 200

; ---------- Text Data ----------

TxtLogo   db 'SE1', 0
TxtSub    db 'SELECT USER', 0
TxtUser1  db 'chabane', 0
TxtAdd    db 'Add user', 0

; ---------- Variables ----------

xc        dw 0
yc        dw 0
rad       dw 0

r_out2    dw 0
r_in2     dw 0

col       db 0
mode      db 0

; mode:
; 0 = Filled circle
; 1 = Gradient filled circle
; 2 = Circular outline
; 3 = Upper arc


; ==========================================
; Main Entry Point
; ==========================================

start:

	mov ax, cs
        mov ds, ax
    mov [BootDrive], dl

    mov ss, ax
    mov sp, 0FFFEh

    cld

    ; Set VGA Mode 13h
    mov ax, 0013h
    int 10h

    ; Initialize gradient palette
    call InitGradient

    ; --------------------------------------
    ; 1. User Gradient Circle
    ; --------------------------------------

    mov word [xc], 95
    mov word [yc], 105
    mov word [rad], 36
    mov byte [mode], 1

    call DrawShape

    ; --------------------------------------
    ; User Icon - Head
    ; --------------------------------------

    mov word [xc], 95
    mov word [yc], 93
    mov word [rad], 11

    mov byte [col], 0Fh
    mov byte [mode], 2

    call DrawShape

    ; --------------------------------------
    ; User Icon - Shoulders
    ; --------------------------------------

    mov word [xc], 95
    mov word [yc], 123
    mov word [rad], 18

    mov byte [col], 0Fh
    mov byte [mode], 3

    call DrawShape

    ; --------------------------------------
    ; 2. Add User Circle
    ; --------------------------------------

    mov word [xc], 225
    mov word [yc], 105
    mov word [rad], 36

    mov byte [col], 0Bh
    mov byte [mode], 2

    call DrawShape

    ; Draw Plus Sign
    call DrawPlus

    ; --------------------------------------
    ; 3. Print Text
    ; --------------------------------------

    ; Logo
    mov si, TxtLogo
    mov dh, 2
    mov dl, 18
    mov bl, 09h

    call PrintText

    ; Subtitle
    mov si, TxtSub
    mov dh, 4
    mov dl, 14
    mov bl, 07h

    call PrintText

    ; Username
    mov si, TxtUser1
    mov dh, 19
    mov dl, 9
    mov bl, 0Fh

    call PrintText

    ; Add User
    mov si, TxtAdd
    mov dh, 19
    mov dl, 24
    mov bl, 0Fh

    call PrintText

    ; Press ENTER to continue to Desktop
.WaitKey:
    xor ah, ah
    int 16h
    cmp al, 13
    jne .WaitKey

    ; Load Desktop from sector 8 into 3000:0000
    mov ax, 3000h
    mov es, ax
    xor bx, bx

    mov bp, 87
    mov ch, 0
    mov cl, 8
    mov dh, 0

.ReadDesktopLoop:
    mov ah, 02h
    mov al, 1
    mov dl, [BootDrive]

    push bx
    push cx
    push dx
    push bp
    push es
    int 13h
    pop es
    pop bp
    pop dx
    pop cx
    pop bx
    jc .DiskError

    add bx, 512

    inc cl
    cmp cl, 19
    jb .ReadDesktopNext

    mov cl, 1
    inc dh
    cmp dh, 2
    jb .ReadDesktopNext

    mov dh, 0
    inc ch

.ReadDesktopNext:
    dec bp
    jnz .ReadDesktopLoop

    jmp 3000h:0000h

.DiskError:
    cli
    hlt
    jmp .DiskError

BootDrive db 0


; ==========================================
; Initialize Gradient Palette
; VGA DAC - Colors 32 to 63
; ==========================================

InitGradient:

    mov dx, 03C8h

    mov al, 32
    out dx, al

    inc dx

    xor cx, cx

.PaletteLoop:

    ; Red = i * 2
    mov al, cl
    shl al, 1
    out dx, al

    ; Green = 52 - i
    mov al, 52
    sub al, cl
    out dx, al

    ; Blue
    mov al, 63

    cmp cl, 16
    jb .OutputBlue

    mov bl, cl
    sub bl, 16
    shl bl, 2
    sub al, bl

.OutputBlue:

    out dx, al

    inc cx
    cmp cx, 32
    jb .PaletteLoop

    ret


; ==========================================
; Draw Circles and Arcs
;
; Uses:
; [xc]     = Center X
; [yc]     = Center Y
; [rad]    = Radius
; [col]    = Color
; [mode]   = Drawing mode
; ==========================================

DrawShape:

    mov ax, 0A000h
    mov es, ax

    ; Calculate outer radius squared
    mov ax, [rad]
    mul ax

    mov [r_out2], ax

    ; Calculate inner radius squared
    mov ax, [rad]
    sub ax, 3
    mul ax

    mov [r_in2], ax

    ; Start Y = -radius
    mov di, [rad]
    neg di

.LoopY:

    cmp di, [rad]
    jg .EndShape

    ; Upper arc mode
    cmp byte [mode], 3
    jne .StartX

    cmp di, -2
    jg .NextY

.StartX:

    ; Start X = -radius
    mov si, [rad]
    neg si

.LoopX:

    cmp si, [rad]
    jg .NextY

    ; Calculate dx squared
    mov ax, si
    imul ax

    mov bx, ax

    ; Calculate dy squared
    mov ax, di
    imul ax

    add bx, ax

    ; Outside outer radius?
    cmp bx, [r_out2]
    ja .NextX

    ; Outline or arc mode?
    cmp byte [mode], 2
    jb .GetColor

    ; Inside inner radius?
    cmp bx, [r_in2]
    jb .NextX

.GetColor:

    mov al, [col]

    ; Gradient mode?
    cmp byte [mode], 1
    jne .PutPixel

    ; Calculate gradient index
    mov ax, di
    add ax, [rad]

    mov cx, 31
    mul cx

    mov cx, [rad]
    shl cx, 1

    div cx

    add al, 32

.PutPixel:

    ; Calculate framebuffer offset
    push ax

    mov ax, [yc]
    add ax, di

    mov bx, SCREEN_WIDTH
    mul bx

    add ax, [xc]
    add ax, si

    mov bp, ax

    pop ax

    mov [es:bp], al

.NextX:

    inc si
    jmp .LoopX

.NextY:

    inc di
    jmp .LoopY

.EndShape:

    ret


; ==========================================
; Draw Plus Sign
; ==========================================

DrawPlus:

    mov ax, 0A000h
    mov es, ax

    cld

    ; --------------------------------------
    ; Vertical Line
    ; --------------------------------------

    mov cx, 91

.VLine:

    mov ax, cx

    mov bx, SCREEN_WIDTH
    mul bx

    add ax, 224

    mov di, ax

    mov byte [es:di],   0Fh
    mov byte [es:di+1], 0Fh
    mov byte [es:di+2], 0Fh

    inc cx
    cmp cx, 119
    jle .VLine

    ; --------------------------------------
    ; Horizontal Line
    ; --------------------------------------

    mov cx, 104

.HLine:

    mov ax, cx

    mov bx, SCREEN_WIDTH
    mul bx

    add ax, 211

    mov di, ax

    push cx

    mov cx, 29
    mov al, 0Fh

    rep stosb

    pop cx

    inc cx
    cmp cx, 106
    jle .HLine

    ret


; ==========================================
; Print Text
;
; SI = String address
; DH = Row
; DL = Column
; BL = Color
; ==========================================

PrintText:

    ; Set cursor position
    mov ah, 02h
    mov bh, 0

    int 10h

.PrintLoop:

    lodsb

    cmp al, 0
    je .PrintDone

    ; BIOS teletype output
    mov ah, 0Eh
    mov bh, 0

    int 10h

    jmp .PrintLoop

.PrintDone:

    ret
