bits 64
default rel
%include "src/abi.inc"
%ifdef WIN64
extern win64_rt_init
extern win64_exit_process
%else
extern __libc_start_main
%endif
extern strcmp
extern dprintf
extern arena_init
extern arena_destroy
extern json_new_obj
extern json_new_arr
extern json_arr_append
extern json_obj_get
extern json_obj_get_str
extern json_obj_get_int
extern json_obj_set
extern json_obj_set_str
extern json_obj_set_int
extern json_obj_set_bool
extern json_parse
extern sha256_hex
extern sanitize_error_text
extern infer_family
extern resolve_thinking_level_for_custom_model
extern build_custom_model_entry
extern gemini_to_openai_request
extern strip_openai_cache_control
extern next_lower_reasoning_effort
extern cstr_starts_with
global _start
global main
section .rodata
s_empty: db 0
s_sha_empty: db "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855", 0
s_err_in: db "bad auth gsk_secret123456 and mytoken99", 0
s_err_sec: db "mytoken99", 0
s_err_exp: db "bad auth REDACTED_KEY and REDACTED_KEY", 0
s_deep: db "opc/deepseek-v4.1-flash", 0
s_deep_full: db "gemini-api://opc/deepseek-v4.1-flash", 0
s_max_lc: db "max", 0
s_max_uc: db "MAX", 0
s_xhigh: db "xhigh", 0
s_high: db "high", 0
s_err_max: db "invalid value: max", 0
s_err_xh: db "invalid enum xhigh", 0
s_err_unsup: db "reasoning_effort unsupported", 0
s_claude: db "claude-opus-4.6", 0
s_or: db "openrouter", 0
s_24h: db "24h", 0
s_agy_pfx: db "agy-", 0
s_eph: db "ephemeral", 0
k_id: db "id", 0
k_ctx: db "context", 0
k_modelName: db "modelName", 0
k_maxOut: db "maxOutputTokens", 0
k_thinkLvl: db "thinkingLevel", 0
k_promptCacheKey: db "prompt_cache_key", 0
k_promptCacheRet: db "prompt_cache_retention", 0
k_reasEff: db "reasoning_effort", 0
k_messages: db "messages", 0
k_content: db "content", 0
k_tools: db "tools", 0
k_cacheCtrl: db "cache_control", 0
k_type: db "type", 0
s_gem_sample:
db "{", 34, "systemInstruction", 34, ":{", 34, "parts", 34, ":[{", 34, "text", 34, ":", 34, "sys", 34, "}]},",
db 34, "contents", 34, ":[{", 34, "role", 34, ":", 34, "user", 34, ",", 34, "parts", 34, ":[{", 34, "text", 34, ":", 34, "hi", 34, "}]}],",
db 34, "tools", 34, ":[{", 34, "functionDeclarations", 34, ":[{", 34, "name", 34, ":", 34, "fn1", 34, ",", 34, "description", 34, ":", 34, "d", 34, ",", 34, "parameters", 34, ":{", 34, "type", 34, ":", 34, "OBJECT", 34, "}}]}]}", 0
s_pass: db "UNIT_PASS: %s", 10, 0
s_fail: db "UNIT_FAIL: %s", 10, 0
n_sha: db "sha256_empty", 0
n_san: db "sanitize_error_text", 0
n_mod: db "build_custom_model_entry", 0
n_cl1: db "gemini_to_openai_claude_cache_and_effort", 0
n_cl2: db "strip_openai_cache_control", 0
n_eff: db "next_lower_reasoning_effort", 0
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
report_chk:
push rbx
mov rbx, rsi
test edi, edi
jz .bad
mov edi, STDOUT_FD
lea rsi, [rel s_pass]
mov rdx, rbx
xor eax, eax
call dprintf wrt ..plt
mov eax, 1
pop rbx
ret
.bad:
mov edi, STDERR_FD
lea rsi, [rel s_fail]
mov rdx, rbx
xor eax, eax
call dprintf wrt ..plt
xor eax, eax
pop rbx
ret
main:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 584
; P=6(48)+F=584+8=640 -> aligned!
; [0..31]=outgoing args, [32..63]=arena, [64..128]=sha_hex(65), [136..391]=err_buf(256), [392]=slug, [400]=changed, [408]=claude_req
xor r12d, r12d
lea rdi, [rsp+32]
call arena_init
; 1) sha256_hex("", 0)
lea rdi, [rel s_empty]
xor esi, esi
lea rdx, [rsp+64]
call sha256_hex
lea rdi, [rsp+64]
lea rsi, [rel s_sha_empty]
call strcmp wrt ..plt
test eax, eax
sete dil
movzx edi, dil
lea rsi, [rel n_sha]
call report_chk
test eax, eax
jnz .t2
inc r12d
.t2:
; 2) sanitize_error_text
lea rdi, [rel s_err_in]
lea rsi, [rel s_err_sec]
lea rdx, [rsp+136]
mov ecx, 256
call sanitize_error_text
lea rdi, [rsp+136]
lea rsi, [rel s_err_exp]
call strcmp wrt ..plt
test eax, eax
sete dil
movzx edi, dil
lea rsi, [rel n_san]
call report_chk
test eax, eax
jnz .t3
inc r12d
.t3:
; 3) build_custom_model_entry
lea rdi, [rsp+32]
call json_new_obj
mov r13, rax
lea rdi, [rsp+32]
mov rsi, r13
lea rdx, [rel k_id]
lea rcx, [rel s_deep]
call json_obj_set_str
lea rdi, [rsp+32]
mov rsi, r13
lea rdx, [rel k_ctx]
mov ecx, 1000000
call json_obj_set_int
lea rdi, [rel s_max_lc]
call resolve_thinking_level_for_custom_model
mov r14, rax
lea r9, [rsp+392]
lea rdi, [rsp+32]
mov rsi, r13
mov rdx, MAX_CONTEXT_DEFAULT
mov rcx, MAX_OUTPUT_DEFAULT
mov r8, r14
call build_custom_model_entry
mov r15, rax
xor ebx, ebx
test r15, r15
jz .t3_rep
mov rdi, [rsp+392]
lea rsi, [rel s_deep]
call strcmp wrt ..plt
test eax, eax
jnz .t3_rep
mov rdi, r15
lea rsi, [rel k_modelName]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
lea rsi, [rel s_deep_full]
call strcmp wrt ..plt
test eax, eax
jnz .t3_rep
mov rdi, r15
lea rsi, [rel k_maxOut]
xor edx, edx
call json_obj_get_int
cmp rax, MAX_OUTPUT_DEFAULT
jne .t3_rep
mov rdi, r15
lea rsi, [rel k_thinkLvl]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
lea rsi, [rel s_max_uc]
call strcmp wrt ..plt
test eax, eax
jnz .t3_rep
mov ebx, 1
.t3_rep:
mov edi, ebx
lea rsi, [rel n_mod]
call report_chk
test eax, eax
jnz .t4
inc r12d
.t4:
; 4) gemini_to_openai_request for Claude + cache + reasoning
lea rdi, [rel s_gem_sample]
; count len cleanly via cstr strlen equivalent -> pass fixed json len or strlen
mov r13, rdi
xor edx, edx
.slen:
cmp byte [r13+rdx], 0
je .s_parse
inc rdx
jmp .slen
.s_parse:
lea rdi, [rsp+32]
mov rsi, r13
call json_parse
mov r13, rax
lea rax, [rel s_max_lc]
mov [rsp], rax
lea rax, [rel s_or]
mov [rsp+8], rax
mov qword [rsp+16], 1
lea rax, [rel s_24h]
mov [rsp+24], rax
lea rdi, [rsp+32]
mov rsi, r13
lea rdx, [rel s_claude]
xor ecx, ecx
xor r8d, r8d
mov r9d, 32768
call gemini_to_openai_request
mov [rsp+408], rax
mov r14, rax
xor ebx, ebx
test r14, r14
jz .t4_rep
mov rdi, r14
lea rsi, [rel k_promptCacheKey]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
lea rsi, [rel s_agy_pfx]
call cstr_starts_with
test eax, eax
jz .t4_rep
mov rdi, r14
lea rsi, [rel k_promptCacheRet]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
lea rsi, [rel s_24h]
call strcmp wrt ..plt
test eax, eax
jnz .t4_rep
mov rdi, r14
lea rsi, [rel k_reasEff]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
lea rsi, [rel s_max_lc]
call strcmp wrt ..plt
test eax, eax
jnz .t4_rep
; check messages[0].content[0].cache_control.type == "ephemeral"
mov rdi, r14
lea rsi, [rel k_messages]
call json_obj_get
test rax, rax
jz .t4_rep
cmp qword [rax+JVAL_TYPE], J_ARR
jne .t4_rep
mov rax, [rax+JVAL_VAL]
test rax, rax
jz .t4_rep
mov rdi, [rax+JELEM_VAL]
lea rsi, [rel k_content]
call json_obj_get
test rax, rax
jz .t4_rep
cmp qword [rax+JVAL_TYPE], J_ARR
jne .t4_rep
mov rax, [rax+JVAL_VAL]
test rax, rax
jz .t4_rep
mov rdi, [rax+JELEM_VAL]
lea rsi, [rel k_cacheCtrl]
call json_obj_get
test rax, rax
jz .t4_rep
mov rdi, rax
lea rsi, [rel k_type]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
lea rsi, [rel s_eph]
call strcmp wrt ..plt
test eax, eax
jnz .t4_rep
; check last tool cache_control
mov rdi, r14
lea rsi, [rel k_tools]
call json_obj_get
test rax, rax
jz .t4_rep
cmp qword [rax+JVAL_TYPE], J_ARR
jne .t4_rep
mov rcx, [rax+JVAL_VAL]
test rcx, rcx
jz .t4_rep
.last_t:
cmp qword [rcx+JELEM_NEXT], 0
je .got_lt
mov rcx, [rcx+JELEM_NEXT]
jmp .last_t
.got_lt:
mov rdi, [rcx+JELEM_VAL]
lea rsi, [rel k_cacheCtrl]
call json_obj_get
test rax, rax
jz .t4_rep
mov ebx, 1
.t4_rep:
mov edi, ebx
lea rsi, [rel n_cl1]
call report_chk
test eax, eax
jnz .t5
inc r12d
.t5:
; 5) strip_openai_cache_control
mov dword [rsp+400], 0
lea rdi, [rsp+32]
mov rsi, [rsp+408]
lea rdx, [rsp+400]
call strip_openai_cache_control
mov r14, rax
xor ebx, ebx
cmp dword [rsp+400], 1
jne .t5_rep
test r14, r14
jz .t5_rep
mov rdi, r14
lea rsi, [rel k_messages]
call json_obj_get
test rax, rax
jz .t5_rep
mov rax, [rax+JVAL_VAL]
mov rdi, [rax+JELEM_VAL]
lea rsi, [rel k_content]
call json_obj_get
test rax, rax
jz .t5_rep
cmp qword [rax+JVAL_TYPE], J_STR
jne .t5_rep
mov rdi, r14
lea rsi, [rel k_tools]
call json_obj_get
mov rcx, [rax+JVAL_VAL]
mov rdi, [rcx+JELEM_VAL]
lea rsi, [rel k_cacheCtrl]
call json_obj_get
test rax, rax
jnz .t5_rep
mov ebx, 1
.t5_rep:
mov edi, ebx
lea rsi, [rel n_cl2]
call report_chk
test eax, eax
jnz .t6
inc r12d
.t6:
; 6) next_lower_reasoning_effort
xor ebx, ebx
lea rdi, [rel s_max_lc]
lea rsi, [rel s_err_max]
call next_lower_reasoning_effort
mov rdi, rax
lea rsi, [rel s_xhigh]
call strcmp wrt ..plt
test eax, eax
jnz .t6_rep
lea rdi, [rel s_xhigh]
lea rsi, [rel s_err_xh]
call next_lower_reasoning_effort
mov rdi, rax
lea rsi, [rel s_high]
call strcmp wrt ..plt
test eax, eax
jnz .t6_rep
lea rdi, [rel s_max_lc]
lea rsi, [rel s_err_unsup]
call next_lower_reasoning_effort
cmp byte [rax], 0
jne .t6_rep
mov ebx, 1
.t6_rep:
mov edi, ebx
lea rsi, [rel n_eff]
call report_chk
test eax, eax
jnz .done
inc r12d
.done:
lea rdi, [rsp+32]
call arena_destroy
xor eax, eax
test r12d, r12d
setnz al
add rsp, 584
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret