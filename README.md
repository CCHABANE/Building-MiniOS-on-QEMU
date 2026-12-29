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



