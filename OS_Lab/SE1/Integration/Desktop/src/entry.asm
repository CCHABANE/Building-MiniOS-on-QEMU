[BITS 16]

GLOBAL _start
EXTERN desktop_main_

_start:
    cli

    ; إعداد مقطع البيانات
    mov ax, 0x0000
    mov ds, ax

    ; إعداد المكدس
    mov ax, 0x7000
    mov ss, ax
    mov sp, 0xFFFE

    ; تفعيل VGA Mode 13h
    mov ax, 0x0013
    int 0x10

    sti

    call desktop_main_

.halt:
    hlt
    jmp .halt
