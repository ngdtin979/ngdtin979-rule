bits 64
default rel
%include "src/abi.inc"
extern malloc
extern realloc
extern free
extern memcpy
extern memmove
extern memset
extern strlen
extern strcmp
extern getenv
extern getpid
extern open
extern read
extern write
extern close
extern lseek
extern rename
extern chmod
extern stat
extern lstat
extern mkdir
extern opendir
extern readdir
extern closedir
extern unlink
extern rmdir
extern access
extern __errno_location
extern clock_gettime
extern usleep
extern dprintf
extern snprintf
global sb_init
global sb_free
global sb_reset
global sb_reserve
global sb_append
global sb_append_cstr
global sb_append_char
global sb_append_i64
global sb_append_u64_hex
global cstr_dup
global cstr_ndup
global cstr_eq
global cstr_ieq
global cstr_starts_with
global cstr_istarts_with
global cstr_ends_with
global cstr_contains_ci
global cstr_trim_inplace
global cstr_lower_inplace
global glob_match_case
global url_decode_str
global parse_i64_strict
global parse_i64_clamped
global get_home_dir
global path_join
global mkdir_p
global file_stat
global is_regular_file
global is_directory
global is_real_directory
global is_executable_file
global read_file_all
global read_file_tail
global write_text_atomic
global remove_tree_rf
global get_realtime_sec
global get_monotonic_ms
%ifndef WIN64
global closesocket_fd
%endif
section .rodata
fallback_home: db "/tmp", 0
fmt_tmp_path: db "%s.tmp.%d.%lx", 0
fmt_i64: db "%ld", 0
section .bss
align 8
g_tmp_seq: resq 1
section .text
; void sb_init(strbuf *sb, size_t initial_cap)
sb_init:
push rbx
push r12
sub rsp, 8
mov rbx, rdi
mov r12, rsi
cmp r12, 256
jae .cap_ok
mov r12, 256
.cap_ok:
mov rdi, r12
call malloc wrt ..plt
test rax, rax
jz .fail
mov [rbx+SB_DATA], rax
mov qword [rbx+SB_LEN], 0
mov [rbx+SB_CAP], r12
mov byte [rax], 0
mov eax, 1
jmp .done
.fail:
mov qword [rbx+SB_DATA], 0
mov qword [rbx+SB_LEN], 0
mov qword [rbx+SB_CAP], 0
xor eax, eax
.done:
add rsp, 8
pop r12
pop rbx
ret
; void sb_free(strbuf *sb)
sb_free:
push rbx
mov rbx, rdi
mov rdi, [rbx+SB_DATA]
test rdi, rdi
jz .skip_free
call free wrt ..plt
.skip_free:
mov qword [rbx+SB_DATA], 0
mov qword [rbx+SB_LEN], 0
mov qword [rbx+SB_CAP], 0
pop rbx
ret
; void sb_reset(strbuf *sb)
sb_reset:
mov qword [rdi+SB_LEN], 0
mov rax, [rdi+SB_DATA]
test rax, rax
jz .done
mov byte [rax], 0
.done:
ret
; int sb_reserve(strbuf *sb, size_t extra)
sb_reserve:
push rbx
push r12
push r13
mov rbx, rdi
mov r13, rsi
mov rax, 0x4000000000000000
cmp r13, rax
jae .fail
mov rax, [rbx+SB_LEN]
add rax, r13
jc .fail
inc rax
jz .fail
mov rcx, 0x4000000000000000
cmp rax, rcx
ja .fail
mov r12, [rbx+SB_CAP]
cmp rax, r12
jbe .ok
test r12, r12
jnz .grow
mov r12, 256
.grow:
cmp r12, rax
jae .do_realloc
shl r12, 1
jmp .grow
.do_realloc:
mov rdi, [rbx+SB_DATA]
mov rsi, r12
call realloc wrt ..plt
test rax, rax
jz .fail
mov [rbx+SB_DATA], rax
mov [rbx+SB_CAP], r12
.ok:
mov eax, 1
jmp .done
.fail:
xor eax, eax
.done:
pop r13
pop r12
pop rbx
ret
; int sb_append(strbuf *sb, const void *data, size_t len)
sb_append:
push rbx
push r12
push r13
mov rbx, rdi
mov r12, rsi
mov r13, rdx
test r13, r13
jz .done_ok
mov rdi, rbx
mov rsi, r13
call sb_reserve
test eax, eax
jz .fail
mov rdi, [rbx+SB_DATA]
add rdi, [rbx+SB_LEN]
mov rsi, r12
mov rdx, r13
call memcpy wrt ..plt
mov rax, [rbx+SB_LEN]
add rax, r13
mov [rbx+SB_LEN], rax
mov rcx, [rbx+SB_DATA]
mov byte [rcx+rax], 0
.done_ok:
mov eax, 1
jmp .ret
.fail:
xor eax, eax
.ret:
pop r13
pop r12
pop rbx
ret
; int sb_append_cstr(strbuf *sb, const char *s)
sb_append_cstr:
push rbx
push r12
sub rsp, 8
mov rbx, rdi
mov r12, rsi
test r12, r12
jz .ok
mov rdi, r12
call strlen wrt ..plt
mov rdi, rbx
mov rsi, r12
mov rdx, rax
call sb_append
jmp .ret
.ok:
mov eax, 1
.ret:
add rsp, 8
pop r12
pop rbx
ret
; int sb_append_char(strbuf *sb, int ch)
sb_append_char:
push rbx
push r12
sub rsp, 8
mov rbx, rdi
mov r12b, sil
mov rdi, rbx
mov esi, 1
call sb_reserve
test eax, eax
jz .fail
mov rax, [rbx+SB_DATA]
mov rcx, [rbx+SB_LEN]
mov [rax+rcx], r12b
inc rcx
mov [rbx+SB_LEN], rcx
mov byte [rax+rcx], 0
mov eax, 1
jmp .done
.fail:
xor eax, eax
.done:
add rsp, 8
pop r12
pop rbx
ret
; int sb_append_i64(strbuf *sb, int64_t val)
sb_append_i64:
push rbx
sub rsp, 32
mov rbx, rdi
mov rax, rsi
lea r8, [rsp+31]
mov byte [r8], 0
xor r9d, r9d
test rax, rax
jns .pos
mov r9d, 1
neg rax
.pos:
mov rcx, 10
.loop:
xor edx, edx
div rcx
add dl, '0'
dec r8
mov [r8], dl
test rax, rax
jnz .loop
test r9d, r9d
jz .app
dec r8
mov byte [r8], '-'
.app:
mov rdi, rbx
mov rsi, r8
call sb_append_cstr
add rsp, 32
pop rbx
ret
; int sb_append_u64_hex(strbuf *sb, uint64_t val)
sb_append_u64_hex:
push rbx
sub rsp, 32
mov rbx, rdi
mov rax, rsi
lea r8, [rsp+31]
mov byte [r8], 0
.loop:
mov rdx, rax
and edx, 0x0f
cmp dl, 10
jl .dec
add dl, ('a' - 10)
jmp .store
.dec:
add dl, '0'
.store:
dec r8
mov [r8], dl
shr rax, 4
jnz .loop
mov rdi, rbx
mov rsi, r8
call sb_append_cstr
add rsp, 32
pop rbx
ret
; char *cstr_ndup(const char *s, size_t len)
cstr_ndup:
push rbx
push r12
push r13
mov rbx, rdi
mov r12, rsi
mov rax, 0x4000000000000000
cmp r12, rax
jae .done_null
lea rdi, [r12+1]
call malloc wrt ..plt
test rax, rax
jz .done
mov r13, rax
test r12, r12
jz .term
mov rdi, r13
mov rsi, rbx
mov rdx, r12
call memcpy wrt ..plt
.term:
mov byte [r13+r12], 0
mov rax, r13
.done:
pop r13
pop r12
pop rbx
ret
.done_null:
xor eax, eax
jmp .done
; char *cstr_dup(const char *s)
cstr_dup:
push rbx
mov rbx, rdi
test rbx, rbx
jz .null
call strlen wrt ..plt
mov rdi, rbx
mov rsi, rax
call cstr_ndup
jmp .done
.null:
xor eax, eax
.done:
pop rbx
ret
; int cstr_eq(const char *a, const char *b)
cstr_eq:
test rdi, rdi
jz .null_chk
test rsi, rsi
jz .ret0
sub rsp, 8
call strcmp wrt ..plt
add rsp, 8
test eax, eax
sete al
movzx eax, al
ret
.null_chk:
test rsi, rsi
sete al
movzx eax, al
ret
.ret0:
xor eax, eax
ret
; int cstr_ieq(const char *a, const char *b)
cstr_ieq:
test rdi, rdi
jz .ret0
test rsi, rsi
jz .ret0
.loop:
mov al, [rdi]
mov cl, [rsi]
cmp al, 'A'
jb .a_ok
cmp al, 'Z'
ja .a_ok
add al, 32
.a_ok:
cmp cl, 'A'
jb .c_ok
cmp cl, 'Z'
ja .c_ok
add cl, 32
.c_ok:
cmp al, cl
jne .ret0
test al, al
jz .ret1
inc rdi
inc rsi
jmp .loop
.ret1:
mov eax, 1
ret
.ret0:
xor eax, eax
ret
; int cstr_starts_with(const char *s, const char *prefix)
cstr_starts_with:
test rdi, rdi
jz .ret0
test rsi, rsi
jz .ret0
.loop:
mov al, [rsi]
test al, al
jz .ret1
cmp al, [rdi]
jne .ret0
inc rdi
inc rsi
jmp .loop
.ret1:
mov eax, 1
ret
.ret0:
xor eax, eax
ret
; int cstr_istarts_with(const char *s, const char *prefix)
cstr_istarts_with:
test rdi, rdi
jz .ret0
test rsi, rsi
jz .ret0
.loop:
mov cl, [rsi]
test cl, cl
jz .ret1
mov al, [rdi]
cmp al, 'A'
jb .a_ok
cmp al, 'Z'
ja .a_ok
add al, 32
.a_ok:
cmp cl, 'A'
jb .c_ok
cmp cl, 'Z'
ja .c_ok
add cl, 32
.c_ok:
cmp al, cl
jne .ret0
inc rdi
inc rsi
jmp .loop
.ret1:
mov eax, 1
ret
.ret0:
xor eax, eax
ret
; int cstr_ends_with(const char *s, const char *suffix)
cstr_ends_with:
push rbx
push r12
push r13
mov rbx, rdi
mov r12, rsi
test rbx, rbx
jz .ret0
test r12, r12
jz .ret0
mov rdi, rbx
call strlen wrt ..plt
mov r13, rax
mov rdi, r12
call strlen wrt ..plt
cmp r13, rax
jb .ret0
sub r13, rax
lea rdi, [rbx+r13]
mov rsi, r12
call strcmp wrt ..plt
test eax, eax
sete al
movzx eax, al
jmp .done
.ret0:
xor eax, eax
.done:
pop r13
pop r12
pop rbx
ret
; int cstr_contains_ci(const char *hay, const char *needle)
cstr_contains_ci:
test rdi, rdi
jz .ret0
test rsi, rsi
jz .ret0
cmp byte [rsi], 0
je .ret1
.outer:
mov al, [rdi]
test al, al
jz .ret0
mov rdx, rdi
mov rcx, rsi
.inner:
mov r8b, [rcx]
test r8b, r8b
jz .ret1
mov r9b, [rdx]
test r9b, r9b
jz .ret0
cmp r8b, 'A'
jb .l1
cmp r8b, 'Z'
ja .l1
add r8b, 32
.l1:
cmp r9b, 'A'
jb .l2
cmp r9b, 'Z'
ja .l2
add r9b, 32
.l2:
cmp r8b, r9b
jne .next_ch
inc rdx
inc rcx
jmp .inner
.next_ch:
inc rdi
jmp .outer
.ret1:
mov eax, 1
ret
.ret0:
xor eax, eax
ret
; void cstr_trim_inplace(char *s)
cstr_trim_inplace:
push rbx
push r12
push r13
test rdi, rdi
jz .done
mov rbx, rdi
mov r12, rdi
.lead:
mov al, [r12]
test al, al
jz .empty
cmp al, ' '
ja .got_start
inc r12
jmp .lead
.empty:
mov byte [rbx], 0
mov rax, rbx
jmp .done
.got_start:
mov rdi, r12
call strlen wrt ..plt
mov r13, rax
.trail:
test r13, r13
jz .move
mov dl, [r12+r13-1]
cmp dl, ' '
ja .move
dec r13
jmp .trail
.move:
mov rdi, rbx
mov rsi, r12
mov rdx, r13
call memmove wrt ..plt
mov byte [rbx+r13], 0
mov rax, rbx
.done:
pop r13
pop r12
pop rbx
ret
; char *cstr_lower_inplace(char *s)
cstr_lower_inplace:
mov rax, rdi
test rdi, rdi
jz .done
.loop:
mov cl, [rdi]
test cl, cl
jz .done
cmp cl, 'A'
jb .next
cmp cl, 'Z'
ja .next
add cl, 32
mov [rdi], cl
.next:
inc rdi
jmp .loop
.done:
ret
; int glob_match_case(const char *pattern, const char *text)
glob_match_case:
push rbx
push rbp
push r12
push r13
xor ebx, ebx
xor ebp, ebp
.loop:
mov al, [rdi]
test al, al
jz .pat_end
cmp al, '*'
je .star
cmp al, '?'
je .qmark
cmp al, '['
je .bracket
mov dl, [rsi]
test dl, dl
jz .fail_bt
cmp al, dl
jne .fail_bt
inc rdi
inc rsi
jmp .loop
.pat_end:
cmp byte [rsi], 0
je .ok
jmp .fail_bt
.qmark:
cmp byte [rsi], 0
je .fail_bt
inc rdi
inc rsi
jmp .loop
.star:
inc rdi
cmp byte [rdi], '*'
je .star
cmp byte [rdi], 0
je .ok
mov rbx, rdi
mov rbp, rsi
jmp .loop
.bracket:
mov dl, [rsi]
test dl, dl
jz .fail_bt
lea r8, [rdi+1]
xor r9d, r9d
cmp byte [r8], '!'
je .neg
cmp byte [r8], '^'
jne .scan_cls
.neg:
mov r9d, 1
inc r8
.scan_cls:
xor r10d, r10d
cmp byte [r8], ']'
jne .cls_loop
cmp dl, ']'
sete r10b
inc r8
.cls_loop:
mov cl, [r8]
test cl, cl
jz .lit_lbrack
cmp cl, ']'
je .cls_done
cmp byte [r8+1], '-'
jne .single_ch
cmp byte [r8+2], ']'
je .single_ch
cmp byte [r8+2], 0
je .lit_lbrack
mov r11b, [r8+2]
cmp dl, cl
jb .skip_rng
cmp dl, r11b
ja .skip_rng
mov r10d, 1
.skip_rng:
add r8, 3
jmp .cls_loop
.single_ch:
cmp dl, cl
jne .next_cls
mov r10d, 1
.next_cls:
inc r8
jmp .cls_loop
.cls_done:
xor r10d, r9d
test r10d, r10d
jz .fail_bt
lea rdi, [r8+1]
inc rsi
jmp .loop
.lit_lbrack:
cmp dl, '['
jne .fail_bt
inc rdi
inc rsi
jmp .loop
.fail_bt:
test rbx, rbx
jz .fail
cmp byte [rbp], 0
je .fail
inc rbp
mov rdi, rbx
mov rsi, rbp
jmp .loop
.ok:
mov eax, 1
pop r13
pop r12
pop rbp
pop rbx
ret
.fail:
xor eax, eax
pop r13
pop r12
pop rbp
pop rbx
ret
; void url_decode_str(const char *src, char *dst, size_t dst_cap)
url_decode_str:
test rdx, rdx
jz .done
dec rdx
xor ecx, ecx
.loop:
cmp rcx, rdx
jae .term
mov al, [rdi]
test al, al
jz .term
cmp al, '%'
jne .plain
mov r8b, [rdi+1]
mov r9b, [rdi+2]
test r8b, r8b
jz .plain
test r9b, r9b
jz .plain
mov r10b, r8b
cmp r10b, '0'
jb .plain
cmp r10b, '9'
jbe .h1_num
or r10b, 32
cmp r10b, 'a'
jb .plain
cmp r10b, 'f'
ja .plain
sub r10b, ('a' - 10)
jmp .h2
.h1_num:
sub r10b, '0'
.h2:
mov r11b, r9b
cmp r11b, '0'
jb .plain
cmp r11b, '9'
jbe .h2_num
or r11b, 32
cmp r11b, 'a'
jb .plain
cmp r11b, 'f'
ja .plain
sub r11b, ('a' - 10)
jmp .emit_hex
.h2_num:
sub r11b, '0'
.emit_hex:
shl r10b, 4
or r10b, r11b
mov [rsi+rcx], r10b
inc rcx
add rdi, 3
jmp .loop
.plain:
mov [rsi+rcx], al
inc rcx
inc rdi
jmp .loop
.term:
mov byte [rsi+rcx], 0
.done:
ret
; int parse_i64_strict(const char *s, int64_t *out)
parse_i64_strict:
test rdi, rdi
jz .fail
.skip_ws:
mov al, [rdi]
test al, al
jz .fail
cmp al, ' '
ja .sign
inc rdi
jmp .skip_ws
.sign:
xor r8d, r8d
cmp byte [rdi], '-'
jne .chk_plus
mov r8d, 1
inc rdi
jmp .digits
.chk_plus:
cmp byte [rdi], '+'
jne .digits
inc rdi
.digits:
mov al, [rdi]
cmp al, '0'
jb .fail
cmp al, '9'
ja .fail
xor rcx, rcx
.dloop:
movzx eax, byte [rdi]
cmp al, '0'
jb .trail
cmp al, '9'
ja .trail
sub al, '0'
imul rcx, rcx, 10
jo .fail
add rcx, rax
jo .fail
inc rdi
jmp .dloop
.trail:
mov al, [rdi]
test al, al
jz .ok
cmp al, ' '
ja .fail
inc rdi
jmp .trail
.ok:
test r8d, r8d
jz .pos
neg rcx
.pos:
mov [rsi], rcx
mov eax, 1
ret
.fail:
xor eax, eax
ret
; int64_t parse_i64_clamped(const char *s, int64_t def_val, int64_t min_val, int64_t max_val)
parse_i64_clamped:
push rbx
push r12
push r13
sub rsp, 16
mov rbx, rsi
mov r12, rdx
mov r13, rcx
lea rsi, [rsp]
call parse_i64_strict
test eax, eax
jz .use_def
mov rax, [rsp]
cmp rax, r12
jge .chk_max
mov rax, r12
jmp .done
.chk_max:
cmp rax, r13
jle .done
mov rax, r13
jmp .done
.use_def:
mov rax, rbx
.done:
add rsp, 16
pop r13
pop r12
pop rbx
ret
; const char *get_home_dir(void)
get_home_dir:
sub rsp, 8
section .rodata
home_env_name: db "HOME", 0
%ifdef WIN64
userprofile_env_name: db "USERPROFILE", 0
%endif
section .text
lea rdi, [rel home_env_name]
call getenv wrt ..plt
test rax, rax
jz .chk_win_up
cmp byte [rax], 0
%ifdef WIN64
jz .chk_win_up
cmp byte [rax], '/'
jne .done
cmp byte [rax+1], '/'
je .done
%else
jnz .done
%endif
.chk_win_up:
%ifdef WIN64
lea rdi, [rel userprofile_env_name]
call getenv wrt ..plt
test rax, rax
jz .fb
cmp byte [rax], 0
jnz .done
%endif
.fb:
lea rax, [rel fallback_home]
.done:
add rsp, 8
ret
; size_t path_join(char *dst, size_t cap, const char *a, const char *b)
path_join:
push rbx
push r12
push r13
push r14
push r15
mov rbx, rdi
mov r12, rsi
mov r13, rdx
mov r14, rcx
test r12, r12
jz .zero
test r13, r13
jnz .a_ok
lea r13, [rel fallback_home+4]
.a_ok:
test r14, r14
jnz .b_ok
lea r14, [rel fallback_home+4]
.b_ok:
mov rdi, r13
call strlen wrt ..plt
mov r15, rax
mov rdi, r14
call strlen wrt ..plt
xor edx, edx
.cp_a:
cmp rdx, r15
jae .slash
lea r10, [r12-1]
cmp rdx, r10
jae .term
mov cl, [r13+rdx]
mov [rbx+rdx], cl
inc rdx
jmp .cp_a
.slash:
test rdx, rdx
jz .cp_b_loop
cmp byte [rbx+rdx-1], '/'
je .cp_b
%ifdef WIN64
cmp byte [rbx+rdx-1], 92
je .cp_b
%endif
lea r10, [r12-1]
cmp rdx, r10
jae .term
mov byte [rbx+rdx], '/'
inc rdx
.cp_b:
cmp byte [r14], '/'
je .skip_sep
%ifdef WIN64
cmp byte [r14], 92
jne .cp_b_loop
.skip_sep:
%else
jne .cp_b_loop
.skip_sep:
%endif
inc r14
dec rax
.cp_b_loop:
xor r11, r11
.bloop:
cmp r11, rax
jae .term
lea r10, [r12-1]
cmp rdx, r10
jae .term
mov cl, [r14+r11]
mov [rbx+rdx], cl
inc rdx
inc r11
jmp .bloop
.term:
mov byte [rbx+rdx], 0
mov rax, rdx
jmp .done
.zero:
xor eax, eax
.done:
pop r15
pop r14
pop r13
pop r12
pop rbx
ret
; int mkdir_p(const char *path, int mode)
mkdir_p:
push rbx
push r12
push r13
push r14
sub rsp, 8
mov r12d, esi
call cstr_dup
test rax, rax
jz .fail
mov rbx, rax
mov r13, rbx
%ifdef WIN64
cmp byte [r13], 0
je .loop
cmp byte [r13+1], ':'
jne .chk_lead_s
add r13, 2
.chk_lead_s:
cmp byte [r13], '/'
je .inc_lead
cmp byte [r13], 92
jne .loop
.inc_lead:
inc r13
%else
cmp byte [r13], '/'
jne .loop
inc r13
%endif
.loop:
mov al, [r13]
test al, al
jz .last
%ifdef WIN64
cmp al, '/'
je .mk_sep
cmp al, 92
jne .next
.mk_sep:
mov r14b, al
mov byte [r13], 0
mov rdi, rbx
mov esi, r12d
call mkdir wrt ..plt
mov byte [r13], r14b
%else
cmp al, '/'
jne .next
mov byte [r13], 0
mov rdi, rbx
mov esi, r12d
call mkdir wrt ..plt
mov byte [r13], '/'
%endif
.next:
inc r13
jmp .loop
.last:
mov rdi, rbx
mov esi, r12d
call mkdir wrt ..plt
test eax, eax
jz .ok
mov rdi, rbx
call is_directory
test eax, eax
jnz .ok
mov rdi, rbx
call free wrt ..plt
jmp .fail
.ok:
mov rdi, rbx
call free wrt ..plt
mov eax, 1
jmp .done
.fail:
xor eax, eax
.done:
add rsp, 8
pop r14
pop r13
pop r12
pop rbx
ret
; int file_stat(const char *path, void *st_buf)
file_stat:
jmp stat wrt ..plt
; int is_regular_file(const char *path)
is_regular_file:
sub rsp, 152
lea rsi, [rsp]
call stat wrt ..plt
test eax, eax
jnz .no
mov eax, [rsp+STAT_OFF_MODE]
and eax, S_IFMT
cmp eax, S_IFREG
sete al
movzx eax, al
jmp .done
.no:
xor eax, eax
.done:
add rsp, 152
ret
; int is_directory(const char *path)
is_directory:
sub rsp, 152
lea rsi, [rsp]
call stat wrt ..plt
test eax, eax
jnz .no
mov eax, [rsp+STAT_OFF_MODE]
and eax, S_IFMT
cmp eax, S_IFDIR
sete al
movzx eax, al
jmp .done
.no:
xor eax, eax
.done:
add rsp, 152
ret
; int is_real_directory(const char *path)
is_real_directory:
sub rsp, 152
lea rsi, [rsp]
call lstat wrt ..plt
test eax, eax
jnz .no
mov eax, [rsp+STAT_OFF_MODE]
and eax, S_IFMT
cmp eax, S_IFDIR
sete al
movzx eax, al
jmp .done
.no:
xor eax, eax
.done:
add rsp, 152
ret
; int is_executable_file(const char *path)
is_executable_file:
push rbx
mov rbx, rdi
call is_regular_file
test eax, eax
jz .no
mov rdi, rbx
mov esi, X_OK
call access wrt ..plt
test eax, eax
sete al
movzx eax, al
jmp .done
.no:
xor eax, eax
.done:
pop rbx
ret
; char *read_file_all(const char *path, size_t *out_len)
read_file_all:
push rbx
push r12
push r13
push r14
push r15
sub rsp, 16
mov r12, rsi
mov esi, O_RDONLY
xor edx, edx
call open wrt ..plt
test eax, eax
js .fail_open
mov ebx, eax
mov edi, ebx
xor esi, esi
mov edx, SEEK_END
call lseek wrt ..plt
test rax, rax
js .fail_fd
mov r13, rax
mov edi, ebx
xor esi, esi
mov edx, SEEK_SET
call lseek wrt ..plt
lea rdi, [r13+1]
call malloc wrt ..plt
test rax, rax
jz .fail_fd
mov r14, rax
xor r15, r15
.rloop:
mov rdx, r13
sub rdx, r15
jz .rdone
mov edi, ebx
lea rsi, [r14+r15]
call read wrt ..plt
test rax, rax
js .chk_eintr
jz .rdone
add r15, rax
jmp .rloop
.chk_eintr:
call __errno_location wrt ..plt
cmp dword [rax], 4
je .rloop
mov rdi, r14
call free wrt ..plt
jmp .fail_fd
.rdone:
mov byte [r14+r15], 0
test r12, r12
jz .close_ok
mov [r12], r15
.close_ok:
mov edi, ebx
call close wrt ..plt
mov rax, r14
jmp .ret
.fail_fd:
mov edi, ebx
call close wrt ..plt
.fail_open:
test r12, r12
jz .ret0
mov qword [r12], 0
.ret0:
xor eax, eax
.ret:
add rsp, 16
pop r15
pop r14
pop r13
pop r12
pop rbx
ret
; char *read_file_tail(const char *path, size_t max_bytes, size_t *out_len)
read_file_tail:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 8
mov r12, rsi
mov r13, rdx
mov esi, O_RDONLY
xor edx, edx
call open wrt ..plt
test eax, eax
js .fail_open
mov ebx, eax
mov edi, ebx
xor esi, esi
mov edx, SEEK_END
call lseek wrt ..plt
test rax, rax
js .fail_fd
mov r14, rax
cmp r14, r12
jbe .from_start
mov rsi, r14
sub rsi, r12
mov r14, r12
mov edi, ebx
mov edx, SEEK_SET
call lseek wrt ..plt
jmp .alloc_buf
.from_start:
mov edi, ebx
xor esi, esi
mov edx, SEEK_SET
call lseek wrt ..plt
.alloc_buf:
lea rdi, [r14+1]
call malloc wrt ..plt
test rax, rax
jz .fail_fd
mov r15, rax
xor ebp, ebp
.rloop:
cmp rbp, r14
jae .rdone
mov edi, ebx
lea rsi, [r15+rbp]
mov rdx, r14
sub rdx, rbp
call read wrt ..plt
test rax, rax
js .chk_eintr
jz .rdone
add rbp, rax
jmp .rloop
.chk_eintr:
call __errno_location wrt ..plt
cmp dword [rax], 4
je .rloop
mov rdi, r15
call free wrt ..plt
jmp .fail_fd
.rdone:
mov byte [r15+rbp], 0
test r13, r13
jz .close_ok
mov [r13], rbp
.close_ok:
mov edi, ebx
call close wrt ..plt
mov rax, r15
jmp .ret
.fail_fd:
mov edi, ebx
call close wrt ..plt
.fail_open:
test r13, r13
jz .ret0
mov qword [r13], 0
.ret0:
xor eax, eax
.ret:
add rsp, 8
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; int write_text_atomic(const char *path, const void *data, size_t len, int mode)
write_text_atomic:
push rbx
push rbp
push r12
push r13
push r14
push r15
ALLOC_STACK 4120
mov r12, rdi
mov r13, rsi
mov r14, rdx
mov r15d, ecx
mov rdi, r12
call cstr_dup
test rax, rax
jz .fail
mov rbx, rax
mov rdi, rbx
call strlen wrt ..plt
mov rcx, rax
.find_slash:
test rcx, rcx
jz .no_parent
dec rcx
%ifdef WIN64
cmp byte [rbx+rcx], '/'
je .got_slash_w
cmp byte [rbx+rcx], 92
jne .find_slash
.got_slash_w:
cmp rcx, 2
jne .trunc_slash_w
cmp byte [rbx+1], ':'
je .no_parent
.trunc_slash_w:
%else
cmp byte [rbx+rcx], '/'
jne .find_slash
%endif
test rcx, rcx
jz .no_parent
mov byte [rbx+rcx], 0
mov rdi, rbx
mov esi, 0x1ED
jmp .dir_p
.dir_p:
call mkdir_p
.no_parent:
mov rdi, rbx
call free wrt ..plt
call getpid wrt ..plt
mov r8d, eax
mov eax, 1
lock xadd [rel g_tmp_seq], rax
mov r9, rax
lea rdi, [rsp]
mov esi, 4096
lea rdx, [rel fmt_tmp_path]
mov rcx, r12
xor eax, eax
call snprintf wrt ..plt
cmp eax, 0
jle .fail
cmp eax, 4096
jge .fail
mov edx, 0x1A4
test r15d, r15d
jle .do_open
mov edx, r15d
.do_open:
lea rdi, [rsp]
mov esi, O_WRONLY | O_CREAT | O_TRUNC
call open wrt ..plt
test eax, eax
js .fail
mov ebx, eax
xor rbp, rbp
.wloop:
cmp rbp, r14
jae .wclose
mov edi, ebx
mov rsi, r13
add rsi, rbp
mov rdx, r14
sub rdx, rbp
call write wrt ..plt
test rax, rax
js .werr
add rbp, rax
jmp .wloop
.werr:
call __errno_location wrt ..plt
cmp dword [rax], 4
je .wloop
mov edi, ebx
call close wrt ..plt
lea rdi, [rsp]
call unlink wrt ..plt
jmp .fail
.wclose:
mov edi, ebx
call close wrt ..plt
test eax, eax
jz .wclosed_ok
lea rdi, [rsp]
call unlink wrt ..plt
jmp .fail
.wclosed_ok:
test r15d, r15d
jle .do_rename
lea rdi, [rsp]
mov esi, r15d
call chmod wrt ..plt
.do_rename:
%ifdef WIN64
xor ebp, ebp
.ren_retry:
lea rdi, [rsp]
mov rsi, r12
call rename wrt ..plt
test eax, eax
jz .ren_ok
inc ebp
cmp ebp, 5
jae .fail_unlink
mov edi, 10000
call usleep wrt ..plt
jmp .ren_retry
.ren_ok:
%else
lea rdi, [rsp]
mov rsi, r12
call rename wrt ..plt
test eax, eax
jnz .fail_unlink
%endif
test r15d, r15d
jle .ok
mov rdi, r12
mov esi, r15d
call chmod wrt ..plt
.ok:
mov eax, 1
jmp .ret
.fail_unlink:
lea rdi, [rsp]
call unlink wrt ..plt
.fail:
xor eax, eax
.ret:
add rsp, 4120
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; int remove_tree_rf(const char *path)
remove_tree_rf:
xor esi, esi
; int remove_tree_rf_depth(const char *path, int depth)
remove_tree_rf_depth:
push rbx
push r12
push r13
push r14
ALLOC_STACK 4112
mov r12, rdi
mov r14d, esi
cmp r14d, 64
jae .done0
call is_real_directory
test eax, eax
jnz .is_dir
mov rdi, r12
call unlink wrt ..plt
test eax, eax
sete al
movzx eax, al
jmp .done
.is_dir:
mov rdi, r12
call opendir wrt ..plt
test rax, rax
jz .done0
mov rbx, rax
.dloop:
mov rdi, rbx
call readdir wrt ..plt
test rax, rax
jz .dclose
lea r13, [rax+DIRENT_OFF_NAME]
cmp byte [r13], '.'
jne .del_child
cmp byte [r13+1], 0
je .dloop
cmp byte [r13+1], '.'
jne .del_child
cmp byte [r13+2], 0
je .dloop
.del_child:
lea rdi, [rsp]
mov esi, 4096
mov rdx, r12
mov rcx, r13
call path_join
lea rdi, [rsp]
lea esi, [r14d+1]
call remove_tree_rf_depth
jmp .dloop
.dclose:
mov rdi, rbx
call closedir wrt ..plt
mov rdi, r12
call rmdir wrt ..plt
test eax, eax
sete al
movzx eax, al
jmp .done
.done0:
xor eax, eax
.done:
add rsp, 4112
pop r14
pop r13
pop r12
pop rbx
ret
%ifndef WIN64
closesocket_fd:
jmp close wrt ..plt
%endif
; int64_t get_realtime_sec(void)
get_realtime_sec:
sub rsp, 24
mov edi, CLOCK_REALTIME
lea rsi, [rsp]
call clock_gettime wrt ..plt
mov rax, [rsp]
add rsp, 24
ret
; int64_t get_monotonic_ms(void)
get_monotonic_ms:
sub rsp, 24
mov edi, CLOCK_MONOTONIC
lea rsi, [rsp]
call clock_gettime wrt ..plt
mov rax, [rsp]
imul rax, rax, 1000
mov rdx, [rsp+8]
mov rcx, 1000000
mov r8, rax
mov rax, rdx
xor edx, edx
div rcx
add rax, r8
add rsp, 24
ret