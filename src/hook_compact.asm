bits 64
default rel
%include "src/abi.inc"
extern read
extern write
extern free
extern getenv
extern snprintf
extern strlen
extern __errno_location
extern sb_init
extern sb_free
extern sb_reset
extern sb_append
extern cstr_eq
extern cstr_trim_inplace
extern parse_i64_clamped
extern path_join
extern read_file_all
extern read_file_tail
extern write_text_atomic
extern arena_init
extern arena_destroy
extern json_new_obj
extern json_new_arr
extern json_new_str
extern json_new_int
extern json_arr_append
extern json_obj_get
extern json_obj_get_str
extern json_obj_get_int
extern json_obj_set
extern json_obj_set_str
extern json_obj_set_int
extern json_obj_remove
extern json_parse
extern json_write
global hook_compact_main
section .rodata
s_empty_json: db "{}", 0
s_env_thresh: db "AGY_AUTO_COMPACT_THRESHOLD", 0
s_env_cool: db "AGY_AUTO_COMPACT_STEP_COOLDOWN", 0
s_k_inv: db "invocationNum", 0
s_k_conv: db "conversationId", 0
s_k_tr: db "transcriptPath", 0
s_k_art: db "artifactDirectoryPath", 0
s_k_step: db "initialNumSteps", 0
s_k_type: db "type", 0
s_planner: db "PLANNER_RESPONSE", 0
s_k_in_tok: db "input_tokens", 0
s_k_cache_tok: db "cache_read_tokens", 0
s_k_out_tok: db "output_tokens", 0
s_k_last_tok: db "last_tokens", 0
s_k_last_bkt: db "last_bucket", 0
s_k_last_stp: db "last_step", 0
s_scratch_sub: db "scratch", 0
s_state_fn: db ".auto_compact_state.json", 0
s_k_inject: db "injectSteps", 0
s_k_sysmsg: db "systemMessage", 0
s_k_term: db "terminationBehavior", 0
s_empty_str: db 0
s_fmt_reminder: db "[auto-compact] Context usage reached ~%ldk tokens (step %ld). Follow the auto-compact skill: update ./MEMORY.md in place before concluding this turn, compact idle threads if needed ('agy conversations compact --yes'), and recommend a tailored '/compact <focus>' command at the end of your reply.", 0
section .text
; int64_t read_latest_context_tokens(const char *transcript_path)
read_latest_context_tokens:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 56
; [0..31]=line_arena, [32]=tail_ptr, [40]=tail_len
mov qword [rsp+32], 0
mov qword [rsp+40], 0
test rdi, rdi
jz .ret_zero
cmp byte [rdi], 0
je .ret_zero
mov esi, 262144
lea rdx, [rsp+40]
call read_file_tail
test rax, rax
jz .ret_zero
mov [rsp+32], rax
mov rbx, rax
mov r12, [rsp+40]
add r12, rbx
.scan_back:
cmp r12, rbx
jbe .none_found
mov r13, r12
.find_nl:
dec r13
cmp r13, rbx
jb .line_start_at_0
cmp byte [r13], 10
je .line_after_nl
jmp .find_nl
.line_start_at_0:
mov r14, rbx
mov r15, r12
jmp .process_line
.line_after_nl:
lea r14, [r13+1]
mov r15, r12
mov r12, r13
jmp .process_line_update
.process_line:
mov r12, rbx
.process_line_update:
; r14..r15 is one line
.trim_l:
cmp r14, r15
jae .scan_back
mov al, [r14]
cmp al, ' '
ja .trim_r
inc r14
jmp .trim_l
.trim_r:
cmp r15, r14
jbe .scan_back
mov al, [r15-1]
cmp al, ' '
ja .chk_brace
dec r15
jmp .trim_r
.chk_brace:
cmp byte [r14], '{'
jne .scan_back
lea rdi, [rsp]
call arena_init
lea rdi, [rsp]
mov rsi, r14
mov rdx, r15
sub rdx, r14
call json_parse
mov rbp, rax
test rbp, rbp
jz .next_line_free
cmp qword [rbp+JVAL_TYPE], J_OBJ
jne .next_line_free
mov rdi, rbp
lea rsi, [rel s_k_type]
lea rdx, [rel s_empty_str]
call json_obj_get_str
mov rdi, rax
lea rsi, [rel s_planner]
call cstr_eq
test eax, eax
jz .next_line_free
mov rdi, rbp
lea rsi, [rel s_k_in_tok]
xor edx, edx
call json_obj_get_int
mov r14, rax
mov rdi, rbp
lea rsi, [rel s_k_cache_tok]
xor edx, edx
call json_obj_get_int
add r14, rax
mov rdi, rbp
lea rsi, [rel s_k_out_tok]
xor edx, edx
call json_obj_get_int
add r14, rax
test r14, r14
jle .next_line_free
lea rdi, [rsp]
call arena_destroy
mov rdi, [rsp+32]
call free wrt ..plt
mov rax, r14
jmp .done
.next_line_free:
lea rdi, [rsp]
call arena_destroy
jmp .scan_back
.none_found:
mov rdi, [rsp+32]
call free wrt ..plt
.ret_zero:
xor eax, eax
.done:
add rsp, 56
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; int hook_compact_main(int argc, char **argv)
hook_compact_main:
push rbx
push rbp
push r12
push r13
push r14
push r15
ALLOC_STACK 8792
; frame map: [0..23]=stdin_sb, [24..55]=main_arena, [56..79]=out_sb, [80..87]=state_ptr,
; [88..95]=threshold, [96..103]=cooldown, [104..111]=ctx_tok, [112..119]=cur_step,
; [120..127]=conv_id, [128..135]=all_state, [136..4231]=scratch_dir, [4232..8327]=state_path, [8328..8775]=reminder_buf
lea rdi, [rsp]
mov esi, 4096
call sb_init
lea rdi, [rsp+24]
call arena_init
lea rdi, [rsp+56]
mov esi, 512
call sb_init
.read_stdin:
mov edi, STDIN_FD
lea rsi, [rsp+8328]
mov edx, 448
call read wrt ..plt
test rax, rax
js .chk_eintr
jz .parse_in
mov rdx, rax
lea rdi, [rsp]
lea rsi, [rsp+8328]
call sb_append
jmp .read_stdin
.chk_eintr:
call __errno_location wrt ..plt
cmp dword [rax], 4
je .read_stdin
.parse_in:
mov rdi, [rsp+SB_DATA]
test rdi, rdi
jz .emit_empty
call cstr_trim_inplace
mov rax, [rsp+SB_DATA]
cmp byte [rax], 0
je .emit_empty
mov rdi, rax
call strlen wrt ..plt
lea rdi, [rsp+24]
mov rsi, [rsp+SB_DATA]
mov rdx, rax
call json_parse
test rax, rax
jz .emit_empty
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .emit_empty
mov rbx, rax
mov rdi, rbx
lea rsi, [rel s_k_inv]
xor edx, edx
call json_obj_get_int
test rax, rax
jnz .emit_empty
mov rdi, rbx
lea rsi, [rel s_k_conv]
lea rdx, [rel s_empty_str]
call json_obj_get_str
mov [rsp+120], rax
cmp byte [rax], 0
je .emit_empty
mov rdi, rbx
lea rsi, [rel s_k_tr]
lea rdx, [rel s_empty_str]
call json_obj_get_str
mov r12, rax
cmp byte [r12], 0
je .emit_empty
mov rdi, rbx
lea rsi, [rel s_k_art]
lea rdx, [rel s_empty_str]
call json_obj_get_str
mov r13, rax
mov rdi, rbx
lea rsi, [rel s_k_step]
xor edx, edx
call json_obj_get_int
mov [rsp+112], rax
lea rdi, [rel s_env_thresh]
call getenv wrt ..plt
mov rdi, rax
mov esi, HOOK_THRESHOLD_DEFAULT
mov edx, HOOK_THRESHOLD_MIN
mov ecx, HOOK_THRESHOLD_MAX
call parse_i64_clamped
mov [rsp+88], rax
lea rdi, [rel s_env_cool]
call getenv wrt ..plt
mov rdi, rax
mov esi, HOOK_COOLDOWN_DEFAULT
mov edx, 4
mov ecx, 200
call parse_i64_clamped
mov [rsp+96], rax
mov rdi, r12
call read_latest_context_tokens
mov [rsp+104], rax
; compute state_path if artifact_dir non-empty
mov byte [rsp+4232], 0
cmp byte [r13], 0
je .no_state_file
lea rdi, [rsp+136]
mov esi, 4096
mov rdx, r13
lea rcx, [rel s_scratch_sub]
call path_join
lea rdi, [rsp+4232]
mov esi, 4096
lea rdx, [rsp+136]
lea rcx, [rel s_state_fn]
call path_join
.no_state_file:
; load state file into [rsp+128]
lea rdi, [rsp+24]
call json_new_obj
mov [rsp+128], rax
cmp byte [rsp+4232], 0
je .chk_thresh
lea rdi, [rsp+4232]
lea rsi, [rsp+80]
call read_file_all
test rax, rax
jz .chk_thresh
mov r14, rax
lea rdi, [rsp+24]
mov rsi, r14
mov rdx, [rsp+80]
call json_parse
mov r15, rax
mov rdi, r14
call free wrt ..plt
test r15, r15
jz .chk_thresh
cmp qword [r15+JVAL_TYPE], J_OBJ
jne .chk_thresh
mov [rsp+128], r15
.chk_thresh:
mov r14, [rsp+128]
mov rdi, r14
mov rsi, [rsp+120]
call json_obj_get
xor r15d, r15d
xor r12d, r12d
xor r13d, r13d
test rax, rax
jz .got_conv_state
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .got_conv_state
mov rbx, rax
mov rdi, rbx
lea rsi, [rel s_k_last_tok]
xor edx, edx
call json_obj_get_int
mov r15, rax
mov rdi, rbx
lea rsi, [rel s_k_last_bkt]
xor edx, edx
call json_obj_get_int
mov r12, rax
mov rdi, rbx
lea rsi, [rel s_k_last_stp]
xor edx, edx
call json_obj_get_int
mov r13, rax
.got_conv_state:
; r15=last_tokens, r12=last_bucket, r13=last_step
mov rax, [rsp+104]
test rax, rax
jle .emit_empty
cmp rax, [rsp+88]
jge .above_thresh
; below threshold: reset if context_tokens * 10 <= last_tokens * 6
cmp byte [rsp+4232], 0
je .emit_empty
test r15, r15
jle .emit_empty
imul rax, rax, 10
imul rcx, r15, 6
cmp rax, rcx
jg .emit_empty
mov rdi, r14
mov rsi, [rsp+120]
call json_obj_remove
jmp .save_and_empty
.above_thresh:
; compacted_recently = (last_tokens > 0 && context_tokens * 10 <= last_tokens * 6)
xor ebp, ebp
test r15, r15
jle .calc_bkt
mov rax, [rsp+104]
imul rax, rax, 10
imul rcx, r15, 6
cmp rax, rcx
jg .calc_bkt
mov ebp, 1
.calc_bkt:
mov rax, [rsp+104]
xor edx, edx
div qword [rsp+88]
mov rbx, rax
test ebp, ebp
jnz .do_emit_reminder
cmp rbx, r12
jg .do_emit_reminder
mov rax, [rsp+112]
cmp rax, r13
jl .do_emit_reminder
sub rax, r13
cmp rax, [rsp+96]
jl .emit_empty
.do_emit_reminder:
; save state if state_path != ""
cmp byte [rsp+4232], 0
je .build_output
lea rdi, [rsp+24]
call json_new_obj
mov r15, rax
lea rdi, [rsp+24]
mov rsi, r15
lea rdx, [rel s_k_last_bkt]
mov rcx, rbx
call json_obj_set_int
lea rdi, [rsp+24]
mov rsi, r15
lea rdx, [rel s_k_last_stp]
mov rcx, [rsp+112]
call json_obj_set_int
lea rdi, [rsp+24]
mov rsi, r15
lea rdx, [rel s_k_last_tok]
mov rcx, [rsp+104]
call json_obj_set_int
lea rdi, [rsp+24]
mov rsi, r14
mov rdx, [rsp+120]
mov rcx, r15
call json_obj_set
cmp qword [r14+JVAL_COUNT], 32
jle .write_state_now
mov rax, [r14+JVAL_VAL]
test rax, rax
jz .write_state_now
mov r15, [rax+JKV_KEY]
mov rdi, r15
mov rsi, [rsp+120]
call cstr_eq
test eax, eax
jnz .write_state_now
mov rdi, r14
mov rsi, r15
call json_obj_remove
.write_state_now:
lea rdi, [rsp+56]
call sb_reset
mov rdi, r14
lea rsi, [rsp+56]
xor edx, edx
call json_write
lea rdi, [rsp+4232]
mov rsi, [rsp+56+SB_DATA]
mov rdx, [rsp+56+SB_LEN]
xor ecx, ecx
call write_text_atomic
.build_output:
mov rax, [rsp+104]
mov rcx, 1000
xor edx, edx
div rcx
cmp rax, 1
jae .k_ok
mov eax, 1
.k_ok:
lea rdi, [rsp+8328]
mov esi, 448
lea rdx, [rel s_fmt_reminder]
mov rcx, rax
mov r8, [rsp+112]
xor eax, eax
call snprintf wrt ..plt
lea rdi, [rsp+24]
call json_new_obj
mov rbx, rax
lea rdi, [rsp+24]
call json_new_obj
mov r12, rax
lea rdi, [rsp+24]
call json_new_obj
mov r13, rax
lea rdi, [rsp+24]
mov rsi, r13
lea rdx, [rel s_k_sysmsg]
lea rcx, [rsp+8328]
call json_obj_set_str
lea rdi, [rsp+24]
mov rsi, r12
lea rdx, [rel s_k_sysmsg]
mov rcx, r13
call json_obj_set
lea rdi, [rsp+24]
call json_new_arr
mov r14, rax
lea rdi, [rsp+24]
mov rsi, r14
mov rdx, r12
call json_arr_append
lea rdi, [rsp+24]
mov rsi, rbx
lea rdx, [rel s_k_inject]
mov rcx, r14
call json_obj_set
lea rdi, [rsp+24]
mov rsi, rbx
lea rdx, [rel s_k_term]
lea rcx, [rel s_empty_str]
call json_obj_set_str
lea rdi, [rsp+56]
call sb_reset
mov rdi, rbx
lea rsi, [rsp+56]
xor edx, edx
call json_write
mov rdi, [rsp+56+SB_DATA]
mov rsi, [rsp+56+SB_LEN]
jmp .write_stdout
.save_and_empty:
lea rdi, [rsp+56]
call sb_reset
mov rdi, r14
lea rsi, [rsp+56]
xor edx, edx
call json_write
lea rdi, [rsp+4232]
mov rsi, [rsp+56+SB_DATA]
mov rdx, [rsp+56+SB_LEN]
xor ecx, ecx
call write_text_atomic
.emit_empty:
lea rdi, [rel s_empty_json]
mov esi, 2
.write_stdout:
mov rdx, rsi
mov rsi, rdi
mov edi, STDOUT_FD
call write wrt ..plt
lea rdi, [rsp+56]
call sb_free
lea rdi, [rsp+24]
call arena_destroy
lea rdi, [rsp]
call sb_free
xor eax, eax
add rsp, 8792
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret