
[BITS 16]
[ORG 0x7C00]

Start:
    CLI

    ; Normalize code segment
    JMP 0000h:Initialize

Initialize:
    XOR AX, AX
    MOV DS, AX
    MOV ES, AX
    MOV SS, AX
    MOV SP, 7C00h

    STI

    ; Preserve BIOS boot drive
    MOV [BootDrive], DL

    ; --------------------------------
    ; Load Splash Screen from sector 4
    ; Destination: 0000:9000
    ; --------------------------------

    MOV AX, 0000h
    MOV ES, AX
    MOV BX, 9000h

    MOV AH, 02h
    MOV AL, 01h
    MOV CH, 00h
    MOV CL, 04h
    MOV DH, 00h
    MOV DL, [BootDrive]

    INT 13h
    JC DiskError

    ; --------------------------------
    ; Execute Splash Screen
    ; --------------------------------

    CALL 9000h

    ; --------------------------------
    ; Wait 3 seconds
    ; BIOS wait service
    ; --------------------------------

    MOV AH, 86h
    MOV CX, 002Dh
    MOV DX, 0C6C0h
    INT 15h

    ; --------------------------------
    ; Load Stage 2 from sector 2
    ; Restore text video mode
     MOV AX, 0003h
    INT 10h
    ; Destination: 0000:8000
    ; --------------------------------

    MOV AX, 0000h
    MOV ES, AX
    MOV BX, 8000h

    MOV AH, 02h
    MOV AL, 01h
    MOV CH, 00h
    MOV CL, 02h
    MOV DH, 00h
    MOV DL, [BootDrive]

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

