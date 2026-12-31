SE1 is a small 16-bit operating system project built from scratch using x86 Assembly.
The goal was to understand how a computer starts, how code runs in Real Mode, how the screen is controlled, and how different parts of an operating system can work together.
This project is not about creating a complete modern OS. It is about learning by building one step at a time.

[Screencast From 2026-12-31 22-45-51.webm](https://github.com/user-attachments/assets/68ed371d-152a-4ada-a29d-9bfb73e3ec29)

## The Journey
### 1. Starting from Zero — The Boot Process

The first step was understanding how a computer starts executing code.

I started with the x86 boot process and the role of the BIOS, then focused on the bootloader itself.

I studied:
- The 8086 architecture and Real Mode.
- CPU registers and memory addressing.
- The BIOS boot process.
- The boot sector and the `0x7C00` loading address.
- BIOS interrupts and disk operations.

The idea was simple: instead of relying on an existing operating system, I wanted SE1 to start directly from its own boot code.

### 2. Building the Bootloader

After understanding the theory, I started writing the boot code in Assembly.

The bootloader became responsible for loading the next parts of SE1 from the disk.

This introduced practical work with:
- BIOS disk services (`INT 13h`).
- Memory segments and offsets.
- Loading sectors into memory.
- Jumping between different code segments.

The project was gradually divided into separate stages instead of putting everything into one large file.

### 3. Moving Beyond the Bootloader

Once the boot process was working, I started organizing the system into multiple components.

The disk layout was divided into stages:

1. Stage 1
2. Stage 2
3. Kernel
4. Splash Screen
5. Boot Screen
6. User Selection
7. Desktop

Each component had its own role, and the boot process connected them together.

This made the project easier to understand and extend.

### 4. Creating the User Selection Interface

The next step was creating the first interactive interface.

I used VGA Mode 13h, which provides a 320×200 screen with 256 colors.

The interface included:
- The SE1 title.
- A user profile representation.
- A username.
- An Add User option.

I also worked on drawing circles, outlines, gradients, and simple graphical elements directly through Assembly.

At this point, SE1 was no longer just a bootloader. It was starting to look like a small operating system.

### 5. Building the Desktop

After the user selection screen, I moved to the desktop.

The desktop was designed to remain simple, with a graphical background and a small settings icon.

I worked with:
- VGA video memory at `0xA000`.
- Pixel positioning and screen coordinates.
- Custom indexed-color graphics.
- VGA palette manipulation.
- Drawing graphical elements directly in Assembly.

The desktop was loaded into memory at `3000:0000` after the user pressed Enter.

### 6. The Settings Interface

One of the most interesting parts was creating the settings menu.

I designed a gear icon that opens a small settings panel when Enter is pressed.

The menu includes three controls:

| Key | Function |
|---|---|
| `2` | Increase brightness |
| `1` | Decrease brightness |
| `0` | Toggle Eye Comfort mode |
| `Enter` | Open or close settings |

The brightness system modifies the VGA color palette, while Eye Comfort changes the blue component of the displayed colors.

This was a good exercise in understanding how graphics hardware works instead of relying on high-level graphical libraries.

## Tools and Technologies

- **Assembly:** x86 16-bit Assembly
- **Assembler:** NASM
- **Emulator:** QEMU
- **Architecture:** x86 Real Mode
- **Graphics:** VGA Mode 13h
- **Firmware interface:** BIOS interrupts
- **Development environment:** Ubuntu

## Current State

SE1 currently reaches the user selection interface and provides a working desktop with its gear icon and settings menu.

The current stable version is focused on the boot process, basic graphical interaction, and understanding the foundations of operating systems.

This project is still a learning journey. Every component was an opportunity to understand something new about computers, from the first instruction executed at boot to the pixels displayed on the desktop.

**One step at a time.**
