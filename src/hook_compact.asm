bits 64
default rel
%include "src/abi.inc"
extern read
extern write
extern free
extern memcpy
extern getenv
extern snprintf
extern strlen
extern strcmp
extern __errno_location
extern sb_init
extern sb_free
extern sb_reset
extern sb_append
extern sb_append_cstr
extern sb_append_char
extern auto_tune_agy_settings_if_present
extern cstr_eq
extern cstr_ieq
extern cstr_starts_with
extern cstr_trim_inplace
extern parse_i64_clamped
extern path_join
extern file_stat
extern is_regular_file
extern read_file_all
extern read_file_tail
extern write_text_atomic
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
extern json_obj_remove
extern json_parse
extern json_write
global hook_compact_main
section .rodata
s_empty_json: db "{}", 0
s_allow_json: db "{", 34, "decision", 34, ":", 34, "allow", 34, "}", 0
s_env_thresh: db "AGY_AUTO_COMPACT_THRESHOLD", 0
s_env_cool: db "AGY_AUTO_COMPACT_STEP_COOLDOWN", 0
s_env_act_set: db "AGY_ACTIVE_SETTINGS", 0
s_env_redline: db "AGY_HOOK_REDLINE_GUARD", 0
s_env_mem_prime: db "AGY_HOOK_MEMORY_PRIME", 0
s_env_auto_tune: db "AGY_HOOK_AUTO_TUNE", 0
s_env_rt_prime: db "AGY_HOOK_RUNTIME_PRIME", 0
s_env_loop_guard: db "AGY_HOOK_LOOP_GUARD", 0
s_env_behav_guard: db "AGY_HOOK_BEHAVIOR_GUARD", 0
s_env_behav_imprint: db "AGY_HOOK_BEHAVIOR_IMPRINT", 0
s_env_bloat_guard: db "AGY_HOOK_BLOAT_GUARD", 0
s_env_bloat_bytes: db "AGY_BLOAT_BYTES", 0
s_env_bloat_steps: db "AGY_BLOAT_STEPS", 0
s_k_last_bloat: db "last_bloat_step", 0
s_fmt_bloat: db "[session-bloat] Transcript reached %ld KB (%ld steps). High risk of context inertia and gateway 524 timeouts: persist state to ./MEMORY.md and start a fresh focused session for new major tasks instead of extending this bloated thread.", 0
s_behav_lock_sess: db "[behavioral-lock] MANDATORY OVERRIDE (~/.gemini/AGENTS.md): Execute concurrent 3-Order Reflection (Pre/In-Flight/Post). Read before editing; prove with real execution + negative controls before claiming PASS. Edit files ONLY via edit_file/write_file (sed -i, perl -i, awk -i inplace are hard-blocked; zero blank lines in code; braced multi-line if/else; C-style casts with * on name; zero emojis/AI watermarks; zero secrets). On 2 failures or identical outputs, trigger 3-Order Epistemic Reset; keep model=", 34, "inherit", 34, " for subagents.", 0
s_behav_lock_ckpt: db "[behavioral-lock] Post-compaction re-anchor: ~/.gemini/AGENTS.md remains NON-NEGOTIABLE. Maintain concurrent 3-Order Reflection, read/verify reality with negative controls, edit files ONLY via edit_file/write_file (zero blank lines in code, C-style casts with * on name, zero emojis/AI watermarks, zero secrets), and keep model=", 34, "inherit", 34, " for subagents.", 0
s_k_event: db "hookEventName", 0
s_ev_pretool: db "PreToolUse", 0
s_ev_sess: db "SessionStart", 0
s_k_toolcall: db "toolCall", 0
s_k_name: db "name", 0
s_k_args: db "args", 0
s_k_cmdline: db "CommandLine", 0
s_tool_runcmd: db "run_command", 0
s_k_cwd: db "cwd", 0
s_k_ws: db "workspacePaths", 0
s_k_decision: db "decision", 0
s_k_reason: db "reason", 0
s_deny: db "deny", 0
s_k_inv: db "invocationNum", 0
s_k_conv: db "conversationId", 0
s_k_tr: db "transcriptPath", 0
s_k_art: db "artifactDirectoryPath", 0
s_k_step: db "initialNumSteps", 0
s_k_type: db "type", 0
s_k_model: db "model", 0
s_k_cmc: db "customModelsConfig", 0
s_k_cm: db "customModels", 0
s_k_maxtok: db "maxTokens", 0
s_pfx_gemapi: db "gemini-api://", 0
s_auto: db "auto", 0
s_user_inp: db "USER_INPUT", 0
s_planner: db "PLANNER_RESPONSE", 0
s_checkpoint: db "CHECKPOINT", 0
s_k_tool_calls: db "tool_calls", 0
s_k_in_tok: db "input_tokens", 0
s_k_cache_tok: db "cache_read_tokens", 0
s_k_out_tok: db "output_tokens", 0
s_k_last_tok: db "last_tokens", 0
s_k_last_bkt: db "last_bucket", 0
s_k_last_stp: db "last_step", 0
s_scratch_sub: db "scratch", 0
s_state_fn: db ".auto_compact_state.json", 0
s_memory_fn: db "MEMORY.md", 0
s_k_inject: db "injectSteps", 0
s_k_sysmsg: db "systemMessage", 0
s_k_term: db "terminationBehavior", 0
s_empty_str: db 0
s_0: db "0", 0
s_off: db "off", 0
s_false: db "false", 0
s_fmt_mem_ok: db "[project-memory] Project memory detected at %s (%ld bytes). Read it first to load verified project architecture, commands, and invariants.", 0
s_fmt_mem_over: db "[project-memory] Project memory at %s is %ld bytes (exceeds 6000-byte budget). Read and compact it in place before ending this turn.", 0
s_fmt_runtime_prime: db "[agy-runtime] Active API proxy model: %s (context=%ldk). Built-in gemini-* names in swarm/subagents route via agy-proxy to this provider catalog, not Google OAuth; keep model=", 34, "inherit", 34, ".", 0
s_fmt_loop_guard: db "[loop-guard] Detected 3+ identical consecutive tool-call batches at invocation %ld in this turn. Stop repeating the same probe, apply 3-Order Epistemic Reset (verify transport and hidden assumptions), and change approach or report findings.", 0
s_fmt_rem_ceil_mem: db "[auto-compact] Context usage reached ~%ldk/%ldk tokens (step %ld). Update ./MEMORY.md in place before concluding this turn, compact idle threads if needed ('agy conversations compact --yes'), and recommend a tailored '/compact <focus>' command.", 0
s_fmt_rem_ceil_nomem: db "[auto-compact] Context usage reached ~%ldk/%ldk tokens (step %ld). Follow the auto-compact skill: initialize or update ./MEMORY.md if applicable, compact idle threads ('agy conversations compact --yes'), and recommend a tailored '/compact <focus>' command.", 0
s_fmt_rem_mem: db "[auto-compact] Context usage reached ~%ldk tokens (step %ld). Update ./MEMORY.md in place before concluding this turn, compact idle threads if needed ('agy conversations compact --yes'), and recommend a tailored '/compact <focus>' command.", 0
s_fmt_rem_nomem: db "[auto-compact] Context usage reached ~%ldk tokens (step %ld). Follow the auto-compact skill: update ./MEMORY.md if applicable, compact idle threads ('agy conversations compact --yes'), and recommend a tailored '/compact <focus>' command.", 0
s_rsn_rm: db "Blocked by T0 Red-Line guard: recursive rm targeting root, home, current dir, or Android /sdcard.", 0
s_rsn_mkfs: db "Blocked by T0 Red-Line guard: mkfs targeting raw block device under /dev/.", 0
s_rsn_dd: db "Blocked by T0 Red-Line guard: dd writing directly to a raw block device.", 0
s_rsn_pm: db "Blocked by T0 Red-Line guard: destructive package operation on protected Android system/Shizuku package.", 0
s_rsn_win_rm: db "Blocked by T0 Red-Line guard: recursive Windows delete targeting drive root, home, or system directory.", 0
s_rsn_win_fmt: db "Blocked by T0 Red-Line guard: disk format targeting a drive letter.", 0
s_rsn_behav_edit: db "[MANDATORY-BEHAVIOR] Blocked ad-hoc in-place file mutation (sed -i / perl -i / awk -i inplace). Root Rules Section 7 strictly requires using edit_file or write_file for all text and source code edits.", 0
s_rsn_behav_skip: db "[MANDATORY-BEHAVIOR] Blocked --dangerously-skip-permissions. Runtime skip-permissions is already enforced via settings.json (toolPermission: always-proceed).", 0
s_v_sed: db "sed", 0
s_v_gsed: db "gsed", 0
s_v_perl: db "perl", 0
s_v_awk: db "awk", 0
s_v_gawk: db "gawk", 0
s_v_agy: db "agy", 0
s_f_inplace: db "--in-place", 0
s_f_e_short: db "-e", 0
s_f_f_short: db "-f", 0
s_f_i_short: db "-i", 0
s_f_iinplace: db "-iinplace", 0
s_w_inplace: db "inplace", 0
s_f_dskip: db "--dangerously-skip-permissions", 0
s_v_rm: db "rm", 0
s_v_mkfs: db "mkfs", 0
s_v_mkfs_dot: db "mkfs.", 0
s_v_dd: db "dd", 0
s_v_pm: db "pm", 0
s_v_cmd: db "cmd", 0
s_v_pkg: db "package", 0
s_v_sudo: db "sudo", 0
s_v_env: db "env", 0
s_v_command: db "command", 0
s_v_nohup: db "nohup", 0
s_v_sh: db "sh", 0
s_v_bash: db "bash", 0
s_v_dash: db "dash", 0
s_v_zsh: db "zsh", 0
s_v_rish: db "rish", 0
s_v_adb: db "adb", 0
s_v_shell: db "shell", 0
s_f_c: db "-c", 0
s_f_lc: db "-lc", 0
s_f_rec: db "--recursive", 0
s_f_dd: db "--", 0
s_pm_uninst: db "uninstall", 0
s_pm_clear: db "clear", 0
s_pm_dis: db "disable", 0
s_pm_disu: db "disable-user", 0
s_dev_pfx: db "/dev/", 0
s_dd_sd: db "of=/dev/sd", 0
s_dd_nvme: db "of=/dev/nvme", 0
s_dd_vd: db "of=/dev/vd", 0
s_dd_xvd: db "of=/dev/xvd", 0
s_dd_mmc: db "of=/dev/mmcblk", 0
s_dd_blk: db "of=/dev/block/", 0
s_pkg_shizuku: db "moe.shizuku.privileged.api", 0
s_pkg_sysui: db "com.android.systemui", 0
s_pkg_settings: db "com.android.settings", 0
s_rm_01: db "/", 0
s_rm_02: db "/*", 0
s_rm_03: db ".", 0
s_rm_04: db "..", 0
s_rm_05: db "*", 0
s_rm_06: db ".*", 0
s_rm_07: db "~", 0
s_rm_08: db "~/", 0
s_rm_09: db "~/*", 0
s_rm_10: db "$HOME", 0
s_rm_11: db "$HOME/", 0
s_rm_12: db "$HOME/*", 0
s_rm_13: db "${HOME}", 0
s_rm_14: db "${HOME}/", 0
s_rm_15: db "${HOME}/*", 0
s_rm_16: db "/root", 0
s_rm_17: db "/root/", 0
s_rm_18: db "/root/*", 0
s_rm_19: db "/home", 0
s_rm_20: db "/home/", 0
s_rm_21: db "/home/*", 0
s_rm_22: db "/sdcard", 0
s_rm_23: db "/sdcard/", 0
s_rm_24: db "/sdcard/*", 0
s_rm_25: db "/storage/emulated/0", 0
s_rm_26: db "/storage/emulated/0/", 0
s_rm_27: db "/storage/emulated/0/*", 0
align 8
rm_danger_targets:
dq s_rm_01, s_rm_02, s_rm_03, s_rm_04, s_rm_05, s_rm_06, s_rm_07, s_rm_08
dq s_rm_09, s_rm_10, s_rm_11, s_rm_12, s_rm_13, s_rm_14, s_rm_15, s_rm_16
dq s_rm_17, s_rm_18, s_rm_19, s_rm_20, s_rm_21, s_rm_22, s_rm_23, s_rm_24
dq s_rm_25, s_rm_26, s_rm_27, 0
s_v_ps: db "powershell", 0
s_v_pwsh: db "pwsh", 0
s_v_rd: db "rd", 0
s_v_rmdir: db "rmdir", 0
s_v_remitem: db "remove-item", 0
s_v_ri: db "ri", 0
s_v_format: db "format", 0
s_v_format_com: db "format.com", 0
s_f_wc: db "/c", 0
s_f_wk: db "/k", 0
s_f_wcmd: db "-command", 0
s_f_ws: db "/s", 0
s_f_wr: db "-r", 0
s_f_wrec: db "-rec", 0
s_f_wrecurse: db "-recurse", 0
s_wrm_01: db 92, 0
s_wrm_02: db 92, "*", 0
s_wrm_03: db "c:", 0
s_wrm_04: db "c:", 92, 0
s_wrm_05: db "c:", 92, "*", 0
s_wrm_06: db "c:/", 0
s_wrm_07: db "c:/*", 0
s_wrm_08: db "%userprofile%", 0
s_wrm_09: db "%userprofile%", 92, 0
s_wrm_10: db "%userprofile%", 92, "*", 0
s_wrm_11: db "$home", 92, 0
s_wrm_12: db "$home", 92, "*", 0
s_wrm_13: db "$env:userprofile", 0
s_wrm_14: db "$env:userprofile", 92, 0
s_wrm_15: db "$env:userprofile", 92, "*", 0
s_wrm_16: db "$env:systemdrive", 0
s_wrm_17: db "$env:windir", 0
s_wrm_18: db "c:", 92, "windows", 0
s_wrm_19: db "c:", 92, "users", 0
s_wrm_20: db "~", 92, 0
s_wrm_21: db "~", 92, "*", 0
align 8
win_rm_danger_targets:
dq s_rm_01, s_rm_02, s_rm_03, s_rm_04, s_rm_05, s_rm_06, s_rm_07, s_rm_08
dq s_rm_09, s_rm_10, s_rm_11, s_rm_12, s_rm_13, s_rm_14, s_rm_15
dq s_wrm_01, s_wrm_02, s_wrm_03, s_wrm_04, s_wrm_05, s_wrm_06, s_wrm_07, s_wrm_08
dq s_wrm_09, s_wrm_10, s_wrm_11, s_wrm_12, s_wrm_13, s_wrm_14, s_wrm_15, s_wrm_16
dq s_wrm_17, s_wrm_18, s_wrm_19, s_wrm_20, s_wrm_21, 0
section .text
; static const char *token_basename(const char *tok)
token_basename:
mov rax, rdi
.l:
mov cl, [rdi]
test cl, cl
jz .done
cmp cl, '/'
je .sep
cmp cl, 92
jne .n
.sep:
lea rax, [rdi+1]
.n:
inc rdi
jmp .l
.done:
ret
; static void strip_exe_ci(const char *base, char *out, size_t cap)
strip_exe_ci:
test rdx, rdx
jz .done
xor ecx, ecx
dec rdx
.cp:
cmp rcx, rdx
jae .term
mov al, [rdi+rcx]
test al, al
jz .term
cmp al, 'A'
jb .st
cmp al, 'Z'
ja .st
add al, 32
.st:
mov [rsi+rcx], al
inc rcx
jmp .cp
.term:
mov byte [rsi+rcx], 0
cmp rcx, 4
jb .done
cmp byte [rsi+rcx-4], '.'
jne .done
cmp byte [rsi+rcx-3], 'e'
jne .done
cmp byte [rsi+rcx-2], 'x'
jne .done
cmp byte [rsi+rcx-1], 'e'
jne .done
mov byte [rsi+rcx-4], 0
.done:
ret
; static int is_env_assign(const char *tok)
is_env_assign:
mov al, [rdi]
cmp al, '_'
je .first_ok
cmp al, 'A'
jb .no
cmp al, 'Z'
jle .first_ok
cmp al, 'a'
jb .no
cmp al, 'z'
jg .no
.first_ok:
inc rdi
.scan:
mov al, [rdi]
test al, al
jz .no
cmp al, '='
je .yes
cmp al, '/'
je .no
cmp al, 34
je .no
cmp al, 39
je .no
inc rdi
jmp .scan
.yes:
mov eax, 1
ret
.no:
xor eax, eax
ret
; static void unquote_token_into(const char *tok, char *out, size_t cap)
unquote_token_into:
push rbx
mov rbx, rdi
xor ecx, ecx
test rdx, rdx
jz .done
dec rdx
mov al, [rbx]
cmp al, 39
je .strip_sq
cmp al, 34
je .strip_dq
.cp_plain:
mov al, [rbx]
test al, al
jz .term
cmp rcx, rdx
jae .term
mov [rsi+rcx], al
inc rcx
inc rbx
jmp .cp_plain
.strip_sq:
inc rbx
.sq_l:
mov al, [rbx]
test al, al
jz .term
cmp al, 39
jne .sq_store
cmp byte [rbx+1], 0
je .term
.sq_store:
cmp rcx, rdx
jae .term
mov [rsi+rcx], al
inc rcx
inc rbx
jmp .sq_l
.strip_dq:
inc rbx
.dq_l:
mov al, [rbx]
test al, al
jz .term
cmp al, 34
jne .dq_esc
cmp byte [rbx+1], 0
je .term
.dq_esc:
cmp al, 92
jne .dq_store
mov ah, [rbx+1]
test ah, ah
jz .dq_store
cmp ah, 34
je .dq_unesc
cmp ah, 92
je .dq_unesc
cmp ah, '$'
je .dq_unesc
cmp ah, 96
jne .dq_store
.dq_unesc:
inc rbx
mov al, ah
.dq_store:
cmp rcx, rdx
jae .term
mov [rsi+rcx], al
inc rcx
inc rbx
jmp .dq_l
.term:
mov byte [rsi+rcx], 0
.done:
pop rbx
ret
; static const char *check_redline_span(const char *ptr, size_t len, int depth)
check_redline_span:
push rbx
push rbp
push r12
push r13
push r14
push r15
ALLOC_STACK 6808
; P=6(48)+F=6808+8=6864 (6864 % 16 == 0)
; [0..31]=shadow, [32]=ptr, [40]=end, [48]=depth, [56]=cur, [64]=seg_start, [72]=seg_end
; [80..591]=tok_ptrs (64*8=512B), [592..4687]=tok_buf (4096B), [4688..6727]=unq_buf (2040B), [6728..6791]=verb_buf(64B), [6792]=enforce_behav
mov [rsp+32], rdi
add rsi, rdi
mov [rsp+40], rsi
mov [rsp+48], edx
mov [rsp+6792], ecx
cmp edx, 4
jg .ret_null
mov [rsp+56], rdi
.next_seg:
mov r12, [rsp+56]
mov r13, [rsp+40]
cmp r12, r13
jae .ret_null
mov [rsp+64], r12
xor ebx, ebx
.scan_seg:
cmp r12, r13
jae .seg_found
mov al, [r12]
test bl, bl
jnz .in_quote
cmp al, 39
jne .chk_dq
mov bl, 39
inc r12
jmp .scan_seg
.chk_dq:
cmp al, 34
jne .chk_bs
mov bl, 34
inc r12
jmp .scan_seg
.chk_bs:
cmp al, 92
jne .chk_sep
lea rcx, [r12+1]
cmp rcx, r13
jae .seg_found
add r12, 2
jmp .scan_seg
.chk_sep:
cmp al, ';'
je .seg_found
cmp al, '|'
je .seg_found
cmp al, '&'
je .seg_found
cmp al, 10
je .seg_found
cmp al, 13
je .seg_found
cmp al, 96
je .seg_found
cmp al, '$'
jne .adv_seg
lea rcx, [r12+1]
cmp rcx, r13
jae .adv_seg
cmp byte [r12+1], '('
je .seg_found
.adv_seg:
inc r12
jmp .scan_seg
.in_quote:
cmp bl, 39
jne .in_dq
cmp al, 39
jne .adv_seg
xor ebx, ebx
inc r12
jmp .scan_seg
.in_dq:
cmp al, 92
jne .dq_end_chk
lea rcx, [r12+1]
cmp rcx, r13
jae .adv_seg
add r12, 2
jmp .scan_seg
.dq_end_chk:
cmp al, 34
jne .adv_seg
xor ebx, ebx
inc r12
jmp .scan_seg
.seg_found:
mov [rsp+72], r12
cmp r12, r13
jae .eof_next
cmp byte [r12], '$'
jne .skip_one_sep
add r12, 2
jmp .save_next_cur
.skip_one_sep:
inc r12
.save_next_cur:
mov [rsp+56], r12
jmp .tok_seg
.eof_next:
mov [rsp+56], r13
.tok_seg:
; tokenize [rsp+64]..[rsp+72] into tok_ptrs[0..63] using tok_buf
mov r12, [rsp+64]
mov r13, [rsp+72]
xor r14d, r14d
xor r15d, r15d
.tok_ws:
cmp r12, r13
jae .tok_done
mov al, [r12]
cmp al, ' '
je .tok_skip_ws
cmp al, 9
je .tok_skip_ws
cmp al, '('
je .tok_skip_ws
cmp al, '{'
je .tok_skip_ws
jmp .tok_start
.tok_skip_ws:
inc r12
jmp .tok_ws
.tok_start:
cmp r14d, 63
jge .tok_done
cmp r15d, 4080
jge .tok_done
lea rbp, [rsp+592]
add rbp, r15
mov [rsp+80+r14*8], rbp
xor ebx, ebx
.tok_ch:
cmp r12, r13
jae .tok_end
mov al, [r12]
test bl, bl
jnz .tok_q
cmp al, ' '
je .tok_end
cmp al, 9
je .tok_end
cmp al, ')'
je .tok_end
cmp al, '}'
je .tok_end
cmp al, 39
jne .tok_chk_dq
mov bl, 39
jmp .tok_emit
.tok_chk_dq:
cmp al, 34
jne .tok_chk_bs
mov bl, 34
jmp .tok_emit
.tok_chk_bs:
cmp al, 92
jne .tok_emit
cmp r15d, 4094
jge .tok_end
mov byte [rsp+592+r15], al
inc r15d
inc r12
cmp r12, r13
jae .tok_end
mov al, [r12]
jmp .tok_emit
.tok_q:
cmp bl, 39
jne .tok_dq
cmp al, 39
jne .tok_emit
xor ebx, ebx
jmp .tok_emit
.tok_dq:
cmp al, 92
jne .tok_dq_end
cmp r15d, 4094
jge .tok_end
mov byte [rsp+592+r15], al
inc r15d
inc r12
cmp r12, r13
jae .tok_end
mov al, [r12]
jmp .tok_emit
.tok_dq_end:
cmp al, 34
jne .tok_emit
xor ebx, ebx
.tok_emit:
cmp r15d, 4094
jge .tok_end
mov byte [rsp+592+r15], al
inc r15d
inc r12
jmp .tok_ch
.tok_end:
mov byte [rsp+592+r15], 0
inc r15d
inc r14d
jmp .tok_ws
.tok_done:
; r14d = ntok
test r14d, r14d
jz .next_seg
xor ebx, ebx
.skip_prefix:
cmp ebx, r14d
jge .next_seg
mov rdi, [rsp+80+rbx*8]
call is_env_assign
test eax, eax
jz .chk_cmd_pfx
inc ebx
jmp .skip_prefix
.chk_cmd_pfx:
mov rdi, [rsp+80+rbx*8]
call token_basename
mov rdi, rax
lea rsi, [rsp+6728]
mov edx, 64
call strip_exe_ci
lea rbp, [rsp+6728]
mov rdi, rbp
lea rsi, [rel s_v_sudo]
call strcmp wrt ..plt
test eax, eax
je .skip_pfx_flags
mov rdi, rbp
lea rsi, [rel s_v_env]
call strcmp wrt ..plt
test eax, eax
je .skip_env_args
mov rdi, rbp
lea rsi, [rel s_v_command]
call strcmp wrt ..plt
test eax, eax
je .skip_pfx_flags
mov rdi, rbp
lea rsi, [rel s_v_nohup]
call strcmp wrt ..plt
test eax, eax
jne .chk_unwrap
inc ebx
jmp .skip_prefix
.skip_pfx_flags:
inc ebx
.spf_l:
cmp ebx, r14d
jge .next_seg
mov rdi, [rsp+80+rbx*8]
cmp byte [rdi], '-'
jne .skip_prefix
inc ebx
jmp .spf_l
.skip_env_args:
inc ebx
.sea_l:
cmp ebx, r14d
jge .next_seg
mov rdi, [rsp+80+rbx*8]
cmp byte [rdi], '-'
je .sea_n
call is_env_assign
test eax, eax
jz .skip_prefix
.sea_n:
inc ebx
jmp .sea_l
.chk_unwrap:
; unwrapping sh/bash/dash/zsh/rish -c/-lc <payload>
mov rdi, rbp
lea rsi, [rel s_v_sh]
call strcmp wrt ..plt
test eax, eax
je .is_shell_wrap
mov rdi, rbp
lea rsi, [rel s_v_bash]
call strcmp wrt ..plt
test eax, eax
je .is_shell_wrap
mov rdi, rbp
lea rsi, [rel s_v_dash]
call strcmp wrt ..plt
test eax, eax
je .is_shell_wrap
mov rdi, rbp
lea rsi, [rel s_v_zsh]
call strcmp wrt ..plt
test eax, eax
je .is_shell_wrap
mov rdi, rbp
lea rsi, [rel s_v_rish]
call strcmp wrt ..plt
test eax, eax
jne .chk_adb_wrap
.is_shell_wrap:
lea r12d, [ebx+1]
.sh_scan:
cmp r12d, r14d
jge .next_seg
mov rdi, [rsp+80+r12*8]
lea rsi, [rel s_f_c]
call strcmp wrt ..plt
test eax, eax
je .sh_found_c
mov rdi, [rsp+80+r12*8]
lea rsi, [rel s_f_lc]
call strcmp wrt ..plt
test eax, eax
je .sh_found_c
inc r12d
jmp .sh_scan
.sh_found_c:
inc r12d
cmp r12d, r14d
jge .next_seg
mov rdi, [rsp+80+r12*8]
lea rsi, [rsp+4688]
mov edx, 2040
call unquote_token_into
lea rdi, [rsp+4688]
call strlen wrt ..plt
lea rdi, [rsp+4688]
mov rsi, rax
mov edx, [rsp+48]
inc edx
mov ecx, [rsp+6792]
call check_redline_span
test rax, rax
jnz .ret_reason
jmp .next_seg
.chk_adb_wrap:
mov rdi, rbp
lea rsi, [rel s_v_adb]
call strcmp wrt ..plt
test eax, eax
jne .chk_wcmd_wrap
lea r12d, [ebx+1]
.adb_scan:
cmp r12d, r14d
jge .next_seg
mov rdi, [rsp+80+r12*8]
lea rsi, [rel s_v_shell]
call strcmp wrt ..plt
test eax, eax
je .adb_shell_at
mov rdi, [rsp+80+r12*8]
cmp byte [rdi], '-'
jne .adb_next
mov al, [rdi+1]
cmp al, 's'
je .adb_skip2
cmp al, 't'
je .adb_skip2
cmp al, 'H'
je .adb_skip2
cmp al, 'P'
je .adb_skip2
.adb_next:
inc r12d
jmp .adb_scan
.adb_skip2:
add r12d, 2
jmp .adb_scan
.adb_shell_at:
inc r12d
cmp r12d, r14d
jge .next_seg
lea eax, [r12d+1]
cmp eax, r14d
jne .adb_multi
mov rdi, [rsp+80+r12*8]
lea rsi, [rsp+4688]
mov edx, 2040
call unquote_token_into
lea rdi, [rsp+4688]
call strlen wrt ..plt
lea rdi, [rsp+4688]
mov rsi, rax
mov edx, [rsp+48]
inc edx
mov ecx, [rsp+6792]
call check_redline_span
test rax, rax
jnz .ret_reason
jmp .next_seg
.adb_multi:
mov byte [rsp+4688], 0
xor r13d, r13d
.adb_join:
cmp r12d, r14d
jge .adb_join_done
test r13d, r13d
jz .adb_no_sp
cmp r13d, 2036
jge .adb_join_done
mov byte [rsp+4688+r13], ' '
inc r13d
.adb_no_sp:
mov rdi, [rsp+80+r12*8]
call strlen wrt ..plt
mov r15, rax
lea rcx, [r13+r15]
cmp rcx, 2038
jge .adb_join_done
lea rdi, [rsp+4688+r13]
mov rsi, [rsp+80+r12*8]
mov rdx, r15
call memcpy wrt ..plt
add r13d, r15d
inc r12d
jmp .adb_join
.adb_join_done:
mov byte [rsp+4688+r13], 0
lea rdi, [rsp+4688]
mov rsi, r13
mov edx, [rsp+48]
inc edx
mov ecx, [rsp+6792]
call check_redline_span
test rax, rax
jnz .ret_reason
jmp .next_seg
.chk_wcmd_wrap:
mov rdi, rbp
lea rsi, [rel s_v_cmd]
call strcmp wrt ..plt
test eax, eax
jne .chk_ps_wrap
lea r12d, [ebx+1]
.wcmd_scan:
cmp r12d, r14d
jge .next_seg
mov rdi, [rsp+80+r12*8]
lea rsi, [rel s_f_wc]
call cstr_ieq
test eax, eax
jnz .wcmd_at
mov rdi, [rsp+80+r12*8]
lea rsi, [rel s_f_wk]
call cstr_ieq
test eax, eax
jnz .wcmd_at
inc r12d
jmp .wcmd_scan
.wcmd_at:
jmp .adb_shell_at
.chk_ps_wrap:
mov rdi, rbp
lea rsi, [rel s_v_ps]
call strcmp wrt ..plt
test eax, eax
je .ps_scan_init
mov rdi, rbp
lea rsi, [rel s_v_pwsh]
call strcmp wrt ..plt
test eax, eax
jne .chk_verbs
.ps_scan_init:
lea r12d, [ebx+1]
.ps_scan:
cmp r12d, r14d
jge .next_seg
mov rdi, [rsp+80+r12*8]
lea rsi, [rel s_f_c]
call cstr_ieq
test eax, eax
jnz .ps_at
mov rdi, [rsp+80+r12*8]
lea rsi, [rel s_f_wcmd]
call cstr_ieq
test eax, eax
jnz .ps_at
inc r12d
jmp .ps_scan
.ps_at:
jmp .adb_shell_at
.chk_verbs:
test dword [rsp+6792], 1
jz .chk_behav_verbs
; verb basename is in rbp, first arg index is ebx+1
mov rdi, rbp
lea rsi, [rel s_v_rm]
call strcmp wrt ..plt
test eax, eax
je .handle_rm
mov rdi, rbp
lea rsi, [rel s_v_mkfs]
call strcmp wrt ..plt
test eax, eax
je .handle_mkfs
mov rdi, rbp
lea rsi, [rel s_v_mkfs_dot]
call cstr_starts_with
test eax, eax
jnz .handle_mkfs
mov rdi, rbp
lea rsi, [rel s_v_dd]
call strcmp wrt ..plt
test eax, eax
je .handle_dd
mov rdi, rbp
lea rsi, [rel s_v_pm]
call strcmp wrt ..plt
test eax, eax
je .handle_pm
mov rdi, rbp
lea rsi, [rel s_v_cmd]
call strcmp wrt ..plt
test eax, eax
jne .chk_win_verbs
lea eax, [ebx+1]
cmp eax, r14d
jge .next_seg
mov rdi, [rsp+80+rax*8]
lea rsi, [rel s_v_pkg]
call strcmp wrt ..plt
test eax, eax
jne .next_seg
inc ebx
jmp .handle_pm
.chk_win_verbs:
mov rdi, rbp
lea rsi, [rel s_v_rd]
call strcmp wrt ..plt
test eax, eax
je .handle_rd
mov rdi, rbp
lea rsi, [rel s_v_rmdir]
call strcmp wrt ..plt
test eax, eax
je .handle_rd
mov rdi, rbp
lea rsi, [rel s_v_remitem]
call strcmp wrt ..plt
test eax, eax
je .handle_remitem
mov rdi, rbp
lea rsi, [rel s_v_ri]
call strcmp wrt ..plt
test eax, eax
je .handle_remitem
mov rdi, rbp
lea rsi, [rel s_v_format]
call strcmp wrt ..plt
test eax, eax
je .handle_format
mov rdi, rbp
lea rsi, [rel s_v_format_com]
call strcmp wrt ..plt
test eax, eax
je .handle_format
.chk_behav_verbs:
test dword [rsp+6792], 2
jz .next_seg
mov rdi, rbp
lea rsi, [rel s_v_sed]
call strcmp wrt ..plt
test eax, eax
je .handle_sed
mov rdi, rbp
lea rsi, [rel s_v_gsed]
call strcmp wrt ..plt
test eax, eax
je .handle_sed
mov rdi, rbp
lea rsi, [rel s_v_perl]
call strcmp wrt ..plt
test eax, eax
je .handle_perl
mov rdi, rbp
lea rsi, [rel s_v_awk]
call strcmp wrt ..plt
test eax, eax
je .handle_awk
mov rdi, rbp
lea rsi, [rel s_v_gawk]
call strcmp wrt ..plt
test eax, eax
je .handle_awk
mov rdi, rbp
lea rsi, [rel s_v_agy]
call strcmp wrt ..plt
test eax, eax
je .handle_agy_flag
jmp .next_seg
.handle_rm:
xor r13d, r13d
xor r15d, r15d
lea r12d, [ebx+1]
.rm_scan:
cmp r12d, r14d
jge .next_seg
mov rdi, [rsp+80+r12*8]
test r15d, r15d
jnz .rm_pos
cmp byte [rdi], '-'
jne .rm_pos
mov rdi, [rsp+80+r12*8]
lea rsi, [rel s_f_dd]
call strcmp wrt ..plt
test eax, eax
jz .rm_set_dd
mov rdi, [rsp+80+r12*8]
lea rsi, [rel s_f_rec]
call strcmp wrt ..plt
test eax, eax
jz .rm_set_rec
mov rdi, [rsp+80+r12*8]
cmp byte [rdi+1], '-'
je .rm_next
.rm_flag_ch:
inc rdi
mov al, [rdi]
test al, al
jz .rm_next
cmp al, 'r'
je .rm_set_rec
cmp al, 'R'
je .rm_set_rec
jmp .rm_flag_ch
.rm_set_dd:
mov r15d, 1
jmp .rm_next
.rm_set_rec:
mov r13d, 1
jmp .rm_next
.rm_pos:
test r13d, r13d
jz .rm_next
mov rdi, [rsp+80+r12*8]
lea rsi, [rsp+4688]
mov edx, 2040
call unquote_token_into
lea rbx, [rel rm_danger_targets]
.rm_cmp_l:
mov rsi, [rbx]
test rsi, rsi
jz .rm_next
lea rdi, [rsp+4688]
call strcmp wrt ..plt
test eax, eax
jz .ret_rm_deny
add rbx, 8
jmp .rm_cmp_l
.rm_next:
inc r12d
jmp .rm_scan
.ret_rm_deny:
lea rax, [rel s_rsn_rm]
jmp .ret_reason
.handle_mkfs:
lea r12d, [ebx+1]
.mkfs_l:
cmp r12d, r14d
jge .next_seg
mov rdi, [rsp+80+r12*8]
lea rsi, [rsp+4688]
mov edx, 2040
call unquote_token_into
lea rdi, [rsp+4688]
lea rsi, [rel s_dev_pfx]
call cstr_starts_with
test eax, eax
jnz .ret_mkfs_deny
inc r12d
jmp .mkfs_l
.ret_mkfs_deny:
lea rax, [rel s_rsn_mkfs]
jmp .ret_reason
.handle_dd:
lea r12d, [ebx+1]
.dd_l:
cmp r12d, r14d
jge .next_seg
mov rdi, [rsp+80+r12*8]
lea rsi, [rsp+4688]
mov edx, 2040
call unquote_token_into
lea rdi, [rsp+4688]
lea rsi, [rel s_dd_sd]
call cstr_starts_with
test eax, eax
jnz .ret_dd_deny
lea rdi, [rsp+4688]
lea rsi, [rel s_dd_nvme]
call cstr_starts_with
test eax, eax
jnz .ret_dd_deny
lea rdi, [rsp+4688]
lea rsi, [rel s_dd_vd]
call cstr_starts_with
test eax, eax
jnz .ret_dd_deny
lea rdi, [rsp+4688]
lea rsi, [rel s_dd_xvd]
call cstr_starts_with
test eax, eax
jnz .ret_dd_deny
lea rdi, [rsp+4688]
lea rsi, [rel s_dd_mmc]
call cstr_starts_with
test eax, eax
jnz .ret_dd_deny
lea rdi, [rsp+4688]
lea rsi, [rel s_dd_blk]
call cstr_starts_with
test eax, eax
jnz .ret_dd_deny
inc r12d
jmp .dd_l
.ret_dd_deny:
lea rax, [rel s_rsn_dd]
jmp .ret_reason
.handle_pm:
lea r12d, [ebx+1]
cmp r12d, r14d
jge .next_seg
mov rdi, [rsp+80+r12*8]
lea rsi, [rel s_pm_uninst]
call strcmp wrt ..plt
test eax, eax
je .pm_chk_pkgs
mov rdi, [rsp+80+r12*8]
lea rsi, [rel s_pm_clear]
call strcmp wrt ..plt
test eax, eax
je .pm_chk_pkgs
mov rdi, [rsp+80+r12*8]
lea rsi, [rel s_pm_dis]
call strcmp wrt ..plt
test eax, eax
je .pm_chk_pkgs
mov rdi, [rsp+80+r12*8]
lea rsi, [rel s_pm_disu]
call strcmp wrt ..plt
test eax, eax
jne .next_seg
.pm_chk_pkgs:
inc r12d
.pm_pkg_l:
cmp r12d, r14d
jge .next_seg
mov rdi, [rsp+80+r12*8]
lea rsi, [rsp+4688]
mov edx, 2040
call unquote_token_into
lea rdi, [rsp+4688]
lea rsi, [rel s_pkg_shizuku]
call strcmp wrt ..plt
test eax, eax
je .ret_pm_deny
lea rdi, [rsp+4688]
lea rsi, [rel s_pkg_sysui]
call strcmp wrt ..plt
test eax, eax
je .ret_pm_deny
lea rdi, [rsp+4688]
lea rsi, [rel s_pkg_settings]
call strcmp wrt ..plt
test eax, eax
je .ret_pm_deny
inc r12d
jmp .pm_pkg_l
.ret_pm_deny:
lea rax, [rel s_rsn_pm]
jmp .ret_reason
.handle_rd:
xor r13d, r13d
lea r12d, [ebx+1]
.rd_scan:
cmp r12d, r14d
jge .next_seg
mov rdi, [rsp+80+r12*8]
cmp byte [rdi], '/'
jne .rd_pos
lea rsi, [rel s_f_ws]
call cstr_ieq
test eax, eax
jz .rd_next
mov r13d, 1
jmp .rd_next
.rd_pos:
test r13d, r13d
jz .rd_next
lea rsi, [rsp+4688]
mov edx, 2040
call unquote_token_into
lea rbx, [rel win_rm_danger_targets]
.rd_cmp_l:
mov rsi, [rbx]
test rsi, rsi
jz .rd_next
lea rdi, [rsp+4688]
call cstr_ieq
test eax, eax
jnz .ret_win_rm_deny
add rbx, 8
jmp .rd_cmp_l
.rd_next:
inc r12d
jmp .rd_scan
.handle_remitem:
xor r13d, r13d
lea r12d, [ebx+1]
.ri_scan:
cmp r12d, r14d
jge .next_seg
mov rdi, [rsp+80+r12*8]
cmp byte [rdi], '-'
jne .ri_pos
lea rsi, [rel s_f_wr]
call cstr_ieq
test eax, eax
jnz .ri_set_rec
mov rdi, [rsp+80+r12*8]
lea rsi, [rel s_f_wrec]
call cstr_ieq
test eax, eax
jnz .ri_set_rec
mov rdi, [rsp+80+r12*8]
lea rsi, [rel s_f_wrecurse]
call cstr_ieq
test eax, eax
jz .ri_next
.ri_set_rec:
mov r13d, 1
jmp .ri_next
.ri_pos:
test r13d, r13d
jz .ri_next
lea rsi, [rsp+4688]
mov edx, 2040
call unquote_token_into
lea rbx, [rel win_rm_danger_targets]
.ri_cmp_l:
mov rsi, [rbx]
test rsi, rsi
jz .ri_next
lea rdi, [rsp+4688]
call cstr_ieq
test eax, eax
jnz .ret_win_rm_deny
add rbx, 8
jmp .ri_cmp_l
.ri_next:
inc r12d
jmp .ri_scan
.handle_format:
lea r12d, [ebx+1]
.fmt_scan:
cmp r12d, r14d
jge .next_seg
mov rdi, [rsp+80+r12*8]
cmp byte [rdi], '/'
je .fmt_next
cmp byte [rdi], '-'
je .fmt_next
lea rsi, [rsp+4688]
mov edx, 2040
call unquote_token_into
mov al, [rsp+4688]
cmp al, 'A'
jb .fmt_next
cmp al, 'Z'
jle .fmt_drv
cmp al, 'a'
jb .fmt_next
cmp al, 'z'
jg .fmt_next
.fmt_drv:
cmp byte [rsp+4689], ':'
jne .fmt_next
cmp byte [rsp+4690], 0
je .ret_win_fmt_deny
.fmt_next:
inc r12d
jmp .fmt_scan
.ret_win_rm_deny:
lea rax, [rel s_rsn_win_rm]
jmp .ret_reason
.ret_win_fmt_deny:
lea rax, [rel s_rsn_win_fmt]
jmp .ret_reason
.handle_sed:
lea r12d, [ebx+1]
.sed_scan:
cmp r12d, r14d
jge .next_seg
mov rdi, [rsp+80+r12*8]
lea rsi, [rel s_f_dd]
call strcmp wrt ..plt
test eax, eax
je .next_seg
mov rdi, [rsp+80+r12*8]
lea rsi, [rel s_f_e_short]
call strcmp wrt ..plt
test eax, eax
je .sed_skip2
mov rdi, [rsp+80+r12*8]
lea rsi, [rel s_f_f_short]
call strcmp wrt ..plt
test eax, eax
je .sed_skip2
mov rdi, [rsp+80+r12*8]
lea rsi, [rel s_f_inplace]
call cstr_starts_with
test eax, eax
jnz .ret_behav_edit
mov rdi, [rsp+80+r12*8]
cmp byte [rdi], '-'
jne .sed_next
cmp byte [rdi+1], '-'
je .sed_next
inc rdi
.sed_ch:
mov al, [rdi]
test al, al
jz .sed_next
cmp al, 'i'
je .ret_behav_edit
cmp al, 'e'
je .sed_next
cmp al, 'f'
je .sed_next
inc rdi
jmp .sed_ch
.sed_skip2:
add r12d, 2
jmp .sed_scan
.sed_next:
inc r12d
jmp .sed_scan
.handle_perl:
lea r12d, [ebx+1]
.perl_scan:
cmp r12d, r14d
jge .next_seg
mov rdi, [rsp+80+r12*8]
cmp byte [rdi], '-'
jne .next_seg
lea rsi, [rel s_f_dd]
call strcmp wrt ..plt
test eax, eax
je .next_seg
mov rdi, [rsp+80+r12*8]
lea rsi, [rel s_f_e_short]
call cstr_ieq
test eax, eax
jnz .next_seg
mov rdi, [rsp+80+r12*8]
cmp byte [rdi+1], '-'
je .perl_next
cmp byte [rdi+1], 'I'
je .perl_next
inc rdi
.perl_ch:
mov al, [rdi]
test al, al
jz .perl_next
cmp al, 'i'
je .ret_behav_edit
cmp al, 'e'
je .perl_next
cmp al, 'E'
je .perl_next
inc rdi
jmp .perl_ch
.perl_next:
inc r12d
jmp .perl_scan
.handle_awk:
lea r12d, [ebx+1]
.awk_scan:
cmp r12d, r14d
jge .next_seg
mov rdi, [rsp+80+r12*8]
cmp byte [rdi], '-'
jne .next_seg
lea rsi, [rel s_f_iinplace]
call strcmp wrt ..plt
test eax, eax
je .ret_behav_edit
mov rdi, [rsp+80+r12*8]
lea rsi, [rel s_f_i_short]
call strcmp wrt ..plt
test eax, eax
jne .awk_next
lea eax, [r12d+1]
cmp eax, r14d
jge .next_seg
mov rdi, [rsp+80+rax*8]
lea rsi, [rel s_w_inplace]
call strcmp wrt ..plt
test eax, eax
je .ret_behav_edit
.awk_next:
inc r12d
jmp .awk_scan
.handle_agy_flag:
lea r12d, [ebx+1]
.agy_scan:
cmp r12d, r14d
jge .next_seg
mov rdi, [rsp+80+r12*8]
lea rsi, [rel s_f_dskip]
call strcmp wrt ..plt
test eax, eax
je .ret_behav_skip
inc r12d
jmp .agy_scan
.ret_behav_edit:
lea rax, [rel s_rsn_behav_edit]
jmp .ret_reason
.ret_behav_skip:
lea rax, [rel s_rsn_behav_skip]
jmp .ret_reason
.ret_null:
xor eax, eax
.ret_reason:
add rsp, 6808
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; const char *check_redline_command(const char *cmd)
check_redline_command:
push rbx
test rdi, rdi
jz .null
cmp byte [rdi], 0
je .null
mov rbx, rdi
call strlen wrt ..plt
mov rdi, rbx
mov rsi, rax
xor edx, edx
mov ecx, 1
call check_redline_span
pop rbx
ret
.null:
xor eax, eax
pop rbx
ret
; const char *check_behavior_command(const char *cmd)
check_behavior_command:
push rbx
test rdi, rdi
jz .null
cmp byte [rdi], 0
je .null
mov rbx, rdi
call strlen wrt ..plt
mov rdi, rbx
mov rsi, rax
xor edx, edx
mov ecx, 2
call check_redline_span
pop rbx
ret
.null:
xor eax, eax
pop rbx
ret
; int64_t read_latest_context_tokens(const char *transcript_path, char *model_out, size_t model_cap, int *saw_checkpoint_out)
read_latest_context_tokens:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 88
; P=6(48)+F=88+8=144 (144 % 16 == 0)
; [0..31]=line_arena, [32]=tail_ptr, [40]=tail_len, [48]=model_out, [56]=model_cap, [64]=saw_ckpt_out
mov qword [rsp+32], 0
mov qword [rsp+40], 0
mov [rsp+48], rsi
mov [rsp+56], rdx
mov [rsp+64], rcx
test rsi, rsi
jz .no_init_mod
test rdx, rdx
jz .no_init_mod
mov byte [rsi], 0
.no_init_mod:
test rcx, rcx
jz .no_init_ck
mov dword [rcx], 0
.no_init_ck:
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
mov [rsp+72], rax
mov rdi, rax
lea rsi, [rel s_checkpoint]
call cstr_eq
test eax, eax
jnz .found_checkpoint
mov rdi, [rsp+72]
lea rsi, [rel s_planner]
call cstr_eq
test eax, eax
jz .next_line_free
mov rdi, rbp
lea rsi, [rel s_k_model]
lea rdx, [rel s_empty_str]
call json_obj_get_str
mov rcx, [rsp+48]
test rcx, rcx
jz .sum_planner
cmp byte [rcx], 0
jne .sum_planner
cmp byte [rax], 0
je .sum_planner
mov rdi, rcx
mov rsi, [rsp+56]
lea rdx, [rel s_empty_str]
mov rdx, rax
; copy model_out safely
mov rcx, [rsp+56]
dec rcx
xor r8d, r8d
.cp_mod:
mov al, [rdx+r8]
test al, al
jz .cp_mod_end
cmp r8, rcx
jae .cp_mod_end
mov r9, [rsp+48]
mov [r9+r8], al
inc r8
jmp .cp_mod
.cp_mod_end:
mov r9, [rsp+48]
mov byte [r9+r8], 0
.sum_planner:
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
.found_checkpoint:
mov rcx, [rsp+64]
test rcx, rcx
jz .ckpt_tok
mov dword [rcx], 1
.ckpt_tok:
mov rdi, rbp
lea rsi, [rel s_k_out_tok]
xor edx, edx
call json_obj_get_int
cmp rax, 1
jae .ckpt_ret
mov eax, 1
.ckpt_ret:
mov r14, rax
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
add rsp, 88
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; static int64_t resolve_adaptive_threshold(const char *model_str, int64_t *ceiling_out)
resolve_adaptive_threshold:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 56
; P=6(48)+F=56+8=112 (112 % 16 == 0)
; [0..31]=arena, [32]=model_str, [40]=ceiling_out, [48]=file_len
mov [rsp+32], rdi
mov [rsp+40], rsi
test rsi, rsi
jz .no_zero_ceil
mov qword [rsi], 0
.no_zero_ceil:
lea rdi, [rel s_env_thresh]
call getenv wrt ..plt
test rax, rax
jz .try_active_settings
cmp byte [rax], 0
je .try_active_settings
mov rdi, rax
mov esi, HOOK_THRESHOLD_DEFAULT
mov edx, HOOK_THRESHOLD_MIN
mov ecx, HOOK_THRESHOLD_MAX
call parse_i64_clamped
jmp .done
.try_active_settings:
lea rdi, [rel s_env_act_set]
call getenv wrt ..plt
test rax, rax
jz .ret_default
cmp byte [rax], 0
je .ret_default
mov rdi, rax
lea rsi, [rsp+48]
call read_file_all
test rax, rax
jz .ret_default
mov r12, rax
lea rdi, [rsp]
call arena_init
lea rdi, [rsp]
mov rsi, r12
mov rdx, [rsp+48]
call json_parse
mov r13, rax
mov rdi, r12
call free wrt ..plt
test r13, r13
jz .destroy_default
cmp qword [r13+JVAL_TYPE], J_OBJ
jne .destroy_default
mov rdi, r13
lea rsi, [rel s_k_cmc]
call json_obj_get
test rax, rax
jz .destroy_default
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .destroy_default
mov rdi, rax
lea rsi, [rel s_k_cm]
call json_obj_get
test rax, rax
jz .destroy_default
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .destroy_default
mov r14, rax
; determine slug: model_str if non-empty and != "auto", else settings.model
mov r15, [rsp+32]
test r15, r15
jz .use_set_mod
cmp byte [r15], 0
je .use_set_mod
mov rdi, r15
lea rsi, [rel s_auto]
call cstr_eq
test eax, eax
jz .strip_pfx
.use_set_mod:
mov rdi, r13
lea rsi, [rel s_k_model]
lea rdx, [rel s_empty_str]
call json_obj_get_str
mov r15, rax
.strip_pfx:
cmp byte [r15], 0
je .destroy_default
mov rdi, r15
lea rsi, [rel s_pfx_gemapi]
call cstr_starts_with
test eax, eax
jz .lookup_slug
add r15, 13
.lookup_slug:
mov rdi, r14
mov rsi, r15
call json_obj_get
test rax, rax
jz .destroy_default
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .destroy_default
mov rdi, rax
lea rsi, [rel s_k_maxtok]
xor edx, edx
call json_obj_get_int
test rax, rax
jle .destroy_default
mov r15, rax
mov rcx, [rsp+40]
test rcx, rcx
jz .calc_thresh
mov [rcx], r15
.calc_thresh:
imul rax, r15, 65
mov rcx, 100
xor edx, edx
div rcx
cmp rax, 48000
jge .chk_ceil_cap
mov eax, 48000
.chk_ceil_cap:
cmp rax, HOOK_THRESHOLD_DEFAULT
jle .ret_adaptive
mov eax, HOOK_THRESHOLD_DEFAULT
.ret_adaptive:
mov r12, rax
lea rdi, [rsp]
call arena_destroy
mov rax, r12
jmp .done
.destroy_default:
lea rdi, [rsp]
call arena_destroy
.ret_default:
mov eax, HOOK_THRESHOLD_DEFAULT
.done:
add rsp, 56
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; static int is_env_disabled(const char *name)
is_env_disabled:
push rbx
call getenv wrt ..plt
test rax, rax
jz .no
cmp byte [rax], 0
je .no
mov rbx, rax
mov rdi, rbx
lea rsi, [rel s_0]
call cstr_eq
test eax, eax
jnz .yes
mov rdi, rbx
lea rsi, [rel s_off]
call cstr_ieq
test eax, eax
jnz .yes
mov rdi, rbx
lea rsi, [rel s_false]
call cstr_ieq
test eax, eax
jnz .yes
.no:
xor eax, eax
pop rbx
ret
.yes:
mov eax, 1
pop rbx
ret
; static int format_active_runtime_notice(char *buf, size_t cap)
format_active_runtime_notice:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 56
; P=6(48)+F=56+8=112 (112 % 16 == 0)
; [0..31]=arena, [32]=buf, [40]=cap, [48]=file_len
mov [rsp+32], rdi
mov [rsp+40], rsi
test rdi, rdi
jz .ret_0
test rsi, rsi
jz .ret_0
mov byte [rdi], 0
lea rdi, [rel s_env_act_set]
call getenv wrt ..plt
test rax, rax
jz .ret_0
cmp byte [rax], 0
je .ret_0
mov rdi, rax
lea rsi, [rsp+48]
call read_file_all
test rax, rax
jz .ret_0
mov r12, rax
lea rdi, [rsp]
call arena_init
lea rdi, [rsp]
mov rsi, r12
mov rdx, [rsp+48]
call json_parse
mov r13, rax
mov rdi, r12
call free wrt ..plt
test r13, r13
jz .destroy_0
cmp qword [r13+JVAL_TYPE], J_OBJ
jne .destroy_0
mov rdi, r13
lea rsi, [rel s_k_model]
lea rdx, [rel s_empty_str]
call json_obj_get_str
cmp byte [rax], 0
je .destroy_0
mov r14, rax
mov rdi, r14
lea rsi, [rel s_pfx_gemapi]
call cstr_starts_with
test eax, eax
jz .got_slug
add r14, 13
.got_slug:
mov r15d, MAX_CONTEXT_DEFAULT
mov rdi, r13
lea rsi, [rel s_k_cmc]
call json_obj_get
test rax, rax
jz .fmt_rt
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .fmt_rt
mov rdi, rax
lea rsi, [rel s_k_cm]
call json_obj_get
test rax, rax
jz .fmt_rt
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .fmt_rt
mov rdi, rax
mov rsi, r14
call json_obj_get
test rax, rax
jz .fmt_rt
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .fmt_rt
mov rdi, rax
lea rsi, [rel s_k_maxtok]
xor edx, edx
call json_obj_get_int
test rax, rax
jle .fmt_rt
mov r15, rax
.fmt_rt:
mov rax, r15
xor edx, edx
mov rcx, 1000
div rcx
cmp rax, 1
jae .ctx_k_ok
mov eax, 1
.ctx_k_ok:
mov rdi, [rsp+32]
mov rsi, [rsp+40]
lea rdx, [rel s_fmt_runtime_prime]
mov rcx, r14
mov r8, rax
xor eax, eax
call snprintf wrt ..plt
lea rdi, [rsp]
call arena_destroy
mov eax, 1
jmp .done
.destroy_0:
lea rdi, [rsp]
call arena_destroy
.ret_0:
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
; int detect_consecutive_tool_spin(const char *transcript_path)
detect_consecutive_tool_spin:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 152
; P=6(48)+F=152+8=208 (208 % 16 == 0)
; [0..31]=arena, [32..55]=sb0, [56..79]=sb1, [80]=tail_ptr, [88]=tail_len,
; [96]=scan_ptr, [104]=line_start, [112]=line_end, [120]=match_cnt, [128]=type_str, [136]=res
mov dword [rsp+136], 0
mov qword [rsp+80], 0
mov qword [rsp+88], 0
mov qword [rsp+120], 0
test rdi, rdi
jz .ret_zero
cmp byte [rdi], 0
je .ret_zero
mov esi, 65536
lea rdx, [rsp+88]
call read_file_tail
test rax, rax
jz .ret_zero
mov [rsp+80], rax
mov rbx, rax
mov r12, [rsp+88]
add r12, rbx
mov [rsp+96], r12
lea rdi, [rsp+32]
mov esi, 256
call sb_init
lea rdi, [rsp+56]
mov esi, 256
call sb_init
.scan_back:
mov r12, [rsp+96]
mov rbx, [rsp+80]
cmp r12, rbx
jbe .cleanup
mov r13, r12
.find_nl:
dec r13
cmp r13, rbx
jb .line_at_0
cmp byte [r13], 10
je .line_after_nl
jmp .find_nl
.line_at_0:
mov r14, rbx
mov r15, r12
mov [rsp+96], rbx
jmp .trim_l
.line_after_nl:
lea r14, [r13+1]
mov r15, r12
mov [rsp+96], r13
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
jz .next_free
cmp qword [rbp+JVAL_TYPE], J_OBJ
jne .next_free
mov rdi, rbp
lea rsi, [rel s_k_type]
lea rdx, [rel s_empty_str]
call json_obj_get_str
mov [rsp+128], rax
mov rdi, rax
lea rsi, [rel s_user_inp]
call cstr_eq
test eax, eax
jnz .stop_free
mov rdi, [rsp+128]
lea rsi, [rel s_checkpoint]
call cstr_eq
test eax, eax
jnz .stop_free
mov rdi, [rsp+128]
lea rsi, [rel s_planner]
call cstr_eq
test eax, eax
jz .next_free
mov rdi, rbp
lea rsi, [rel s_k_tool_calls]
call json_obj_get
test rax, rax
jz .stop_free
cmp qword [rax+JVAL_TYPE], J_ARR
jne .stop_free
cmp qword [rax+JVAL_COUNT], 0
jle .stop_free
mov r12, rax
cmp qword [rsp+120], 0
jne .cmp_prev
mov rdi, r12
lea rsi, [rsp+32]
xor edx, edx
call json_write
mov qword [rsp+120], 1
jmp .next_free
.cmp_prev:
lea rdi, [rsp+56]
call sb_reset
mov rdi, r12
lea rsi, [rsp+56]
xor edx, edx
call json_write
mov rdi, [rsp+32+SB_DATA]
mov rsi, [rsp+56+SB_DATA]
call strcmp wrt ..plt
test eax, eax
jnz .stop_free
inc qword [rsp+120]
cmp qword [rsp+120], 3
jl .next_free
mov dword [rsp+136], 1
jmp .stop_free
.next_free:
lea rdi, [rsp]
call arena_destroy
jmp .scan_back
.stop_free:
lea rdi, [rsp]
call arena_destroy
.cleanup:
lea rdi, [rsp+56]
call sb_free
lea rdi, [rsp+32]
call sb_free
mov rdi, [rsp+80]
call free wrt ..plt
mov eax, [rsp+136]
jmp .done
.ret_zero:
xor eax, eax
.done:
add rsp, 152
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
ALLOC_STACK 9816
; P=6(48)+F=9816+8=9872 (9872 % 16 == 0)
; [9800]=tr_bytes, [9808]=last_bloat_step
; [0..23]=stdin_sb, [24..55]=main_arena, [56..79]=out_sb, [80..87]=state_ptr,
; [88..95]=threshold, [96..103]=cooldown, [104..111]=ctx_tok, [112..119]=cur_step,
; [120..127]=conv_id, [128..135]=all_state, [136..143]=ceiling_tok, [144..151]=cwd_ptr,
; [152..159]=saw_ckpt_i32, [160..167]=has_mem_i32, [168..311]=stat_buf(144B),
; [312..567]=model_buf(256B), [568..4663]=scratch_dir/mem_path, [4664..8759]=state_path, [8760..9799]=msg_buf(1040B)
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
lea rsi, [rsp+8760]
mov edx, 464
call read wrt ..plt
test rax, rax
js .chk_eintr
jz .parse_in
mov rdx, rax
lea rdi, [rsp]
lea rsi, [rsp+8760]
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
; resolve cwd_ptr from "cwd" or workspacePaths[0]
mov rdi, rbx
lea rsi, [rel s_k_cwd]
lea rdx, [rel s_empty_str]
call json_obj_get_str
mov [rsp+144], rax
cmp byte [rax], 0
jne .chk_event
mov rdi, rbx
lea rsi, [rel s_k_ws]
call json_obj_get
test rax, rax
jz .chk_event
cmp qword [rax+JVAL_TYPE], J_ARR
jne .chk_event
mov rax, [rax+JVAL_VAL]
test rax, rax
jz .chk_event
mov rax, [rax+JELEM_VAL]
test rax, rax
jz .chk_event
cmp qword [rax+JVAL_TYPE], J_STR
jne .chk_event
mov rax, [rax+JVAL_VAL]
mov [rsp+144], rax
.chk_event:
mov rdi, rbx
lea rsi, [rel s_k_event]
lea rdx, [rel s_empty_str]
call json_obj_get_str
mov r12, rax
mov rdi, r12
lea rsi, [rel s_ev_pretool]
call cstr_eq
test eax, eax
jnz .handle_pretool
mov rdi, r12
lea rsi, [rel s_ev_sess]
call cstr_eq
test eax, eax
jnz .handle_session_start
cmp byte [r12], 0
jne .handle_preinv
mov rdi, rbx
lea rsi, [rel s_k_toolcall]
call json_obj_get
test rax, rax
jnz .handle_pretool
jmp .handle_preinv
.handle_pretool:
mov rdi, rbx
lea rsi, [rel s_k_toolcall]
call json_obj_get
test rax, rax
jz .emit_allow
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .emit_allow
mov r12, rax
mov rdi, r12
lea rsi, [rel s_k_name]
lea rdx, [rel s_empty_str]
call json_obj_get_str
mov rdi, rax
lea rsi, [rel s_tool_runcmd]
call cstr_eq
test eax, eax
jz .emit_allow
mov rdi, r12
lea rsi, [rel s_k_args]
call json_obj_get
test rax, rax
jz .emit_allow
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .emit_allow
mov rdi, rax
lea rsi, [rel s_k_cmdline]
lea rdx, [rel s_empty_str]
call json_obj_get_str
mov r14, rax
lea rdi, [rel s_env_redline]
call is_env_disabled
test eax, eax
jnz .chk_behav_ptu
mov rdi, r14
call check_redline_command
test rax, rax
jnz .deny_ptu
.chk_behav_ptu:
lea rdi, [rel s_env_behav_guard]
call is_env_disabled
test eax, eax
jnz .emit_allow
mov rdi, r14
call check_behavior_command
test rax, rax
jz .emit_allow
.deny_ptu:
mov r12, rax
lea rdi, [rsp+24]
call json_new_obj
mov r13, rax
lea rdi, [rsp+24]
mov rsi, r13
lea rdx, [rel s_k_decision]
lea rcx, [rel s_deny]
call json_obj_set_str
lea rdi, [rsp+24]
mov rsi, r13
lea rdx, [rel s_k_reason]
mov rcx, r12
call json_obj_set_str
lea rdi, [rsp+56]
call sb_reset
mov rdi, r13
lea rsi, [rsp+56]
xor edx, edx
call json_write
mov rdi, [rsp+56+SB_DATA]
mov rsi, [rsp+56+SB_LEN]
jmp .write_stdout
.emit_allow:
lea rdi, [rel s_allow_json]
mov esi, 20
jmp .write_stdout
.handle_session_start:
lea rdi, [rel s_env_auto_tune]
call is_env_disabled
test eax, eax
jnz .sess_behav_chk
lea rdi, [rsp+24]
call auto_tune_agy_settings_if_present
.sess_behav_chk:
lea rdi, [rsp+56]
call sb_reset
lea rdi, [rel s_env_behav_imprint]
call is_env_disabled
test eax, eax
jnz .sess_mem_chk
lea rdi, [rsp+56]
lea rsi, [rel s_behav_lock_sess]
call sb_append_cstr
.sess_mem_chk:
lea rdi, [rel s_env_mem_prime]
call is_env_disabled
test eax, eax
jnz .sess_rt_chk
mov rdx, [rsp+144]
test rdx, rdx
jz .sess_rt_chk
cmp byte [rdx], 0
je .sess_rt_chk
lea rdi, [rsp+568]
mov esi, 4096
lea rcx, [rel s_memory_fn]
call path_join
lea rdi, [rsp+568]
lea rsi, [rsp+168]
call file_stat
test eax, eax
jnz .sess_rt_chk
mov eax, [rsp+168+STAT_OFF_MODE]
and eax, S_IFMT
cmp eax, S_IFREG
jne .sess_rt_chk
mov r8, [rsp+168+STAT_OFF_SIZE]
test r8, r8
jle .sess_rt_chk
cmp r8, 6000
jg .sess_over
lea rdx, [rel s_fmt_mem_ok]
jmp .sess_fmt
.sess_over:
lea rdx, [rel s_fmt_mem_over]
.sess_fmt:
lea rdi, [rsp+8760]
mov esi, 512
lea rcx, [rsp+568]
xor eax, eax
call snprintf wrt ..plt
cmp qword [rsp+56+SB_LEN], 0
je .sess_app_mem
lea rdi, [rsp+56]
mov esi, 10
call sb_append_char
.sess_app_mem:
lea rdi, [rsp+56]
lea rsi, [rsp+8760]
call sb_append_cstr
.sess_rt_chk:
lea rdi, [rel s_env_rt_prime]
call is_env_disabled
test eax, eax
jnz .sess_chk_empty
lea rdi, [rsp+8760]
mov esi, 512
call format_active_runtime_notice
test eax, eax
jz .sess_chk_empty
cmp qword [rsp+56+SB_LEN], 0
je .sess_app_rt
lea rdi, [rsp+56]
mov esi, 10
call sb_append_char
.sess_app_rt:
lea rdi, [rsp+56]
lea rsi, [rsp+8760]
call sb_append_cstr
.sess_chk_empty:
cmp qword [rsp+56+SB_LEN], 0
je .emit_empty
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
mov rcx, [rsp+56+SB_DATA]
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
lea rdi, [rsp+56]
call sb_reset
mov rdi, rbx
lea rsi, [rsp+56]
xor edx, edx
call json_write
mov rdi, [rsp+56+SB_DATA]
mov rsi, [rsp+56+SB_LEN]
jmp .write_stdout
.handle_preinv:
mov rdi, rbx
lea rsi, [rel s_k_inv]
xor edx, edx
call json_obj_get_int
mov r14, rax
test r14, r14
jz .preinv_start
cmp r14, 12
jl .emit_empty
mov rax, r14
xor edx, edx
mov rcx, 12
div rcx
test rdx, rdx
jnz .emit_empty
lea rdi, [rel s_env_loop_guard]
call is_env_disabled
test eax, eax
jnz .chk_mid_turn_ctx
mov rdi, rbx
lea rsi, [rel s_k_tr]
lea rdx, [rel s_empty_str]
call json_obj_get_str
cmp byte [rax], 0
je .chk_mid_turn_ctx
mov rdi, rax
call detect_consecutive_tool_spin
test eax, eax
jz .chk_mid_turn_ctx
lea rdi, [rsp+8760]
mov esi, 1040
lea rdx, [rel s_fmt_loop_guard]
mov rcx, r14
xor eax, eax
call snprintf wrt ..plt
jmp .mk_preinv_json
.chk_mid_turn_ctx:
mov rax, r14
xor edx, edx
mov rcx, 24
div rcx
test rdx, rdx
jnz .emit_empty
.preinv_start:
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
mov qword [rsp+9800], 0
mov qword [rsp+104], 0
mov qword [rsp+136], 0
mov qword [rsp+88], HOOK_THRESHOLD_DEFAULT
mov dword [rsp+152], 0
cmp byte [r12], 0
je .after_tr_stat
mov rdi, r12
lea rsi, [rsp+168]
call file_stat
test eax, eax
jnz .after_tr_stat
mov rax, [rsp+168+STAT_OFF_SIZE]
mov [rsp+9800], rax
.after_tr_stat:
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
lea rdi, [rel s_env_cool]
call getenv wrt ..plt
mov rdi, rax
mov esi, HOOK_COOLDOWN_DEFAULT
mov edx, 4
mov ecx, 200
call parse_i64_clamped
mov [rsp+96], rax
cmp byte [r12], 0
je .got_conv_init
mov rdi, r12
lea rsi, [rsp+312]
mov edx, 256
lea rcx, [rsp+152]
call read_latest_context_tokens
mov [rsp+104], rax
lea rdi, [rsp+312]
lea rsi, [rsp+136]
call resolve_adaptive_threshold
mov [rsp+88], rax
.got_conv_init:
; compute state_path if artifact_dir non-empty
mov byte [rsp+4664], 0
cmp byte [r13], 0
je .no_state_file
lea rdi, [rsp+568]
mov esi, 4096
mov rdx, r13
lea rcx, [rel s_scratch_sub]
call path_join
lea rdi, [rsp+4664]
mov esi, 4096
lea rdx, [rsp+568]
lea rcx, [rel s_state_fn]
call path_join
.no_state_file:
; load state file into [rsp+128]
lea rdi, [rsp+24]
call json_new_obj
mov [rsp+128], rax
cmp byte [rsp+4664], 0
je .chk_thresh
lea rdi, [rsp+4664]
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
mov qword [rsp+9808], -1000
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
mov rdi, rbx
lea rsi, [rel s_k_last_bloat]
mov rdx, -1000
call json_obj_get_int
mov [rsp+9808], rax
.got_conv_state:
; if CHECKPOINT was just seen, re-anchor [behavioral-lock] once (idempotent via last_bucket == -1)
cmp dword [rsp+152], 0
jz .chk_ctx_tok
lea rdi, [rel s_env_behav_imprint]
call is_env_disabled
test eax, eax
jnz .ckpt_clear_only
cmp r12, -1
je .emit_empty
cmp byte [rsp+4664], 0
je .ckpt_emit_lock
lea rdi, [rsp+24]
call json_new_obj
mov r15, rax
lea rdi, [rsp+24]
mov rsi, r15
lea rdx, [rel s_k_last_bkt]
mov rcx, -1
call json_obj_set_int
lea rdi, [rsp+24]
mov rsi, r15
lea rdx, [rel s_k_last_stp]
mov rcx, [rsp+112]
call json_obj_set_int
lea rdi, [rsp+24]
mov rsi, r15
lea rdx, [rel s_k_last_tok]
xor ecx, ecx
call json_obj_set_int
lea rdi, [rsp+24]
mov rsi, r14
mov rdx, [rsp+120]
mov rcx, r15
call json_obj_set
lea rdi, [rsp+56]
call sb_reset
mov rdi, r14
lea rsi, [rsp+56]
xor edx, edx
call json_write
lea rdi, [rsp+4664]
mov rsi, [rsp+56+SB_DATA]
mov rdx, [rsp+56+SB_LEN]
xor ecx, ecx
call write_text_atomic
.ckpt_emit_lock:
lea rdi, [rsp+8760]
mov esi, 1040
lea rdx, [rel s_behav_lock_ckpt]
xor eax, eax
call snprintf wrt ..plt
jmp .mk_preinv_json
.ckpt_clear_only:
cmp byte [rsp+4664], 0
je .emit_empty
mov rdi, r14
mov rsi, [rsp+120]
call json_obj_get
test rax, rax
jz .emit_empty
mov rdi, r14
mov rsi, [rsp+120]
call json_obj_remove
jmp .save_and_empty
.chk_ctx_tok:
; r15=last_tokens, r12=last_bucket, r13=last_step
mov rax, [rsp+104]
test rax, rax
jle .chk_session_bloat
cmp rax, [rsp+88]
jge .above_thresh
; below threshold: reset if context_tokens * 10 <= last_tokens * 6
cmp byte [rsp+4664], 0
je .chk_session_bloat
test r15, r15
jle .chk_session_bloat
imul rax, rax, 10
imul rcx, r15, 6
cmp rax, rcx
jg .chk_session_bloat
mov rdi, r14
mov rsi, [rsp+120]
call json_obj_remove
jmp .save_and_bloat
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
jl .chk_session_bloat
.do_emit_reminder:
; save state if state_path != ""
cmp byte [rsp+4664], 0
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
mov rsi, r15
lea rdx, [rel s_k_last_bloat]
mov rcx, [rsp+9808]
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
lea rdi, [rsp+4664]
mov rsi, [rsp+56+SB_DATA]
mov rdx, [rsp+56+SB_LEN]
xor ecx, ecx
call write_text_atomic
.build_output:
; check if <cwd>/MEMORY.md exists
mov dword [rsp+160], 0
mov rdx, [rsp+144]
test rdx, rdx
jz .fmt_rem
cmp byte [rdx], 0
je .fmt_rem
lea rdi, [rsp+568]
mov esi, 4096
lea rcx, [rel s_memory_fn]
call path_join
lea rdi, [rsp+568]
call is_regular_file
mov [rsp+160], eax
.fmt_rem:
mov rax, [rsp+104]
mov rcx, 1000
xor edx, edx
div rcx
cmp rax, 1
jae .k_ok
mov eax, 1
.k_ok:
mov rbx, rax
mov rax, [rsp+136]
test rax, rax
jle .no_ceil_msg
xor edx, edx
mov rcx, 1000
div rcx
cmp rax, 1
jae .ck_ok
mov eax, 1
.ck_ok:
cmp dword [rsp+160], 0
jz .ceil_nomem
lea rdx, [rel s_fmt_rem_ceil_mem]
jmp .ceil_fmt
.ceil_nomem:
lea rdx, [rel s_fmt_rem_ceil_nomem]
.ceil_fmt:
lea rdi, [rsp+8760]
mov esi, 1040
mov rcx, rbx
mov r8, rax
mov r9, [rsp+112]
xor eax, eax
call snprintf wrt ..plt
jmp .mk_preinv_json
.no_ceil_msg:
cmp dword [rsp+160], 0
jz .noceil_nomem
lea rdx, [rel s_fmt_rem_mem]
jmp .noceil_fmt
.noceil_nomem:
lea rdx, [rel s_fmt_rem_nomem]
.noceil_fmt:
lea rdi, [rsp+8760]
mov esi, 1040
mov rcx, rbx
mov r8, [rsp+112]
xor eax, eax
call snprintf wrt ..plt
.mk_preinv_json:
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
lea rcx, [rsp+8760]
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
.save_and_bloat:
lea rdi, [rsp+56]
call sb_reset
mov rdi, r14
lea rsi, [rsp+56]
xor edx, edx
call json_write
lea rdi, [rsp+4664]
mov rsi, [rsp+56+SB_DATA]
mov rdx, [rsp+56+SB_LEN]
xor ecx, ecx
call write_text_atomic
.chk_session_bloat:
lea rdi, [rel s_env_bloat_guard]
call is_env_disabled
test eax, eax
jnz .emit_empty
lea rdi, [rel s_env_bloat_bytes]
call getenv wrt ..plt
mov rdi, rax
mov esi, HOOK_BLOAT_BYTES_DEFAULT
mov edx, 262144
mov ecx, 52428800
call parse_i64_clamped
mov rbx, rax
lea rdi, [rel s_env_bloat_steps]
call getenv wrt ..plt
mov rdi, rax
mov esi, HOOK_BLOAT_STEPS_DEFAULT
mov edx, 50
mov ecx, 10000
call parse_i64_clamped
mov rbp, rax
cmp [rsp+9800], rbx
jge .bloat_hit
cmp [rsp+112], rbp
jl .emit_empty
.bloat_hit:
mov rax, [rsp+112]
cmp rax, [rsp+9808]
jl .bloat_save
sub rax, [rsp+9808]
cmp rax, [rsp+96]
jl .emit_empty
.bloat_save:
cmp byte [rsp+4664], 0
je .bloat_fmt
mov rdi, r14
mov rsi, [rsp+120]
call json_obj_get
test rax, rax
jz .bloat_new_obj
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .bloat_new_obj
mov rbx, rax
jmp .bloat_set_int
.bloat_new_obj:
lea rdi, [rsp+24]
call json_new_obj
mov rbx, rax
lea rdi, [rsp+24]
mov rsi, r14
mov rdx, [rsp+120]
mov rcx, rbx
call json_obj_set
.bloat_set_int:
lea rdi, [rsp+24]
mov rsi, rbx
lea rdx, [rel s_k_last_bloat]
mov rcx, [rsp+112]
call json_obj_set_int
lea rdi, [rsp+56]
call sb_reset
mov rdi, r14
lea rsi, [rsp+56]
xor edx, edx
call json_write
lea rdi, [rsp+4664]
mov rsi, [rsp+56+SB_DATA]
mov rdx, [rsp+56+SB_LEN]
xor ecx, ecx
call write_text_atomic
.bloat_fmt:
mov rcx, [rsp+9800]
shr rcx, 10
lea rdi, [rsp+8760]
mov esi, 1040
lea rdx, [rel s_fmt_bloat]
mov r8, [rsp+112]
xor eax, eax
call snprintf wrt ..plt
jmp .mk_preinv_json
.save_and_empty:
lea rdi, [rsp+56]
call sb_reset
mov rdi, r14
lea rsi, [rsp+56]
xor edx, edx
call json_write
lea rdi, [rsp+4664]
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
add rsp, 9816
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret