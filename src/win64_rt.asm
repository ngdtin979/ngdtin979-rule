bits 64
default rel
%include "src/abi.inc"
extern __imp_ExitProcess
extern __imp_GetCommandLineW
extern __imp_CommandLineToArgvW
extern __imp_LocalFree
extern __imp_WideCharToMultiByte
extern __imp_MultiByteToWideChar
extern __imp_GetEnvironmentStringsW
extern __imp_FreeEnvironmentStringsW
extern __imp_GetModuleFileNameA
extern __imp_GetLastError
extern __imp_GetFileAttributesA
extern __imp_GetFileAttributesExA
extern __imp_CreateDirectoryA
extern __imp_MoveFileExA
extern __imp_DeleteFileA
extern __imp_RemoveDirectoryA
extern __imp_FindFirstFileA
extern __imp_FindNextFileA
extern __imp_FindClose
extern __imp_CreateFileA
extern __imp_CreateProcessA
extern __imp_OpenProcess
extern __imp_GetExitCodeProcess
extern __imp_TerminateProcess
extern __imp_WaitForSingleObject
extern __imp_CloseHandle
extern __imp_InitializeCriticalSection
extern __imp_EnterCriticalSection
extern __imp_LeaveCriticalSection
extern __imp_CreateThread
extern __imp_Sleep
extern __imp_GetTickCount64
extern __imp_GetSystemTimeAsFileTime
extern __imp_GetCurrentProcessId
extern __imp_GetStdHandle
extern __imp_GetFileType
extern __imp_GetConsoleMode
extern __imp_SetConsoleMode
extern __imp_WSAStartup
extern __imp_WSAGetLastError
extern __imp_socket
extern __imp_setsockopt
extern __imp_getsockopt
extern __imp_bind
extern __imp_getsockname
extern __imp_listen
extern __imp_accept
extern __imp_recv
extern __imp_send
extern __imp_shutdown
extern __imp_closesocket
extern __imp_htons
extern __imp_ntohs
extern __imp_inet_pton
extern __imp_malloc
extern __imp_calloc
extern __imp_realloc
extern __imp_free
extern __imp_memcpy
extern __imp_memmove
extern __imp_memset
extern __imp_memcmp
extern __imp_strlen
extern __imp_strcmp
extern __imp_strncmp
extern __imp_strchr
extern __imp_strrchr
extern __imp_strstr
extern __imp_getenv
extern __imp_strftime
extern __imp_signal
extern __imp__open
extern __imp__read
extern __imp__write
extern __imp__close
extern __imp__lseeki64
extern __imp__unlink
extern __imp__fullpath
extern __imp__gmtime64_s
extern __imp__errno
extern __imp__isatty
extern __imp___stdio_common_vsprintf
global win64_rt_init
global win64_exit_process
global win64_get_self_exe
global win64_pid_is_alive
global win64_terminate_pid
global win64_spawn_proxy
global win64_exec_child
global win64_set_echo
global malloc
global calloc
global realloc
global free
global memcpy
global memmove
global memset
global memcmp
global memmem
global strlen
global strcmp
global strncmp
global strchr
global strrchr
global strstr
global getenv
global snprintf
global dprintf
global open
global read
global write
global close
global lseek
global access
global stat
global lstat
global unlink
global chmod
global mkdir
global rmdir
global rename
global realpath
global opendir
global readdir
global closedir
global gmtime_r
global strftime
global clock_gettime
global usleep
global getpid
global isatty
global signal
global _exit
global __errno_location
global pthread_mutex_init
global pthread_mutex_lock
global pthread_mutex_unlock
global pthread_attr_init
global pthread_attr_setdetachstate
global pthread_attr_setstacksize
global pthread_attr_destroy
global pthread_create
global socket
global setsockopt
global bind
global getsockname
global listen
global accept
global recv
global send
global shutdown
global closesocket_fd
global htons
global ntohs
global inet_pton
section .bss
g_wsa_data: resb 512
g_win_argc: resd 1
g_win_argv: resq 1
g_win_envp: resq 1
g_old_console_mode: resd 1
g_has_console_mode: resd 1
section .rodata
s_nul_dev: db "NUL", 0
s_wildcard_sfx: db "/*", 0
s_dot_self: db ".", 0
section .text
; void win64_exit_process(int code)
win64_exit_process:
sub rsp, 40
mov ecx, edi
call [rel __imp_ExitProcess]
hlt
; void win64_rt_init(int *out_argc, char ***out_argv, char ***out_envp)
win64_rt_init:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 120
; P=6(48)+F=120+8=176 -> aligned!
; [0..31]=shadow, [32..63]=outgoing args 5..8, [64]=out_argc, [72]=out_argv, [80]=out_envp, [88]=wargc, [96]=wargv, [104]=wenv
mov [rsp+64], rdi
mov [rsp+72], rsi
mov [rsp+80], rdx
mov ecx, 0x0202
lea rdx, [rel g_wsa_data]
call [rel __imp_WSAStartup]
call [rel __imp_GetCommandLineW]
mov rcx, rax
lea rdx, [rsp+88]
call [rel __imp_CommandLineToArgvW]
mov [rsp+96], rax
mov ebx, [rsp+88]
test rax, rax
jnz .wargv_ok
xor ebx, ebx
.wargv_ok:
mov [rel g_win_argc], ebx
mov ecx, ebx
inc ecx
shl rcx, 3
call [rel __imp_malloc]
mov r12, rax
mov [rel g_win_argv], r12
xor r13d, r13d
.arg_l:
cmp r13d, ebx
jge .arg_done
mov rax, [rsp+96]
mov r14, [rax+r13*8]
mov qword [rsp+32], 0
mov dword [rsp+40], 0
mov qword [rsp+48], 0
mov qword [rsp+56], 0
mov ecx, 65001
xor edx, edx
mov r8, r14
mov r9d, -1
call [rel __imp_WideCharToMultiByte]
test eax, eax
jle .arg_empty
mov r15d, eax
mov ecx, r15d
call [rel __imp_malloc]
mov rbp, rax
mov [rsp+32], rbp
mov [rsp+40], r15d
mov qword [rsp+48], 0
mov qword [rsp+56], 0
mov ecx, 65001
xor edx, edx
mov r8, r14
mov r9d, -1
call [rel __imp_WideCharToMultiByte]
mov [r12+r13*8], rbp
jmp .arg_n
.arg_empty:
mov ecx, 1
call [rel __imp_malloc]
mov byte [rax], 0
mov [r12+r13*8], rax
.arg_n:
inc r13d
jmp .arg_l
.arg_done:
mov qword [r12+r13*8], 0
mov rcx, [rsp+96]
test rcx, rcx
jz .do_env
call [rel __imp_LocalFree]
.do_env:
call [rel __imp_GetEnvironmentStringsW]
mov [rsp+104], rax
xor ebx, ebx
test rax, rax
jz .env_alloc
mov r14, rax
.ecnt:
cmp word [r14], 0
je .env_alloc
inc ebx
.eskp:
cmp word [r14], 0
lea r14, [r14+2]
jne .eskp
jmp .ecnt
.env_alloc:
mov ecx, ebx
inc ecx
shl rcx, 3
call [rel __imp_malloc]
mov r12, rax
mov [rel g_win_envp], r12
xor r13d, r13d
mov r14, [rsp+104]
test r14, r14
jz .env_done
.env_l:
cmp word [r14], 0
je .env_done
mov qword [rsp+32], 0
mov dword [rsp+40], 0
mov qword [rsp+48], 0
mov qword [rsp+56], 0
mov ecx, 65001
xor edx, edx
mov r8, r14
mov r9d, -1
call [rel __imp_WideCharToMultiByte]
test eax, eax
jle .env_nxt
mov r15d, eax
mov ecx, r15d
call [rel __imp_malloc]
mov rbp, rax
mov [rsp+32], rbp
mov [rsp+40], r15d
mov qword [rsp+48], 0
mov qword [rsp+56], 0
mov ecx, 65001
xor edx, edx
mov r8, r14
mov r9d, -1
call [rel __imp_WideCharToMultiByte]
mov [r12+r13*8], rbp
inc r13d
.env_nxt:
cmp word [r14], 0
lea r14, [r14+2]
jne .env_nxt
jmp .env_l
.env_done:
mov qword [r12+r13*8], 0
mov rcx, [rsp+104]
test rcx, rcx
jz .ret_out
call [rel __imp_FreeEnvironmentStringsW]
.ret_out:
mov rax, [rsp+64]
test rax, rax
jz .r1
mov ecx, [rel g_win_argc]
mov [rax], ecx
.r1:
mov rax, [rsp+72]
test rax, rax
jz .r2
mov rcx, [rel g_win_argv]
mov [rax], rcx
.r2:
mov rax, [rsp+80]
test rax, rax
jz .done
mov rcx, [rel g_win_envp]
mov [rax], rcx
.done:
add rsp, 120
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; Simple UCRT wrappers (SysV -> MS x64)
malloc:
sub rsp, 40
mov rcx, rdi
call [rel __imp_malloc]
add rsp, 40
ret
calloc:
sub rsp, 40
mov rcx, rdi
mov rdx, rsi
call [rel __imp_calloc]
add rsp, 40
ret
realloc:
sub rsp, 40
mov rcx, rdi
mov rdx, rsi
call [rel __imp_realloc]
add rsp, 40
ret
free:
sub rsp, 40
mov rcx, rdi
call [rel __imp_free]
add rsp, 40
ret
memcpy:
sub rsp, 40
mov rcx, rdi
mov r8, rdx
mov rdx, rsi
call [rel __imp_memcpy]
add rsp, 40
ret
memmove:
sub rsp, 40
mov rcx, rdi
mov r8, rdx
mov rdx, rsi
call [rel __imp_memmove]
add rsp, 40
ret
memset:
sub rsp, 40
mov rcx, rdi
mov r8, rdx
mov edx, esi
call [rel __imp_memset]
add rsp, 40
ret
memcmp:
sub rsp, 40
mov rcx, rdi
mov r8, rdx
mov rdx, rsi
call [rel __imp_memcmp]
add rsp, 40
ret
; void *memmem(const void *hay, size_t haylen, const void *needle, size_t nlen)
memmem:
push rbx
push r12
push r13
push r14
test rcx, rcx
jz .ret_hay
cmp rsi, rcx
jb .none
mov rbx, rdi
mov r12, rsi
sub r12, rcx
inc r12
mov r13, rdx
mov r14, rcx
xor eax, eax
.loop:
cmp rax, r12
jae .none
xor r8d, r8d
.cmp_b:
cmp r8, r14
je .found
lea r9, [rbx+rax]
mov r10b, [r9+r8]
cmp r10b, [r13+r8]
jne .next
inc r8
jmp .cmp_b
.found:
lea rax, [rbx+rax]
jmp .done
.next:
inc rax
jmp .loop
.ret_hay:
mov rax, rdi
jmp .done
.none:
xor eax, eax
.done:
pop r14
pop r13
pop r12
pop rbx
ret
strlen:
sub rsp, 40
mov rcx, rdi
call [rel __imp_strlen]
add rsp, 40
ret
strcmp:
sub rsp, 40
mov rcx, rdi
mov rdx, rsi
call [rel __imp_strcmp]
add rsp, 40
ret
strncmp:
sub rsp, 40
mov rcx, rdi
mov r8, rdx
mov rdx, rsi
call [rel __imp_strncmp]
add rsp, 40
ret
strchr:
sub rsp, 40
mov rcx, rdi
mov edx, esi
call [rel __imp_strchr]
add rsp, 40
ret
strrchr:
sub rsp, 40
mov rcx, rdi
mov edx, esi
call [rel __imp_strrchr]
add rsp, 40
ret
strstr:
sub rsp, 40
mov rcx, rdi
mov rdx, rsi
call [rel __imp_strstr]
add rsp, 40
ret
; const char *getenv(const char *name) -> scan UTF-8 g_win_envp first (case-insensitive on Windows), fallback __imp_getenv
getenv:
push rbx
push rbp
push r12
push r13
sub rsp, 40
test rdi, rdi
jz .null
mov rbx, rdi
mov rcx, rbx
call [rel __imp_strlen]
mov r12, rax
test r12, r12
jz .null
mov r13, [rel g_win_envp]
test r13, r13
jz .crt_env
.ev_l:
mov rbp, [r13]
test rbp, rbp
jz .crt_env
xor ecx, ecx
.ev_cmp:
cmp rcx, r12
je .ev_eq
mov al, [rbp+rcx]
mov dl, [rbx+rcx]
cmp al, 'a'
jb .a_ok
cmp al, 'z'
ja .a_ok
sub al, 32
.a_ok:
cmp dl, 'a'
jb .d_ok
cmp dl, 'z'
ja .d_ok
sub dl, 32
.d_ok:
cmp al, dl
jne .ev_n
inc rcx
jmp .ev_cmp
.ev_eq:
cmp byte [rbp+r12], '='
jne .ev_n
lea rax, [rbp+r12+1]
jmp .done
.ev_n:
add r13, 8
jmp .ev_l
.crt_env:
mov rcx, rbx
call [rel __imp_getenv]
jmp .done
.null:
xor eax, eax
.done:
add rsp, 40
pop r13
pop r12
pop rbp
pop rbx
ret
; internal helper: normalize %ld/%02ld/%lu/%lx -> %lld/%02lld/%llu/%llx into dst
win64_norm_fmt:
xor eax, eax
test rdi, rdi
jz .done
.loop:
mov cl, [rdi]
test cl, cl
jz .done
cmp rsi, 8
jb .done
cmp cl, '%'
jne .copy1
mov [rdx], cl
inc rdi
inc rdx
dec rsi
cmp byte [rdi], '%'
je .copy1
; copy flags/width/precision until alpha or end
.spec:
mov cl, [rdi]
test cl, cl
jz .done
cmp rsi, 6
jb .done
cmp cl, 'l'
je .chk_l
cmp cl, 'd'
je .copy1
cmp cl, 'i'
je .copy1
cmp cl, 'u'
je .copy1
cmp cl, 'x'
je .copy1
cmp cl, 'X'
je .copy1
cmp cl, 's'
je .copy1
cmp cl, 'c'
je .copy1
cmp cl, 'p'
je .copy1
cmp cl, 'z'
je .copy1
mov [rdx], cl
inc rdi
inc rdx
dec rsi
jmp .spec
.chk_l:
mov cl, [rdi+1]
cmp cl, 'l'
je .already_ll
cmp cl, 'd'
je .ins_ll
cmp cl, 'i'
je .ins_ll
cmp cl, 'u'
je .ins_ll
cmp cl, 'x'
je .ins_ll
cmp cl, 'X'
je .ins_ll
jmp .copy1
.already_ll:
mov word [rdx], 'll'
add rdi, 2
add rdx, 2
sub rsi, 2
mov cl, [rdi]
test cl, cl
jz .done
jmp .copy1
.ins_ll:
mov word [rdx], 'll'
inc rdi
add rdx, 2
sub rsi, 2
jmp .copy1
.copy1:
mov cl, [rdi]
test cl, cl
jz .done
mov [rdx], cl
inc rdi
inc rdx
dec rsi
jmp .loop
.done:
mov byte [rdx], 0
ret
; int snprintf(char *dst, size_t cap, const char *fmt, ...)
snprintf:
push rbx
push rbp
push r12
push r13
sub rsp, 1144
; P=4(32)+F=1144+8=1184 (% 16 == 0)
; [0..31]=shadow, [32..47]=args5..6, [48..111]=va_arr(64B), [112..1135]=fmt_buf(1024B)
; caller stack args at [rsp + 1184] -> [1184]=arg4, [1192]=arg5, [1200]=arg6, ...
mov [rsp+48], rcx
mov [rsp+56], r8
mov [rsp+64], r9
mov rax, [rsp+1184]
mov [rsp+72], rax
mov rax, [rsp+1192]
mov [rsp+80], rax
mov rax, [rsp+1200]
mov [rsp+88], rax
mov rax, [rsp+1208]
mov [rsp+96], rax
mov r12, rdi
mov r13, rsi
mov rdi, rdx
lea rdx, [rsp+112]
mov esi, 1024
call win64_norm_fmt
mov ecx, 2
mov rdx, r12
mov r8, r13
lea r9, [rsp+112]
mov qword [rsp+32], 0
lea rax, [rsp+48]
mov [rsp+40], rax
call [rel __imp___stdio_common_vsprintf]
add rsp, 1144
pop r13
pop r12
pop rbp
pop rbx
ret
; int dprintf(int fd, const char *fmt, ...)
dprintf:
push rbx
push rbp
push r12
push r13
push r14
ALLOC_STACK 5280
; P=5(40)+F=5280+8=5328 -> aligned!
; [0..31]=shadow, [32..47]=args5..6, [48..111]=va_arr(64B), [112..1135]=fmt_buf(1024B), [1136..5231]=out_buf(4096B)
; caller stack args at [rsp + 5328] -> [5328]=arg3, [5336]=arg4, ...
mov [rsp+48], rdx
mov [rsp+56], rcx
mov [rsp+64], r8
mov [rsp+72], r9
mov rax, [rsp+5328]
mov [rsp+80], rax
mov rax, [rsp+5336]
mov [rsp+88], rax
mov rax, [rsp+5344]
mov [rsp+96], rax
mov rax, [rsp+5352]
mov [rsp+104], rax
mov ebx, edi
mov rdi, rsi
lea rdx, [rsp+112]
mov esi, 1024
call win64_norm_fmt
mov ecx, 2
lea rdx, [rsp+1136]
mov r8d, 4096
lea r9, [rsp+112]
mov qword [rsp+32], 0
lea rax, [rsp+48]
mov [rsp+40], rax
call [rel __imp___stdio_common_vsprintf]
test eax, eax
jle .done
mov r12d, eax
cmp r12d, 4096
jl .wr_stack
lea rcx, [r12+1]
call [rel __imp_malloc]
test rax, rax
jz .wr_trunc
mov r13, rax
mov ecx, 2
mov rdx, r13
lea r8d, [r12+1]
lea r9, [rsp+112]
mov qword [rsp+32], 0
lea rax, [rsp+48]
mov [rsp+40], rax
call [rel __imp___stdio_common_vsprintf]
mov ecx, ebx
mov rdx, r13
mov r8d, r12d
call [rel __imp__write]
mov r14d, eax
mov rcx, r13
call [rel __imp_free]
mov eax, r14d
jmp .done
.wr_trunc:
mov r12d, 4095
.wr_stack:
mov ecx, ebx
lea rdx, [rsp+1136]
mov r8d, r12d
call [rel __imp__write]
.done:
add rsp, 5280
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; POSIX file I/O mapped to UCRT/Win32
open:
sub rsp, 40
; translate Linux O_CREAT(0x40), O_TRUNC(0x200), O_APPEND(0x400) -> UCRT + O_BINARY(0x8000)
mov rcx, rdi
mov eax, esi
and eax, 3
or eax, 0x8000
test esi, 0x40
jz .no_c
or eax, 0x0100
.no_c:
test esi, 0x200
jz .no_t
or eax, 0x0200
.no_t:
test esi, 0x400
jz .no_a
or eax, 0x0008
.no_a:
mov r8d, edx
test r8d, r8d
jnz .pm_ok
mov r8d, 0x180
.pm_ok:
mov edx, eax
call [rel __imp__open]
add rsp, 40
ret
read:
sub rsp, 40
mov ecx, edi
mov r8d, edx
mov rdx, rsi
call [rel __imp__read]
cdqe
add rsp, 40
ret
write:
sub rsp, 40
mov ecx, edi
mov r8d, edx
mov rdx, rsi
call [rel __imp__write]
cdqe
add rsp, 40
ret
lseek:
sub rsp, 40
mov ecx, edi
mov r8d, edx
mov rdx, rsi
call [rel __imp__lseeki64]
add rsp, 40
ret
close:
sub rsp, 40
test edi, edi
js .bad_close
mov ecx, edi
call [rel __imp__close]
add rsp, 40
ret
.bad_close:
mov eax, -1
add rsp, 40
ret
closesocket_fd:
sub rsp, 40
cmp rdi, -1
je .bad_sock
mov rcx, rdi
call [rel __imp_closesocket]
add rsp, 40
ret
.bad_sock:
mov eax, -1
add rsp, 40
ret
access:
sub rsp, 40
mov rcx, rdi
call [rel __imp_GetFileAttributesA]
cmp eax, -1
je .bad
test esi, 1
jz .ok
test eax, 0x10
jnz .bad
.ok:
xor eax, eax
add rsp, 40
ret
.bad:
mov eax, -1
add rsp, 40
ret
stat:
xor edx, edx
jmp win64_stat_impl
lstat:
mov edx, 1
win64_stat_impl:
push rbx
push r12
push r13
sub rsp, 112
; [0..31]=shadow, [32..67]=WIN32_FILE_ATTRIBUTE_DATA(36B), [72..87]=clean_buf ptr if trimmed
mov rbx, rsi
mov r13d, edx
test rdi, rdi
jz .fail
test rbx, rbx
jz .fail
mov rcx, rdi
call [rel __imp_strlen]
mov r12, rax
lea rcx, [r12+1]
call [rel __imp_malloc]
mov r10, rax
test rax, rax
jz .fail
mov [rsp+72], r10
mov rcx, r10
mov rdx, rdi
lea r8, [r12+1]
call [rel __imp_memcpy]
mov r10, [rsp+72]
; strip trailing '/' or '\' unless root "C:/" or "/"
.strip:
cmp r12, 1
jle .query
cmp r12, 3
jne .chk_sep
cmp byte [r10+1], ':'
je .query
.chk_sep:
mov al, [r10+r12-1]
cmp al, '/'
je .dec_s
cmp al, 92
jne .query
.dec_s:
mov byte [r10+r12-1], 0
dec r12
jmp .strip
.query:
mov rcx, r10
xor edx, edx
lea r8, [rsp+32]
call [rel __imp_GetFileAttributesExA]
mov r12d, eax
mov rcx, [rsp+72]
call [rel __imp_free]
test r12d, r12d
jz .fail
mov rcx, rbx
xor edx, edx
mov r8d, STAT_SIZE
call [rel __imp_memset]
mov eax, [rsp+32]
test r13d, r13d
jz .norm_mode
test eax, 0x400
jz .norm_mode
mov edx, 0xA1FF
jmp .mode_ok
.norm_mode:
mov edx, S_IFREG | 0x1A4
test eax, 0x10
jz .mode_ok
mov edx, S_IFDIR | 0x1ED
.mode_ok:
mov [rbx+STAT_OFF_MODE], edx
mov eax, [rsp+32+28]
shl rax, 32
mov edx, [rsp+32+32]
or rax, rdx
mov [rbx+STAT_OFF_SIZE], rax
; ftLastWriteTime at [rsp+32+20] (two DWORDs: low at +20, high at +24)
mov eax, [rsp+32+24]
shl rax, 32
mov edx, [rsp+32+20]
or rax, rdx
mov rcx, 116444736000000000
sub rax, rcx
jns .pos_t
xor eax, eax
jmp .t_ok
.pos_t:
xor edx, edx
mov rcx, 10000000
div rcx
.t_ok:
mov [rbx+STAT_OFF_MTIME], rax
xor eax, eax
jmp .done
.fail:
mov eax, -1
.done:
add rsp, 112
pop r13
pop r12
pop rbx
ret
unlink:
push rbx
sub rsp, 32
mov rbx, rdi
mov rcx, rbx
call [rel __imp_DeleteFileA]
test eax, eax
jnz .u_ok
mov rcx, rbx
call [rel __imp_GetFileAttributesA]
cmp eax, -1
je .u_fail
and eax, 0x410
cmp eax, 0x410
jne .u_fail
mov rcx, rbx
call [rel __imp_RemoveDirectoryA]
test eax, eax
jz .u_fail
.u_ok:
xor eax, eax
add rsp, 32
pop rbx
ret
.u_fail:
mov eax, -1
add rsp, 32
pop rbx
ret
chmod:
xor eax, eax
ret
mkdir:
sub rsp, 40
mov rcx, rdi
xor edx, edx
call [rel __imp_CreateDirectoryA]
test eax, eax
jz .fail
xor eax, eax
add rsp, 40
ret
.fail:
call [rel __imp__errno]
mov dword [rax], 17
mov eax, -1
add rsp, 40
ret
rmdir:
sub rsp, 40
mov rcx, rdi
call [rel __imp_RemoveDirectoryA]
test eax, eax
jz .fail
xor eax, eax
add rsp, 40
ret
.fail:
mov eax, -1
add rsp, 40
ret
rename:
sub rsp, 40
mov rcx, rdi
mov rdx, rsi
mov r8d, 9
call [rel __imp_MoveFileExA]
test eax, eax
jz .fail
xor eax, eax
add rsp, 40
ret
.fail:
mov eax, -1
add rsp, 40
ret
realpath:
sub rsp, 40
mov rax, rdi
mov rcx, rsi
mov rdx, rax
mov r8d, 4096
call [rel __imp__fullpath]
add rsp, 40
ret
; Directory emulation: struct win_dir { HANDLE hFind(8), int first_pending(4), WIN32_FIND_DATAA fd(320), uint8_t dirent[280] } -> 624B
opendir:
push rbx
push rbp
push r12
push r13
sub rsp, 40
; P=4(32)+F=40+8=80 -> aligned!
test rdi, rdi
jz .fail
mov rbx, rdi
mov ecx, 624
call [rel __imp_calloc]
test rax, rax
jz .fail
mov r12, rax
mov rcx, rbx
call [rel __imp_strlen]
mov r13, rax
lea rcx, [r13+8]
call [rel __imp_malloc]
test rax, rax
jz .free_d
mov rbp, rax
mov rcx, rbp
mov rdx, rbx
lea r8, [r13+1]
call [rel __imp_memcpy]
test r13, r13
jz .app_star
mov al, [rbp+r13-1]
cmp al, '/'
je .app_star
cmp al, 92
je .app_star
mov byte [rbp+r13], '/'
inc r13
.app_star:
mov byte [rbp+r13], '*'
mov byte [rbp+r13+1], 0
mov rcx, rbp
lea rdx, [r12+16]
call [rel __imp_FindFirstFileA]
mov r13, rax
mov rcx, rbp
call [rel __imp_free]
cmp r13, -1
je .free_d
mov [r12], r13
mov dword [r12+8], 1
mov rax, r12
jmp .done
.free_d:
mov rcx, r12
call [rel __imp_free]
.fail:
xor eax, eax
.done:
add rsp, 40
pop r13
pop r12
pop rbp
pop rbx
ret
readdir:
push rbx
sub rsp, 32
mov rbx, rdi
test rbx, rbx
jz .eof
cmp dword [rbx+8], 0
je .next
mov dword [rbx+8], 0
jmp .fill
.next:
mov rcx, [rbx]
lea rdx, [rbx+16]
call [rel __imp_FindNextFileA]
test eax, eax
jz .eof
.fill:
; WIN32_FIND_DATAA at [rbx+16]: attr at +0, cFileName at +44
mov edx, DT_REG
mov eax, [rbx+16]
test eax, 0x10
jz .t_ok
mov edx, DT_DIR
.t_ok:
lea rcx, [rbx+336]
mov [rcx+DIRENT_OFF_DTYPE], dl
lea rcx, [rcx+DIRENT_OFF_NAME]
lea rdx, [rbx+16+44]
mov r8d, 260
call [rel __imp_memcpy]
lea rax, [rbx+336]
jmp .done
.eof:
xor eax, eax
.done:
add rsp, 32
pop rbx
ret
closedir:
push rbx
sub rsp, 32
mov rbx, rdi
test rbx, rbx
jz .done
mov rcx, [rbx]
cmp rcx, -1
je .fr
call [rel __imp_FindClose]
.fr:
mov rcx, rbx
call [rel __imp_free]
.done:
xor eax, eax
add rsp, 32
pop rbx
ret
gmtime_r:
push rbx
sub rsp, 32
mov rbx, rsi
mov rcx, rsi
mov rdx, rdi
call [rel __imp__gmtime64_s]
test eax, eax
mov rax, rbx
jz .gm_ok
xor eax, eax
.gm_ok:
add rsp, 32
pop rbx
ret
strftime:
sub rsp, 40
mov r8, rdx
mov r9, rcx
mov rdx, rsi
mov rcx, rdi
call [rel __imp_strftime]
add rsp, 40
ret
clock_gettime:
push rbx
sub rsp, 48
mov rbx, rsi
test rbx, rbx
jz .ret0
cmp edi, CLOCK_MONOTONIC
jne .rt
call [rel __imp_GetTickCount64]
xor edx, edx
mov rcx, 1000
div rcx
mov [rbx], rax
imul rdx, rdx, 1000000
mov [rbx+8], rdx
jmp .ret0
.rt:
lea rcx, [rsp+32]
call [rel __imp_GetSystemTimeAsFileTime]
mov eax, [rsp+36]
shl rax, 32
mov edx, [rsp+32]
or rax, rdx
mov rcx, 116444736000000000
sub rax, rcx
jns .pos
xor eax, eax
xor edx, edx
jmp .st
.pos:
xor edx, edx
mov rcx, 10000000
div rcx
imul rdx, rdx, 100
.st:
mov [rbx], rax
mov [rbx+8], rdx
.ret0:
xor eax, eax
add rsp, 48
pop rbx
ret
usleep:
sub rsp, 40
mov rax, rdi
xor edx, edx
mov rcx, 1000
div rcx
test rax, rax
jnz .sl
test rdi, rdi
jz .sl
mov eax, 1
.sl:
mov rcx, rax
call [rel __imp_Sleep]
xor eax, eax
add rsp, 40
ret
getpid:
sub rsp, 40
call [rel __imp_GetCurrentProcessId]
add rsp, 40
ret
isatty:
sub rsp, 40
mov ecx, edi
call [rel __imp__isatty]
test eax, eax
setnz al
movzx eax, al
add rsp, 40
ret
signal:
xor eax, eax
ret
_exit:
sub rsp, 40
mov ecx, edi
call [rel __imp_ExitProcess]
hlt
__errno_location:
sub rsp, 40
call [rel __imp__errno]
add rsp, 40
ret
; Pthreads mapped to Win32 CRITICAL_SECTION (40B) + CreateThread
pthread_mutex_init:
sub rsp, 40
mov rcx, rdi
call [rel __imp_InitializeCriticalSection]
xor eax, eax
add rsp, 40
ret
pthread_mutex_lock:
sub rsp, 40
mov rcx, rdi
call [rel __imp_EnterCriticalSection]
xor eax, eax
add rsp, 40
ret
pthread_mutex_unlock:
sub rsp, 40
mov rcx, rdi
call [rel __imp_LeaveCriticalSection]
xor eax, eax
add rsp, 40
ret
pthread_attr_init:
test rdi, rdi
jz .pa_ok
mov qword [rdi], 0
.pa_ok:
xor eax, eax
ret
pthread_attr_setdetachstate:
xor eax, eax
ret
pthread_attr_setstacksize:
test rdi, rdi
jz .done
mov [rdi], rsi
.done:
xor eax, eax
ret
pthread_attr_destroy:
xor eax, eax
ret
; DWORD WINAPI win64_thread_proc(LPVOID ctx) -> ctx[0]=fn, ctx[8]=arg
win64_thread_proc:
push rbx
push rbp
push rdi
push rsi
push r12
push r13
push r14
push r15
sub rsp, 40
mov rbx, rcx
mov r12, [rbx]
mov r13, [rbx+8]
mov rcx, rbx
call [rel __imp_free]
mov rdi, r13
call r12
xor eax, eax
add rsp, 40
pop r15
pop r14
pop r13
pop r12
pop rsi
pop rdi
pop rbp
pop rbx
ret
pthread_create:
push rbx
push rbp
push r12
push r13
sub rsp, 56
; P=4(32)+F=56+8=96 -> aligned!
mov rbx, rdi
mov rbp, rsi
mov r12, rdx
mov r13, rcx
mov ecx, 16
call [rel __imp_malloc]
test rax, rax
jz .fail
mov [rax], r12
mov [rax+8], r13
xor r8d, r8d
test rbp, rbp
jz .stk_ok
mov r8, [rbp]
.stk_ok:
xor ecx, ecx
mov rdx, r8
lea r8, [rel win64_thread_proc]
mov r9, rax
mov dword [rsp+32], 0
lea r10, [rsp+48]
mov [rsp+40], r10
mov r12, rax
call [rel __imp_CreateThread]
test rax, rax
jnz .ok
mov rcx, r12
call [rel __imp_free]
.fail:
mov eax, 1
jmp .done
.ok:
test rbx, rbx
jz .cls
mov [rbx], rax
.cls:
mov rcx, rax
call [rel __imp_CloseHandle]
xor eax, eax
.done:
add rsp, 56
pop r13
pop r12
pop rbp
pop rbx
ret
; Winsock2 wrappers
socket:
sub rsp, 40
mov ecx, edi
mov r8d, edx
mov edx, esi
call [rel __imp_socket]
add rsp, 40
ret
setsockopt:
push rbx
sub rsp, 48
; orig SysV: rdi=fd, esi=level, edx=optname, rcx=optval, r8d=optlen
mov r10, rcx
mov rcx, rdi
mov eax, esi
cmp eax, 1
jne .lvl_ok
mov eax, 0xFFFF
.lvl_ok:
mov ebx, edx
cmp eax, 0xFFFF
jne .opt_ok
cmp ebx, 2
jne .opt_ok
mov ebx, -5
.opt_ok:
mov edx, eax
mov r9, r10
mov [rsp+32], r8d
mov r8d, ebx
call [rel __imp_setsockopt]
add rsp, 48
pop rbx
ret
bind:
sub rsp, 40
mov rcx, rdi
mov r8d, edx
mov rdx, rsi
call [rel __imp_bind]
add rsp, 40
ret
getsockname:
sub rsp, 40
mov rcx, rdi
mov r8, rdx
mov rdx, rsi
call [rel __imp_getsockname]
add rsp, 40
ret
listen:
sub rsp, 40
mov rcx, rdi
mov edx, esi
call [rel __imp_listen]
add rsp, 40
ret
accept:
sub rsp, 40
mov rcx, rdi
mov r8, rdx
mov rdx, rsi
call [rel __imp_accept]
cmp rax, -1
jne .done
call [rel __imp_WSAGetLastError]
cmp eax, 10004
jne .neg
call [rel __imp__errno]
mov dword [rax], 4
.neg:
mov rax, -1
.done:
add rsp, 40
ret
recv:
sub rsp, 40
mov r9d, ecx
mov rcx, rdi
mov r8d, edx
mov rdx, rsi
call [rel __imp_recv]
cmp eax, -1
jne .ok
call [rel __imp_WSAGetLastError]
cmp eax, 10004
jne .neg
call [rel __imp__errno]
mov dword [rax], 4
.neg:
mov rax, -1
jmp .done
.ok:
cdqe
.done:
add rsp, 40
ret
send:
sub rsp, 40
mov r9d, ecx
mov rcx, rdi
mov r8d, edx
mov rdx, rsi
call [rel __imp_send]
cmp eax, -1
jne .ok
mov rax, -1
jmp .done
.ok:
cdqe
.done:
add rsp, 40
ret
shutdown:
sub rsp, 40
mov rcx, rdi
mov edx, esi
call [rel __imp_shutdown]
add rsp, 40
ret
htons:
sub rsp, 40
mov ecx, edi
call [rel __imp_htons]
add rsp, 40
ret
ntohs:
sub rsp, 40
mov ecx, edi
call [rel __imp_ntohs]
add rsp, 40
ret
inet_pton:
sub rsp, 40
mov rcx, rdi
mov r8, rdx
mov rdx, rsi
call [rel __imp_inet_pton]
add rsp, 40
ret
; Win64 process/console helpers for cli.asm & main.asm
win64_get_self_exe:
sub rsp, 40
mov rdx, rdi
mov r8d, esi
xor ecx, ecx
call [rel __imp_GetModuleFileNameA]
add rsp, 40
ret
win64_pid_is_alive:
push rbx
sub rsp, 48
test rdi, rdi
jle .no
mov ecx, 0x1000
xor edx, edx
mov r8d, edi
call [rel __imp_OpenProcess]
test rax, rax
jz .no
mov rbx, rax
mov rcx, rbx
lea rdx, [rsp+36]
call [rel __imp_GetExitCodeProcess]
mov r8d, eax
mov rcx, rbx
call [rel __imp_CloseHandle]
test r8d, r8d
jz .no
cmp dword [rsp+36], 259
jne .no
mov eax, 1
jmp .done
.no:
xor eax, eax
.done:
add rsp, 48
pop rbx
ret
win64_terminate_pid:
push rbx
sub rsp, 32
test rdi, rdi
jle .done
mov ecx, 1
xor edx, edx
mov r8d, edi
call [rel __imp_OpenProcess]
test rax, rax
jz .done
mov rbx, rax
mov rcx, rbx
xor edx, edx
call [rel __imp_TerminateProcess]
mov rcx, rbx
call [rel __imp_CloseHandle]
.done:
add rsp, 32
pop rbx
ret
; helper: build Win32 command line from NULL-terminated char **argv -> malloc'd string
win64_build_cmdline:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 40
mov r12, rdi
xor r13d, r13d
xor ebx, ebx
.cnt:
mov rax, [r12+rbx*8]
test rax, rax
jz .alloc
mov rcx, rax
call [rel __imp_strlen]
lea r13, [r13+rax*2+6]
inc ebx
jmp .cnt
.alloc:
lea rcx, [r13+16]
call [rel __imp_malloc]
test rax, rax
jz .done
mov r14, rax
mov r15, rax
xor ebx, ebx
.arg:
mov rbp, [r12+rbx*8]
test rbp, rbp
jz .term
test ebx, ebx
jz .no_sp
mov byte [r15], ' '
inc r15
.no_sp:
mov byte [r15], 34
inc r15
xor ecx, ecx
.ch:
mov al, [rbp]
test al, al
jz .end_q_bs
cmp al, 92
jne .not_bs
inc ecx
inc rbp
jmp .ch
.not_bs:
cmp al, 34
jne .emit_bs_norm
; emit 2*ecx + 1 backslashes then '"'
add ecx, ecx
inc ecx
.bs_q_loop:
test ecx, ecx
jz .emit_q_ch
mov byte [r15], 92
inc r15
dec ecx
jmp .bs_q_loop
.emit_q_ch:
mov byte [r15], 34
inc r15
inc rbp
jmp .ch
.emit_bs_norm:
test ecx, ecx
jz .cp_ch
mov byte [r15], 92
inc r15
dec ecx
jmp .emit_bs_norm
.cp_ch:
mov [r15], al
inc r15
inc rbp
jmp .ch
.end_q_bs:
add ecx, ecx
.end_bs_loop:
test ecx, ecx
jz .end_q
mov byte [r15], 92
inc r15
dec ecx
jmp .end_bs_loop
.end_q:
mov byte [r15], 34
inc r15
inc ebx
jmp .arg
.term:
mov byte [r15], 0
mov rax, r14
.done:
add rsp, 40
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; helper: build flat NUL-separated env block from char **envp -> malloc'd string (NULL if empty)
win64_build_envblock:
push rbx
push rbp
push r12
push r13
push r14
sub rsp, 40
test rdi, rdi
jz .ret_null
mov r12, rdi
xor r13d, r13d
xor ebx, ebx
.cnt:
mov rax, [r12+rbx*8]
test rax, rax
jz .alloc
mov rcx, rax
call [rel __imp_strlen]
lea r13, [r13+rax+1]
inc ebx
jmp .cnt
.alloc:
lea rcx, [r13+4]
call [rel __imp_malloc]
test rax, rax
jz .ret_null
mov r14, rax
mov rbp, rax
xor ebx, ebx
.cp_l:
mov rax, [r12+rbx*8]
test rax, rax
jz .term
mov rcx, rax
mov r15, rax
call [rel __imp_strlen]
mov r8, rax
inc r8
mov rcx, rbp
mov rdx, r15
mov r13, r8
call [rel __imp_memcpy]
add rbp, r13
inc ebx
jmp .cp_l
.term:
mov byte [rbp], 0
mov byte [rbp+1], 0
mov rax, r14
jmp .done
.ret_null:
xor eax, eax
.done:
add rsp, 40
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; int64_t win64_spawn_proxy(const char *self_exe, char **argv, const char *log_file)
win64_spawn_proxy:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 264
; P=6(48)+F=264+8=320 -> aligned!
; [0..79]=outgoing args (5..10 at +32..+72), [80..183]=STARTUPINFOA(104), [184..207]=PROCESS_INFO(24),
; [208..231]=SECURITY_ATTR(24), [232]=hLog, [240]=hNul, [248]=cmdline, [256]=self_exe
mov [rsp+256], rdi
mov r12, rsi
mov r13, rdx
mov dword [rsp+208], 24
mov qword [rsp+216], 0
mov dword [rsp+224], 1
; open log file (FILE_APPEND_DATA | SYNCHRONIZE = 0x00100004, share RW=3, OPEN_ALWAYS=4)
mov rcx, r13
mov edx, 0x00100004
mov r8d, 3
lea r9, [rsp+208]
mov dword [rsp+32], 4
mov dword [rsp+40], 0x80
mov qword [rsp+48], 0
call [rel __imp_CreateFileA]
cmp rax, -1
je .fail0
mov [rsp+232], rax
; open NUL
lea rcx, [rel s_nul_dev]
mov edx, 0x80000000
mov r8d, 3
lea r9, [rsp+208]
mov dword [rsp+32], 3
mov dword [rsp+40], 0x80
mov qword [rsp+48], 0
call [rel __imp_CreateFileA]
mov [rsp+240], rax
mov rdi, r12
call win64_build_cmdline
test rax, rax
jz .cls_files
mov [rsp+248], rax
lea rcx, [rsp+80]
xor edx, edx
mov r8d, 104
call [rel __imp_memset]
mov dword [rsp+80], 104
mov dword [rsp+80+60], 0x100
mov rax, [rsp+240]
mov [rsp+80+80], rax
mov rax, [rsp+232]
mov [rsp+80+88], rax
mov [rsp+80+96], rax
lea rcx, [rsp+184]
xor edx, edx
mov r8d, 24
call [rel __imp_memset]
mov rcx, [rsp+256]
mov rdx, [rsp+248]
xor r8d, r8d
xor r9d, r9d
mov dword [rsp+32], 1
mov dword [rsp+40], 0x08000000
mov qword [rsp+48], 0
mov qword [rsp+56], 0
lea rax, [rsp+80]
mov [rsp+64], rax
lea rax, [rsp+184]
mov [rsp+72], rax
call [rel __imp_CreateProcessA]
mov r14d, eax
mov rcx, [rsp+248]
call [rel __imp_free]
xor ebx, ebx
test r14d, r14d
jz .cls_files
mov ebx, [rsp+184+16]
mov rcx, [rsp+184]
call [rel __imp_CloseHandle]
mov rcx, [rsp+184+8]
call [rel __imp_CloseHandle]
.cls_files:
mov rcx, [rsp+232]
call [rel __imp_CloseHandle]
mov rcx, [rsp+240]
cmp rcx, -1
je .ret_pid
call [rel __imp_CloseHandle]
.ret_pid:
mov eax, ebx
jmp .done
.fail0:
xor eax, eax
.done:
add rsp, 264
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; int win64_exec_child(const char *exe, char **argv, char **envp)
win64_exec_child:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 232
; [0..79]=outgoing args, [80..183]=STARTUPINFOA, [184..207]=PROCESS_INFO, [208]=exe, [216]=cmdline, [224]=envblock
mov [rsp+208], rdi
mov r12, rsi
mov r13, rdx
mov rdi, r12
call win64_build_cmdline
test rax, rax
jz .fail1
mov [rsp+216], rax
mov rdi, r13
call win64_build_envblock
mov [rsp+224], rax
lea rcx, [rsp+80]
xor edx, edx
mov r8d, 104
call [rel __imp_memset]
mov dword [rsp+80], 104
lea rcx, [rsp+184]
xor edx, edx
mov r8d, 24
call [rel __imp_memset]
mov rcx, [rsp+208]
mov rdx, [rsp+216]
xor r8d, r8d
xor r9d, r9d
mov dword [rsp+32], 1
mov dword [rsp+40], 0
mov rax, [rsp+224]
mov [rsp+48], rax
mov qword [rsp+56], 0
lea rax, [rsp+80]
mov [rsp+64], rax
lea rax, [rsp+184]
mov [rsp+72], rax
call [rel __imp_CreateProcessA]
mov r14d, eax
mov rcx, [rsp+216]
call [rel __imp_free]
mov rcx, [rsp+224]
test rcx, rcx
jz .chk_cp
call [rel __imp_free]
.chk_cp:
test r14d, r14d
jz .fail1
mov rcx, [rsp+184]
mov edx, -1
call [rel __imp_WaitForSingleObject]
mov dword [rsp+208], 1
mov rcx, [rsp+184]
lea rdx, [rsp+208]
call [rel __imp_GetExitCodeProcess]
mov rcx, [rsp+184]
call [rel __imp_CloseHandle]
mov rcx, [rsp+184+8]
call [rel __imp_CloseHandle]
mov eax, [rsp+208]
jmp .done
.fail1:
mov eax, 1
.done:
add rsp, 232
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; int win64_set_echo(int enable)
win64_set_echo:
push rbx
push rbp
sub rsp, 40
mov ebp, edi
mov ecx, -10
call [rel __imp_GetStdHandle]
cmp rax, -1
je .fail
mov rbx, rax
mov rcx, rbx
lea rdx, [rsp+32]
call [rel __imp_GetConsoleMode]
test eax, eax
jz .fail
mov edx, [rsp+32]
test ebp, ebp
jz .off
or edx, 4
jmp .set
.off:
and edx, ~4
.set:
mov rcx, rbx
call [rel __imp_SetConsoleMode]
mov eax, 1
jmp .done
.fail:
xor eax, eax
.done:
add rsp, 40
pop rbp
pop rbx
ret