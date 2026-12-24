bits 64
default rel
%include "src/abi.inc"
extern strcmp
extern getenv
extern dprintf
extern write
global _start
global main
%ifdef WIN64
extern win64_rt_init
extern win64_exit_process
%else
extern __libc_start_main
%endif
section .rodata
s_ver_flag: db "--version", 0
s_ver_out: db "agy stub 9.9.9", 10, 0
s_gem_key: db "GEMINI_API_KEY", 0
s_gem_base: db "GOOGLE_GEMINI_BASE_URL", 0
s_empty: db 0
s_pfx: db "STUB_LAUNCH:{", 34, "argv", 34, ":[", 0
s_pfx_len equ $ - s_pfx - 1
s_mid1: db "],", 34, "GEMINI_API_KEY", 34, ":", 34, 0
s_mid1_len equ $ - s_mid1 - 1
s_mid2: db 34, ",", 34, "GOOGLE_GEMINI_BASE_URL", 34, ":", 34, 0
s_mid2_len equ $ - s_mid2 - 1
s_end: db 34, "}", 10, 0
s_end_len equ $ - s_end - 1
s_comma: db ",", 0
s_q: db 34, 0
s_esc_q: db 92, 34, 0
s_esc_bs: db 92, 92, 0
section .text
%ifdef WIN64
_start:
push rbx
push rbp
push rdi
push rsi
push r12
push r13
push r14
push r15
sub rsp, 56
lea rdi, [rsp+32]
lea rsi, [rsp+40]
lea rdx, [rsp+48]
call win64_rt_init
mov edi, [rsp+32]
mov rsi, [rsp+40]
call main
mov edi, eax
call win64_exit_process
hlt
%else
_start:
xor ebp, ebp
mov r9, rdx
pop rsi
mov rdx, rsp
and rsp, -16
push rax
push rsp
lea rdi, [rel main]
xor ecx, ecx
xor r8d, r8d
call __libc_start_main wrt ..plt
hlt
%endif
; void write_json_str_raw(const char *s)
write_json_str_raw:
push rbx
push r12
sub rsp, 8
mov rbx, rdi
test rbx, rbx
jz .done
.loop:
mov al, [rbx]
test al, al
jz .done
cmp al, 34
je .eq
cmp al, 92
je .ebs
mov edi, STDOUT_FD
mov rsi, rbx
mov edx, 1
call write wrt ..plt
inc rbx
jmp .loop
.eq:
mov edi, STDOUT_FD
lea rsi, [rel s_esc_q]
mov edx, 2
call write wrt ..plt
inc rbx
jmp .loop
.ebs:
mov edi, STDOUT_FD
lea rsi, [rel s_esc_bs]
mov edx, 2
call write wrt ..plt
inc rbx
jmp .loop
.done:
add rsp, 8
pop r12
pop rbx
ret
main:
push rbx
push rbp
push r12
push r13
sub rsp, 8
mov ebx, edi
mov r12, rsi
cmp ebx, 2
jne .launch_json
mov rdi, [r12+8]
lea rsi, [rel s_ver_flag]
call strcmp wrt ..plt
test eax, eax
jnz .launch_json
mov edi, STDOUT_FD
lea rsi, [rel s_ver_out]
xor eax, eax
call dprintf wrt ..plt
xor eax, eax
jmp .done
.launch_json:
mov edi, STDOUT_FD
lea rsi, [rel s_pfx]
mov edx, s_pfx_len
call write wrt ..plt
mov r13d, 1
.arg_l:
cmp r13d, ebx
jge .args_end
cmp r13d, 1
jle .no_c
mov edi, STDOUT_FD
lea rsi, [rel s_comma]
mov edx, 1
call write wrt ..plt
.no_c:
mov edi, STDOUT_FD
lea rsi, [rel s_q]
mov edx, 1
call write wrt ..plt
mov rdi, [r12+r13*8]
call write_json_str_raw
mov edi, STDOUT_FD
lea rsi, [rel s_q]
mov edx, 1
call write wrt ..plt
inc r13d
jmp .arg_l
.args_end:
mov edi, STDOUT_FD
lea rsi, [rel s_mid1]
mov edx, s_mid1_len
call write wrt ..plt
lea rdi, [rel s_gem_key]
call getenv wrt ..plt
test rax, rax
jz .no_gk
mov rdi, rax
call write_json_str_raw
.no_gk:
mov edi, STDOUT_FD
lea rsi, [rel s_mid2]
mov edx, s_mid2_len
call write wrt ..plt
lea rdi, [rel s_gem_base]
call getenv wrt ..plt
test rax, rax
jz .no_gb
mov rdi, rax
call write_json_str_raw
.no_gb:
mov edi, STDOUT_FD
lea rsi, [rel s_end]
mov edx, s_end_len
call write wrt ..plt
xor eax, eax
.done:
add rsp, 8
pop r13
pop r12
pop rbp
pop rbx
ret