[BITS 16]
[ORG 0x8000]

Start:
    CLI

    XOR AX, AX
    MOV DS, AX
    MOV SS, AX
    MOV SP, 7C00h

    STI

    MOV [BootDrive], DL
    ; Load Boot Screen from sector 5
    XOR AX, AX
    MOV ES, AX
    MOV BX, 9000h

    MOV AH, 02h
    MOV AL, 01h
    MOV CH, 00h
    MOV CL, 05h
    MOV DH, 00h
    MOV DL, [BootDrive]

    INT 13h
    JC DiskError

    ; Execute Boot Screen
    CALL 9000h

    ; Wait 4 seconds
    MOV AH, 86h
    MOV CX, 003Dh
    MOV DX, 0900h
    INT 15h

    ; Display loading message
    MOV SI, Message

Print:
    LODSB
    CMP AL, 0
    JE LoadKernel

    MOV AH, 0Eh
    INT 10h
    JMP Print

LoadKernel:
    ; Kernel destination: 1000:0000
    MOV AX, 1000h
    MOV ES, AX
    XOR BX, BX

    ; Read kernel from sector 3
    MOV AH, 02h
    MOV AL, 01h
    MOV CH, 00h
    MOV CL, 03h
    MOV DH, 00h
    MOV DL, [BootDrive]

    INT 13h
    JC DiskError

    ; Transfer control to kernel
    JMP 1000h:0000h

DiskError:
    MOV SI, ErrorMessage

ErrorPrint:
    LODSB
    CMP AL, 0
    JE Hang

    MOV AH, 0Eh
    INT 10h
    JMP ErrorPrint

Hang:
    CLI
    HLT
    JMP Hang

BootDrive:
    DB 0

Message:
    DB 13, 10, 'SE1 Stage 2: Loading kernel...', 13, 10, 0

ErrorMessage:
    DB 'Kernel loading failed!', 0

times 512 - ($ - $$) db 0
