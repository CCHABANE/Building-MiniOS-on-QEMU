[BITS 16]
[ORG 0x0000]

Start:
    CLI

    ; Initialize data segment
    MOV AX, CS
    MOV DS, AX

    STI

    MOV SI, Message

Print:
    LODSB
    CMP AL, 0
    JE Hang

    MOV AH, 0Eh
    INT 10h

    JMP Print

Hang:
    CLI
    HLT
    JMP Hang

Message:
    DB 13, 10
    DB '================================', 13, 10
    DB '       SE1 KERNEL STARTED       ', 13, 10
    DB '================================', 13, 10
    DB 'Boot sequence completed!', 13, 10, 0

times 512 - ($ - $$) db 0
