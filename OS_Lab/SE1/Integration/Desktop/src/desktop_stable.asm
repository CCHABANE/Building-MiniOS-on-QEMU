[BITS 16]
[ORG 0]

start:
    cli
    mov ax, cs
    mov ds, ax
    mov ax, 7000h
    mov ss, ax
    mov sp, 0FFFEh
    sti

    mov ax, 0013h
    int 10h

    call SavePalette
    call LoadLogoPalette
    call ApplyPalette
    call ApplyIconPalette
    call DrawDesktop

main_loop:
    xor ah, ah
    int 16h

    cmp al, 13
    je toggle_settings

    cmp byte [settings_open], 0
    je main_loop

    cmp al, '1'
    je lower_brightness

    cmp al, '2'
    je raise_brightness

    cmp al, '0'
    je toggle_eye

    jmp main_loop

toggle_settings:
    xor byte [settings_open], 1
    call DrawDesktop
    jmp main_loop

lower_brightness:
    cmp byte [brightness], 1
    jbe main_loop
    dec byte [brightness]
    call ApplyPalette
    call ApplyIconPalette
    jmp main_loop

raise_brightness:
    cmp byte [brightness], 5
    jae main_loop
    inc byte [brightness]
    call ApplyPalette
    call ApplyIconPalette
    jmp main_loop

toggle_eye:
    xor byte [eye_mode], 1
    call ApplyPalette
    call ApplyIconPalette
    jmp main_loop

; Save original VGA palette at 4000:0000
SavePalette:
    mov ax, 4000h
    mov es, ax
    xor di, di
    mov dx, 3C7h
    xor al, al
    out dx, al
    mov dx, 3C9h
    mov cx, 768
.save:
    in al, dx
    mov [es:di], al
    inc di
    loop .save
    ret

; Apply brightness and eye comfort to all palette entries
LoadLogoPalette:
    push ax
    push cx
    push si
    push di
    push es

    mov ax, 4000h
    mov es, ax
    mov si, LogoPalette
    xor di, di
    mov cx, 672
    rep movsb

    pop es
    pop di
    pop si
    pop cx
    pop ax
    ret

DrawLogo:
    push ax
    push cx
    push dx
    push si
    push di
    push es

    mov ax, 0A000h
    mov es, ax
    mov si, LogoBitmap
    mov di, 6432
    mov dx, 160

.logo_row:
    push di
    mov cx, 256
    rep movsb
    pop di
    add di, 320
    dec dx
    jnz .logo_row

    pop es
    pop di
    pop si
    pop dx
    pop cx
    pop ax
    ret

ApplyPalette:
    push es
    push si
    push cx
    push bx

    mov ax, 4000h
    mov es, ax
    xor si, si

    mov dx, 3C8h
    xor al, al
    out dx, al
    mov dx, 3C9h

    mov cx, 768
    xor bx, bx

.apply:
    xor ax, ax
    mov al, [es:si]
    mul byte [brightness]
    shr ax, 2

    cmp byte [eye_mode], 0
    je .clamp

    ; Reduce blue, slightly increase red
    cmp bl, 2
    jne .clamp
    shr ax, 1

.clamp:
    cmp ax, 63
    jbe .output
    mov ax, 63

.output:
    out dx, al
    inc si
    inc bl
    cmp bl, 3
    jb .next
    xor bl, bl

.next:
    loop .apply

    pop bx
    pop cx
    pop si
    pop es
    ret


; Apply custom 16-color icon palette at VGA entries 240-255
ApplyIconPalette:
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov dx, 3C8h
    mov al, 240
    out dx, al
    inc dx

    mov si, IconPalette
    mov cx, 48
    xor di, di

.palette_loop:
    xor ax, ax
    mov al, [cs:si]
    mul byte [brightness]
    shr ax, 2

    ; Warm color adjustment: reduce blue
    cmp byte [eye_mode], 0
    je .clamp
    cmp di, 2
    jne .clamp
    mov bx, ax
    shl ax, 1
    add ax, bx
    shr ax, 2

.clamp:
    cmp ax, 63
    jbe .output
    mov ax, 63

.output:
    out dx, al
    inc si
    inc di
    cmp di, 3
    jb .next
    xor di, di

.next:
    loop .palette_loop

    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

DrawDesktop:
    mov ax, 0A000h
    mov es, ax
    xor di, di
    xor ax, ax
    mov cx, 32000
    rep stosw

    call DrawLogo

    cmp byte [settings_open], 0
    je .draw_icon

    ; Compact settings panel: 180 x 64 pixels
    mov di, 2610
    mov dx, 58
.panel:
    mov cx, 190
    mov al, 8
    rep stosb
    add di, 130
    dec dx
    jnz .panel

    call PrintSettings

.draw_icon:
    ; Draw 32x32 indexed icon with transparency
    mov si, GearMask
    mov bx, GearBitmap
    mov di, 3210
    mov dx, 32

.icon_row:
    push di
    mov cx, 32

.icon_pixel:
    mov al, [cs:si]
    mov ah, [cs:bx]
    inc si
    inc bx

    test al, al
    jz .transparent

    mov al, ah
    add al, 240
    mov [es:di], al

.transparent:
    inc di
    loop .icon_pixel

    pop di
    add di, 320
    dec dx
    jnz .icon_row

.done:
    ret

; Print the three settings instructions
PrintSettings:
    push ax
    push bx
    push dx
    push si

    mov ah, 02h
    mov bh, 0
    mov dh, 2
    mov dl, 7
    int 10h
    mov si, TextBrightnessUp
    call PrintText

    mov ah, 02h
    mov bh, 0
    mov dh, 4
    mov dl, 7
    int 10h
    mov si, TextBrightnessDown
    call PrintText

    mov ah, 02h
    mov bh, 0
    mov dh, 6
    mov dl, 7
    int 10h
    mov si, TextEyeComfort
    call PrintText

    pop si
    pop dx
    pop bx
    pop ax
    ret

PrintText:
    push ax
    push bx
.next:
    lodsb
    test al, al
    jz .finish
    mov ah, 0Eh
    mov bh, 0
    mov bl, 15
    int 10h
    jmp .next
.finish:
    pop bx
    pop ax
    ret

TextBrightnessUp db 'Brightness + : 2', 0
TextBrightnessDown db 'Brightness - : 1', 0
TextEyeComfort db 'Eye comfort  : 0', 0

brightness db 4
eye_mode db 0
settings_open db 0
palette_count dw 768

; External icon bitmap: 32x32 VGA indexed pixels
LogoBitmap:
    incbin "Integration/Desktop/assets/logo/logo.bin"

LogoPalette:
    incbin "Integration/Desktop/assets/logo/logo.pal"

GearBitmap:
    incbin "Integration/Desktop/assets/settings/gear_32.idx"

GearMask:
    incbin "Integration/Desktop/assets/settings/gear_32.mask"

IconPalette:
    incbin "Integration/Desktop/assets/settings/gear_32.pal"
