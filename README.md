# Building-MiniOS-on-QEMU
Hello
I would like to share with you my hard experience in building this **OPERATING SYSTEM** which is considered as the hardest one for me.
it took about a month and half to understand and apply new concepts, However it provides very well understanding for how **OPERATING SYSTEMS** works and how do developers design User Interfaces and the logic that computers work with. i preferred to finish it up but its not that easy.
I tried to simulate the architecture 8086 processor by intel on QEMU.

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

+-------------------------------------------------------------------------+
|                        Intel 8086 Microprocessor                        |
|                                                                         |
|  +---------------------------+           +---------------------------+  |
|  |  Bus Interface Unit (BIU) |           |   Execution Unit (EU)     |  |
|  |                           |           |                           |  |
|  |  • Segment Registers:     |           |  • General Registers:     |  |
|  |    [ CS ] [ DS ]          |           |    [ AX ] [ AH | AL ]     |  |
|  |    [ SS ] [ ES ]          |           |    [ BX ] [ BH | BL ]     |  |
|  |  • Instruction Pointer:   |           |    [ CX ] [ CH | CL ]     |  |
|  |    [ IP ]                 |           |    [ DX ] [ DH | DL ]     |  |
|  |  • 20-bit Address Adder   |           |    [ SP ] [ BP ]          |  |
|  |                           |           |    [ SI ] [ DI ]          |  |
|  |  • 6-Byte Prefetch Queue  |           |                           |  |
|  |    [1][2][3][4][5][6] ----+---------> |  • Control Circuitry &    |  |
|  |      (FIFO Buffer)        |  Decoded  |    Instruction Decoder    |  |
|  +-------------+-------------+  Opcodes  |  • ALU (Arithmetic Logic) |  |
|                |                         |  • 16-bit FLAGS Register  |  |
+----------------|-------------------------+---------------------------+--+
                 |
      20-bit Address Bus / 16-bit Data Bus
                 |
                 v
      [ External RAM (1 MiB) & I/O Devices ]
