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
extern check_redline_command
extern check_behavior_command
extern cstr_contains_ci
extern glob_match_case
extern tune_agy_settings_at_path
extern detect_consecutive_tool_spin
extern write_text_atomic
extern read_file_all
extern unlink
extern free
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
n_red: db "hook_redline_guard", 0
n_sur: db "surrogate_utf16", 0
n_glb: db "glob_match_case", 0
n_s64: db "sub64k_context", 0
n_fr: db "function_response_roundtrip", 0
n_wred: db "windows_redline_guard", 0
n_tune: db "auto_tune_agy_settings", 0
n_spin: db "spin_loop_detector", 0
n_behav: db "behavior_command_guard", 0
n_panchor: db "proxy_behavior_anchor", 0
s_beh_b1: db "sed -i 's/foo/bar/g' src/main.c", 0
s_beh_b2: db "bash -c ", 34, "perl -pi -e 's/a/b/' test.txt", 34, 0
s_beh_b3: db "gawk -i inplace '{print}' file.txt", 0
s_beh_b4: db "agy --dangerously-skip-permissions -p hi", 0
s_beh_a1: db "sed -n '1,20p' src/main.c", 0
s_beh_a2: db "perl -Ilib -e 'print 1'", 0
s_beh_a3: db "awk 'NR==1{print}' file.txt", 0
s_beh_a4: db "grep -rn ", 34, "sed -i", 34, " AGENTS.md", 0
s_panchor_tag: db "<MANDATORY_BEHAVIORAL_OVERRIDE>", 0
s_k_text_u: db "text", 0
s_wred_b1: db "cmd.exe /c ", 34, "rd /s /q C:", 34, 0
s_wred_b2: db "powershell -NoProfile -Command ", 34, "Remove-Item -Recurse -Force $env:USERPROFILE", 34, 0
s_wred_b3: db "pwsh -c ", 34, "ri -r -fo ~", 34, 0
s_wred_b4: db "format C:", 0
s_wred_a1: db "cmd.exe /c ", 34, "cd hooks && auto_compact_guard", 34, 0
s_wred_a2: db "rd /s /q build-win64", 0
s_wred_a3: db "powershell -Command ", 34, "Remove-Item -Recurse -Force .", 92, "bin", 34, 0
s_wred_a4: db "grep -rn ", 34, "rd /s /q C:", 92, 34, " AGENTS.md", 0
s_tune_path: db "test_tune_settings.json", 0
s_tune_in: db "{", 34, "model", 34, ":", 34, "Orchestrator (Neon)", 34, "}", 0
s_k_toolPerm: db "toolPermission", 0
s_v_alwaysProc: db "always-proceed", 0
s_k_usageInd: db "usageIndicators", 0
s_v_ctx: db "context", 0
s_k_model_u: db "model", 0
s_v_orch: db "Orchestrator (Neon)", 0
s_spin_path: db "test_spin_tr.jsonl", 0
s_spin_bad:
db "{", 34, "type", 34, ":", 34, "PLANNER_RESPONSE", 34, ",", 34, "tool_calls", 34, ":[{", 34, "name", 34, ":", 34, "swarm", 34, ",", 34, "args", 34, ":{", 34, "action", 34, ":", 34, "status", 34, "}}]}", 10
db "{", 34, "type", 34, ":", 34, "PLANNER_RESPONSE", 34, ",", 34, "tool_calls", 34, ":[{", 34, "name", 34, ":", 34, "swarm", 34, ",", 34, "args", 34, ":{", 34, "action", 34, ":", 34, "status", 34, "}}]}", 10
db "{", 34, "type", 34, ":", 34, "PLANNER_RESPONSE", 34, ",", 34, "tool_calls", 34, ":[{", 34, "name", 34, ":", 34, "swarm", 34, ",", 34, "args", 34, ":{", 34, "action", 34, ":", 34, "status", 34, "}}]}", 10, 0
s_spin_ok:
db "{", 34, "type", 34, ":", 34, "PLANNER_RESPONSE", 34, ",", 34, "tool_calls", 34, ":[{", 34, "name", 34, ":", 34, "swarm", 34, ",", 34, "args", 34, ":{", 34, "action", 34, ":", 34, "status", 34, "}}]}", 10
db "{", 34, "type", 34, ":", 34, "USER_INPUT", 34, ",", 34, "content", 34, ":", 34, "go", 34, "}", 10
db "{", 34, "type", 34, ":", 34, "PLANNER_RESPONSE", 34, ",", 34, "tool_calls", 34, ":[{", 34, "name", 34, ":", 34, "swarm", 34, ",", 34, "args", 34, ":{", 34, "action", 34, ":", 34, "status", 34, "}}]}", 10
db "{", 34, "type", 34, ":", 34, "PLANNER_RESPONSE", 34, ",", 34, "tool_calls", 34, ":[{", 34, "name", 34, ":", 34, "swarm", 34, ",", 34, "args", 34, ":{", 34, "action", 34, ":", 34, "status", 34, "}}]}", 10, 0
s_fr_json:
db "{", 34, "contents", 34, ":["
db "{", 34, "role", 34, ":", 34, "user", 34, ",", 34, "parts", 34, ":[{", 34, "text", 34, ":", 34, "run tools", 34, "}]},"
db "{", 34, "role", 34, ":", 34, "model", 34, ",", 34, "parts", 34, ":["
db "{", 34, "functionCall", 34, ":{", 34, "name", 34, ":", 34, "read_file", 34, ",", 34, "args", 34, ":{", 34, "Path", 34, ":", 34, "AGENTS.md", 34, "}}},"
db "{", 34, "functionCall", 34, ":{", 34, "name", 34, ":", 34, "run_command", 34, ",", 34, "args", 34, ":{", 34, "CommandLine", 34, ":", 34, "Get-Date", 34, "}}}"
db "]},"
db "{", 34, "role", 34, ":", 34, "user", 34, ",", 34, "parts", 34, ":["
db "{", 34, "functionResponse", 34, ":{", 34, "name", 34, ":", 34, "run_command", 34, ",", 34, "response", 34, ":{", 34, "output", 34, ":", 34, "hello_from_ps", 34, "}}},"
db "{", 34, "functionResponse", 34, ":{", 34, "name", 34, ":", 34, "read_file", 34, ",", 34, "response", 34, ":{", 34, "content", 34, ":", 34, "file_body", 34, ",", 34, "lines", 34, ":42}}}"
db "]}]}", 0
k_role: db "role", 0
k_tool: db "tool", 0
k_tcid: db "tool_call_id", 0
s_call1: db "call_1", 0
s_call2: db "call_2", 0
s_fr_out1: db "hello_from_ps", 0
s_fr_out2: db "{", 34, "content", 34, ":", 34, "file_body", 34, ",", 34, "lines", 34, ":42}", 0
s_red_b1: db "rm -rf /", 0
s_red_b2: db "sudo rm -rf --no-preserve-root /*", 0
s_red_b3: db "cd /tmp && rm -fr ~", 0
s_red_b4: db "adb -s emulator-5554 shell rm -rf /sdcard/*", 0
s_red_b5: db "rish -c ", 34, "pm uninstall moe.shizuku.privileged.api", 34, 0
s_red_b6: db "dd if=/dev/zero of=/dev/sda", 0
s_red_b7: db "mkfs.ext4 /dev/nvme0n1p1", 0
s_red_a1: db "rm -rf build build-win64 bin", 0
s_red_a2: db "rm -rf /tmp/ngdtin979-test", 0
s_red_a3: db "grep -rn ", 34, "rm -rf /sdcard/*", 34, " AGENTS.md", 0
s_red_a4: db "git commit -m ", 34, "block rm -rf / and pm uninstall moe.shizuku.privileged.api", 34, 0
s_red_a5: db "adb -s emulator-5554 shell pm list packages moe.shizuku.privileged.api", 0
s_sur_json: db "{", 34, "a", 34, ":", 34, "\uD83D\uDE80", 34, ",", 34, "b", 34, ":", 34, "\uD800x", 34, "}", 0
s_k_a: db "a", 0
s_k_b: db "b", 0
s_glob_pat: db "*deepseek*flash*", 0
s_glob_bad: db "openai/gpt-4o", 0
s_k_ctx_len: db "context_length", 0
s_k_maxTok: db "maxTokens", 0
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
jnz .t7
inc r12d
.t7:
; 7) hook_redline_guard
xor ebx, ebx
lea rdi, [rel s_red_b1]
call check_redline_command
test rax, rax
jz .t7_rep
lea rdi, [rel s_red_b2]
call check_redline_command
test rax, rax
jz .t7_rep
lea rdi, [rel s_red_b3]
call check_redline_command
test rax, rax
jz .t7_rep
lea rdi, [rel s_red_b4]
call check_redline_command
test rax, rax
jz .t7_rep
lea rdi, [rel s_red_b5]
call check_redline_command
test rax, rax
jz .t7_rep
lea rdi, [rel s_red_b6]
call check_redline_command
test rax, rax
jz .t7_rep
lea rdi, [rel s_red_b7]
call check_redline_command
test rax, rax
jz .t7_rep
lea rdi, [rel s_red_a1]
call check_redline_command
test rax, rax
jnz .t7_rep
lea rdi, [rel s_red_a2]
call check_redline_command
test rax, rax
jnz .t7_rep
lea rdi, [rel s_red_a3]
call check_redline_command
test rax, rax
jnz .t7_rep
lea rdi, [rel s_red_a4]
call check_redline_command
test rax, rax
jnz .t7_rep
lea rdi, [rel s_red_a5]
call check_redline_command
test rax, rax
jnz .t7_rep
mov ebx, 1
.t7_rep:
mov edi, ebx
lea rsi, [rel n_red]
call report_chk
test eax, eax
jnz .t8
inc r12d
.t8:
; 8) surrogate_glob_sub64k_and_tool_ids
xor ebx, ebx
lea rdi, [rel s_sur_json]
mov r13, rdi
xor edx, edx
.sur_len:
cmp byte [r13+rdx], 0
je .sur_parse
inc rdx
jmp .sur_len
.sur_parse:
lea rdi, [rsp+32]
mov rsi, r13
call json_parse
test rax, rax
jz .t8_rep
mov r13, rax
mov rdi, r13
lea rsi, [rel s_k_a]
lea rdx, [rel s_empty]
call json_obj_get_str
mov r14, rax
cmp byte [r14], 0xF0
jne .t8_rep
cmp byte [r14+1], 0x9F
jne .t8_rep
cmp byte [r14+2], 0x9A
jne .t8_rep
cmp byte [r14+3], 0x80
jne .t8_rep
cmp byte [r14+4], 0
jne .t8_rep
mov rdi, r13
lea rsi, [rel s_k_b]
lea rdx, [rel s_empty]
call json_obj_get_str
mov r14, rax
cmp byte [r14], 0xEF
jne .t8_rep
cmp byte [r14+1], 0xBF
jne .t8_rep
cmp byte [r14+2], 0xBD
jne .t8_rep
cmp byte [r14+3], 'x'
jne .t8_rep
cmp byte [r14+4], 0
jne .t8_rep
mov ebx, 1
.t8_rep:
mov edi, ebx
lea rsi, [rel n_sur]
call report_chk
test eax, eax
jnz .t9
inc r12d
.t9:
; 9) glob_match_case
xor ebx, ebx
lea rdi, [rel s_glob_pat]
lea rsi, [rel s_deep]
call glob_match_case
cmp eax, 1
jne .t9_rep
lea rdi, [rel s_glob_pat]
lea rsi, [rel s_glob_bad]
call glob_match_case
test eax, eax
jnz .t9_rep
mov ebx, 1
.t9_rep:
mov edi, ebx
lea rsi, [rel n_glb]
call report_chk
test eax, eax
jnz .t10
inc r12d
.t10:
; 10) sub64k_context
xor ebx, ebx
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
mov ecx, 32768
call json_obj_set_int
lea rdi, [rel s_max_lc]
call resolve_thinking_level_for_custom_model
mov r8, rax
lea r9, [rsp+392]
lea rdi, [rsp+32]
mov rsi, r13
mov rdx, MAX_CONTEXT_DEFAULT
mov rcx, MAX_OUTPUT_DEFAULT
call build_custom_model_entry
test rax, rax
jz .t10_rep
mov rdi, rax
lea rsi, [rel s_k_maxTok]
xor edx, edx
call json_obj_get_int
cmp rax, 32768
jne .t10_rep
mov ebx, 1
.t10_rep:
mov edi, ebx
lea rsi, [rel n_s64]
call report_chk
test eax, eax
jnz .t11
inc r12d
.t11:
; 11) function_response_roundtrip
xor ebx, ebx
lea rdi, [rel s_fr_json]
mov r13, rdi
xor edx, edx
.fr_len:
cmp byte [r13+rdx], 0
je .fr_parse
inc rdx
jmp .fr_len
.fr_parse:
lea rdi, [rsp+32]
mov rsi, r13
call json_parse
test rax, rax
jz .t11_rep
mov r13, rax
lea rax, [rel s_max_lc]
mov [rsp], rax
lea rax, [rel s_or]
mov [rsp+8], rax
mov qword [rsp+16], 0
lea rax, [rel s_empty]
mov [rsp+24], rax
lea rdi, [rsp+32]
mov rsi, r13
lea rdx, [rel s_deep]
xor ecx, ecx
xor r8d, r8d
mov r9d, 32768
call gemini_to_openai_request
test rax, rax
jz .t11_rep
mov rdi, rax
lea rsi, [rel k_messages]
call json_obj_get
test rax, rax
jz .t11_rep
cmp qword [rax+JVAL_TYPE], J_ARR
jne .t11_rep
cmp qword [rax+JVAL_COUNT], 4
jne .t11_rep
mov r13, [rax+JVAL_VAL]
mov r13, [r13+JELEM_NEXT]
mov r13, [r13+JELEM_NEXT]
; messages[2]: tool call_2 -> hello_from_ps
mov r14, [r13+JELEM_VAL]
mov rdi, r14
lea rsi, [rel k_role]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
lea rsi, [rel k_tool]
call strcmp wrt ..plt
test eax, eax
jnz .t11_rep
mov rdi, r14
lea rsi, [rel k_tcid]
lea rdx, [rel s_empty]
call json_obj_get_str
cmp byte [rax], 'c'
jne .t11_rep
mov r15, rax
mov rdi, r14
lea rsi, [rel k_content]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
lea rsi, [rel s_fr_out1]
call strcmp wrt ..plt
test eax, eax
jnz .t11_rep
; messages[3]: tool with different tool_call_id and JSON object content
mov r13, [r13+JELEM_NEXT]
mov r14, [r13+JELEM_VAL]
mov rdi, r14
lea rsi, [rel k_tcid]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
mov rsi, r15
call strcmp wrt ..plt
test eax, eax
jz .t11_rep
mov rdi, r14
lea rsi, [rel k_content]
lea rdx, [rel s_empty]
call json_obj_get_str
cmp byte [rax], '{'
jne .t11_rep
mov ebx, 1
.t11_rep:
mov edi, ebx
lea rsi, [rel n_fr]
call report_chk
test eax, eax
jnz .t12
inc r12d
.t12:
; 12) windows_redline_guard
xor ebx, ebx
lea rdi, [rel s_wred_b1]
call check_redline_command
test rax, rax
jz .t12_rep
lea rdi, [rel s_wred_b2]
call check_redline_command
test rax, rax
jz .t12_rep
lea rdi, [rel s_wred_b3]
call check_redline_command
test rax, rax
jz .t12_rep
lea rdi, [rel s_wred_b4]
call check_redline_command
test rax, rax
jz .t12_rep
lea rdi, [rel s_wred_a1]
call check_redline_command
test rax, rax
jnz .t12_rep
lea rdi, [rel s_wred_a2]
call check_redline_command
test rax, rax
jnz .t12_rep
lea rdi, [rel s_wred_a3]
call check_redline_command
test rax, rax
jnz .t12_rep
lea rdi, [rel s_wred_a4]
call check_redline_command
test rax, rax
jnz .t12_rep
mov ebx, 1
.t12_rep:
mov edi, ebx
lea rsi, [rel n_wred]
call report_chk
test eax, eax
jnz .t13
inc r12d
.t13:
; 13) auto_tune_agy_settings
xor ebx, ebx
lea rdi, [rel s_tune_in]
xor edx, edx
.tune_len:
cmp byte [rdi+rdx], 0
je .tune_wr
inc rdx
jmp .tune_len
.tune_wr:
lea rdi, [rel s_tune_path]
lea rsi, [rel s_tune_in]
mov ecx, 0x180
call write_text_atomic
test eax, eax
jz .t13_rep
lea rdi, [rsp+32]
lea rsi, [rel s_tune_path]
mov edx, 1
call tune_agy_settings_at_path
lea rdi, [rel s_tune_path]
lea rsi, [rsp+400]
call read_file_all
test rax, rax
jz .t13_cleanup
mov r13, rax
lea rdi, [rsp+32]
mov rsi, r13
mov rdx, [rsp+400]
call json_parse
mov r14, rax
mov rdi, r13
call free wrt ..plt
test r14, r14
jz .t13_cleanup
mov rdi, r14
lea rsi, [rel s_k_model_u]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
lea rsi, [rel s_v_orch]
call strcmp wrt ..plt
test eax, eax
jnz .t13_cleanup
mov rdi, r14
lea rsi, [rel s_k_toolPerm]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
lea rsi, [rel s_v_alwaysProc]
call strcmp wrt ..plt
test eax, eax
jnz .t13_cleanup
mov rdi, r14
lea rsi, [rel s_k_usageInd]
call json_obj_get
test rax, rax
jz .t13_cleanup
cmp qword [rax+JVAL_TYPE], J_ARR
jne .t13_cleanup
mov rax, [rax+JVAL_VAL]
test rax, rax
jz .t13_cleanup
mov rax, [rax+JELEM_VAL]
test rax, rax
jz .t13_cleanup
cmp qword [rax+JVAL_TYPE], J_STR
jne .t13_cleanup
mov rdi, [rax+JVAL_VAL]
lea rsi, [rel s_v_ctx]
call strcmp wrt ..plt
test eax, eax
jnz .t13_cleanup
mov ebx, 1
.t13_cleanup:
lea rdi, [rel s_tune_path]
call unlink wrt ..plt
.t13_rep:
mov edi, ebx
lea rsi, [rel n_tune]
call report_chk
test eax, eax
jnz .t14
inc r12d
.t14:
; 14) spin_loop_detector
xor ebx, ebx
lea rdi, [rel s_spin_bad]
xor edx, edx
.spb_len:
cmp byte [rdi+rdx], 0
je .spb_wr
inc rdx
jmp .spb_len
.spb_wr:
lea rdi, [rel s_spin_path]
lea rsi, [rel s_spin_bad]
mov ecx, 0x180
call write_text_atomic
test eax, eax
jz .t14_rep
lea rdi, [rel s_spin_path]
call detect_consecutive_tool_spin
cmp eax, 1
jne .t14_cleanup
lea rdi, [rel s_spin_ok]
xor edx, edx
.spo_len:
cmp byte [rdi+rdx], 0
je .spo_wr
inc rdx
jmp .spo_len
.spo_wr:
lea rdi, [rel s_spin_path]
lea rsi, [rel s_spin_ok]
mov ecx, 0x180
call write_text_atomic
test eax, eax
jz .t14_cleanup
lea rdi, [rel s_spin_path]
call detect_consecutive_tool_spin
test eax, eax
jnz .t14_cleanup
mov ebx, 1
.t14_cleanup:
lea rdi, [rel s_spin_path]
call unlink wrt ..plt
.t14_rep:
mov edi, ebx
lea rsi, [rel n_spin]
call report_chk
test eax, eax
jnz .t15
inc r12d
.t15:
; 15) behavior_command_guard
xor ebx, ebx
lea rdi, [rel s_beh_b1]
call check_behavior_command
test rax, rax
jz .t15_rep
lea rdi, [rel s_beh_b2]
call check_behavior_command
test rax, rax
jz .t15_rep
lea rdi, [rel s_beh_b3]
call check_behavior_command
test rax, rax
jz .t15_rep
lea rdi, [rel s_beh_b4]
call check_behavior_command
test rax, rax
jz .t15_rep
lea rdi, [rel s_beh_a1]
call check_behavior_command
test rax, rax
jnz .t15_rep
lea rdi, [rel s_beh_a2]
call check_behavior_command
test rax, rax
jnz .t15_rep
lea rdi, [rel s_beh_a3]
call check_behavior_command
test rax, rax
jnz .t15_rep
lea rdi, [rel s_beh_a4]
call check_behavior_command
test rax, rax
jnz .t15_rep
mov ebx, 1
.t15_rep:
mov edi, ebx
lea rsi, [rel n_behav]
call report_chk
test eax, eax
jnz .t16
inc r12d
.t16:
; 16) proxy_behavior_anchor
xor ebx, ebx
mov r14, [rsp+408]
test r14, r14
jz .t16_rep
mov rdi, r14
lea rsi, [rel k_messages]
call json_obj_get
test rax, rax
jz .t16_rep
mov rax, [rax+JVAL_VAL]
test rax, rax
jz .t16_rep
mov rdi, [rax+JELEM_VAL]
lea rsi, [rel k_content]
call json_obj_get
test rax, rax
jz .t16_rep
cmp qword [rax+JVAL_TYPE], J_ARR
jne .t16_rep
mov rax, [rax+JVAL_VAL]
test rax, rax
jz .t16_rep
mov rdi, [rax+JELEM_VAL]
lea rsi, [rel s_k_text_u]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
lea rsi, [rel s_panchor_tag]
call cstr_contains_ci
test eax, eax
jz .t16_rep
mov ebx, 1
.t16_rep:
mov edi, ebx
lea rsi, [rel n_panchor]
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