bits 64
default rel
%include "src/abi.inc"
%ifdef WIN64
extern win64_rt_init
extern win64_exit_process
extern cstr_ieq
%else
extern __libc_start_main
%endif
extern strrchr
extern strcmp
extern hook_compact_main
extern http_global_init
extern proxy_main
extern cli_main
global _start
global main
%ifndef WIN64
section .note.agy note alloc noexec nowrite align=4
dd 4
dd 21
dd 1
db "AGY", 0
db "AGY_PROVIDER_WRAPPER", 0, 0, 0, 0
%endif
section .rodata
agy_marker_ro: db "AGY_PROVIDER_WRAPPER", 0
s_hook_name: db "auto_compact_guard", 0
%ifdef WIN64
s_hook_name_exe: db "auto_compact_guard.exe", 0
%endif
s_hook_flag1: db "--hook-compact", 0
s_hook_flag2: db "__hook-compact", 0
s_proxy_flag: db "__proxy", 0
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
; P=8(64) -> entry rsp+8 -> +64+56 = +128 (%16 == 0)
; [32]=argc(8), [40]=argv(8), [48]=envp(8), [0..31]=shadow
lea rdi, [rsp+32]
lea rsi, [rsp+40]
lea rdx, [rsp+48]
call win64_rt_init
mov edi, [rsp+32]
mov rsi, [rsp+40]
mov rdx, [rsp+48]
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
; int main(int argc, char **argv, char **envp)
main:
push rbx
push rbp
push r12
push r13
push r14
mov r12d, edi
mov r13, rsi
mov r14, rdx
test r12d, r12d
jle .run_cli
mov rdi, [r13]
test rdi, rdi
jz .chk_arg1
mov esi, '/'
call strrchr wrt ..plt
%ifdef WIN64
mov rbx, rax
mov rdi, [r13]
mov esi, 92
call strrchr
cmp rax, rbx
ja .use_bs_base
mov rax, rbx
.use_bs_base:
%endif
test rax, rax
jz .chk_base
lea rdi, [rax+1]
jmp .cmp_hook_name
.chk_base:
mov rdi, [r13]
.cmp_hook_name:
lea rsi, [rel s_hook_name]
call strcmp wrt ..plt
test eax, eax
je .run_hook
%ifdef WIN64
; case-insensitive check for auto_compact_guard / auto_compact_guard.exe on Windows
mov rbx, rdi
lea rsi, [rel s_hook_name]
call cstr_ieq
test eax, eax
jnz .run_hook
mov rdi, rbx
lea rsi, [rel s_hook_name_exe]
call cstr_ieq
test eax, eax
jnz .run_hook
%endif
.chk_arg1:
cmp r12d, 2
jl .run_cli
mov rbx, [r13+8]
test rbx, rbx
jz .run_cli
mov rdi, rbx
lea rsi, [rel s_hook_flag1]
call strcmp wrt ..plt
test eax, eax
je .run_hook
mov rdi, rbx
lea rsi, [rel s_hook_flag2]
call strcmp wrt ..plt
test eax, eax
je .run_hook
mov rdi, rbx
lea rsi, [rel s_proxy_flag]
call strcmp wrt ..plt
test eax, eax
je .run_proxy
.run_cli:
call http_global_init
test eax, eax
jnz .cli_go
.cli_go:
mov edi, r12d
mov rsi, r13
mov rdx, r14
call cli_main
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
.run_hook:
mov edi, r12d
mov rsi, r13
call hook_compact_main
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
.run_proxy:
call http_global_init
lea edi, [r12-1]
lea rsi, [r13+8]
call proxy_main
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret