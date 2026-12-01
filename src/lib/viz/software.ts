import type { Viz } from "./types";

/** Scene for the Software lesson (Topic 4). */
export type SoftScene = {
  mode: "layers" | "interrupt" | "translate";
  hi?: string[];                                   // layers: apps os utility firmware hardware
  istage?: number;                                 // interrupt: 0 running … 5 resumed
  trans?: "compiler" | "interpreter" | "assembler";
  error?: boolean;                                 // translate: show a program with an error on line 3
};

export const INT_STAGES = [
  "CPU running Program A",
  "Interrupt signal arrives (key pressed)",
  "CPU finishes the current fetch–decode–execute cycle",
  "Checks the priority, then saves Program A's state (registers) on the stack",
  "Runs the interrupt service routine (ISR) to handle the key press",
  "Restores Program A's state and carries on",
];

export const SOFTWARE_VIZ: Viz<SoftScene> = {
  id: "software-layers",
  course: "o-computer-science",
  chapter: "4",
  title: "Software: Layers, Interrupts & Translators",
  emoji: "🧩",
  blurb: "Build the software stack, watch the CPU handle an interrupt, and see a compiler and an interpreter at work.",
  steps: [
    {
      title: "Hardware needs software",
      caption: "Hardware is the physical parts. Software is the programs that tell it what to do. Software comes in layers: each layer depends on the one below it.",
      scene: { mode: "layers", hi: ["hardware", "firmware", "os", "apps"] },
    },
    {
      title: "System vs application software",
      caption: "SYSTEM software runs and looks after the computer (the operating system, utilities). APPLICATION software lets the user do a task (a word processor, a game, a browser).",
      scene: { mode: "layers", hi: ["os", "utility", "apps"] },
      task: { kind: "choice", prompt: "Which of these is application software?", options: ["Operating system", "Anti-virus utility", "Spreadsheet", "Defragmenter"], answer: 2 },
      why: "A spreadsheet helps the user do a task, so it's an application. The others look after the computer: system software.",
    },
    {
      title: "What the OS does",
      caption: "The operating system manages everything: memory, files, peripherals (drivers), multitasking, security (user accounts), interrupts, and the user interface.",
      scene: { mode: "layers", hi: ["os"] },
      task: { kind: "choice", prompt: "Which is a function of the operating system?", options: ["Managing memory for running programs", "Checking spelling in an essay", "Translating code into machine code", "Editing photos for social media"], answer: 0 },
      why: "Memory management is an OS job. Spell checking and photo editing are applications; translating is done by a translator.",
    },
    {
      title: "Starting the computer",
      caption: "Switch on: FIRMWARE (the bootloader, stored in ROM) runs first and loads the OPERATING SYSTEM into RAM. The OS then runs your APPLICATIONS.",
      scene: { mode: "layers", hi: ["firmware", "os", "apps"] },
      task: { kind: "order", prompt: "Put the start-up in order.", items: ["Power on: the hardware starts", "Firmware (bootloader) runs from ROM", "The operating system is loaded into RAM", "The user opens an application"], answer: [0, 1, 2, 3] },
      why: "Hardware → firmware → operating system → applications. Each layer is loaded by the one below.",
    },
    {
      title: "Interrupts",
      caption: "An INTERRUPT is a signal to the CPU asking for attention. Hardware interrupts: a key press, a mouse move, the printer is out of paper. Software interrupts: division by zero, two programs using the same memory.",
      scene: { mode: "interrupt", istage: 1 },
      task: { kind: "choice", prompt: "Which of these causes a SOFTWARE interrupt?", options: ["A key is pressed", "The printer runs out of paper", "A program divides by zero", "The mouse is moved"], answer: 2 },
      why: "Division by zero comes from a running program. The others come from hardware devices.",
    },
    {
      title: "How the CPU handles it",
      caption: "The CPU checks for interrupts at the end of each fetch–decode–execute cycle. It saves what it was doing, runs the interrupt service routine (ISR), then restores its state and carries on.",
      scene: { mode: "interrupt", istage: 4 },
      task: { kind: "order", prompt: "Put the interrupt handling in order.", items: ["The current FDE cycle finishes", "The current task's state is saved", "The interrupt service routine runs", "The saved state is restored and the task resumes"], answer: [0, 1, 2, 3] },
      why: "Finish the cycle → save state → run the ISR → restore and resume. Saving the state is why nothing is lost.",
    },
    {
      title: "High-level vs low-level",
      caption: "HIGH-LEVEL languages (Python, VB) are English-like, easy to read and portable. LOW-LEVEL: assembly uses mnemonics (LDA, ADD) and machine code is binary. Every program must end up as machine code to run.",
      scene: { mode: "translate", trans: "assembler" },
      task: { kind: "choice", prompt: "Why might a programmer write in assembly language?", options: ["To control the hardware directly", "So it runs on any type of CPU", "Because it needs no translator", "Because it's easier to read"], answer: 0 },
      why: "Assembly gives direct control of the hardware and can be very efficient. It still needs an assembler, and it isn't portable.",
    },
    {
      title: "Compiler",
      caption: "A COMPILER translates the WHOLE program in one go and creates an executable file. Errors are listed at the end. Once compiled, it runs without the compiler (good for giving to customers).",
      scene: { mode: "translate", trans: "compiler", error: true },
      task: { kind: "choice", prompt: "What does a compiler produce?", options: ["An executable file of machine code", "One translated line at a time", "Assembly language mnemonics", "A list of the program's users"], answer: 0 },
      why: "A compiler outputs an executable that can run on its own, without the source code or a translator.",
    },
    {
      title: "Interpreter",
      caption: "An INTERPRETER translates and runs the program ONE LINE AT A TIME. It stops at the first error, so it's great while you're writing and debugging, but it doesn't create an executable.",
      scene: { mode: "translate", trans: "interpreter", error: true },
      task: { kind: "choice", prompt: "A programmer is still writing and testing her game. Which translator suits her best?", options: ["An interpreter", "A compiler", "An assembler", "A linker"], answer: 0 },
      why: "It stops at the first error and shows where it is, so she can fix it straight away.",
    },
    {
      title: "IDEs help programmers",
      caption: "An IDE (integrated development environment) has: a code editor, a translator, a run-time environment, error diagnostics, auto-completion, auto-correction and prettyprinting (colours and indents code).",
      scene: { mode: "translate", trans: "interpreter" },
      task: { kind: "choice", prompt: "Which IDE feature underlines a mistake and explains it?", options: ["Error diagnostics", "Prettyprinting", "Auto-completion", "Run-time environment"], answer: 0 },
      why: "Error diagnostics highlight errors and say what's wrong. Prettyprinting only colours and indents code.",
    },
  ],
};
