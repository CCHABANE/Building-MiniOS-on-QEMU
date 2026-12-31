[BITS 16]
[ORG 0x7C00]

Start:
    CLI

    XOR AX, AX
    MOV DS, AX
    MOV ES, AX
    MOV SS, AX
    MOV SP, 0x7C00

    STI

    ; Preserve BIOS boot drive
    MOV [BootDrive], DL

    ; Read Stage 2: sector 2
    MOV AH, 02h
    MOV AL, 01h
    MOV CH, 00h
    MOV CL, 02h
    MOV DH, 00h
    MOV DL, [BootDrive]

    MOV BX, 8000h
    INT 13h

    JC DiskError

    ; Transfer control to Stage 2
    MOV DL, [BootDrive]
    JMP 0000h:8000h

DiskError:
    CLI
Hang:
    HLT
    JMP Hang

BootDrive:
    DB 0

times 510 - ($ - $$) db 0
DW 0xAA55
