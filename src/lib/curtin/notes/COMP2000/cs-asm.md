Assembly is the human-readable form of machine instructions. You'll rarely write it, but reading it tells you what your C really does.

[!] Curtin may teach a specific instruction set (x86-64, ARM or MIPS). These notes use x86-64 because that's what `gcc -S` gives on your PCs. Check the unit outline.

## See your own code as assembly

~~~c
/* sum.c: compile with  gcc -O1 -S sum.c  and open sum.s */
int sum(const int *a, int n)
{
    int i, total = 0;
    for (i = 0; i < n; i++) {
        total += a[i];
    }
    return total;
}
~~~

You'll see something like:

~~~
sum:
        testl   %esi, %esi        # n <= 0 ?
        jle     .L4
        ...
.L3:
        addl    (%rdi), %eax      # total += *a
        addq    $4, %rdi          # a++ (4 bytes per int)
        cmpq    %rdx, %rdi
        jne     .L3               # loop
        ret
~~~

## The ideas that matter

- **Registers** hold the working values. On x86-64 Linux, the first function arguments arrive in `%rdi`, `%rsi`, `%rdx`, ... and the return value goes in `%rax`/`%eax` (the **calling convention**).
- **Memory operands**: `(%rdi)` means "the memory at the address in rdi", exactly like `*p` in C.
- **Jumps** implement if, while and for: a compare sets flags, then a conditional jump (`jle`, `jne`) reads them.
- **The stack**: `call` pushes the return address, `ret` pops it. Local variables live in the function's **stack frame**. This is why returning a pointer to a local is a bug: the frame is reused by the next call.
- Pointer arithmetic is visible: `addq $4` is `a++` because an int is 4 bytes.

## Check yourself

1. In which register does a function's first argument arrive on x86-64 Linux?
2. What does `(%rdi)` mean in C terms?
3. Why does `a++` on an `int *` add 4?
