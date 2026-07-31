bits 64

section .text
global _start

%macro print 2
    mov rax, 1
    mov rdi, 1
    lea rsi, [%1] 
    mov rdx, %2
    syscall
%endmacro

%macro print_int 1
    push rax
    push rbx
    push r12
    push rdx

    mov rax, qword [%1]
    mov rbx, 10
    mov r12, 0

    push 0x0A
    inc r12

    %%convert_to_string:
        xor rdx, rdx
        div rbx
        add rdx, '0'
        push rdx
        inc r12
        test rax, rax
        jnz %%convert_to_string

    %%print_int_loop:
        print rsp, 1
        
        pop rdx
        dec r12
        jnz %%print_int_loop

    pop rdx
    pop r12
    pop rbx
    pop rax
%endmacro

%macro endwith 1
    mov rax, 60
    mov rdi, %1
    syscall
%endmacro

%macro setup_stack 1 
    push rbp
    mov rbp, rsp
    sub rsp, %1
%endmacro

%macro str 2-* 
    section .rodata
        %1_str:
            %rep %0 - 1
                %rotate 1
                db %1
            %endrep
            %rotate 1
            db 0
        %1_len equ $ - %1_str - 1
    section .text
%endmacro

%macro add_case 2-*
    section .rodata
    %1:
        %%table_start:
        %rep %0 - 1
            %rotate 1
            dd %1 - %%table_start
        %endrep
    section .text
%endmacro

%macro print_str 1
    mov rax, 1
    mov rdi, 1
    lea rsi, [rel %1_str]
    mov rdx, %1_len
    syscall
%endmacro

%macro switch 2
    mov rax, [%1]
    lea rbx, [rel %2]
    movsxd rcx, dword [rbx + rax * 4]
    add rcx, rbx
    jmp rcx
%endmacro

%macro define_vars 1-*
    section .rodata
    %assign %%i 8
    %rep %0
        %rotate 1
        %define %1 rbp - %%i
        %assign %%i %%i + 8
    %endrep
    section .text
%endmacro

%macro set 2
mov qword [%1], %2
%endmacro

_start:
    setup_stack 2*8
    define_vars VAR_X, VAR_I
    set VAR_X, 0
    str greeting, "Hello, World!", 0x0A, "This is written in assembly!!!!", 0x0A
    str message, "The length of the previous string is: "
    add_case label_table, case0, case1, case2, case_done
    switch VAR_X, label_table
    case0:
        print_str greeting
        print_str message
        set VAR_I, greeting_len
        print_int VAR_I
        jmp case_done
    case1:
        endwith 1
    case2:
        endwith 2
    case_done:
        endwith 0
