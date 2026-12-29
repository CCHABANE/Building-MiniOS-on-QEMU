# Building-MiniOS-on-QEMU
Hello
I would like to share with you my hard experience in building this **OPERATING SYSTEM** which is considered as the hardest one for me.
it took about a month and half to understand and apply new concepts, However it provides very well understanding for how **OPERATING SYSTEMS** works and how do developers design User Interfaces and the logic that computers work with. i preferred to finish it up but its not that easy.
I tried to emulate the architecture 8086 processor by intel on QEMU.

Intel 8086 Architecture Foundation
Released by Intel in 1978, the Intel 8086 is the foundational 16-bit x86 microprocessor that introduced Real Mode addressing and serves as the target execution environment for this operating system simulation.

Processor Core: 16 bit architecture featuring 16 bit internal registers and a 16 bit external data bus and Address Bus: 20 bit address bus capable of directly addressing 2^20 = 1,048,576 bytes (1 MiB) of physical memory (range 00000h–FFFFFh)  and Multiplexed Bus Architecture (Added): To reduce pin count, the lower 16 address lines are time multiplexed with the data bus (AD0–AD15), while the upper 4 address lines (A16–A19) are multiplexed with status signals (S3–S6).Clock & Operating Mode (Added): Operates strictly in 16-bit Real Mode (no built-in hardware memory protection, paging, or privilege rings). Original clock speeds ranged from 5 MHz to 10 MHz.

**Simulation tools :**
NASM (Netwide Assembler): Assembles x86 assembly source code into flat binaries or object files
QEMU: Fast hardware emulation/simulation for running and testing the OS image
Bochs: Instruction-level debugging and low-level architectural analysis (provides granular register, stack, and memory inspection during boot)

Internal Architecture: Logical Division & Instruction Prefetching
Internally, the 8086 is partitioned into two specialized, concurrently operating units: the Bus Interface Unit (BIU) and the Execution Unit (EU).

here is a diagram :

<img width="635" height="470" alt="Simulation_Diagram" src="https://github.com/user-attachments/assets/2968cc67-a628-4c9f-93f8-82dd35e24b11" />


1. Bus Interface Unit (BIU) : The BIU manages all external communication with system RAM and I/O devices.
2. Contained Components: Segment registers (CS, DS, SS, ES), the Instruction Pointer (IP), the internal 6-byte Instruction Queue, and the address calculation adder.
3. Core Responsibilities:Fetching upcoming instructions from RAM into the instruction queue.
4. Reading and writing data and operands (as well as accessing instruction bytes) on the RAM bus.   Managing the external system bus (address, data, and control signals) and I/O port transfers.
5. Computing 20-bit physical memory addresses from 16-bit Segment:Offset pairs.2. Execution Unit (EU)The EU is responsible for decoding and executing instructions already fetched by the BIU.
6. Contained Components: Arithmetic Logic Unit (ALU), Instruction Decoder, Control Circuitry, General-Purpose & Index/Pointer Registers (AX, BX, CX, DX, SP, BP, SI, DI), and the FLAGS register.
7. Note on External Memory: The EU has no direct connection to the external address or data buses; it relies entirely on the BIU whenever memory operands or new instructions are required.How the BIU and EU Collaborate: Instruction PrefetchingInstead of strictly alternating between fetching one instruction and executing it, the 8086 implements a 2-stage pipeline through Instruction Prefetching:
8. Fetch (BIU): While the EU is busy executing an instruction, the BIU reads upcoming machine-code bytes from RAM.Buffer
9. (Instruction Queue): Those fetched bytes are stored temporarily in a 6-byte FIFO (First-In, First-Out)
10. Instruction Queue.Decode & Execute (EU): The EU pulls bytes sequentially from the queue, decodes them, and executes them through the control circuitry and ALU.Architectural Clarification — Logical vs. Physical Partitioning:
Separating the BIU from the EU is a logical (functional) division, not two separate standalone processors—physically, both reside on the same unified monolithic silicon chip and share internal die pathways. While the 6-byte queue improves throughput by overlapping fetch and execute cycles, overall performance remains fundamentally constrained by the physical bus bandwidth and memory access latency—commonly known as the Memory Bottleneck (Von Neumann bottleneck).
Pipeline Flush (Added): Whenever a control-transfer instruction executes (such as JMP, CALL, RET, or an interrupt), the prefetched bytes already waiting in the 6-byte queue become invalid and are flushed, forcing the BIU to reload the queue from the new target address.Minimal Execution Trace ExampleConsider the following assembly sequence:

MOV AX, 5    ; Load immediate value 5 into AX      -> AX = 0005h
ADD AX, 3    ; Add 3 to AX                         -> AX = 0008h
SUB AX, 1    ; Subtract 1 from AX                  -> AX = 0007h

The BIU prefetches these three instructions from CS:IP into the 6-byte queue, after which the EU sequentially decodes each opcode, directs the ALU to perform the arithmetic operations, writes each updated result back into AX, and updates the status bits in FLAGS (ADD and SUB affect flags; MOV does not).
CPU Register Architecture
Registers are small, ultra-fast on-chip storage locations inside the processor used to hold active data, memory addresses, intermediate results, and execution control states.

<img width="602" height="249" alt="CPU_Registers" src="https://github.com/user-attachments/assets/d3a5fd79-9aa8-4820-a2da-ebfbbae260a3" />

Accumulator (AX) 16bits : Primary register for arithmetic/logic operations, multiplication/division, and I/O port data transfers (IN/OUT).
its divided into two regiters : AH, AL.

Base Register(BX) 16bits : Used for memory addressing (indirect/base addressing) and general data access (defaults to DS)
its divided into two regiters : BH, BL.

Counter Register(CX): Controls loop iteration counts (LOOP, REP), counting/enumeration, and variable bit-shifts/rotates (CL holds the shift count).
its divided into two regiters : CH, CL

	
Data Register(DX): Extended 32-bit storage paired with AX (DX:AX) for 16-bit MUL/DIV, plus indirect I/O port addressing (DX holds 16-bit port numbers).
its divided into two regiters :DH, DL

**Architectural Design Rationale (Why Is It Built This Way?)**
Why split AX (and BX, CX, DX) into 8-bit halves?
It provides greater flexibility for manipulating 8-bit data directly—such as ASCII characters, byte-oriented protocols, and BIOS interrupt sub-function numbers (AH)—without wasting registers or requiring constant bit-shifting/masking. It also preserved backward software compatibility with Intel's earlier 8-bit 8080/8085 processors.

Why not perform calculations directly inside RAM?
RAM is orders of magnitude slower than internal CPU registers. Performing ALU operations directly in RAM would incur severe bus transfer overhead and wait states on every single instruction cycle.

Why not replace RAM entirely with register technology?
Building megabytes or gigabytes of storage out of register-grade flip-flops/SRAM would cause prohibitive power consumption, drastically increased chip design complexity, and excessive logic gate and interconnect/wiring complexity (plus far higher manufacturing cost and heat output compared to capacitor-based DRAM).

Why use four 16-bit registers (AX, BX, CX, DX) instead of one large 64-bit register?
Separating storage into discrete registers enables task specialization (holding an operand, an address pointer, a loop counter, and an I/O/extended result simultaneously) and reduces resource contention/overhead. It also keeps opcode encoding compact and aligns cleanly with the 8086's 16-bit ALU and data bus.

2. Segment Registers (CS, DS, SS, ES) & Real Mode Memory Segmentation
To bridge the gap between 16-bit registers (max offset = FFFFh, or 64 KiB) and the 20-bit address bus (1 MiB total RAM), the 8086 divides memory logically into overlapping segments, each up to 64 KiB in size and aligned on 16-byte boundaries called paragraphs.
CS (Code Segment): Points to the base of the segmentcontaining executable instructions.
DS (Data Segment): Points to the base of the segment containing program variables and data.
SS (Stack Segment): Points to the base of the segment reserved for the hardware stack.
ES (Extra Segment): Auxiliary data segment used primarily as the destination segment for string operations (and commonly loaded with video memory bases like B800h or A000h in OS development).



Each segment has a starting base address held in its 16-bit segment register, and the BIU computes the exact 20-bit Physical Address (PA) using the formula: Physical Address= Segment * 16 + Offset (In binary, multiplying by 16 is equivalent to shifting the 16-bit segment value left by 4 bits—appending four 0 bits and adding the 16-bit offset.)Loading a Segment Register (DS Example):
On the 8086, immediate values cannot be moved directly into a segment register (e.g., MOV DS, 1234h is illegal in hardware); you must load via a general-purpose register first:

MOV AX, 1234h   ; Load segment value into AX first
MOV DS, AX      ; Transfer into DS -> DS = 1234h
DS (16-bit):        1234h    ->  0001 0010 0011 0100
DS << 4 (× 16):    12340h    ->  0001 0010 0011 0100 0000
+ Offset (16-bit):  XXXXh    ->  +    [ 16-bit offset ]
equals
= 20-bit PA: Exact RAM Address
Important Segmentation Properties (Added):
Segment Overlapping: Different Segment:Offset pairs can resolve to the exact same physical address (e.g., 1234h:0000h and 1230h:0040h both equal 12340h).
1 MiB Wrap-Around: On a true 8086 (no A20 address line), an address exceeding FFFFFh (e.g., FFFFh:0010h = 100000h) wraps around back to 00000h.

3. Pointer & Index Registers (SP, BP, SI, DI)
These 16-bit registers hold offsets within their default segments for stack tracking, parameter access, and array/string processing.

SP	Stack Pointer: 
Holds the offset of the top of the stack (SS:SP). Automatically modified by PUSH, POP, CALL, RET (as well as INT, IRET, PUSHF, POPF).
Note: The x86 stack grows downward toward lower memory addresses (PUSH subtracts 2; POP adds 2).   
default segment is : SS
BP	Base Pointer:
Used to access data, function parameters, and local variables stored inside the stack frame without disturbing SP
default segment is : SS

SI	Source Index : Holds the offset of source data, commonly used when processing arrays/matrices and strings (MOVSB/W, LODSB/W, CMPSB/W).
default segment is : DS

DI	Destination Index : 
Holds the offset of destination data/buffers in arrays, matrices, and string operations (MOVSB/W, STOSB/W, SCASB/W, CMPSB/W).

default : DS (general indexing) / ES (mandatory in string instructions)

Usage Note: None of these registers are locked exclusively to their specialized roles; BP, SI,and DI can be used as general-purpose 16-bit registers. While SP is technically readable/writable too, modifying it arbitrarily in OS code risks corrupting the stack during interrupts or subroutine calls.
Segment override prefixes ( ES:[BX], CS:[SI]) can override default segments except for CS:IP instruction fetches and the ES:DI destination in string instructions.


4. Instruction Pointer (IP)
The Instruction Pointer (IP) is a 16-bit register maintained by the BIU that holds the offset of the next instruction byte to be fetched from memory.

Pairing: Always paired with the Code Segment (CS:IP) to produce the 20-bit physical address of the next instruction.
Modification: Automatically incremented during sequential instruction fetching, and altered indirectly by control-transfer instructions such as JMP (as well as CALL, RET, conditional jumps like JZ/JNZ, LOOP, INT, and IRET). It cannot be written to directly via MOV IP, ....

Physical Address Calculation Example:
Given CS 1000h  abd IP 0020h
= 1000h and IP = 0020h: PA = (1000h)*16 + 0020h = 10020h

(Note on Prefetching): Because of the 6-byte queue, IP strictly points to the next instruction byte the BIU will fetch, not necessarily the exact byte currently executing inside the EU.

The 16-Bit FLAGS Register
The FLAGS register is a 16-bit status and control register where individual bits reflect the outcome of the most recent ALU/comparison instruction or control core CPU behavior.

<img width="688" height="185" alt="Flags16bitsRegister" src="https://github.com/user-attachments/assets/5a0392b4-a2f0-43ea-a67e-93b4245e4da5" />


================================================================
                      8086 FLAG REGISTER
================================================================
 
 
----------------------------------------------------------------
1. STATUS FLAGS
----------------------------------------------------------------
 
CF - Carry Flag (bit 0)
    Set (1) on unsigned arithmetic overflow (carry out of the MSB)
    or on a borrow during subtraction.
 
PF - Parity Flag (bit 2)
    Set (1) if the least significant byte of the result contains
    an even number of 1 bits.
    Cleared (0) if the number is odd.
 
AF - Auxiliary Carry Flag (bit 4)
    Set (1) on a carry or borrow between bit 3 and bit 4
    (lower nibble to upper nibble).
    Mainly used for BCD (Binary-Coded Decimal) arithmetic.
 
ZF - Zero Flag (bit 6)
    Set (1) when the result of the operation is exactly 0.
 
SF - Sign Flag (bit 7)
    Copies the most significant bit (MSB) of the result.
    In signed two's-complement:
        1 = negative (-)
        0 = positive or zero (+)
 
OF - Overflow Flag (bit 11)
    Set (1) when a signed operation exceeds the representable
    signed range.
    Example: adding two positives gives a negative result.
 
----------------------------------------------------------------
2. CONTROL FLAGS (critical for OS development)
----------------------------------------------------------------
 
TF - Trap Flag (bit 8)
    Enables single-step debugging mode.
    1 = a Type 1 interrupt is generated after every executed
        instruction.
 
IF - Interrupt Enable Flag (bit 9)
    Controls maskable hardware interrupts.
        1 = enabled  (set with STI)
        0 = disabled (cleared with CLI)
    Critical when modifying the stack or the Interrupt Vector
    Table (IVT).
 
DF - Direction Flag (bit 10)
    Controls the pointer direction for string operations.
        0 = SI/DI auto-increment, forward  (set with CLD)
        1 = SI/DI auto-decrement, backward (set with STD)
 
----------------------------------------------------------------
NOTES
----------------------------------------------------------------
 
* Bits 1, 3 and 5 are reserved, with fixed values 1, 0 and 0.
* Bits 12-15 are always 1 on the original 8086/8088.
* The whole register can be saved with PUSHF and restored
  with POPF.
 
**CHAPTER2 : Legacy x86 PC Boot Process & BIOS Internals**
This section documents the complete Legacy BIOS + MBR boot sequence on x86 hardware, from the moment the power button is pressed until control is handed off to our custom Stage 1 bootloader.


Power-On: Pressing the power button initializes power rails and signals the processor to start from a known reset state.

BIOS & POST (Power-On Self-Test): The BIOS firmware tests itself and verifies essential system hardware (CPU, RAM, chipset, display, storage, and input devices).

Boot Device Selection & Code Loading: Based on the configured boot priority order, BIOS locates a bootable storage medium, determines the boot device, and loads the boot code into RAM to launch the operating system.


2. Core Motherboard Components & Hardware Redundancy
To understand how early boot code executes before an OS exists, consider the core motherboard subsystems:

CPU (Central Processing Unit): Executes machine instructions fetched from memory[cite: 7].

Chipset (Historically Two Chips):

Northbridge / MCH (Memory Controller Hub): Connects the CPU to high-speed components such as system RAM and AGP graphics. In modern processors, nearly all Northbridge functions have been integrated directly into the CPU die (and PCIe replaced AGP).

Southbridge / ICH (I/O Controller Hub): Connects all slower peripheral and I/O devices to the CPU. On newer platforms, the ICH was replaced by the PCH (Platform Controller Hub) with architectural refinements (connected to the CPU via high-speed links such as Intel DMI).

Dual BIOS Redundancy (Main + Backup Chips): Some motherboards include two physical BIOS chips—a Main BIOS and a Backup BIOS—so that if the primary chip becomes corrupted (e.g., from a failed firmware update or power loss), the backup chip restores the main chip to a factory default version.


3. The Cold-Start Problem: Why a Fixed Address Is RequiredUnder normal operation, the microprocessor executes instructions stored in RAM. However, at the exact instant a PC is powered on, RAM is volatile and holds either empty values or random electrical garbage, and CPU registers contain undefined states. Without an OS or loaded code in RAM, the processor cannot guess where its first instruction resides.   Hardware Solution: x86 microprocessors are hardwired by design to initialize their registers to fixed default values on reset and begin fetching instructions from a hardcoded memory address mapped to non-volatile BIOS ROM/Flash.

4. Hardware Reset Sequence & the 8284 Clock Generator
When the power button is pressed, the system enters an ongoing Fetch → Decode → Execute cycle (running continuously until power-off), initiated by a hardware reset sequence:

Power Good & Clock Generation (Added detail): The power supply stabilizes voltage rails and signals the motherboard's clock circuitry (on original 8086 systems, the Intel 8284 Clock Generator chip).   
RESET Pin Assertion: A digital HIGH signal is sent to the processor's RESET pin (Pin 21 on the 8086) and held HIGH for at least 4 clock cycles on the 8086. Reset Release (HIGH → LOW): When the RESET signal drops from HIGH to LOW, the CPU aborts any prior activity and completes an internal register reset sequence (taking roughly 10 clock cycles on the 8086).   
Prefetch Queue Flush (Added): The BIU's 6-byte instruction prefetch queue is completely emptied.Deterministic Register Initialization: Internal CPU registers are forced into predetermined known values before fetching begins. 

================================================================
              INTEL 8086 POST-RESET REGISTER STATE
================================================================
----------------------------------------------------------------
1. SEGMENT REGISTERS
----------------------------------------------------------------
 
CS - Code Segment
    Value after reset: FFFFh
    Segment base is FFFF0h, 16 bytes below the top of the
    1 MiB address space.
 
DS - Data Segment
    Value after reset: 0000h
    Initialized to zero.
 
SS - Stack Segment
    Value after reset: 0000h
    Initialized to zero.
 
ES - Extra Segment
    Value after reset: 0000h
    Initialized to zero.
 
----------------------------------------------------------------
2. INSTRUCTION POINTER
----------------------------------------------------------------
 
IP - Instruction Pointer
    Value after reset: 0000h
    Offset 0 inside CS.
 
----------------------------------------------------------------
3. FLAGS REGISTER
----------------------------------------------------------------
 
FLAGS
    Value after reset: 0000h (all flags cleared)
    Clears IF, TF, DF and the status flags.
    On a physical 8086 it reads as F002h, because bits 12-15
    and bit 1 are hardwired to 1.
 
----------------------------------------------------------------
NOTE
----------------------------------------------------------------
 
* The first instruction is fetched from CS:IP = FFFFh:0000h,
  which is physical address FFFF0h.


 5. The Reset Vector & Execute In Place (XIP)The Reset Vector (vector = address) is the exact fixed address from which the CPU fetches its very first instruction after power-on or hardware reset.
Using the post-reset values of CS and IP, the 8086 BIU computes the 20-bit physical Reset Vector as follows:

CS (16-bit):         FFFFh   (1111 1111 1111 1111)
CS << 4 (× 16):     FFFF0h   (1111 1111 1111 1111 0000)
+ IP (16-bit):       0000h   (0000 0000 0000 0000 0000)
-------------------------------------------------------
= 20-bit PA:        FFFF0h   <-- Reset Vector (Always identical on 8086)


CPU (Central Processing Unit): Executes machine instructions fetched from memory.

Chipset (Historically Two Chips):

Northbridge / MCH (Memory Controller Hub): Connects the CPU to high-speed components such as system RAM and AGP graphics. In modern processors, nearly all Northbridge functions have been integrated directly into the CPU die (and PCIe replaced AGP).

Southbridge / ICH (I/O Controller Hub): Connects all slower peripheral and I/O devices to the CPU. On newer platforms, the ICH was replaced by the PCH (Platform Controller Hub) with architectural refinements (connected to the CPU via high-speed links such as Intel DMI).

Dual BIOS Redundancy (Main + Backup Chips): Some motherboards include two physical BIOS chips—a Main BIOS and a Backup BIOS—so that if the primary chip becomes corrupted (e.g., from a failed firmware update or power loss), the backup chip restores the main chip to a factory default version.


3. The Cold-Start Problem: Why a Fixed Address Is RequiredUnder normal operation, the microprocessor executes instructions stored in RAM. However, at the exact instant a PC is powered on, RAM is volatile and holds either empty values or random electrical garbage, and CPU registers contain undefined states. Without an OS or loaded code in RAM, the processor cannot guess where its first instruction resides.
Hardware Solution: x86 microprocessors are hardwired by design to initialize their registers to fixed default values on reset and begin fetching instructions from a hardcoded memory address mapped to non-volatile BIOS ROM/Flash.


4. Hardware Reset Sequence & the 8284 Clock GeneratorWhen the power button is pressed, the system enters an ongoing Fetch → Decode → Execute cycle (running continuously until power-off), initiated by a hardware reset sequence:   Power Good & Clock Generation

(Added detail): The power supply stabilizes voltage rails and signals the motherboard's clock circuitry (on original 8086 systems, the Intel 8284 Clock Generator chip).   
RESET Pin Assertion: A digital HIGH signal is sent to the processor's RESET pin (Pin 21 on the 8086) and held HIGH for at least 4 clock cycles on the 8086. Reset Release (HIGH → LOW): When the RESET signal drops from HIGH to LOW, the CPU aborts any prior activity and completes an internal register reset sequence (taking roughly 10 clock cycles on the 8086).   
Prefetch Queue Flush (Added): The BIU's 6-byte instruction prefetch queue is completely emptied.
Deterministic Register Initialization: Internal CPU registers are forced into predetermined known values before fetching begins. 
//////
5. The Reset Vector & Execute In Place (XIP)
The Reset Vector (vector = address) is the exact fixed address from which the CPU fetches its very first instruction after power-on or hardware reset.

ROM Mapping: On the motherboard, the chipset decodes reads near the top of the 1 MiB address space so that physical address FFFF0h maps directly to the BIOS ROM/Flash chip rather than DRAM.
Execute In Place (XIP): The earliest instructions at FFFF0h are fetched and executed directly from the BIOS chip without first being copied into RAM—a technique known as Execute In Place (XIP). Because system RAM and memory controllers are not yet initialized at Stage 0 / early boot, XIP is mandatory.

Why FFFF0h Holds Only a Jump: Only 16 bytes exist between FFFF0h and the top of the 1 MiB address space (FFFFFh) (Added). Therefore, FFFF0h contains little more than a far JMP instruction redirecting the CPU to the true entry point of the main BIOS startup routines.

Modern x86 Evolution & BIOS Shadowing (Added):

On 80386 and later CPUs (32/64-bit), the processor still wakes up in Real Mode, but internal hidden base registers set the initial linear Reset Vector to FFFFFFF0h (16 bytes below 4 GiB, using CS = F000h with hidden base FFFF0000h and IP = FFF0h).

Once POST finishes initializing DRAM, BIOS typically copies (shadows) its runtime routines from slow Flash/ROM into faster system RAM (BIOS Shadowing) to improve performance.

6. BIOS Architecture, Physical Buses & Runtime RoleBIOS (Basic Input/Output System) is a collection of low-level firmware programs stored on a non-volatile EEPROM or Flash memory chip soldered to the motherboard.   Chipset Connection & Bus Evolution: The BIOS chip is typically attached to the Southbridge (or modern PCH) via a relatively low-bandwidth interface. Historically, this used the LPC (Low Pin Count) or FWH (Firmware Hub) bus; on newer Intel chipsets, BIOS flash chips communicate over SPI (Serial Peripheral Interface).Three Primary Components of BIOS:Startup Routines: Execute exclusively during boot (Power-On Self-Test / POST, hardware initialization, and boot device discovery).Service Handling Routines: Low-level software interrupt services exposed to Real Mode software (Added examples: INT 10h for video, INT 13h for disk I/O, INT 16h for keyboard, INT 15h for system memory detection).Hardware Interrupt Handling Routines: Handle hardware I/O events (such as keyboard presses) on older 16-bit Real Mode operating systems like DOS, where these routines remain resident in RAM until the computer powers off.

Legacy OS vs. Modern OS Transition (Completed from page 12):
When a modern protected-mode or 64-bit operating system (such as Windows or Linux) boots and takes full control of the CPU, it loads its own native 32/64-bit device drivers and bypasses/replaces Real Mode BIOS service routines and hardware interrupt handlers (with legacy calls largely unavailable outside Real Mode/VM86). Because SE1 operates in 16-bit Real Mode, it directly leverages BIOS services and the Interrupt Vector Table (IVT) at 0000:0000h–0000:03FFh.

7. The Legacy Boot Chain: From BIOS to Kernel (MBR & VBR)
After POST completes successfully, BIOS transfers control from firmware to disk-based boot code through four stages:


BIOS Bootstrap (INT 19h): BIOS invokes the bootstrap loader interrupt (INT 19h) to scan configured boot devices (HDD/SSD, floppy, USB) for valid boot code.

MBR (Master Boot Record — 512 Bytes): BIOS reads the first sector (512 bytes) of the boot drive into memory, validates it by checking the 2-byte boot signature (0xAA55, stored as 55h AAh), and loads it into physical RAM at address 0x7C00.

VBR (Volume Boot Record): On a partitioned disk, the MBR bootstrap code inspects the partition table to locate the partition marked Active (bootable), then loads that partition's boot sector (VBR) into memory and jumps to it.

OS Loader & Kernel Launch: The VBR/extended bootloader (Stage 2) loads the full kernel and core OS files into RAM, initializes the target execution environment, and transfers control to the Kernel entry point.

Offset:   0x000                  0x1BE                  0x1FE   0x200
          +----------------------+----------------------+-------+
Size:     |      446 Bytes       |       64 Bytes       | 2 B   |
          |  Bootstrap Code Area |   Partition Table    | 55 AA |
          |  (Executable x86)    |  (4 × 16-Byte Entry) | Sig.  |
          +----------------------+----------------------+-------+

Note on SE1 Booting & 0x7C00 (Added):

Why 0x7C00? IBM chose 0x7C00 for the original IBM PC (5150, 1981) to leave room at the bottom of the baseline 32 KiB RAM for the IVT (0x0000–0x03FF), BIOS Data Area (0x0400–0x04FF), stack, and OS area (0x7C00 left 512 bytes for the boot sector plus 512 bytes for stack/buffers at the top of 32 KiB).

BIOS Handoff State: When BIOS jumps to 0x7C00, it passes the boot drive ID in register DL (e.g., 0x00 for floppy, 0x80 for first hard drive). Because some older BIOS implementations jump to 07C0:0000 instead of 0000:7C00, robust bootloaders often execute a far jump (jmp 0x0000:start) to normalize CS to 0x0000.

Modern Contrast: Modern systems have largely replaced Legacy BIOS + MBR with UEFI + GPT (GUID Partition Table), loading .efi binaries directly from a FAT32 EFI System Partition without a 512-byte sector limit.


Stage 1 Bootloader Implementation (SE1)
In SE1, our Stage 1 bootloader (boot.asm) is assembled directly as a raw 512-byte boot sector and loaded by BIOS INT 19h into RAM at 0000:7C00h


Annotated Source Code (boot.asm)

[8086_boot_sector.pdf](https://github.com/user-attachments/files/36987626/8086_boot_sector.pdf)


Build, Verification & Virtual Testing Pipeline
SE1 uses three primary artifacts to assemble and test the bootloader inside a virtual disk[cite: 15]:

boot.asm: Human-readable x86 NASM assembly source file.


Stage 2: Extended Bootloader Architecture
Because the Stage 1 MBR boot sector is strictly limited to 512 bytes, SE1 employs a two-stage boot design: Stage 1 (boot.asm) loads a larger Extended Bootloader (Stage 2) from disk into RAM and transfers execution control to it.


Stage 2: Extended Bootloader Architecture
Because the Stage 1 MBR boot sector is strictly limited to 512 bytes, SE1 employs a two-stage boot design: Stage 1 (boot.asm) loads a larger Extended Bootloader (Stage 2) from disk into RAM and transfers execution control to it.

Disk-to-RAM Loading Concept

<img width="777" height="387" alt="Disk-to-RAM Loading Concept" src="https://github.com/user-attachments/assets/61790852-0972-4d74-8f0b-cdabc824fc08" />


boot.bin: Flat raw machine-code binary produced by assembling boot.asm.
se1.img: Virtual disk image containing boot.bin on sector 0, used to boot and test SE1 inside an emulator.
boot.asm  --( NASM )-->  boot.bin  --( Verify 512B + 55 AA )-->  se1.img  --( QEMU )-->  Test & Debug


Write Source: Author the Stage 1 bootloader in boot.asm.

Assemble with NASM: Compile boot.asm into flat binary boot.bin.

Validate Binary: Confirm that boot.bin is strictly 512 bytes long and that the final two bytes hold the boot signature 55 AA (0xAA55 in little-endian order).

Create Virtual Disk: Write boot.bin into the first sector of the virtual disk image

Boot in QEMU: Attach to QEMU and run the emulation to test SE1

Example Build & Inspection Commands (Added):
# 1. Assemble raw 16-bit binary
nasm -f bin boot.asm -o boot.bin

# 2. Verify exact size (must output 512) and last two bytes (must end in 55aa)
wc -c boot.bin
xxd -s 510 boot.bin

# 3. Create a raw virtual disk image (se1.img) containing boot.bin
cp boot.bin se1.img
# (Or pad to a standard 1.44 MiB floppy image:)
# dd if=/dev/zero of=se1.img bs=512 count=2880
# dd if=boot.bin of=se1.img conv=notrunc

# 4. Boot SE1 in QEMU
qemu-system-i386 -drive format=raw,file=se1.img



SE1 Development Roadmap (All 8 Phases):
The end-to-end engineering plan to construct SE1 progresses through eight modular stages:


Boot Code (Stage 1): Initialize the minimal Real Mode register/stack environment inside the 512-byte boot sector and hand over control.
Extended Bootloader (Stage 2): Load secondary boot code from disk sectors into RAM beyond the 512-byte limit and jump to Stage 2.
CPU Environment Setup: Configure the processor execution mode and core runtime environment according to the chosen OS architecture (e.g., staying in 16-bit Real Mode vs. transitioning to 32-bit Protected Mode / A20 / GDT).

Kernel Entry: Define the kernel entry stub/point and transfer execution cleanly from the bootloader to the kernel.
Basic Kernel: Build the initial minimal kernel foundation and core system initialization routines.

Hardware Abstraction Layer (HAL): Decouple low-level hardware register/port interactions from upper kernel logic through clean abstraction interfaces.
Basic Drivers: Develop essential device drivers required to operate core hardware components (e.g., VGA display, COM1 serial output, keyboard, timer, disk I/O).

SE1 Interface: Build the interactive user-facing interface layer for SE1



Added Technical Reference — INT 13h, AH = 02h Register Contract & Addressing Pitfall:
When calling BIOS INT 13h to read sectors in CHS (Cylinder-Head-Sector) mode, sector numbers are 1-indexed, whereas LBA disk images are 0-indexed:

LBA 0 (Stage 1 / MBR) → CL = 0x01 (Cylinder 0, Head 0, Sector 1)

LBA 1 (Stage 2 start) → CL = 0x02 (Cylinder 0, Head 0, Sector 2)


Stage 2 Responsibilities & Register Re-Initialization
Once loaded at 0000:8000h, the SE1 Extended Bootloader carries out four core missions:

Initialize and verify the execution environment.

Load the kernel from disk into RAM.

Prepare the system state required to enter the kernel.

Hand over control to the kernel entry point.

Why Stage 2 Must Re-Initialize Registers
When Stage 1 transfers control using JMP 0000h:8000h, that far jump only updates CS:IP (CS = 0000h, IP = 8000h) and leaves all other segment and stack registers untouched or unguaranteed. Therefore, Stage 2 explicitly establishes a clean known state across DS, ES, SS:SP, CS, IP, and IF:


cli             ; Clear IF (0): disable maskable interrupts during setup
xor ax, ax      ; AX = 0000h
mov ss, ax      ; SS = 0000h (Stack Segment base)
mov ds, ax      ; DS = 0000h (Data Segment base)
mov es, ax      ; ES = 0000h (Extra Segment base)
mov sp, 9000h   ; SP = 9000h (Top of stack offset inside SS; grows downward)
sti             ; Set IF (1): re-enable maskable interrupts


SS:SP (Stack Addressing): SS is the segment register holding the stack segment base (not an offset), while SP holds the offset of the top of the stack inside that segment. With SS = 0000h and SP = 9000h, the stack starts at physical address 0x9000 and grows downward toward 0x8000 (leaving at most 4 KiB—0x8000 to 0x8FFF—shared between Stage 2 code and the downward-growing stack, so Stage 2 must remain strictly smaller than 4 KiB minus maximum stack usage).

CS:IP (Instruction Fetching): CS defines the active code segment and IP holds the offset of the next instruction to fetch; together they form the physical execution address (CS × 16 + IP).


Pre-Kernel Environment Verification & Interrupt ControlBefore loading the kernel, Stage 2 performs a pre-flight check of five runtime invariants:   CPU Operating Mode: Is the processor currently in Real Mode or Protected Mode? (Answer for SE1: an original Intel 8086 always operates strictly in Real Mode and has no Protected Mode hardware. On 80286+ CPUs, software verifies this by testing bit 0 — PE, Protection Enable — of CR0/MSW.)   Interrupt State: Are maskable interrupts currently enabled (IF = 1) or disabled (IF = 0)?Segment Registers: Are CS, DS, ES, and SS properly initialized and valid?Stack Pointer: Is SP initialized to a safe, non-overlapping address?Memory Availability: Is sufficient contiguous RAM available to load the kernel without colliding with Stage 2 or the stack?


Control Flags Deep Dive: TF (Bit 8) & IF (Bit 9)
Both TF and IF are 1-bit control flags inside the 16-bit FLAGS register (bit positions and STI/CLI targets corrected from notebook draft):

================================================================
                     8086 TF AND IF FLAGS
================================================================
 
 
----------------------------------------------------------------
TF - Trap Flag (bit 8)
----------------------------------------------------------------
 
Purpose:
    Used by debuggers for precise single-step tracing.
 
TF = 1
    The CPU executes one instruction, then automatically raises
    an internal INT 1 interrupt, so the debugger can inspect the
    registers and program state.
 
TF = 0
    Instructions execute continuously without stopping.
 
 
----------------------------------------------------------------
IF - Interrupt Enable Flag (bit 9)
----------------------------------------------------------------
 
Purpose:
    Enables or blocks external maskable hardware interrupts
    arriving on the INTR pin.
 
IF = 1 (enabled)
    The CPU services pending maskable interrupts after finishing
    the current instruction.
 
IF = 0 (disabled)
    The CPU ignores external INTR signals until IF is enabled
    again.
 

Modifying IF and TF
Controlling IF (Bit 9):

STI (Set Interrupt Flag) → sets IF = 1 (enables maskable interrupts) (not TF)

CLI (Clear Interrupt Flag) → clears IF = 0 (disables maskable interrupts) (not TF)

Controlling TF (Bit 8) (Added): x86 provides no dedicated STF/CTF instructions; debuggers toggle TF by manipulating FLAGS on the stack:


pushf                   ; Push FLAGS onto stack
pop ax
or ax, 0x0100           ; Set bit 8 (TF = 1); use 'and ax, 0xFEFF' to clear (TF = 0)
push ax
popf                    ; Reload modified FLAGS


Classification of x86 InterruptsInterrupts fall into three primary categories by origin, and hardware interrupts are further divided by maskability:   Hardware Interrupts: Triggered asynchronously by external devices (e.g., keyboard, mouse, programmable interval timer, disk controller).Maskable (INTR): Can be enabled or ignored using the IF flag (STI/CLI).Non-Maskable (NMI): Cannot be blocked by IF; reserved for critical hardware events (routed to vector INT 2 on x86).Software Interrupts: Triggered explicitly by program code using the INT n instruction (e.g., INT 10h for BIOS video services).Exceptions: Generated internally by the CPU during instruction execution when an error or special condition occurs (e.g., division by zero DIV 0, vector INT 0).


Pre-Loading Memory Bounds & Overlap Verification
To prevent the kernel from overwriting Stage 2, colliding with the stack, or overflowing past addressable RAM, the Stage 2 design defines memory regions and validates them using a Carry Flag (CF) return convention (CF = 0 valid, CF = 1 error).


Original Design Logic (Conceptual Assembly Draft)


[8086_memory_check.pdf](https://github.com/user-attachments/files/36987881/8086_memory_check.pdf)


Device Drivers, Controllers & Hardware Abstraction
A device driver is an intermediary software component sitting between the operating system and hardware devices (e.g., screen, keyboard, hard disk, mouse). It abstracts hardware-specific internals so neither the kernel core nor user applications need to manipulate low-level device registers directly.


Full Layered Communication Stack

[8086_drivers_interrupts.pdf](https://github.com/user-attachments/files/36987915/8086_drivers_interrupts.pdf)





