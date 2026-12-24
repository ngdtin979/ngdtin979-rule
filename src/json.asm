bits 64
default rel
%include "src/abi.inc"
extern malloc
extern free
extern memcpy
extern memcmp
extern strlen
extern strcmp
extern sb_init
extern sb_free
extern sb_reset
extern sb_append
extern sb_append_cstr
extern sb_append_char
extern sb_append_i64
extern parse_i64_strict
global arena_init
global arena_alloc
global arena_strdup
global arena_strdup_n
global arena_destroy
global json_new
global json_new_null
global json_new_bool
global json_new_int
global json_new_raw
global json_new_str
global json_new_str_n
global json_new_arr
global json_new_obj
global json_arr_append
global json_obj_find_kv
global json_obj_get
global json_obj_get_str
global json_obj_get_int
global json_obj_get_bool
global json_obj_set
global json_obj_set_str
global json_obj_set_int
global json_obj_set_bool
global json_obj_remove
global json_deep_clone
global json_parse
global json_write
section .rodata
s_null: db "null", 0
s_true: db "true", 0
s_false: db "false", 0
s_empty_str: db 0
s_colon_space: db ": ", 0
s_comma: db ",", 0
s_empty_obj: db "{}", 0
s_empty_arr: db "[]", 0
s_esc_u00: db "\u00", 0
s_hex: db "0123456789abcdef"
section .text
; void arena_init(arena_t *a)
arena_init:
mov qword [rdi+ARENA_HEAD], 0
mov qword [rdi+ARENA_CUR], 0
mov qword [rdi+ARENA_POS], 0
mov qword [rdi+ARENA_END], 0
ret
; void *arena_alloc(arena_t *a, size_t size)
arena_alloc:
push rbx
push r12
push r13
mov rbx, rdi
mov r12, rsi
mov rax, 0x4000000000000000
cmp r12, rax
jae .oom_fail
add r12, 7
and r12, -8
cmp r12, 8
jae .sz_ok
mov r12, 8
.sz_ok:
mov rax, [rbx+ARENA_POS]
mov rcx, [rbx+ARENA_END]
test rax, rax
jz .need_chunk
lea rdx, [rax+r12]
cmp rdx, rcx
ja .need_chunk
mov [rbx+ARENA_POS], rdx
jmp .done
.need_chunk:
mov r13, 65536
cmp r12, r13
jbe .alloc_chunk
mov r13, r12
.alloc_chunk:
lea rdi, [r13+16]
call malloc wrt ..plt
test rax, rax
jz .done
mov rcx, [rbx+ARENA_HEAD]
mov [rax], rcx
mov [rax+8], r13
mov [rbx+ARENA_HEAD], rax
mov [rbx+ARENA_CUR], rax
lea rdx, [rax+16]
lea rcx, [rdx+r13]
mov [rbx+ARENA_END], rcx
lea rcx, [rdx+r12]
mov [rbx+ARENA_POS], rcx
mov rax, rdx
.done:
pop r13
pop r12
pop rbx
ret
.oom_fail:
xor eax, eax
jmp .done
; char *arena_strdup_n(arena_t *a, const char *s, size_t len)
arena_strdup_n:
push rbx
push r12
push r13
mov rbx, rsi
mov r12, rdx
mov rax, 0x4000000000000000
cmp r12, rax
jae .fail_ret
lea rsi, [r12+1]
call arena_alloc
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
.fail_ret:
xor eax, eax
jmp .done
; char *arena_strdup(arena_t *a, const char *s)
arena_strdup:
push rbx
push r12
sub rsp, 8
test rsi, rsi
jnz .has_s
lea rsi, [rel s_empty_str]
.has_s:
mov rbx, rdi
mov r12, rsi
mov rdi, r12
call strlen wrt ..plt
mov rdi, rbx
mov rsi, r12
mov rdx, rax
call arena_strdup_n
add rsp, 8
pop r12
pop rbx
ret
; void arena_destroy(arena_t *a)
arena_destroy:
push rbx
push r12
sub rsp, 8
mov rbx, rdi
mov r12, [rbx+ARENA_HEAD]
.loop:
test r12, r12
jz .done
mov rdi, r12
mov r12, [r12]
call free wrt ..plt
jmp .loop
.done:
mov qword [rbx+ARENA_HEAD], 0
mov qword [rbx+ARENA_CUR], 0
mov qword [rbx+ARENA_POS], 0
mov qword [rbx+ARENA_END], 0
add rsp, 8
pop r12
pop rbx
ret
; jval_t *json_new(arena_t *a, int type)
json_new:
push rbx
mov ebx, esi
mov esi, JVAL_SIZE
call arena_alloc
test rax, rax
jz .done
mov qword [rax+JVAL_TYPE], rbx
mov qword [rax+JVAL_VAL], 0
mov qword [rax+JVAL_TAIL], 0
mov qword [rax+JVAL_COUNT], 0
.done:
pop rbx
ret
; jval_t *json_new_null(arena_t *a)
json_new_null:
mov esi, J_NULL
jmp json_new
; jval_t *json_new_bool(arena_t *a, int val)
json_new_bool:
push rbx
xor ebx, ebx
test esi, esi
setnz bl
mov esi, J_BOOL
call json_new
test rax, rax
jz .done
mov [rax+JVAL_VAL], rbx
.done:
pop rbx
ret
; jval_t *json_new_int(arena_t *a, int64_t val)
json_new_int:
push rbx
mov rbx, rsi
mov esi, J_INT
call json_new
test rax, rax
jz .done
mov [rax+JVAL_VAL], rbx
.done:
pop rbx
ret
; jval_t *json_new_raw(arena_t *a, const char *raw, size_t len)
json_new_raw:
push rbx
push r12
push r13
mov rbx, rdi
mov r12, rsi
mov r13, rdx
test r12, r12
jnz .raw_ok
test r13, r13
jnz .fail
.raw_ok:
mov rdi, rbx
mov rsi, r12
mov rdx, r13
call arena_strdup_n
test rax, rax
jz .fail
mov r12, rax
mov rdi, rbx
mov esi, J_RAW
call json_new
test rax, rax
jz .fail
mov [rax+JVAL_VAL], r12
mov [rax+JVAL_COUNT], r13
jmp .done
.fail:
xor eax, eax
.done:
pop r13
pop r12
pop rbx
ret
; jval_t *json_new_str_n(arena_t *a, const char *s, size_t len)
json_new_str_n:
push rbx
push r12
push r13
mov rbx, rdi
mov r12, rsi
mov r13, rdx
test r12, r12
jnz .raw_ok
test r13, r13
jnz .fail
.raw_ok:
test r12, r12
jnz .cp
lea r12, [rel s_empty_str]
xor r13d, r13d
.cp:
mov rdi, rbx
mov rsi, r12
mov rdx, r13
call arena_strdup_n
test rax, rax
jz .fail
mov r12, rax
mov rdi, rbx
mov esi, J_STR
call json_new
test rax, rax
jz .fail
mov [rax+JVAL_VAL], r12
mov [rax+JVAL_COUNT], r13
jmp .done
.fail:
xor eax, eax
.done:
pop r13
pop r12
pop rbx
ret
; jval_t *json_new_str(arena_t *a, const char *s)
json_new_str:
push rbx
push r12
sub rsp, 8
mov rbx, rdi
mov r12, rsi
test r12, r12
jnz .len
xor edx, edx
jmp .mk
.len:
mov rdi, r12
call strlen wrt ..plt
mov rdx, rax
.mk:
mov rdi, rbx
mov rsi, r12
call json_new_str_n
add rsp, 8
pop r12
pop rbx
ret
; jval_t *json_new_arr(arena_t *a)
json_new_arr:
mov esi, J_ARR
jmp json_new
; jval_t *json_new_obj(arena_t *a)
json_new_obj:
mov esi, J_OBJ
jmp json_new
; int json_arr_append(arena_t *a, jval_t *arr, jval_t *elem_val)
json_arr_append:
push rbx
push r12
sub rsp, 8
test rsi, rsi
jz .fail
cmp qword [rsi+JVAL_TYPE], J_ARR
jne .fail
test rdx, rdx
jz .fail
mov rbx, rsi
mov r12, rdx
mov esi, JELEM_SIZE
call arena_alloc
test rax, rax
jz .fail
mov [rax+JELEM_VAL], r12
mov qword [rax+JELEM_NEXT], 0
mov rcx, [rbx+JVAL_TAIL]
test rcx, rcx
jnz .append_tail
mov [rbx+JVAL_VAL], rax
jmp .set_tail
.append_tail:
mov [rcx+JELEM_NEXT], rax
.set_tail:
mov [rbx+JVAL_TAIL], rax
inc qword [rbx+JVAL_COUNT]
mov eax, 1
jmp .done
.fail:
xor eax, eax
.done:
add rsp, 8
pop r12
pop rbx
ret
; jkv_t *json_obj_find_kv(const jval_t *obj, const char *key)
json_obj_find_kv:
push rbx
push r12
sub rsp, 8
test rdi, rdi
jz .none
test rsi, rsi
jz .none
cmp qword [rdi+JVAL_TYPE], J_OBJ
jne .none
mov rbx, [rdi+JVAL_VAL]
mov r12, rsi
.loop:
test rbx, rbx
jz .none
mov rdi, [rbx+JKV_KEY]
mov rsi, r12
call strcmp wrt ..plt
test eax, eax
jz .found
mov rbx, [rbx+JKV_NEXT]
jmp .loop
.found:
mov rax, rbx
jmp .done
.none:
xor eax, eax
.done:
add rsp, 8
pop r12
pop rbx
ret
; jval_t *json_obj_get(const jval_t *obj, const char *key)
json_obj_get:
sub rsp, 8
call json_obj_find_kv
test rax, rax
jz .none
mov rax, [rax+JKV_VAL]
.none:
add rsp, 8
ret
; const char *json_obj_get_str(const jval_t *obj, const char *key, const char *def_val)
json_obj_get_str:
push rbx
mov rbx, rdx
call json_obj_get
test rax, rax
jz .use_def
cmp qword [rax+JVAL_TYPE], J_STR
jne .use_def
mov rax, [rax+JVAL_VAL]
jmp .done
.use_def:
mov rax, rbx
.done:
pop rbx
ret
; int64_t json_obj_get_int(const jval_t *obj, const char *key, int64_t def_val)
json_obj_get_int:
push rbx
sub rsp, 16
mov rbx, rdx
call json_obj_get
test rax, rax
jz .use_def
mov rcx, [rax+JVAL_TYPE]
cmp rcx, J_INT
jne .chk_raw
mov rax, [rax+JVAL_VAL]
jmp .done
.chk_raw:
cmp rcx, J_RAW
je .try_parse
cmp rcx, J_STR
jne .use_def
.try_parse:
mov rdi, [rax+JVAL_VAL]
lea rsi, [rsp]
call parse_i64_strict
test eax, eax
jz .use_def
mov rax, [rsp]
jmp .done
.use_def:
mov rax, rbx
.done:
add rsp, 16
pop rbx
ret
; int json_obj_get_bool(const jval_t *obj, const char *key, int def_val)
json_obj_get_bool:
push rbx
mov ebx, edx
call json_obj_get
test rax, rax
jz .use_def
cmp qword [rax+JVAL_TYPE], J_BOOL
jne .use_def
mov eax, [rax+JVAL_VAL]
jmp .done
.use_def:
mov eax, ebx
.done:
pop rbx
ret
; int json_obj_set(arena_t *a, jval_t *obj, const char *key, jval_t *val)
json_obj_set:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 8
mov r12, rdi
mov rbx, rsi
mov r13, rdx
mov r14, rcx
test rbx, rbx
jz .fail
cmp qword [rbx+JVAL_TYPE], J_OBJ
jne .fail
test r13, r13
jz .fail
test r14, r14
jz .fail
mov rdi, rbx
mov rsi, r13
call json_obj_find_kv
test rax, rax
jz .new_kv
mov [rax+JKV_VAL], r14
mov eax, 1
jmp .done
.new_kv:
mov rdi, r13
call strlen wrt ..plt
mov r15, rax
mov rdi, r12
mov esi, JKV_SIZE
call arena_alloc
test rax, rax
jz .fail
mov rbp, rax
mov rdi, r12
mov rsi, r13
mov rdx, r15
call arena_strdup_n
test rax, rax
jz .fail
mov [rbp+JKV_KEY], rax
mov [rbp+JKV_KLEN], r15
mov [rbp+JKV_VAL], r14
mov qword [rbp+JKV_NEXT], 0
mov rcx, [rbx+JVAL_TAIL]
test rcx, rcx
jnz .link_tail
mov [rbx+JVAL_VAL], rbp
jmp .set_tail
.link_tail:
mov [rcx+JKV_NEXT], rbp
.set_tail:
mov [rbx+JVAL_TAIL], rbp
inc qword [rbx+JVAL_COUNT]
mov eax, 1
jmp .done
.fail:
xor eax, eax
.done:
add rsp, 8
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; int json_obj_set_str(arena_t *a, jval_t *obj, const char *key, const char *val)
json_obj_set_str:
push rbx
push r12
push r13
mov rbx, rdi
mov r12, rsi
mov r13, rdx
test r12, r12
jnz .raw_ok
test r13, r13
jnz .fail
.raw_ok:
mov rsi, rcx
call json_new_str
test rax, rax
jz .fail
mov rdi, rbx
mov rsi, r12
mov rdx, r13
mov rcx, rax
call json_obj_set
jmp .done
.fail:
xor eax, eax
.done:
pop r13
pop r12
pop rbx
ret
; int json_obj_set_int(arena_t *a, jval_t *obj, const char *key, int64_t val)
json_obj_set_int:
push rbx
push r12
push r13
mov rbx, rdi
mov r12, rsi
mov r13, rdx
test r12, r12
jnz .raw_ok
test r13, r13
jnz .fail
.raw_ok:
mov rsi, rcx
call json_new_int
test rax, rax
jz .fail
mov rdi, rbx
mov rsi, r12
mov rdx, r13
mov rcx, rax
call json_obj_set
jmp .done
.fail:
xor eax, eax
.done:
pop r13
pop r12
pop rbx
ret
; int json_obj_set_bool(arena_t *a, jval_t *obj, const char *key, int val)
json_obj_set_bool:
push rbx
push r12
push r13
mov rbx, rdi
mov r12, rsi
mov r13, rdx
test r12, r12
jnz .raw_ok
test r13, r13
jnz .fail
.raw_ok:
mov esi, ecx
call json_new_bool
test rax, rax
jz .fail
mov rdi, rbx
mov rsi, r12
mov rdx, r13
mov rcx, rax
call json_obj_set
jmp .done
.fail:
xor eax, eax
.done:
pop r13
pop r12
pop rbx
ret
; int json_obj_remove(jval_t *obj, const char *key)
json_obj_remove:
push rbx
push rbp
push r12
push r13
sub rsp, 8
test rdi, rdi
jz .no
test rsi, rsi
jz .no
cmp qword [rdi+JVAL_TYPE], J_OBJ
jne .no
mov rbx, rdi
mov r12, rsi
xor ebp, ebp
mov r13, [rbx+JVAL_VAL]
.loop:
test r13, r13
jz .no
mov rdi, [r13+JKV_KEY]
mov rsi, r12
call strcmp wrt ..plt
test eax, eax
jz .found
mov rbp, r13
mov r13, [r13+JKV_NEXT]
jmp .loop
.found:
mov rax, [r13+JKV_NEXT]
test rbp, rbp
jnz .not_head
mov [rbx+JVAL_VAL], rax
jmp .chk_tail
.not_head:
mov [rbp+JKV_NEXT], rax
.chk_tail:
test rax, rax
jnz .dec_cnt
mov [rbx+JVAL_TAIL], rbp
.dec_cnt:
dec qword [rbx+JVAL_COUNT]
mov eax, 1
jmp .done
.no:
xor eax, eax
.done:
add rsp, 8
pop r13
pop r12
pop rbp
pop rbx
ret
; jval_t *json_deep_clone(arena_t *a, const jval_t *src)
json_deep_clone:
push rbx
push rbp
push r12
push r13
sub rsp, 8
mov rbx, rdi
mov r12, rsi
test r12, r12
jz .ret_null
mov rax, [r12+JVAL_TYPE]
cmp rax, J_NULL
je .mk_null
cmp rax, J_BOOL
je .mk_bool
cmp rax, J_INT
je .mk_int
cmp rax, J_RAW
je .mk_raw
cmp rax, J_STR
je .mk_str
cmp rax, J_ARR
je .mk_arr
cmp rax, J_OBJ
je .mk_obj
.ret_null:
xor eax, eax
jmp .done
.mk_null:
mov rdi, rbx
call json_new_null
jmp .done
.mk_bool:
mov rdi, rbx
mov esi, [r12+JVAL_VAL]
call json_new_bool
jmp .done
.mk_int:
mov rdi, rbx
mov rsi, [r12+JVAL_VAL]
call json_new_int
jmp .done
.mk_raw:
mov rdi, rbx
mov rsi, [r12+JVAL_VAL]
mov rdx, [r12+JVAL_COUNT]
call json_new_raw
jmp .done
.mk_str:
mov rdi, rbx
mov rsi, [r12+JVAL_VAL]
mov rdx, [r12+JVAL_COUNT]
call json_new_str_n
jmp .done
.mk_arr:
mov rdi, rbx
call json_new_arr
test rax, rax
jz .done
mov rbp, rax
mov r13, [r12+JVAL_VAL]
.arr_loop:
test r13, r13
jz .ret_rbp
mov rdi, rbx
mov rsi, [r13+JELEM_VAL]
call json_deep_clone
test rax, rax
jz .ret_null
mov rdi, rbx
mov rsi, rbp
mov rdx, rax
call json_arr_append
test eax, eax
jz .ret_null
mov r13, [r13+JELEM_NEXT]
jmp .arr_loop
.mk_obj:
mov rdi, rbx
call json_new_obj
test rax, rax
jz .done
mov rbp, rax
mov r13, [r12+JVAL_VAL]
.obj_loop:
test r13, r13
jz .ret_rbp
mov rdi, rbx
mov rsi, [r13+JKV_VAL]
call json_deep_clone
test rax, rax
jz .ret_null
mov rdi, rbx
mov rsi, rbp
mov rdx, [r13+JKV_KEY]
mov rcx, rax
call json_obj_set
test eax, eax
jz .ret_null
mov r13, [r13+JKV_NEXT]
jmp .obj_loop
.ret_rbp:
mov rax, rbp
.done:
add rsp, 8
pop r13
pop r12
pop rbp
pop rbx
ret
; jp_t layout (56 bytes): [0]=arena, [8]=cur, [16]=end, [24]=depth, [32..55]=strbuf
jp_skip_ws:
mov rax, [rdi+8]
mov rcx, [rdi+16]
.loop:
cmp rax, rcx
jae .done
mov dl, [rax]
cmp dl, ' '
je .next
cmp dl, 9
je .next
cmp dl, 10
je .next
cmp dl, 13
jne .done
.next:
inc rax
jmp .loop
.done:
mov [rdi+8], rax
ret
; int hex_val(uint8_t ch) -> 0..15 or -1
hex_val:
cmp dil, '0'
jb .bad
cmp dil, '9'
jbe .num
or dil, 32
cmp dil, 'a'
jb .bad
cmp dil, 'f'
ja .bad
movzx eax, dil
sub eax, ('a' - 10)
ret
.num:
movzx eax, dil
sub eax, '0'
ret
.bad:
mov eax, -1
ret
; int parse_hex4(const char *p, uint32_t *out)
parse_hex4:
push rbx
push r12
sub rsp, 8
mov rbx, rdi
mov r12, rsi
xor ecx, ecx
xor edx, edx
.loop:
cmp ecx, 4
jae .ok
movzx edi, byte [rbx+rcx]
push rcx
push rdx
call hex_val
pop rdx
pop rcx
test eax, eax
js .bad
shl edx, 4
or edx, eax
inc ecx
jmp .loop
.ok:
mov [r12], edx
mov eax, 1
jmp .done
.bad:
xor eax, eax
.done:
add rsp, 8
pop r12
pop rbx
ret
; int append_utf8_cp(strbuf *sb, uint32_t cp)
append_utf8_cp:
push rbx
sub rsp, 16
mov rbx, rdi
mov eax, esi
cmp eax, 0x10FFFF
ja .repl_fffd
cmp eax, 0xD800
jb .cp_valid
cmp eax, 0xDFFF
ja .cp_valid
.repl_fffd:
mov eax, 0xFFFD
.cp_valid:
cmp eax, 0x80
jae .u2
mov [rsp], al
mov edx, 1
jmp .app
.u2:
cmp eax, 0x800
jae .u3
mov ecx, eax
shr ecx, 6
or cl, 0xC0
mov [rsp], cl
and al, 0x3F
or al, 0x80
mov [rsp+1], al
mov edx, 2
jmp .app
.u3:
cmp eax, 0x10000
jae .u4
mov ecx, eax
shr ecx, 12
or cl, 0xE0
mov [rsp], cl
mov ecx, eax
shr ecx, 6
and cl, 0x3F
or cl, 0x80
mov [rsp+1], cl
and al, 0x3F
or al, 0x80
mov [rsp+2], al
mov edx, 3
jmp .app
.u4:
mov ecx, eax
shr ecx, 18
or cl, 0xF0
mov [rsp], cl
mov ecx, eax
shr ecx, 12
and cl, 0x3F
or cl, 0x80
mov [rsp+1], cl
mov ecx, eax
shr ecx, 6
and cl, 0x3F
or cl, 0x80
mov [rsp+2], cl
and al, 0x3F
or al, 0x80
mov [rsp+3], al
mov edx, 4
.app:
mov rdi, rbx
lea rsi, [rsp]
call sb_append
add rsp, 16
pop rbx
ret
; int jp_parse_string_into_sb(jp_t *jp) -> 1 ok, 0 fail
jp_parse_string_into_sb:
push rbx
push r12
push r13
sub rsp, 16
mov rbx, rdi
mov rax, [rbx+8]
mov rcx, [rbx+16]
cmp rax, rcx
jae .fail
cmp byte [rax], '"'
jne .fail
inc rax
mov [rbx+8], rax
lea rdi, [rbx+32]
call sb_reset
.loop:
mov r12, [rbx+8]
mov r13, [rbx+16]
cmp r12, r13
jae .fail
movzx eax, byte [r12]
cmp al, '"'
je .end_str
cmp al, '\'
je .escape
cmp al, 0x20
jb .fail
mov r8, r12
.run:
inc r12
cmp r12, r13
jae .fail
movzx eax, byte [r12]
cmp al, '"'
je .flush_run
cmp al, '\'
je .flush_run
cmp al, 0x20
jb .fail
jmp .run
.flush_run:
mov [rbx+8], r12
mov rdx, r12
sub rdx, r8
lea rdi, [rbx+32]
mov rsi, r8
call sb_append
test eax, eax
jz .fail
jmp .loop
.escape:
inc r12
cmp r12, r13
jae .fail
movzx esi, byte [r12]
inc r12
mov [rbx+8], r12
cmp sil, '"'
je .emit_ch
cmp sil, '\'
je .emit_ch
cmp sil, '/'
je .emit_ch
cmp sil, 'b'
jne .chk_f
mov esi, 8
jmp .emit_ch
.chk_f:
cmp sil, 'f'
jne .chk_n
mov esi, 12
jmp .emit_ch
.chk_n:
cmp sil, 'n'
jne .chk_r
mov esi, 10
jmp .emit_ch
.chk_r:
cmp sil, 'r'
jne .chk_t
mov esi, 13
jmp .emit_ch
.chk_t:
cmp sil, 't'
jne .chk_u
mov esi, 9
.emit_ch:
lea rdi, [rbx+32]
call sb_append_char
test eax, eax
jz .fail
jmp .loop
.chk_u:
cmp sil, 'u'
jne .fail
lea rcx, [r12+4]
cmp rcx, r13
ja .fail
mov rdi, r12
lea rsi, [rsp]
call parse_hex4
test eax, eax
jz .fail
add r12, 4
mov [rbx+8], r12
mov eax, [rsp]
cmp eax, 0xD800
jb .emit_cp
cmp eax, 0xDBFF
ja .emit_cp
lea rcx, [r12+6]
cmp rcx, r13
ja .emit_cp
cmp byte [r12], '\'
jne .emit_cp
cmp byte [r12+1], 'u'
jne .emit_cp
lea rdi, [r12+2]
lea rsi, [rsp+4]
call parse_hex4
test eax, eax
jz .lone_high
mov edx, [rsp+4]
cmp edx, 0xDC00
jb .lone_high
cmp edx, 0xDFFF
ja .lone_high
add r12, 6
mov [rbx+8], r12
mov eax, [rsp]
sub eax, 0xD800
shl eax, 10
sub edx, 0xDC00
add eax, edx
add eax, 0x10000
jmp .emit_cp
.lone_high:
mov eax, [rsp]
.emit_cp:
lea rdi, [rbx+32]
mov esi, eax
call append_utf8_cp
test eax, eax
jz .fail
jmp .loop
.end_str:
inc r12
mov [rbx+8], r12
mov eax, 1
jmp .done
.fail:
xor eax, eax
.done:
add rsp, 16
pop r13
pop r12
pop rbx
ret
; jval_t *jp_parse_value(jp_t *jp)
jp_parse_value:
push rbx
push rbp
push r12
push r13
push r14
sub rsp, 32
mov rbx, rdi
call jp_skip_ws
mov r12, [rbx+8]
mov r13, [rbx+16]
cmp r12, r13
jae .fail
movzx eax, byte [r12]
cmp al, '"'
je .do_str
cmp al, '{'
je .do_obj
cmp al, '['
je .do_arr
cmp al, 't'
je .do_true
cmp al, 'f'
je .do_false
cmp al, 'n'
je .do_null
jmp .do_num
.do_true:
lea rcx, [r12+4]
cmp rcx, r13
ja .fail
mov rdi, r12
lea rsi, [rel s_true]
mov edx, 4
call memcmp wrt ..plt
test eax, eax
jnz .fail
add qword [rbx+8], 4
mov rdi, [rbx]
mov esi, 1
call json_new_bool
jmp .done
.do_false:
lea rcx, [r12+5]
cmp rcx, r13
ja .fail
mov rdi, r12
lea rsi, [rel s_false]
mov edx, 5
call memcmp wrt ..plt
test eax, eax
jnz .fail
add qword [rbx+8], 5
mov rdi, [rbx]
xor esi, esi
call json_new_bool
jmp .done
.do_null:
lea rcx, [r12+4]
cmp rcx, r13
ja .fail
mov rdi, r12
lea rsi, [rel s_null]
mov edx, 4
call memcmp wrt ..plt
test eax, eax
jnz .fail
add qword [rbx+8], 4
mov rdi, [rbx]
call json_new_null
jmp .done
.do_str:
mov rdi, rbx
call jp_parse_string_into_sb
test eax, eax
jz .fail
mov rdi, [rbx]
mov rsi, [rbx+32+SB_DATA]
mov rdx, [rbx+32+SB_LEN]
call json_new_str_n
jmp .done
.do_num:
mov r8, r12
xor r14d, r14d
cmp byte [r12], '-'
jne .num_int
inc r12
cmp r12, r13
jae .fail
.num_int:
mov al, [r12]
cmp al, '0'
je .num_zero
cmp al, '1'
jb .fail
cmp al, '9'
ja .fail
.num_digits:
inc r12
cmp r12, r13
jae .num_done
mov al, [r12]
cmp al, '0'
jb .num_frac
cmp al, '9'
jbe .num_digits
jmp .num_frac
.num_zero:
inc r12
.num_frac:
cmp r12, r13
jae .num_done
cmp byte [r12], '.'
jne .num_exp
mov r14d, 1
inc r12
cmp r12, r13
jae .fail
mov al, [r12]
cmp al, '0'
jb .fail
cmp al, '9'
ja .fail
.num_fdig:
inc r12
cmp r12, r13
jae .num_done
mov al, [r12]
cmp al, '0'
jb .num_exp
cmp al, '9'
jbe .num_fdig
.num_exp:
cmp r12, r13
jae .num_done
mov al, [r12]
cmp al, 'e'
je .has_exp
cmp al, 'E'
jne .num_done
.has_exp:
mov r14d, 1
inc r12
cmp r12, r13
jae .fail
mov al, [r12]
cmp al, '+'
je .exp_sign
cmp al, '-'
jne .exp_req
.exp_sign:
inc r12
.exp_req:
cmp r12, r13
jae .fail
mov al, [r12]
cmp al, '0'
jb .fail
cmp al, '9'
ja .fail
.num_edig:
inc r12
cmp r12, r13
jae .num_done
mov al, [r12]
cmp al, '0'
jb .num_done
cmp al, '9'
jbe .num_edig
.num_done:
mov [rbx+8], r12
mov [rsp], r8
mov rbp, r12
sub rbp, r8
test r14d, r14d
jnz .num_raw
mov rdi, [rbx]
mov rsi, r8
mov rdx, rbp
call arena_strdup_n
test rax, rax
jz .fail
mov rdi, rax
lea rsi, [rsp+8]
call parse_i64_strict
test eax, eax
jz .num_raw
mov rdi, [rbx]
mov rsi, [rsp+8]
call json_new_int
jmp .done
.num_raw:
mov rdi, [rbx]
mov rsi, [rsp]
mov rdx, rbp
call json_new_raw
jmp .done
.do_arr:
cmp qword [rbx+24], 128
jge .fail
inc qword [rbx+24]
inc r12
mov [rbx+8], r12
mov rdi, [rbx]
call json_new_arr
test rax, rax
jz .fail_dec
mov rbp, rax
mov rdi, rbx
call jp_skip_ws
mov r12, [rbx+8]
cmp r12, r13
jae .fail_dec
cmp byte [r12], ']'
jne .arr_loop
inc r12
mov [rbx+8], r12
dec qword [rbx+24]
mov rax, rbp
jmp .done
.arr_loop:
mov rdi, rbx
call jp_parse_value
test rax, rax
jz .fail_dec
mov rdi, [rbx]
mov rsi, rbp
mov rdx, rax
call json_arr_append
test eax, eax
jz .fail_dec
mov rdi, rbx
call jp_skip_ws
mov r12, [rbx+8]
cmp r12, r13
jae .fail_dec
mov al, [r12]
cmp al, ','
je .arr_next
cmp al, ']'
jne .fail_dec
inc r12
mov [rbx+8], r12
dec qword [rbx+24]
mov rax, rbp
jmp .done
.arr_next:
inc r12
mov [rbx+8], r12
jmp .arr_loop
.do_obj:
cmp qword [rbx+24], 128
jge .fail
inc qword [rbx+24]
inc r12
mov [rbx+8], r12
mov rdi, [rbx]
call json_new_obj
test rax, rax
jz .fail_dec
mov rbp, rax
mov rdi, rbx
call jp_skip_ws
mov r12, [rbx+8]
cmp r12, r13
jae .fail_dec
cmp byte [r12], '}'
jne .obj_loop
inc r12
mov [rbx+8], r12
dec qword [rbx+24]
mov rax, rbp
jmp .done
.obj_loop:
mov rdi, rbx
call jp_skip_ws
mov rdi, rbx
call jp_parse_string_into_sb
test eax, eax
jz .fail_dec
mov rdi, [rbx]
mov rsi, [rbx+32+SB_DATA]
mov rdx, [rbx+32+SB_LEN]
call arena_strdup_n
test rax, rax
jz .fail_dec
mov [rsp], rax
mov rdi, rbx
call jp_skip_ws
mov r12, [rbx+8]
cmp r12, r13
jae .fail_dec
cmp byte [r12], ':'
jne .fail_dec
inc r12
mov [rbx+8], r12
mov rdi, rbx
call jp_parse_value
test rax, rax
jz .fail_dec
mov rdi, [rbx]
mov rsi, rbp
mov rdx, [rsp]
mov rcx, rax
call json_obj_set
test eax, eax
jz .fail_dec
mov rdi, rbx
call jp_skip_ws
mov r12, [rbx+8]
cmp r12, r13
jae .fail_dec
mov al, [r12]
cmp al, ','
je .obj_next
cmp al, '}'
jne .fail_dec
inc r12
mov [rbx+8], r12
dec qword [rbx+24]
mov rax, rbp
jmp .done
.obj_next:
inc r12
mov [rbx+8], r12
jmp .obj_loop
.fail_dec:
dec qword [rbx+24]
.fail:
xor eax, eax
.done:
add rsp, 32
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; jval_t *json_parse(arena_t *a, const char *buf, size_t len)
json_parse:
push rbx
push r12
sub rsp, 72
test rdi, rdi
jz .fail_no_sb
test rsi, rsi
jz .fail_no_sb
mov [rsp], rdi
mov [rsp+8], rsi
add rsi, rdx
mov [rsp+16], rsi
mov qword [rsp+24], 0
lea rdi, [rsp+32]
mov esi, 512
call sb_init
test eax, eax
jz .fail_no_sb
mov rdi, rsp
call jp_parse_value
mov rbx, rax
test rbx, rbx
jz .cleanup_fail
mov rdi, rsp
call jp_skip_ws
mov rax, [rsp+8]
cmp rax, [rsp+16]
jne .cleanup_fail
lea rdi, [rsp+32]
call sb_free
mov rax, rbx
jmp .done
.cleanup_fail:
lea rdi, [rsp+32]
call sb_free
.fail_no_sb:
xor eax, eax
.done:
add rsp, 72
pop r12
pop rbx
ret
; int json_write_str_escaped(strbuf *sb, const char *s, size_t len)
json_write_str_escaped:
push rbx
push rbp
push r12
push r13
push r14
mov rbx, rdi
mov r12, rsi
mov r13, rdx
mov rdi, rbx
mov esi, '"'
call sb_append_char
xor r14d, r14d
.loop:
cmp r14, r13
jae .close
movzx ebp, byte [r12+r14]
cmp bpl, '"'
je .esc_quote
cmp bpl, '\'
je .esc_bs
cmp bpl, 8
je .esc_b
cmp bpl, 12
je .esc_f
cmp bpl, 10
je .esc_n
cmp bpl, 13
je .esc_r
cmp bpl, 9
je .esc_t
cmp bpl, 0x20
jb .esc_ctrl
mov rdi, rbx
mov esi, ebp
call sb_append_char
inc r14
jmp .loop
.esc_quote:
lea rsi, [rel s_esc_u00]
mov rdi, rbx
mov esi, '\'
call sb_append_char
mov rdi, rbx
mov esi, '"'
call sb_append_char
inc r14
jmp .loop
.esc_bs:
mov rdi, rbx
mov esi, '\'
call sb_append_char
mov rdi, rbx
mov esi, '\'
call sb_append_char
inc r14
jmp .loop
.esc_b:
mov rdi, rbx
mov esi, '\'
call sb_append_char
mov rdi, rbx
mov esi, 'b'
call sb_append_char
inc r14
jmp .loop
.esc_f:
mov rdi, rbx
mov esi, '\'
call sb_append_char
mov rdi, rbx
mov esi, 'f'
call sb_append_char
inc r14
jmp .loop
.esc_n:
mov rdi, rbx
mov esi, '\'
call sb_append_char
mov rdi, rbx
mov esi, 'n'
call sb_append_char
inc r14
jmp .loop
.esc_r:
mov rdi, rbx
mov esi, '\'
call sb_append_char
mov rdi, rbx
mov esi, 'r'
call sb_append_char
inc r14
jmp .loop
.esc_t:
mov rdi, rbx
mov esi, '\'
call sb_append_char
mov rdi, rbx
mov esi, 't'
call sb_append_char
inc r14
jmp .loop
.esc_ctrl:
mov rdi, rbx
lea rsi, [rel s_esc_u00]
call sb_append_cstr
lea r8, [rel s_hex]
mov eax, ebp
shr eax, 4
and eax, 0x0f
movzx esi, byte [r8+rax]
mov rdi, rbx
call sb_append_char
lea r8, [rel s_hex]
mov eax, ebp
and eax, 0x0f
movzx esi, byte [r8+rax]
mov rdi, rbx
call sb_append_char
inc r14
jmp .loop
.close:
mov rdi, rbx
mov esi, '"'
call sb_append_char
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; void emit_indent(strbuf *sb, int depth, int indent_step)
emit_indent:
push rbx
push r12
sub rsp, 8
test edx, edx
jle .done
imul esi, edx
mov ebx, esi
mov r12, rdi
.loop:
test ebx, ebx
jle .done
mov rdi, r12
mov esi, ' '
call sb_append_char
dec ebx
jmp .loop
.done:
add rsp, 8
pop r12
pop rbx
ret
; void json_write_rec(const jval_t *v, strbuf *sb, int indent_step, int depth)
json_write_rec:
push rbx
push rbp
push r12
push r13
push r14
mov rbx, rdi
mov r12, rsi
mov r13d, edx
mov r14d, ecx
test rbx, rbx
jnz .not_null_ptr
mov rdi, r12
lea rsi, [rel s_null]
call sb_append_cstr
jmp .done
.not_null_ptr:
mov rax, [rbx+JVAL_TYPE]
cmp rax, J_NULL
jne .chk_bool
mov rdi, r12
lea rsi, [rel s_null]
call sb_append_cstr
jmp .done
.chk_bool:
cmp rax, J_BOOL
jne .chk_int
mov rdi, r12
lea rsi, [rel s_true]
cmp qword [rbx+JVAL_VAL], 0
jnz .w_bool
lea rsi, [rel s_false]
.w_bool:
call sb_append_cstr
jmp .done
.chk_int:
cmp rax, J_INT
jne .chk_raw
mov rdi, r12
mov rsi, [rbx+JVAL_VAL]
call sb_append_i64
jmp .done
.chk_raw:
cmp rax, J_RAW
jne .chk_str
mov rdi, r12
mov rsi, [rbx+JVAL_VAL]
mov rdx, [rbx+JVAL_COUNT]
call sb_append
jmp .done
.chk_str:
cmp rax, J_STR
jne .chk_arr
mov rdi, r12
mov rsi, [rbx+JVAL_VAL]
mov rdx, [rbx+JVAL_COUNT]
call json_write_str_escaped
jmp .done
.chk_arr:
cmp rax, J_ARR
jne .chk_obj
mov rbp, [rbx+JVAL_VAL]
test rbp, rbp
jnz .arr_nonempty
mov rdi, r12
lea rsi, [rel s_empty_arr]
call sb_append_cstr
jmp .done
.arr_nonempty:
mov rdi, r12
mov esi, '['
call sb_append_char
.arr_loop:
test r13d, r13d
jle .arr_elem
mov rdi, r12
mov esi, 10
call sb_append_char
mov rdi, r12
lea esi, [r14d+1]
mov edx, r13d
call emit_indent
.arr_elem:
mov rdi, [rbp+JELEM_VAL]
mov rsi, r12
mov edx, r13d
lea ecx, [r14d+1]
call json_write_rec
mov rbp, [rbp+JELEM_NEXT]
test rbp, rbp
jz .arr_close
mov rdi, r12
mov esi, ','
call sb_append_char
jmp .arr_loop
.arr_close:
test r13d, r13d
jle .arr_br
mov rdi, r12
mov esi, 10
call sb_append_char
mov rdi, r12
mov esi, r14d
mov edx, r13d
call emit_indent
.arr_br:
mov rdi, r12
mov esi, ']'
call sb_append_char
jmp .done
.chk_obj:
cmp rax, J_OBJ
jne .write_invalid_null
mov rbp, [rbx+JVAL_VAL]
test rbp, rbp
jnz .obj_nonempty
mov rdi, r12
lea rsi, [rel s_empty_obj]
call sb_append_cstr
jmp .done
.obj_nonempty:
mov rdi, r12
mov esi, '{'
call sb_append_char
.obj_loop:
test r13d, r13d
jle .obj_kv
mov rdi, r12
mov esi, 10
call sb_append_char
mov rdi, r12
lea esi, [r14d+1]
mov edx, r13d
call emit_indent
.obj_kv:
mov rdi, r12
mov rsi, [rbp+JKV_KEY]
mov rdx, [rbp+JKV_KLEN]
call json_write_str_escaped
mov rdi, r12
mov esi, ':'
call sb_append_char
test r13d, r13d
jle .obj_val
mov rdi, r12
mov esi, ' '
call sb_append_char
.obj_val:
mov rdi, [rbp+JKV_VAL]
mov rsi, r12
mov edx, r13d
lea ecx, [r14d+1]
call json_write_rec
mov rbp, [rbp+JKV_NEXT]
test rbp, rbp
jz .obj_close
mov rdi, r12
mov esi, ','
call sb_append_char
jmp .obj_loop
.obj_close:
test r13d, r13d
jle .obj_br
mov rdi, r12
mov esi, 10
call sb_append_char
mov rdi, r12
mov esi, r14d
mov edx, r13d
call emit_indent
.obj_br:
mov rdi, r12
mov esi, '}'
call sb_append_char
jmp .done
.write_invalid_null:
mov rdi, r12
lea rsi, [rel s_null]
call sb_append_cstr
.done:
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; int json_write(const jval_t *v, strbuf *sb, int indent_step)
json_write:
sub rsp, 8
xor ecx, ecx
call json_write_rec
mov eax, 1
add rsp, 8
ret