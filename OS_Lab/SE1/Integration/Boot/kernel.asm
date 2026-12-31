[BITS 16]
[ORG 0x0000]

Start:
    CLI

    ; Initialize data segment
    MOV AX, CS
    MOV DS, AX
    MOV [BootDrive], DL
    STI

    MOV SI, Message

Print:
    LODSB
    CMP AL, 0
    JE LoadUserSelection

    MOV AH, 0Eh
    INT 10h

    JMP Print

LoadUserSelection:

    ; Load User Selection into 2000:0000
    MOV AX, 2000h
    MOV ES, AX
    XOR BX, BX

    MOV AH, 02h
    MOV AL, 02h
    MOV CH, 00h
    MOV CL, 06h
    MOV DH, 00h
    MOV DL, [BootDrive]

    INT 13h
    JC Hang

    ; Transfer control to User Selection
    JMP 2000h:0000h

Hang:
    CLI
    HLT
    JMP Hang
BootDrive:
    DB 0
Message:
    DB 13, 10
    DB '================================', 13, 10
    DB '       SE1 KERNEL STARTED       ', 13, 10
    DB '================================', 13, 10
    DB 'Boot sequence completed!', 13, 10, 0

times 512 - ($ - $$) db 0
