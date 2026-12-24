bits 64
default rel
%include "src/abi.inc"
extern __libc_start_main
extern posix_openpt
extern grantpt
extern unlockpt
extern ptsname_r
extern open
extern close
extern fork
extern setsid
extern ioctl
extern dup2
extern execvp
extern _exit
extern poll
extern read
extern write
extern strlen
extern usleep
extern waitpid
extern __errno_location
global _start
global main
%define O_NOCTTY 0x100
%define TIOCSCTTY 0x540E
section .rodata
s_nl: db 10
section .text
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
; int pty_run <choice_line> <prog> [args...]
main:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 4376
; P=6(48)+F=4376+8=4432 -> aligned!
; [0..127]=slave_name, [128..135]=pollfd(8B), [136..139]=wstatus, [144..4239]=io_buf(4096B)
; [4240]=argc, [4248]=argv, [4256]=mfd, [4260]=sfd, [4264]=child_pid, [4268]=sent_input
mov [rsp+4240], edi
mov [rsp+4248], rsi
cmp edi, 3
jl .usage_err
mov edi, O_RDWR | O_NOCTTY
call posix_openpt wrt ..plt
test eax, eax
js .err_exit
mov [rsp+4256], eax
mov edi, eax
call grantpt wrt ..plt
test eax, eax
js .err_close_m
mov edi, [rsp+4256]
call unlockpt wrt ..plt
test eax, eax
js .err_close_m
mov edi, [rsp+4256]
lea rsi, [rsp]
mov edx, 128
call ptsname_r wrt ..plt
test eax, eax
jnz .err_close_m
lea rdi, [rsp]
mov esi, O_RDWR | O_NOCTTY
call open wrt ..plt
test eax, eax
js .err_close_m
mov [rsp+4260], eax
call fork wrt ..plt
test eax, eax
js .err_close_both
jz .child
; parent
mov [rsp+4264], eax
mov edi, [rsp+4260]
call close wrt ..plt
mov dword [rsp+4268], 0
; wait briefly for menu prompt, read available output, send input + \n, then drain until EOF/child exit
xor r12d, r12d
.io_loop:
mov eax, [rsp+4256]
mov [rsp+128], eax
mov word [rsp+132], POLLIN
mov word [rsp+134], 0
lea rdi, [rsp+128]
mov esi, 1
mov edx, 150
call poll wrt ..plt
test eax, eax
jg .can_read
test eax, eax
jz .chk_send
call __errno_location wrt ..plt
cmp dword [rax], 4
je .io_loop
jmp .wait_child
.can_read:
mov ax, [rsp+134]
test ax, POLLIN
jz .chk_hup
mov edi, [rsp+4256]
lea rsi, [rsp+144]
mov edx, 4096
call read wrt ..plt
test rax, rax
jle .chk_hup
mov edi, STDOUT_FD
lea rsi, [rsp+144]
mov rdx, rax
call write wrt ..plt
jmp .chk_send
.chk_hup:
mov ax, [rsp+134]
test ax, 0x18
jnz .wait_child
.chk_send:
cmp dword [rsp+4268], 0
jne .io_loop
inc r12d
; send after first prompt bytes arrived or 2 polls (300ms)
cmp r12d, 1
jl .io_loop
mov dword [rsp+4268], 1
mov rbx, [rsp+4248]
mov rbx, [rbx+8]
test rbx, rbx
jz .send_nl
mov rdi, rbx
call strlen wrt ..plt
test rax, rax
jz .send_nl
mov edi, [rsp+4256]
mov rsi, rbx
mov rdx, rax
call write wrt ..plt
.send_nl:
mov edi, [rsp+4256]
lea rsi, [rel s_nl]
mov edx, 1
call write wrt ..plt
jmp .io_loop
.wait_child:
mov edi, [rsp+4256]
call close wrt ..plt
mov edi, [rsp+4264]
lea rsi, [rsp+136]
xor edx, edx
call waitpid wrt ..plt
test eax, eax
js .w_chk_e
mov eax, [rsp+136]
mov ecx, eax
and ecx, 0x7F
test ecx, ecx
jnz .sig_rc
shr eax, 8
and eax, 0xFF
jmp .done
.w_chk_e:
call __errno_location wrt ..plt
cmp dword [rax], 4
je .wait_child
mov eax, 1
jmp .done
.sig_rc:
lea eax, [rcx+128]
jmp .done
.child:
mov edi, [rsp+4256]
call close wrt ..plt
call setsid wrt ..plt
mov edi, [rsp+4260]
mov esi, TIOCSCTTY
xor edx, edx
call ioctl wrt ..plt
mov edi, [rsp+4260]
xor esi, esi
call dup2 wrt ..plt
mov edi, [rsp+4260]
mov esi, 1
call dup2 wrt ..plt
mov edi, [rsp+4260]
mov esi, 2
call dup2 wrt ..plt
cmp dword [rsp+4260], 2
jle .do_exec
mov edi, [rsp+4260]
call close wrt ..plt
.do_exec:
mov rax, [rsp+4248]
mov rdi, [rax+16]
lea rsi, [rax+16]
call execvp wrt ..plt
mov edi, 127
call _exit wrt ..plt
.err_close_both:
mov edi, [rsp+4260]
call close wrt ..plt
.err_close_m:
mov edi, [rsp+4256]
call close wrt ..plt
.err_exit:
.usage_err:
mov eax, 1
.done:
add rsp, 4376
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret