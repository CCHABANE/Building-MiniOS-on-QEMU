
[BITS 16]
ORG 7C00h

jmp start

; ==========================================
; SE1 - Boot Screen
; NASM - 16-bit Real Mode
; VGA Text Mode 03h (80x25)
; ==========================================

; ---------- Constants ----------

SCREEN_COLS equ 80

COLOR_LOGO  equ 09h
COLOR_SUB   equ 0Fh
COLOR_MSG   equ 08h

ROW_LOGO    equ 9
ROW_SUB     equ 11
ROW_MSG     equ 16

; ---------- Data ----------

TxtLogo db 'SE1', 0
TxtSub  db 'SYST', 8Ah, 'ME D', 27h, 'EXPLOITATION 1', 0
TxtMsg  db 'Initializing system...', 0


; ==========================================
; Print Centered
;
; Input:
; SI = String address
; DH = Row
; BL = Color
; ==========================================

PrintCentered:

    push ax
    push bx
    push cx
    push dx
    push si
    push bp

    mov bp, si
    xor cx, cx

.count:
    cmp byte [si], 0
    je .count_done

    inc si
    inc cx
    jmp .count

.count_done:

    ; Calculate centered column
    mov ax, SCREEN_COLS
    sub ax, cx
    shr ax, 1

    mov dl, al

    ; BIOS write string
    ; BIOS write string
mov ax, 1301h
mov bh, 0
push ds
pop es

int 10h

    pop bp
    pop si
    pop dx
    pop cx
    pop bx
    pop ax

    ret


; ==========================================
; Main
; ==========================================

start:

    xor ax, ax
    mov ds, ax
    mov es, ax

    ; Set 80x25 text mode
    mov ax, 0003h
    int 10h

    ; Hide cursor
    mov ah, 01h
    mov cx, 2000h
    int 10h

    ; Logo
    mov si, TxtLogo
    mov dh, ROW_LOGO
    mov bl, COLOR_LOGO
    call PrintCentered

    ; Subtitle
    mov si, TxtSub
    mov dh, ROW_SUB
    mov bl, COLOR_SUB
    call PrintCentered

    ; Initialization message
    mov si, TxtMsg
    mov dh, ROW_MSG
    mov bl, COLOR_MSG
    call PrintCentered

.halt:
    jmp .halt
