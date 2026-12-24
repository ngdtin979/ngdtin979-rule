bits 64
default rel
%include "src/abi.inc"
extern free
extern memset
extern memcpy
extern strlen
extern strcmp
extern snprintf
extern write
extern dprintf
extern gmtime_r
extern strftime
extern sb_init
extern sb_free
extern sb_reset
extern sb_append
extern sb_append_cstr
extern sb_append_char
extern sb_append_i64
extern cstr_dup
extern cstr_eq
extern cstr_ieq
extern cstr_starts_with
extern cstr_contains_ci
extern cstr_trim_inplace
extern cstr_lower_inplace
extern glob_match_case
extern parse_i64_clamped
extern get_realtime_sec
extern file_stat
extern is_regular_file
extern read_file_all
extern write_text_atomic
extern arena_init
extern arena_alloc
extern arena_strdup
extern arena_strdup_n
extern arena_destroy
extern json_new_obj
extern json_new_arr
extern json_new_str
extern json_new_int
extern json_new_bool
extern json_arr_append
extern json_obj_get
extern json_obj_get_str
extern json_obj_get_int
extern json_obj_get_bool
extern json_obj_set
extern json_obj_set_str
extern json_obj_set_int
extern json_obj_set_bool
extern json_deep_clone
extern json_parse
extern json_write
extern get_base_agy_settings_path
extern get_provider_paths
extern normalize_upstream_root
extern parse_config_list
extern resolve_provider_env
extern http_request_sync
global infer_family
global resolve_thinking_level_for_custom_model
global matches_model_patterns
global build_custom_model_entry
global count_configured_models
global render_models_table
global sync_provider_models
section .rodata
s_empty: db 0
s_vilao_up: db "https://api.vilao.ai", 0
s_hunyuan: db "hunyuan", 0
s_hy4: db "hy4", 0
s_claude: db "claude", 0
s_deepseek: db "deepseek", 0
s_gemini: db "gemini", 0
s_gpt: db "gpt", 0
s_o1: db "o1", 0
s_o3: db "o3", 0
s_o4: db "o4", 0
s_qwen: db "qwen", 0
s_glm: db "glm", 0
s_kimi: db "kimi", 0
s_grok: db "grok", 0
s_other: db "other", 0
align 8
family_list:
dq s_claude, s_deepseek, s_gemini, s_gpt, s_o1, s_o3, s_o4, s_qwen, s_glm, s_kimi, s_grok, 0
s_off: db "off", 0
s_none: db "none", 0
s_auto: db "auto", 0
s_max_lo: db "max", 0
s_xhigh_lo: db "xhigh", 0
s_high_lo: db "high", 0
s_med_lo: db "medium", 0
s_low_lo: db "low", 0
s_min_lo: db "minimal", 0
s_MAX: db "MAX", 0
s_XHIGH: db "XHIGH", 0
s_HIGH: db "HIGH", 0
s_k_ctx_win: db "context_window", 0
s_k_in_tok_lim_sc: db "input_token_limit", 0
s_k_max_in_tok: db "max_input_tokens", 0
s_k_max_model_len: db "max_model_len", 0
s_k_max_out_tok_sc: db "max_output_tokens", 0
s_k_out_tok_lim_sc: db "output_token_limit", 0
s_k_max_tokens: db "max_tokens", 0
s_k_inc_raw: db "include_raw", 0
s_k_exc_raw: db "exclude_raw", 0
s_nc_emb: db "embedding", 0
s_nc_rerank: db "rerank", 0
s_nc_whisper: db "whisper", 0
s_nc_tts: db "tts-", 0
s_nc_mod: db "moderation", 0
s_nc_dalle: db "dall-e", 0
s_MEDIUM: db "MEDIUM", 0
s_LOW: db "LOW", 0
s_MINIMAL: db "MINIMAL", 0
s_k_id: db "id", 0
s_k_name: db "name", 0
s_k_source: db "source", 0
s_extra: db "extra", 0
s_k_models: db "models", 0
s_k_data: db "data", 0
s_k_ctx: db "context", 0
s_k_ctx_len: db "context_length", 0
s_k_max_ctx_t: db "max_context_tokens", 0
s_k_in_tok_lim: db "inputTokenLimit", 0
s_k_top_prov: db "top_provider", 0
s_k_max_out: db "max_output", 0
s_k_max_comp: db "max_completion_tokens", 0
s_k_out_tok_lim: db "outputTokenLimit", 0
s_k_arch: db "architecture", 0
s_k_in_mod: db "input_modalities", 0
s_k_image: db "image", 0
s_k_supp_params: db "supported_parameters", 0
s_k_tools: db "tools", 0
s_k_mopts: db "model_options", 0
s_k_supp_vis: db "supports_vision", 0
s_k_supp_tools: db "supports_tools", 0
s_k_supp_think: db "supports_thinking", 0
s_k_supp_ep: db "supported_endpoint_types", 0
s_k_model_id: db "model_id", 0
s_k_ppfx: db "provider_prefix", 0
s_k_mtype: db "model_type", 0
s_k_pmode: db "pricing_mode", 0
s_k_active: db "active", 0
s_k_owned: db "owned_by", 0
s_k_pricing: db "pricing", 0
s_k_family: db "family", 0
s_text: db "text", 0
s_openai: db "openai", 0
s_dash: db "-", 0
s_def_str: db "default", 0
s_models_slash: db "models/", 0
s_fmt_gem_api: db "gemini-api://%s", 0
s_k_modelName: db "modelName", 0
s_k_label: db "label", 0
s_k_maxTokens: db "maxTokens", 0
s_k_maxOutTok: db "maxOutputTokens", 0
s_k_toolFmt: db "toolFormatterType", 0
s_toolFmt_none: db "TOOL_FORMATTER_TYPE_NONE", 0
s_k_modelFeat: db "modelFeatures", 0
s_k_suppImg: db "supportsImages", 0
s_k_suppVid: db "supportsVideo", 0
s_k_suppPdf: db "supportsPdf", 0
s_k_suppAud: db "supportsAudio", 0
s_k_suppTC: db "supportsToolCalls", 0
s_k_suppThk: db "supportsThinking", 0
s_k_zeroShot: db "zeroShotCapable", 0
s_k_thinkLvl: db "thinkingLevel", 0
s_k_modelProv: db "modelProvider", 0
s_k_model: db "model", 0
s_k_agentMode: db "agentMode", 0
s_accept_edits: db "accept-edits", 0
s_k_toolPerm: db "toolPermission", 0
s_always_proc: db "always-proceed", 0
s_k_allowNonWs: db "allowNonWorkspaceAccess", 0
s_k_artRev: db "artifactReviewPolicy", 0
s_k_usageInd: db "usageIndicators", 0
s_k_customMC: db "customModelsConfig", 0
s_k_customM: db "customModels", 0
s_trustedWs: db "trustedWorkspaces", 0
s_colorScheme: db "colorScheme", 0
s_lightColor: db "lightColorScheme", 0
s_darkColor: db "darkColorScheme", 0
s_permissions: db "permissions", 0
s_k_schemaVer: db "schema_version", 0
s_k_provId: db "provider_id", 0
s_k_genAt: db "generated_at", 0
s_k_maxCtxCap: db "max_context_cap", 0
s_k_maxOutCap: db "max_output_cap", 0
s_k_defModel: db "default_model", 0
s_k_thinkCache: db "thinking_level", 0
s_k_upBase: db "upstream_base", 0
s_k_extraIds: db "extra_model_ids", 0
s_k_extraSig: db "extra_models_signature", 0
s_k_incMods: db "include_models", 0
s_k_excMods: db "exclude_models", 0
s_k_totV1: db "total_v1_models", 0
s_k_selMods: db "selected_models", 0
s_fmt_tbl_hdr1: db "Provider /v1/models Snapshot (%s: %s)", 10, 0
s_fmt_tbl_hdr2: db "Provider /v1/models Snapshot (%s)", 10, 0
s_fmt_tbl_cnt: db "Total models loaded into /model (unfiltered): %ld", 10, 0
s_tbl_cols: db "# | Model | Type | Provider | Pricing | Context", 10, "--- | --- | --- | --- | --- | ---", 10, 0
s_fmt_tbl_row: db "%ld | %s | %s | %s | %s | %s", 10, 0
s_fmt_rep_h1: db "# Danh sach Model Live (%s)", 10, 10, 0
s_fmt_rep_meta: db "Cap nhat luc: `%s` | Upstream: `%s` | Tong model: `%ld`", 10, 10, 0
s_rep_cols: db "| Hang | Model | Type | Provider | Pricing | Context |", 10, "| :--- | :--- | :--- | :--- | :--- | :--- |", 10, 0
s_fmt_rep_row: db "| %ld | `%s` | `%s` | `%s` | `%s` | %s |", 10, 0
s_fmt_utc: db "%Y-%m-%d %H:%M:%S UTC", 0
s_get_method: db "GET", 0
s_hdr_ua: db "User-Agent: agy-models-filler/2.0", 0
s_fmt_auth_hdr: db "%s: %s%s", 0
s_auth_hdr_m: db "Authorization", 0
s_fmt_kv_hdr: db "%s: %s", 0
s_err_no_key: db "ERROR: API key for provider '%s' is missing. Set it with 'agy provider set-key %s'.", 10, 0
s_err_http_code: db "ERROR: %s returned HTTP %ld", 10, 0
s_err_fetch: db "ERROR: Failed to fetch %s (curl code %d)", 10, 0
s_err_json: db "ERROR: Invalid JSON from %s", 10, 0
s_err_keep_existing: db "ERROR: %s returned 0 models while %ld models are already configured. Keeping %s and %s unchanged. Pass --allow-empty to overwrite.", 10, 0
s_warn_zero_models: db "WARNING: %s returned 0 models; check model subscriptions on this API key.", 10, 0
section .text
; const char *infer_family(const char *model_id)
infer_family:
push rbx
push r12
sub rsp, 8
mov rbx, rdi
test rbx, rbx
jz .other
lea rsi, [rel s_hy4]
call cstr_contains_ci
test eax, eax
jnz .hunyuan
mov rdi, rbx
lea rsi, [rel s_hunyuan]
call cstr_contains_ci
test eax, eax
jnz .hunyuan
lea r12, [rel family_list]
.loop:
mov rsi, [r12]
test rsi, rsi
jz .other
mov rdi, rbx
call cstr_contains_ci
test eax, eax
jnz .found
add r12, 8
jmp .loop
.found:
mov rax, [r12]
jmp .done
.hunyuan:
lea rax, [rel s_hunyuan]
jmp .done
.other:
lea rax, [rel s_other]
.done:
add rsp, 8
pop r12
pop rbx
ret
; const char *resolve_thinking_level_for_custom_model(const char *reasoning_effort)
resolve_thinking_level_for_custom_model:
push rbx
sub rsp, 64
test rdi, rdi
jz .ret_max
mov rsi, rdi
lea rdi, [rsp]
mov edx, 64
; quick lower+trim
xor ecx, ecx
.cp:
cmp rcx, 63
jae .t
mov al, [rsi+rcx]
test al, al
jz .t
mov [rsp+rcx], al
inc rcx
jmp .cp
.t:
mov byte [rsp+rcx], 0
lea rdi, [rsp]
call cstr_trim_inplace
lea rdi, [rsp]
call cstr_lower_inplace
cmp byte [rsp], 0
je .ret_max
lea rdi, [rsp]
lea rsi, [rel s_off]
call strcmp wrt ..plt
test eax, eax
jz .ret_empty
lea rdi, [rsp]
lea rsi, [rel s_none]
call strcmp wrt ..plt
test eax, eax
jz .ret_empty
lea rdi, [rsp]
lea rsi, [rel s_xhigh_lo]
call strcmp wrt ..plt
test eax, eax
jz .ret_xhigh
lea rdi, [rsp]
lea rsi, [rel s_high_lo]
call strcmp wrt ..plt
test eax, eax
jz .ret_high
lea rdi, [rsp]
lea rsi, [rel s_med_lo]
call strcmp wrt ..plt
test eax, eax
jz .ret_med
lea rdi, [rsp]
lea rsi, [rel s_low_lo]
call strcmp wrt ..plt
test eax, eax
jz .ret_low
lea rdi, [rsp]
lea rsi, [rel s_min_lo]
call strcmp wrt ..plt
test eax, eax
jz .ret_min
.ret_max:
lea rax, [rel s_MAX]
jmp .done
.ret_xhigh:
lea rax, [rel s_XHIGH]
jmp .done
.ret_high:
lea rax, [rel s_HIGH]
jmp .done
.ret_med:
lea rax, [rel s_MEDIUM]
jmp .done
.ret_low:
lea rax, [rel s_LOW]
jmp .done
.ret_min:
lea rax, [rel s_MINIMAL]
jmp .done
.ret_empty:
lea rax, [rel s_empty]
.done:
add rsp, 64
pop rbx
ret
; int matches_model_patterns(const char *model_id, const jval_t *pattern_arr)
matches_model_patterns:
push rbx
push r12
push r13
test rdi, rdi
jz .no
test rsi, rsi
jz .no
cmp qword [rsi+JVAL_TYPE], J_ARR
jne .no
mov rbx, rdi
mov r12, [rsi+JVAL_VAL]
.loop:
test r12, r12
jz .no
mov r13, [r12+JELEM_VAL]
cmp qword [r13+JVAL_TYPE], J_STR
jne .next
mov r13, [r13+JVAL_VAL]
cmp byte [r13], 0
je .next
; check if wildcard chars '*', '?', '[' exist
mov rcx, r13
.wchk:
mov al, [rcx]
test al, al
jz .exact
cmp al, '*'
je .glob
cmp al, '?'
je .glob
cmp al, '['
je .glob
inc rcx
jmp .wchk
.glob:
mov rdi, r13
mov rsi, rbx
call glob_match_case
test eax, eax
jnz .yes
jmp .next
.exact:
mov rdi, rbx
mov rsi, r13
call strcmp wrt ..plt
test eax, eax
jz .yes
.next:
mov r12, [r12+JELEM_NEXT]
jmp .loop
.yes:
mov eax, 1
jmp .done
.no:
xor eax, eax
.done:
pop r13
pop r12
pop rbx
ret
; jval_t *parse_extra_models_any(arena_t *a, const char *raw_str, const jval_t *raw_arr)
parse_extra_models_any:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 24
; [0]=arena, [8]=res_arr
mov [rsp], rdi
mov r12, rsi
mov r13, rdx
call json_new_arr
mov [rsp+8], rax
test r13, r13
jnz .have_raw
test r12, r12
jz .done
cmp byte [r12], 0
je .done
mov rdi, r12
call strlen wrt ..plt
mov rdi, [rsp]
mov rsi, r12
mov rdx, rax
call json_parse
test rax, rax
jz .done
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .chk_arr
mov rdi, rax
lea rsi, [rel s_k_models]
call json_obj_get
.chk_arr:
mov r13, rax
.have_raw:
test r13, r13
jz .done
cmp qword [r13+JVAL_TYPE], J_ARR
jne .done
mov rbx, [r13+JVAL_VAL]
.loop:
test rbx, rbx
jz .done
mov r14, [rbx+JELEM_VAL]
mov rax, [r14+JVAL_TYPE]
cmp rax, J_STR
jne .chk_obj
mov rdi, [rsp]
call json_new_obj
mov r15, rax
mov rdi, [rsp]
mov rsi, r15
lea rdx, [rel s_k_id]
mov rcx, [r14+JVAL_VAL]
call json_obj_set_str
mov r14, r15
jmp .norm_item
.chk_obj:
cmp rax, J_OBJ
jne .next
mov rdi, [rsp]
mov rsi, r14
call json_deep_clone
mov r14, rax
.norm_item:
mov rdi, r14
lea rsi, [rel s_k_id]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
call cstr_dup
mov rbp, rax
mov rdi, rbp
call cstr_trim_inplace
cmp byte [rbp], 0
jne .keep
mov rdi, rbp
call free wrt ..plt
jmp .next
.keep:
mov rdi, [rsp]
mov rsi, r14
lea rdx, [rel s_k_id]
mov rcx, rbp
call json_obj_set_str
mov rdi, rbp
call free wrt ..plt
mov rdi, [rsp]
mov rsi, r14
lea rdx, [rel s_k_source]
lea rcx, [rel s_extra]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, [rsp+8]
mov rdx, r14
call json_arr_append
.next:
mov rbx, [rbx+JELEM_NEXT]
jmp .loop
.done:
mov rax, [rsp+8]
add rsp, 24
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; jval_t *build_custom_model_entry(arena_t *a, const jval_t *item, int64_t max_ctx, int64_t max_out, const char *thinking_level, const char **out_slug)
build_custom_model_entry:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 552
; [0..511]=modelName_buf, [512]=arena, [520]=item, [528]=max_ctx, [536]=max_out, [544]=thinking_level, out_slug=r9
mov [rsp+512], rdi
mov [rsp+520], rsi
mov [rsp+528], rdx
mov [rsp+536], rcx
mov [rsp+544], r8
mov rbp, r9
mov rdi, rsi
lea rsi, [rel s_k_id]
lea rdx, [rel s_empty]
call json_obj_get_str
mov r12, rax
test rbp, rbp
jz .no_slug
mov [rbp], r12
.no_slug:
mov rdi, [rsp+520]
lea rsi, [rel s_k_ctx]
xor edx, edx
call json_obj_get_int
mov rbx, [rsp+528]
test rax, rax
jle .use_cap_ctx
mov r13, rax
cmp r13, rbx
jle .ctx_ok
mov r13, rbx
jmp .ctx_ok
.use_cap_ctx:
mov r13, rbx
.ctx_ok:
mov rdi, [rsp+520]
lea rsi, [rel s_k_max_out]
xor edx, edx
call json_obj_get_int
mov rbx, [rsp+536]
test rax, rax
jle .use_cap_out
mov r14, rax
cmp r14, rbx
jle .out_ok
mov r14, rbx
jmp .out_ok
.use_cap_out:
mov r14, rbx
.out_ok:
; model_options flags
mov rdi, [rsp+520]
lea rsi, [rel s_k_mopts]
call json_obj_get
mov rbp, rax
; defaults: vis=1, tools=1, think=1 -> pack in r15 bit0=vis, bit1=tools, bit2=think
mov r15d, 7
test rbp, rbp
jz .mk_entry
cmp qword [rbp+JVAL_TYPE], J_OBJ
jne .mk_entry
mov rdi, rbp
lea rsi, [rel s_k_supp_vis]
mov edx, 1
call json_obj_get_bool
and r15d, ~1
test eax, eax
jz .chk_tc
or r15d, 1
.chk_tc:
mov rdi, rbp
lea rsi, [rel s_k_supp_tools]
mov edx, 1
call json_obj_get_bool
and r15d, ~2
test eax, eax
jz .chk_thk
or r15d, 2
.chk_thk:
mov rdi, rbp
lea rsi, [rel s_k_supp_think]
mov edx, 1
call json_obj_get_bool
and r15d, ~4
test eax, eax
jz .mk_entry
or r15d, 4
.mk_entry:
lea rdi, [rsp]
mov esi, 512
lea rdx, [rel s_fmt_gem_api]
mov rcx, r12
xor eax, eax
call snprintf wrt ..plt
mov rdi, [rsp+512]
call json_new_obj
mov rbx, rax
mov rdi, [rsp+512]
mov rsi, rbx
lea rdx, [rel s_k_modelName]
lea rcx, [rsp]
call json_obj_set_str
mov rdi, [rsp+512]
mov rsi, rbx
lea rdx, [rel s_k_label]
mov rcx, r12
call json_obj_set_str
mov rdi, [rsp+512]
mov rsi, rbx
lea rdx, [rel s_k_maxTokens]
mov rcx, r13
call json_obj_set_int
mov rdi, [rsp+512]
mov rsi, rbx
lea rdx, [rel s_k_maxOutTok]
mov rcx, r14
call json_obj_set_int
mov rdi, [rsp+512]
mov rsi, rbx
lea rdx, [rel s_k_toolFmt]
lea rcx, [rel s_toolFmt_none]
call json_obj_set_str
mov rdi, [rsp+512]
call json_new_obj
mov rbp, rax
mov ecx, r15d
and ecx, 1
mov rdi, [rsp+512]
mov rsi, rbp
lea rdx, [rel s_k_suppImg]
call json_obj_set_bool
mov rdi, [rsp+512]
mov rsi, rbp
lea rdx, [rel s_k_suppVid]
xor ecx, ecx
call json_obj_set_bool
mov ecx, r15d
and ecx, 1
mov rdi, [rsp+512]
mov rsi, rbp
lea rdx, [rel s_k_suppPdf]
call json_obj_set_bool
mov rdi, [rsp+512]
mov rsi, rbp
lea rdx, [rel s_k_suppAud]
xor ecx, ecx
call json_obj_set_bool
mov ecx, r15d
shr ecx, 1
and ecx, 1
mov rdi, [rsp+512]
mov rsi, rbp
lea rdx, [rel s_k_suppTC]
call json_obj_set_bool
mov ecx, r15d
shr ecx, 2
and ecx, 1
mov rdi, [rsp+512]
mov rsi, rbp
lea rdx, [rel s_k_suppThk]
call json_obj_set_bool
mov rdi, [rsp+512]
mov rsi, rbp
lea rdx, [rel s_k_zeroShot]
mov ecx, 1
call json_obj_set_bool
mov rdi, [rsp+512]
mov rsi, rbx
lea rdx, [rel s_k_modelFeat]
mov rcx, rbp
call json_obj_set
test r15d, 4
jz .done
mov rcx, [rsp+544]
test rcx, rcx
jz .done
cmp byte [rcx], 0
je .done
mov rdi, [rsp+512]
mov rsi, rbx
lea rdx, [rel s_k_thinkLvl]
call json_obj_set_str
.done:
mov rax, rbx
add rsp, 552
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; int64_t count_configured_models(const char *settings_path)
count_configured_models:
push rbx
push r12
sub rsp, 56
; [0..31]=arena, [32]=file_buf, [40]=file_len
mov qword [rsp+32], 0
test rdi, rdi
jz .zero
mov rbx, rdi
call is_regular_file
test eax, eax
jz .zero
mov rdi, rbx
lea rsi, [rsp+40]
call read_file_all
test rax, rax
jz .zero
mov [rsp+32], rax
mov rdi, rsp
call arena_init
mov rdi, rsp
mov rsi, [rsp+32]
mov rdx, [rsp+40]
call json_parse
mov r12, rax
mov rdi, [rsp+32]
call free wrt ..plt
test r12, r12
jz .free_a0
mov rdi, r12
lea rsi, [rel s_k_customMC]
call json_obj_get
test rax, rax
jz .free_a0
mov rdi, rax
lea rsi, [rel s_k_customM]
call json_obj_get
test rax, rax
jz .free_a0
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .free_a0
mov rbx, [rax+JVAL_COUNT]
mov rdi, rsp
call arena_destroy
mov rax, rbx
jmp .done
.free_a0:
mov rdi, rsp
call arena_destroy
.zero:
xor eax, eax
.done:
add rsp, 56
pop r12
pop rbx
ret
; jval_t *build_settings_payload(arena, selected_arr, base_path, out_path, max_ctx, pref_def, max_out, thinking_lvl)
; stack (+48): [600? let's count carefully!]
build_settings_payload:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 120
; P=6(48)+F=120+8=176 -> arg7(max_out)=[rsp+176], arg8(thinking_lvl)=[rsp+184]
; locals: [0]=arena, [8]=sel_arr, [16]=base_path, [24]=out_path, [32]=max_ctx, [40]=pref_def,
; [48]=base_obj, [56]=existing_model, [64]=custom_models_obj, [72]=first_label, [80]=first_text_label, [88]=slug, [96]=flen, [104]=elem_ptr
mov [rsp], rdi
mov [rsp+8], rsi
mov [rsp+16], rdx
mov [rsp+24], rcx
mov [rsp+32], r8
mov [rsp+40], r9
mov qword [rsp+48], 0
lea rax, [rel s_empty]
mov [rsp+56], rax
mov [rsp+72], rax
mov [rsp+80], rax
; load base_settings if exists
test rdx, rdx
jz .chk_existing
mov rdi, rdx
call is_regular_file
test eax, eax
jz .chk_existing
mov rdi, [rsp+16]
lea rsi, [rsp+96]
call read_file_all
test rax, rax
jz .chk_existing
mov rbx, rax
mov rdi, [rsp]
mov rsi, rbx
mov rdx, [rsp+96]
call json_parse
mov r12, rax
mov rdi, rbx
call free wrt ..plt
test r12, r12
jz .chk_existing
cmp qword [r12+JVAL_TYPE], J_OBJ
jne .chk_existing
mov [rsp+48], r12
.chk_existing:
mov rdi, [rsp+24]
test rdi, rdi
jz .mk_custom
call is_regular_file
test eax, eax
jz .mk_custom
mov rdi, [rsp+24]
lea rsi, [rsp+96]
call read_file_all
test rax, rax
jz .mk_custom
mov rbx, rax
mov rdi, [rsp]
mov rsi, rbx
mov rdx, [rsp+96]
call json_parse
mov r12, rax
mov rdi, rbx
call free wrt ..plt
test r12, r12
jz .mk_custom
mov rdi, r12
lea rsi, [rel s_k_model]
lea rdx, [rel s_empty]
call json_obj_get_str
mov [rsp+56], rax
.mk_custom:
mov rdi, [rsp]
call json_new_obj
mov [rsp+64], rax
mov rax, [rsp+8]
test rax, rax
jz .choose_default
mov r12, [rax+JVAL_VAL]
.sel_loop:
test r12, r12
jz .choose_default
mov r13, [r12+JELEM_VAL]
lea r9, [rsp+88]
mov rdi, [rsp]
mov rsi, r13
mov rdx, [rsp+32]
mov rcx, [rsp+176]
mov r8, [rsp+184]
call build_custom_model_entry
mov r14, rax
mov rdi, [rsp]
mov rsi, [rsp+64]
mov rdx, [rsp+88]
mov rcx, r14
call json_obj_set
mov rdi, r14
lea rsi, [rel s_k_label]
lea rdx, [rel s_empty]
call json_obj_get_str
mov r15, rax
mov rax, [rsp+72]
cmp byte [rax], 0
jne .chk_first_txt
mov [rsp+72], r15
.chk_first_txt:
mov rax, [rsp+80]
cmp byte [rax], 0
jne .sel_next
mov rdi, r13
lea rsi, [rel s_k_active]
mov edx, 1
call json_obj_get_bool
test eax, eax
jz .sel_next
mov rdi, r13
lea rsi, [rel s_k_mtype]
lea rdx, [rel s_empty]
call json_obj_get_str
cmp byte [rax], 0
je .set_first_txt
mov rdi, rax
lea rsi, [rel s_text]
call strcmp wrt ..plt
test eax, eax
jnz .sel_next
.set_first_txt:
mov [rsp+80], r15
.sel_next:
mov r12, [r12+JELEM_NEXT]
jmp .sel_loop
.choose_default:
mov r12, [rsp+40]
test r12, r12
jz .chk_ex_mod
mov rdi, r12
call cstr_dup
mov r12, rax
mov rdi, r12
call cstr_trim_inplace
cmp byte [r12], 0
je .free_pref_none
mov rdi, [rsp+64]
mov rsi, r12
call json_obj_get
test rax, rax
jz .free_pref_none
mov rdi, [rsp]
mov rsi, r12
call arena_strdup
mov r13, rax
mov rdi, r12
call free wrt ..plt
jmp .build_merged
.free_pref_none:
mov rdi, r12
call free wrt ..plt
.chk_ex_mod:
mov rax, [rsp+56]
cmp byte [rax], 0
je .use_ft
mov rdi, [rsp+64]
mov rsi, rax
call json_obj_get
test rax, rax
jz .use_ft
mov r13, [rsp+56]
jmp .build_merged
.use_ft:
mov r13, [rsp+80]
cmp byte [r13], 0
jne .build_merged
mov r13, [rsp+72]
.build_merged:
mov rax, [rsp+48]
test rax, rax
jz .new_merged
mov rdi, [rsp]
mov rsi, rax
call json_deep_clone
test rax, rax
jnz .got_merged
.new_merged:
mov rdi, [rsp]
call json_new_obj
.got_merged:
mov rbx, rax
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_modelProv]
lea rcx, [rel s_gemini]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_model]
mov rcx, r13
call json_obj_set_str
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_agentMode]
lea rcx, [rel s_accept_edits]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_toolPerm]
lea rcx, [rel s_always_proc]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_allowNonWs]
mov ecx, 1
call json_obj_set_bool
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_artRev]
lea rcx, [rel s_always_proc]
call json_obj_set_str
mov rdi, [rsp]
call json_new_arr
mov r12, rax
mov rdi, [rsp]
lea rsi, [rel s_k_ctx]
call json_new_str
mov rdi, [rsp]
mov rsi, r12
mov rdx, rax
call json_arr_append
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_usageInd]
mov rcx, r12
call json_obj_set
mov rdi, [rsp]
call json_new_obj
mov r12, rax
mov rdi, [rsp]
mov rsi, r12
lea rdx, [rel s_k_customM]
mov rcx, [rsp+64]
call json_obj_set
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_customMC]
mov rcx, r12
call json_obj_set
; preserve keys from base_obj
mov r14, [rsp+48]
test r14, r14
jz .done
lea r15, [rel preserved_base_keys]
.pres_loop:
mov r12, [r15]
test r12, r12
jz .done
mov rdi, r14
mov rsi, r12
call json_obj_get
test rax, rax
jz .pres_next
mov rdi, [rsp]
mov rsi, rax
call json_deep_clone
mov rdi, [rsp]
mov rsi, rbx
mov rdx, r12
mov rcx, rax
call json_obj_set
.pres_next:
add r15, 8
jmp .pres_loop
.done:
mov rax, rbx
add rsp, 120
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
section .rodata
align 8
preserved_base_keys:
dq s_trustedWs, s_colorScheme, s_lightColor, s_darkColor, s_permissions, 0
section .text
; internal helpers for table/report formatting
format_model_type_label:
push rbx
mov rbx, rdi
lea rsi, [rel s_k_supp_ep]
call json_obj_get
test rax, rax
jz .mtype
cmp qword [rax+JVAL_TYPE], J_ARR
jne .mtype
cmp qword [rax+JVAL_COUNT], 0
jle .mtype
; join array with ',' into caller's static? No pass sb! Re-signature: (item, arena)
.mtype:
mov rdi, rbx
lea rsi, [rel s_k_mtype]
lea rdx, [rel s_openai]
call json_obj_get_str
cmp byte [rax], 0
jne .done
lea rax, [rel s_openai]
.done:
pop rbx
ret
append_model_type_label_sb:
push rbx
push r12
sub rsp, 8
mov rbx, rdi
mov r12, rsi
mov rdi, r12
lea rsi, [rel s_k_supp_ep]
call json_obj_get
test rax, rax
jz .use_mtype
cmp qword [rax+JVAL_TYPE], J_ARR
jne .use_mtype
mov r12, [rax+JVAL_VAL]
test r12, r12
jz .use_mtype
.ep_loop:
mov rcx, [r12+JELEM_VAL]
cmp qword [rcx+JVAL_TYPE], J_STR
jne .ep_next
mov rdi, rbx
mov rsi, [rcx+JVAL_VAL]
call sb_append_cstr
mov r12, [r12+JELEM_NEXT]
test r12, r12
jz .done
mov rdi, rbx
mov esi, ','
call sb_append_char
jmp .ep_loop
.ep_next:
mov r12, [r12+JELEM_NEXT]
test r12, r12
jnz .ep_loop
jmp .done
.use_mtype:
mov rdi, r12
lea rsi, [rel s_k_mtype]
lea rdx, [rel s_openai]
call json_obj_get_str
cmp byte [rax], 0
jne .app_t
lea rax, [rel s_openai]
.app_t:
mov rdi, rbx
mov rsi, rax
call sb_append_cstr
.done:
add rsp, 8
pop r12
pop rbx
ret
format_provider_label:
push rbx
mov rbx, rdi
lea rsi, [rel s_k_ppfx]
lea rdx, [rel s_empty]
call json_obj_get_str
cmp byte [rax], 0
jne .done
mov rdi, rbx
lea rsi, [rel s_k_owned]
lea rdx, [rel s_dash]
call json_obj_get_str
cmp byte [rax], 0
jne .done
lea rax, [rel s_dash]
.done:
pop rbx
ret
; void render_models_table(selected_arr, upstream_base, provider_id, out_sb)
render_models_table:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 1080
; [0..23]=type_sb, [24..55]=ctx_buf, [56..1079]=line_buf
mov r12, rdi
mov r13, rsi
mov r14, rdx
mov rbx, rcx
lea rdi, [rsp]
mov esi, 128
call sb_init
test r14, r14
jz .hdr2
cmp byte [r14], 0
je .hdr2
lea rdi, [rsp+56]
mov esi, 1024
lea rdx, [rel s_fmt_tbl_hdr1]
mov rcx, r14
mov r8, r13
xor eax, eax
call snprintf wrt ..plt
jmp .hdr_app
.hdr2:
lea rdi, [rsp+56]
mov esi, 1024
lea rdx, [rel s_fmt_tbl_hdr2]
mov rcx, r13
xor eax, eax
call snprintf wrt ..plt
.hdr_app:
mov rdi, rbx
lea rsi, [rsp+56]
call sb_append_cstr
xor ecx, ecx
test r12, r12
jz .cnt_ok
mov rcx, [r12+JVAL_COUNT]
.cnt_ok:
lea rdi, [rsp+56]
mov esi, 1024
lea rdx, [rel s_fmt_tbl_cnt]
xor eax, eax
call snprintf wrt ..plt
mov rdi, rbx
lea rsi, [rsp+56]
call sb_append_cstr
mov rdi, rbx
lea rsi, [rel s_tbl_cols]
call sb_append_cstr
test r12, r12
jz .done
mov rbp, [r12+JVAL_VAL]
mov r15d, 1
.row_loop:
test rbp, rbp
jz .done
mov r14, [rbp+JELEM_VAL]
lea rdi, [rsp]
call sb_reset
mov rdi, rsp
mov rsi, r14
call append_model_type_label_sb
mov rdi, r14
lea rsi, [rel s_k_ctx]
xor edx, edx
call json_obj_get_int
test rax, rax
jle .ctx_def
lea rdi, [rsp+24]
mov esi, 32
lea rdx, [rel fmt_ld_m]
mov rcx, rax
xor eax, eax
call snprintf wrt ..plt
jmp .fmt_row
.ctx_def:
lea rdi, [rsp+24]
mov esi, 32
lea rdx, [rel s_def_str]
xor eax, eax
call snprintf wrt ..plt
.fmt_row:
mov rdi, r14
call format_provider_label
mov r13, rax
mov rdi, r14
lea rsi, [rel s_k_pmode]
lea rdx, [rel s_dash]
call json_obj_get_str
cmp byte [rax], 0
jne .pm_ok
lea rax, [rel s_dash]
.pm_ok:
mov r12, rax
mov rdi, r14
lea rsi, [rel s_k_id]
lea rdx, [rel s_empty]
call json_obj_get_str
lea rcx, [rsp+24]
push 0
push rcx
push r12
push r13
mov r9, [rsp+SB_DATA+32]
mov r8, rax
mov rcx, r15
lea rdi, [rsp+56+32]
mov esi, 1024
lea rdx, [rel s_fmt_tbl_row]
xor eax, eax
call snprintf wrt ..plt
add rsp, 32
mov rdi, rbx
lea rsi, [rsp+56]
call sb_append_cstr
inc r15
mov rbp, [rbp+JELEM_NEXT]
jmp .row_loop
.done:
lea rdi, [rsp]
call sb_free
add rsp, 1080
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
section .rodata
fmt_ld_m: db "%ld", 0
section .text
; void write_survey_report(report_path, cache_obj, now_ts)
write_survey_report:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 1240
; [0..23]=rep_sb, [24..47]=type_sb, [48..111]=tm(64B), [112..159]=utc(48B), [160..191]=ctx_buf, [192..1215]=line_buf, [1216]=now_ts
mov rbx, rdi
mov r12, rsi
mov [rsp+1216], rdx
lea rdi, [rsp]
mov esi, 2048
call sb_init
lea rdi, [rsp+24]
mov esi, 128
call sb_init
lea rdi, [rsp+1216]
lea rsi, [rsp+48]
call gmtime_r wrt ..plt
lea rdi, [rsp+112]
mov esi, 48
lea rdx, [rel s_fmt_utc]
lea rcx, [rsp+48]
call strftime wrt ..plt
mov rdi, r12
lea rsi, [rel s_k_provId]
lea rdx, [rel s_openai]
call json_obj_get_str
mov r13, rax
lea rdi, [rsp+192]
mov esi, 1024
lea rdx, [rel s_fmt_rep_h1]
mov rcx, r13
xor eax, eax
call snprintf wrt ..plt
mov rdi, rsp
lea rsi, [rsp+192]
call sb_append_cstr
mov rdi, r12
lea rsi, [rel s_k_upBase]
lea rdx, [rel s_vilao_up]
call json_obj_get_str
mov r14, rax
mov rdi, r12
lea rsi, [rel s_k_selMods]
call json_obj_get
mov r15, rax
xor ecx, ecx
test r15, r15
jz .cnt_done
mov rcx, [r15+JVAL_COUNT]
.cnt_done:
lea rdi, [rsp+192]
mov esi, 1024
lea rdx, [rel s_fmt_rep_meta]
mov r8, r14
mov r9, rcx
lea rcx, [rsp+112]
xor eax, eax
call snprintf wrt ..plt
mov rdi, rsp
lea rsi, [rsp+192]
call sb_append_cstr
mov rdi, rsp
lea rsi, [rel s_rep_cols]
call sb_append_cstr
test r15, r15
jz .write_rep
mov rbp, [r15+JVAL_VAL]
mov r13d, 1
.rloop:
test rbp, rbp
jz .write_rep
mov r14, [rbp+JELEM_VAL]
lea rdi, [rsp+24]
call sb_reset
lea rdi, [rsp+24]
mov rsi, r14
call append_model_type_label_sb
mov rdi, r14
lea rsi, [rel s_k_ctx]
xor edx, edx
call json_obj_get_int
test rax, rax
jle .r_cdef
lea rdi, [rsp+160]
mov esi, 32
lea rdx, [rel fmt_ld_m]
mov rcx, rax
xor eax, eax
call snprintf wrt ..plt
jmp .r_fmt
.r_cdef:
lea rdi, [rsp+160]
mov esi, 32
lea rdx, [rel s_def_str]
xor eax, eax
call snprintf wrt ..plt
.r_fmt:
mov rdi, r14
call format_provider_label
mov r12, rax
mov rdi, r14
lea rsi, [rel s_k_pmode]
lea rdx, [rel s_dash]
call json_obj_get_str
cmp byte [rax], 0
jne .r_pm
lea rax, [rel s_dash]
.r_pm:
mov r15, rax
mov rdi, r14
lea rsi, [rel s_k_id]
lea rdx, [rel s_empty]
call json_obj_get_str
lea rcx, [rsp+160]
push 0
push rcx
push r15
push r12
mov r9, [rsp+24+SB_DATA+32]
mov r8, rax
mov rcx, r13
lea rdi, [rsp+192+32]
mov esi, 1024
lea rdx, [rel s_fmt_rep_row]
xor eax, eax
call snprintf wrt ..plt
add rsp, 32
mov rdi, rsp
lea rsi, [rsp+192]
call sb_append_cstr
inc r13
mov rbp, [rbp+JELEM_NEXT]
jmp .rloop
.write_rep:
mov rdi, rbx
mov rsi, [rsp+SB_DATA]
mov rdx, [rsp+SB_LEN]
xor ecx, ecx
call write_text_atomic
lea rdi, [rsp+24]
call sb_free
lea rdi, [rsp]
call sb_free
add rsp, 1240
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; jval_t *normalize_catalog_entries(arena, raw_models_arr, extra_arr, exclude_arr, include_arr)
normalize_catalog_entries:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 104
; [0]=arena, [8]=sel_arr, [16]=seen_obj, [24]=extra_arr, [32]=exclude_arr, [40]=include_arr, [48]=cur_elem, [56]=raw_obj, [64]=model_id, [72]=ctx, [80]=max_out
mov [rsp], rdi
mov [rsp+24], rdx
mov [rsp+32], rcx
mov [rsp+40], r8
mov rbx, rsi
call json_new_arr
mov [rsp+8], rax
mov rdi, [rsp]
call json_new_obj
mov [rsp+16], rax
test rbx, rbx
jz .do_extra
cmp qword [rbx+JVAL_TYPE], J_ARR
jne .do_extra
mov r12, [rbx+JVAL_VAL]
.raw_loop:
test r12, r12
jz .do_extra
mov r13, [r12+JELEM_VAL]
cmp qword [r13+JVAL_TYPE], J_OBJ
jne .raw_next
mov rdi, r13
lea rsi, [rel s_k_id]
lea rdx, [rel s_empty]
call json_obj_get_str
cmp byte [rax], 0
jne .got_raw_id
mov rdi, r13
lea rsi, [rel s_k_name]
lea rdx, [rel s_empty]
call json_obj_get_str
.got_raw_id:
mov rdi, rax
call cstr_dup
mov r14, rax
mov rdi, r14
call cstr_trim_inplace
mov r15, r14
mov rdi, r15
lea rsi, [rel s_models_slash]
call cstr_starts_with
test eax, eax
jz .chk_raw_id
add r15, 7
.chk_raw_id:
cmp byte [r15], 0
je .raw_free_next
; skip non-chat models
mov rdi, r15
lea rsi, [rel s_nc_emb]
call cstr_contains_ci
test eax, eax
jnz .raw_free_next
mov rdi, r15
lea rsi, [rel s_nc_rerank]
call cstr_contains_ci
test eax, eax
jnz .raw_free_next
mov rdi, r15
lea rsi, [rel s_nc_whisper]
call cstr_contains_ci
test eax, eax
jnz .raw_free_next
mov rdi, r15
lea rsi, [rel s_nc_tts]
call cstr_contains_ci
test eax, eax
jnz .raw_free_next
mov rdi, r15
lea rsi, [rel s_nc_mod]
call cstr_contains_ci
test eax, eax
jnz .raw_free_next
mov rdi, r15
lea rsi, [rel s_nc_dalle]
call cstr_contains_ci
test eax, eax
jnz .raw_free_next
mov rdi, [rsp+16]
mov rsi, r15
call json_obj_get
test rax, rax
jnz .raw_free_next
; include filter
mov rax, [rsp+40]
test rax, rax
jz .chk_exc
cmp qword [rax+JVAL_COUNT], 0
je .chk_exc
mov rdi, r15
mov rsi, rax
call matches_model_patterns
test eax, eax
jz .raw_free_next
.chk_exc:
mov rax, [rsp+32]
test rax, rax
jz .keep_raw
mov rdi, r15
mov rsi, rax
call matches_model_patterns
test eax, eax
jnz .raw_free_next
.keep_raw:
mov rdi, [rsp]
mov rsi, [rsp+16]
mov rdx, r15
mov ecx, 1
call json_obj_set_bool
; copy clean model_id string in arena
mov rdi, [rsp]
mov rsi, r15
call arena_strdup
mov [rsp+64], rax
mov rdi, r14
call free wrt ..plt
; build normalized entry
mov rdi, [rsp]
call json_new_obj
mov rbp, rax
mov rdi, [rsp]
mov rsi, rbp
lea rdx, [rel s_k_id]
mov rcx, [rsp+64]
call json_obj_set_str
; top_provider & architecture & model_options
mov rdi, r13
lea rsi, [rel s_k_top_prov]
call json_obj_get
mov [rsp+56], rax
; context resolution
mov rdi, r13
lea rsi, [rel s_k_ctx]
xor edx, edx
call json_obj_get_int
test rax, rax
jg .got_ctx
mov rdi, r13
lea rsi, [rel s_k_ctx_len]
xor edx, edx
call json_obj_get_int
test rax, rax
jg .got_ctx
mov rdi, r13
lea rsi, [rel s_k_max_ctx_t]
xor edx, edx
call json_obj_get_int
test rax, rax
jg .got_ctx
mov rdi, r13
lea rsi, [rel s_k_in_tok_lim]
xor edx, edx
call json_obj_get_int
test rax, rax
jg .got_ctx
mov rdi, r13
lea rsi, [rel s_k_ctx_win]
xor edx, edx
call json_obj_get_int
test rax, rax
jg .got_ctx
mov rdi, r13
lea rsi, [rel s_k_in_tok_lim_sc]
xor edx, edx
call json_obj_get_int
test rax, rax
jg .got_ctx
mov rdi, r13
lea rsi, [rel s_k_max_in_tok]
xor edx, edx
call json_obj_get_int
test rax, rax
jg .got_ctx
mov rdi, r13
lea rsi, [rel s_k_max_model_len]
xor edx, edx
call json_obj_get_int
test rax, rax
jg .got_ctx
mov rdi, [rsp+56]
test rdi, rdi
jz .got_ctx
lea rsi, [rel s_k_ctx_len]
xor edx, edx
call json_obj_get_int
.got_ctx:
mov [rsp+72], rax
; max_output resolution
mov rdi, r13
lea rsi, [rel s_k_max_out]
xor edx, edx
call json_obj_get_int
test rax, rax
jg .got_mo
mov rdi, r13
lea rsi, [rel s_k_max_comp]
xor edx, edx
call json_obj_get_int
test rax, rax
jg .got_mo
mov rdi, r13
lea rsi, [rel s_k_out_tok_lim]
xor edx, edx
call json_obj_get_int
test rax, rax
jg .got_mo
mov rdi, r13
lea rsi, [rel s_k_max_out_tok_sc]
xor edx, edx
call json_obj_get_int
test rax, rax
jg .got_mo
mov rdi, r13
lea rsi, [rel s_k_out_tok_lim_sc]
xor edx, edx
call json_obj_get_int
test rax, rax
jg .got_mo
mov rdi, r13
lea rsi, [rel s_k_max_tokens]
xor edx, edx
call json_obj_get_int
test rax, rax
jg .got_mo
mov rdi, [rsp+56]
test rdi, rdi
jz .got_mo
lea rsi, [rel s_k_max_comp]
xor edx, edx
call json_obj_get_int
.got_mo:
mov [rsp+80], rax
; model_options clone or new obj
mov rdi, r13
lea rsi, [rel s_k_mopts]
call json_obj_get
test rax, rax
jz .new_mo
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .new_mo
mov rdi, [rsp]
mov rsi, rax
call json_deep_clone
mov r14, rax
jmp .chk_arch
.new_mo:
mov rdi, [rsp]
call json_new_obj
mov r14, rax
.chk_arch:
mov rdi, r14
lea rsi, [rel s_k_supp_vis]
call json_obj_get
test rax, rax
jnz .chk_tools_param
mov rdi, r13
lea rsi, [rel s_k_arch]
call json_obj_get
test rax, rax
jz .chk_tools_param
mov rdi, rax
lea rsi, [rel s_k_in_mod]
call json_obj_get
test rax, rax
jz .chk_tools_param
cmp qword [rax+JVAL_TYPE], J_ARR
jne .chk_tools_param
mov r15, [rax+JVAL_VAL]
xor ebx, ebx
.in_mod_loop:
test r15, r15
jz .set_vis
mov rcx, [r15+JELEM_VAL]
cmp qword [rcx+JVAL_TYPE], J_STR
jne .in_mod_n
mov rdi, [rcx+JVAL_VAL]
lea rsi, [rel s_k_image]
call cstr_ieq
test eax, eax
jz .in_mod_n
mov ebx, 1
.in_mod_n:
mov r15, [r15+JELEM_NEXT]
jmp .in_mod_loop
.set_vis:
mov rdi, [rsp]
mov rsi, r14
lea rdx, [rel s_k_supp_vis]
mov ecx, ebx
call json_obj_set_bool
.chk_tools_param:
mov rdi, r14
lea rsi, [rel s_k_supp_tools]
call json_obj_get
test rax, rax
jnz .fill_raw_fields
mov rdi, r13
lea rsi, [rel s_k_supp_params]
call json_obj_get
test rax, rax
jz .fill_raw_fields
cmp qword [rax+JVAL_TYPE], J_ARR
jne .fill_raw_fields
mov r15, [rax+JVAL_VAL]
xor ebx, ebx
.sp_loop:
test r15, r15
jz .set_sp_tools
mov rcx, [r15+JELEM_VAL]
cmp qword [rcx+JVAL_TYPE], J_STR
jne .sp_n
mov rdi, [rcx+JVAL_VAL]
lea rsi, [rel s_k_tools]
call cstr_ieq
test eax, eax
jz .sp_n
mov ebx, 1
.sp_n:
mov r15, [r15+JELEM_NEXT]
jmp .sp_loop
.set_sp_tools:
mov rdi, [rsp]
mov rsi, r14
lea rdx, [rel s_k_supp_tools]
mov ecx, ebx
call json_obj_set_bool
.fill_raw_fields:
mov rdi, [rsp]
mov rsi, rbp
lea rdx, [rel s_k_mopts]
mov rcx, r14
call json_obj_set
mov rdi, [rsp]
mov rsi, rbp
lea rdx, [rel s_k_ctx]
mov rcx, [rsp+72]
call json_obj_set_int
mov rdi, [rsp]
mov rsi, rbp
lea rdx, [rel s_k_max_out]
mov rcx, [rsp+80]
call json_obj_set_int
mov rdi, r13
lea rsi, [rel s_k_ppfx]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, [rsp]
mov rsi, rbp
lea rdx, [rel s_k_ppfx]
mov rcx, rax
call json_obj_set_str
mov rdi, r13
lea rsi, [rel s_k_mtype]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, [rsp]
mov rsi, rbp
lea rdx, [rel s_k_mtype]
mov rcx, rax
call json_obj_set_str
mov rdi, r13
lea rsi, [rel s_k_pmode]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, [rsp]
mov rsi, rbp
lea rdx, [rel s_k_pmode]
mov rcx, rax
call json_obj_set_str
mov rdi, r13
lea rsi, [rel s_k_owned]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, [rsp]
mov rsi, rbp
lea rdx, [rel s_k_owned]
mov rcx, rax
call json_obj_set_str
mov rdi, r13
lea rsi, [rel s_k_active]
mov edx, 1
call json_obj_get_bool
mov rdi, [rsp]
mov rsi, rbp
lea rdx, [rel s_k_active]
mov ecx, eax
call json_obj_set_bool
; supported_endpoint_types
mov rdi, r13
lea rsi, [rel s_k_supp_ep]
call json_obj_get
test rax, rax
jz .def_ep
cmp qword [rax+JVAL_TYPE], J_ARR
jne .def_ep
mov rdi, [rsp]
mov rsi, rax
call json_deep_clone
mov rcx, rax
jmp .set_ep
.def_ep:
mov rdi, [rsp]
call json_new_arr
mov rcx, rax
.set_ep:
mov rdi, [rsp]
mov rsi, rbp
lea rdx, [rel s_k_supp_ep]
call json_obj_set
mov rdi, [rsp+64]
call infer_family
mov rdi, [rsp]
mov rsi, rbp
lea rdx, [rel s_k_family]
mov rcx, rax
call json_obj_set_str
mov rdi, [rsp]
mov rsi, [rsp+8]
mov rdx, rbp
call json_arr_append
jmp .raw_next
.raw_free_next:
mov rdi, r14
call free wrt ..plt
.raw_next:
mov r12, [r12+JELEM_NEXT]
jmp .raw_loop
.do_extra:
mov rax, [rsp+24]
test rax, rax
jz .done
mov r12, [rax+JVAL_VAL]
.ex_loop:
test r12, r12
jz .done
mov r13, [r12+JELEM_VAL]
mov rdi, r13
lea rsi, [rel s_k_id]
lea rdx, [rel s_empty]
call json_obj_get_str
mov r14, rax
cmp byte [r14], 0
je .ex_next
mov rdi, [rsp+16]
mov rsi, r14
call json_obj_get
test rax, rax
jnz .ex_next
mov rax, [rsp+32]
test rax, rax
jz .keep_ex
mov rdi, r14
mov rsi, rax
call matches_model_patterns
test eax, eax
jnz .ex_next
.keep_ex:
mov rdi, [rsp]
mov rsi, [rsp+16]
mov rdx, r14
mov ecx, 1
call json_obj_set_bool
mov rdi, [rsp]
call json_new_obj
mov rbp, rax
mov rdi, [rsp]
mov rsi, rbp
lea rdx, [rel s_k_id]
mov rcx, r14
call json_obj_set_str
mov rdi, r13
lea rsi, [rel s_k_ctx]
xor edx, edx
call json_obj_get_int
mov rdi, [rsp]
mov rsi, rbp
lea rdx, [rel s_k_ctx]
mov rcx, rax
call json_obj_set_int
mov rdi, r13
lea rsi, [rel s_k_max_out]
xor edx, edx
call json_obj_get_int
mov rdi, [rsp]
mov rsi, rbp
lea rdx, [rel s_k_max_out]
mov rcx, rax
call json_obj_set_int
mov rdi, r13
lea rsi, [rel s_k_mopts]
call json_obj_get
test rax, rax
jz .ex_empty_mo
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .ex_empty_mo
mov rdi, [rsp]
mov rsi, rax
call json_deep_clone
mov rcx, rax
jmp .ex_set_mo
.ex_empty_mo:
mov rdi, [rsp]
call json_new_obj
mov rcx, rax
.ex_set_mo:
mov rdi, [rsp]
mov rsi, rbp
lea rdx, [rel s_k_mopts]
call json_obj_set
mov rdi, r13
lea rsi, [rel s_k_mtype]
lea rdx, [rel s_text]
call json_obj_get_str
mov rdi, [rsp]
mov rsi, rbp
lea rdx, [rel s_k_mtype]
mov rcx, rax
call json_obj_set_str
mov rdi, [rsp]
mov rsi, rbp
lea rdx, [rel s_k_active]
mov ecx, 1
call json_obj_set_bool
mov rdi, [rsp]
call json_new_arr
mov rcx, rax
mov rdi, [rsp]
mov rsi, rbp
lea rdx, [rel s_k_supp_ep]
call json_obj_set
mov rdi, r14
call infer_family
mov rdi, [rsp]
mov rsi, rbp
lea rdx, [rel s_k_family]
mov rcx, rax
call json_obj_set_str
mov rdi, [rsp]
mov rsi, [rsp+8]
mov rdx, rbp
call json_arr_append
.ex_next:
mov r12, [r12+JELEM_NEXT]
jmp .ex_loop
.done:
mov rax, [rsp+8]
add rsp, 104
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; int sync_provider_models(manifest, refresh_if_stale, print_table, write_report, allow_empty)
sync_provider_models:
push rbx
push rbp
push r12
push r13
push r14
push r15
ALLOC_STACK 12728
; P=6(48)+F=12728 -> rsp % 16 == 0!
; [0..31]=arena, [32..103]=ppaths, [104..327]=resolved_env, [328..351]=out_sb, [352..375]=url_sb,
; [376..399]=hdrs_arr(32 ptrs=256B -> 376..631), [632..655]=body_sb,
; [656..4751]=base_settings, [4752..4759]=now_ts, [4760..4767]=max_ctx, [4768..4775]=max_out,
; [4776..4783]=sync_to, [4784..4791]=thinking_lvl, [4792..4799]=upstream_base,
; [4800..4807]=extra_all, [4808..4815]=inc_arr, [4816..4823]=exc_arr,
; [4824..4831]=refresh_stale, [4832]=print_table, [4836]=allow_empty, [4840..4847]=write_report,
; [4848..4855]=status_code, [4856..4863]=retry_after, [4864..4871]=manifest, [4872..4879]=cached_obj,
; [4880..4887]=extra_ids, [4888..4895]=extra_sig, [4896..12727]=err/scratch
mov [rsp+4864], rdi
mov [rsp+4824], rsi
mov [rsp+4832], edx
mov [rsp+4840], rcx
mov [rsp+4836], r8d
mov rdi, rsp
call arena_init
lea rdi, [rsp+328]
mov esi, 2048
call sb_init
lea rdi, [rsp+352]
mov esi, 256
call sb_init
lea rdi, [rsp+632]
mov esi, 4096
call sb_init
mov rdi, rsp
mov rsi, [rsp+4864]
lea rdx, [rsp+32]
call get_provider_paths
lea rdi, [rsp+656]
mov esi, 4096
call get_base_agy_settings_path
mov rdi, rsp
mov rsi, [rsp+4864]
mov rdx, [rsp+32+PPATH_ENV_FILE]
lea rcx, [rsp+104]
call resolve_provider_env
call get_realtime_sec
mov [rsp+4752], rax
mov rdi, [rsp+104+RENV_MAX_CTX]
mov esi, MAX_CONTEXT_DEFAULT
mov edx, MAX_CONTEXT_MIN
mov ecx, MAX_CONTEXT_MAX
call parse_i64_clamped
mov [rsp+4760], rax
mov rdi, [rsp+104+RENV_MAX_OUT]
mov esi, MAX_OUTPUT_DEFAULT
mov edx, MAX_OUTPUT_MIN
mov ecx, MAX_OUTPUT_MAX
call parse_i64_clamped
mov [rsp+4768], rax
mov rdi, [rsp+104+RENV_SYNC_TO]
mov esi, 10
mov edx, 3
mov ecx, 120
call parse_i64_clamped
mov [rsp+4776], rax
mov rdi, [rsp+104+RENV_REASONING]
call resolve_thinking_level_for_custom_model
mov [rsp+4784], rax
mov rdi, rsp
mov rsi, [rsp+104+RENV_UPSTREAM]
lea rdx, [rel s_vilao_up]
call normalize_upstream_root
mov [rsp+4792], rax
; extra models = env_extra + manifest.static_models
mov rdi, rsp
mov rsi, [rsp+104+RENV_EXTRA_MODS]
xor edx, edx
call parse_extra_models_any
mov rbx, rax
mov rax, [rsp+4864]
mov rdx, [rax+PM_STATIC_MODELS]
mov rdi, rsp
xor esi, esi
call parse_extra_models_any
test rax, rax
jz .ext_done
mov r12, [rax+JVAL_VAL]
.ext_m:
test r12, r12
jz .ext_done
mov rdi, rsp
mov rsi, rbx
mov rdx, [r12+JELEM_VAL]
call json_arr_append
mov r12, [r12+JELEM_NEXT]
jmp .ext_m
.ext_done:
mov [rsp+4800], rbx
mov rdi, rsp
mov rsi, [rsp+104+RENV_INC_MODS]
call parse_config_list
mov [rsp+4808], rax
mov rdi, rsp
mov rsi, [rsp+104+RENV_EXC_MODS]
call parse_config_list
mov [rsp+4816], rax
; build filtered extra ids + signature
mov rdi, rsp
call json_new_arr
mov [rsp+4880], rax
mov rdi, rsp
call json_new_arr
mov r14, rax
mov r12, [rbx+JVAL_VAL]
.fex_loop:
test r12, r12
jz .fex_sig
mov r13, [r12+JELEM_VAL]
mov rdi, r13
lea rsi, [rel s_k_id]
lea rdx, [rel s_empty]
call json_obj_get_str
mov r15, rax
mov rdi, r15
mov rsi, [rsp+4816]
call matches_model_patterns
test eax, eax
jnz .fex_next
mov rdi, rsp
mov rsi, r15
call json_new_str
mov rdi, rsp
mov rsi, [rsp+4880]
mov rdx, rax
call json_arr_append
mov rdi, rsp
mov rsi, r14
mov rdx, r13
call json_arr_append
.fex_next:
mov r12, [r12+JELEM_NEXT]
jmp .fex_loop
.fex_sig:
lea rdi, [rsp+328]
call sb_reset
mov rdi, r14
lea rsi, [rsp+328]
xor edx, edx
call json_write
mov rdi, rsp
mov rsi, [rsp+328+SB_DATA]
mov rdx, [rsp+328+SB_LEN]
call arena_strdup_n
mov [rsp+4888], rax
; cache freshness check if refresh_if_stale > 0
cmp qword [rsp+4824], 0
jle .fetch_live
mov rdi, [rsp+32+PPATH_CACHE]
call is_regular_file
test eax, eax
jz .fetch_live
mov rdi, [rsp+32+PPATH_SETTINGS]
call is_regular_file
test eax, eax
jz .fetch_live
mov rdi, [rsp+32+PPATH_CACHE]
lea rsi, [rsp+4872]
call read_file_all
test rax, rax
jz .fetch_live
mov rbx, rax
mov rdi, rsp
mov rsi, rbx
mov rdx, [rsp+4872]
call json_parse
mov r12, rax
mov rdi, rbx
call free wrt ..plt
test r12, r12
jz .fetch_live
cmp qword [r12+JVAL_TYPE], J_OBJ
jne .fetch_live
mov rdi, r12
lea rsi, [rel s_k_schemaVer]
xor edx, edx
call json_obj_get_int
cmp rax, SCHEMA_VERSION
jne .fetch_live
mov rdi, r12
lea rsi, [rel s_k_provId]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
mov rsi, [rsp+4864]
call cstr_eq
test eax, eax
jz .fetch_live
mov rdi, r12
lea rsi, [rel s_k_maxCtxCap]
xor edx, edx
call json_obj_get_int
cmp rax, [rsp+4760]
jne .fetch_live
mov rdi, r12
lea rsi, [rel s_k_maxOutCap]
xor edx, edx
call json_obj_get_int
cmp rax, [rsp+4768]
jne .fetch_live
mov rdi, r12
lea rsi, [rel s_k_defModel]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
mov rsi, [rsp+104+RENV_DEF_MOD]
call cstr_eq
test eax, eax
jz .fetch_live
mov rdi, r12
lea rsi, [rel s_k_thinkCache]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
mov rsi, [rsp+4784]
call cstr_eq
test eax, eax
jz .fetch_live
mov rdi, r12
lea rsi, [rel s_k_upBase]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rsp
mov rsi, rax
lea rdx, [rel s_vilao_up]
call normalize_upstream_root
mov rdi, rax
mov rsi, [rsp+4792]
call cstr_eq
test eax, eax
jz .fetch_live
mov rdi, r12
lea rsi, [rel s_k_extraSig]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
mov rsi, [rsp+4888]
call cstr_eq
test eax, eax
jz .fetch_live
mov rdi, r12
lea rsi, [rel s_k_inc_raw]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
mov rsi, [rsp+104+RENV_INC_MODS]
call cstr_eq
test eax, eax
jz .fetch_live
mov rdi, r12
lea rsi, [rel s_k_exc_raw]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
mov rsi, [rsp+104+RENV_EXC_MODS]
call cstr_eq
test eax, eax
jz .fetch_live
mov rdi, r12
lea rsi, [rel s_k_genAt]
xor edx, edx
call json_obj_get_int
mov r14, rax
mov rcx, [rsp+4752]
sub rcx, rax
cmp rcx, [rsp+4824]
jg .fetch_live
mov rdi, r12
lea rsi, [rel s_k_selMods]
call json_obj_get
test rax, rax
jz .fetch_live
cmp qword [rax+JVAL_TYPE], J_ARR
jne .fetch_live
; cache hit! ensure provider settings.json is fresh vs base settings.json mtime
mov r13, rax
mov rdi, [rsp+32+PPATH_SETTINGS]
call is_regular_file
test eax, eax
jz .rebuild_cached_set
lea rdi, [rsp+656]
lea rsi, [rsp+4896]
call file_stat
test eax, eax
jnz .cache_print
mov rax, [rsp+4896+STAT_OFF_MTIME]
cmp rax, r14
jle .cache_print
.rebuild_cached_set:
push qword [rsp+4784]
push qword [rsp+4768+8]
mov rdi, rsp
add rdi, 16
mov rsi, r13
lea rdx, [rsp+656+16]
mov rcx, [rsp+32+PPATH_SETTINGS+16]
mov r8, [rsp+4760+16]
mov r9, [rsp+104+RENV_DEF_MOD+16]
call build_settings_payload
add rsp, 16
mov r13, rax
lea rdi, [rsp+328]
call sb_reset
mov rdi, r13
lea rsi, [rsp+328]
mov edx, 2
call json_write
lea rdi, [rsp+328]
mov esi, 10
call sb_append_char
mov rdi, [rsp+32+PPATH_SETTINGS]
mov rsi, [rsp+328+SB_DATA]
mov rdx, [rsp+328+SB_LEN]
mov ecx, 0x1A4
call write_text_atomic
.cache_print:
cmp dword [rsp+4832], 0
je .cache_rep
lea rdi, [rsp+328]
call sb_reset
mov rdi, r13
mov rsi, [rsp+4792]
mov rdx, [rsp+4864]
lea rcx, [rsp+328]
call render_models_table
mov edi, STDOUT_FD
mov rsi, [rsp+328+SB_DATA]
mov rdx, [rsp+328+SB_LEN]
call write wrt ..plt
.cache_rep:
mov rdi, [rsp+4840]
test rdi, rdi
jz .ret_ok
cmp byte [rdi], 0
je .ret_ok
mov rsi, r12
mov rdx, [rsp+4752]
call write_survey_report
jmp .ret_ok
.fetch_live:
mov rax, [rsp+104+RENV_API_KEY]
cmp byte [rax], 0
jne .have_key
mov rax, [rsp+4864]
mov edi, STDERR_FD
lea rsi, [rel s_err_no_key]
mov rdx, rax
mov rcx, rax
xor eax, eax
call dprintf wrt ..plt
mov ebx, 1
jmp .cleanup_exit
.have_key:
; build models_url = upstream_base + models_path
mov r12, [rsp+4864]
lea r13, [r12+PM_MODELS_PATH]
xor ebx, ebx
cmp byte [r13], 0
je .norm_models
lea rdi, [rsp+352]
call sb_reset
lea rdi, [rsp+352]
mov rsi, [rsp+4792]
call sb_append_cstr
cmp byte [r13], '/'
je .app_mp
lea rdi, [rsp+352]
mov esi, '/'
call sb_append_char
.app_mp:
lea rdi, [rsp+352]
mov rsi, r13
call sb_append_cstr
; build headers array at [rsp+376]
xor r14d, r14d
lea rax, [rel s_hdr_ua]
mov [rsp+376], rax
inc r14
; auth header
lea r9, [r12+PM_AUTH_HDR]
cmp byte [r9], 0
jne .ah_ok
lea r9, [rel s_auth_hdr_m]
.ah_ok:
lea rdi, [rsp+4896]
mov esi, 4096
lea rdx, [rel s_fmt_auth_hdr]
mov rcx, r9
lea r8, [r12+PM_AUTH_PFX]
mov r9, [rsp+104+RENV_API_KEY]
xor eax, eax
call snprintf wrt ..plt
lea rax, [rsp+4896]
mov [rsp+376+8], rax
inc r14
; extra headers if object
mov rax, [r12+PM_EXTRA_HDRS]
test rax, rax
jz .do_get
mov rbp, [rax+JVAL_VAL]
.eh_loop:
test rbp, rbp
jz .do_get
cmp r14, 30
jae .do_get
mov rcx, [rbp+JKV_VAL]
cmp qword [rcx+JVAL_TYPE], J_STR
jne .eh_next
lea rdi, [rsp+328]
call sb_reset
lea rdi, [rsp+328]
mov rsi, [rbp+JKV_KEY]
call sb_append_cstr
lea rdi, [rsp+328]
mov esi, ':'
call sb_append_char
lea rdi, [rsp+328]
mov esi, ' '
call sb_append_char
lea rdi, [rsp+328]
mov rcx, [rbp+JKV_VAL]
mov rsi, [rcx+JVAL_VAL]
call sb_append_cstr
mov rdi, rsp
mov rsi, [rsp+328+SB_DATA]
call arena_strdup
mov [rsp+376+r14*8], rax
inc r14
.eh_next:
mov rbp, [rbp+JKV_NEXT]
jmp .eh_loop
.do_get:
lea rdi, [rsp+632]
call sb_reset
mov qword [rsp+4848], 0
mov qword [rsp+4856], 0
lea rax, [rsp+632]
push rax
lea rax, [rsp+4856+8]
push rax
lea rax, [rsp+4848+16]
push rax
push qword [rsp+4776+24]
lea rdi, [rel s_get_method]
mov rsi, [rsp+352+SB_DATA+32]
lea rdx, [rsp+376+32]
mov rcx, r14
xor r8d, r8d
xor r9d, r9d
call http_request_sync
add rsp, 32
test eax, eax
jz .chk_http_status
mov edi, STDERR_FD
lea rsi, [rel s_err_fetch]
mov rdx, [rsp+352+SB_DATA]
mov ecx, eax
xor eax, eax
call dprintf wrt ..plt
mov ebx, 1
jmp .cleanup_exit
.chk_http_status:
mov rax, [rsp+4848]
cmp rax, 400
jl .parse_v1
mov edi, STDERR_FD
lea rsi, [rel s_err_http_code]
mov rdx, [rsp+352+SB_DATA]
mov rcx, rax
xor eax, eax
call dprintf wrt ..plt
mov ebx, 1
jmp .cleanup_exit
.parse_v1:
mov rdi, rsp
mov rsi, [rsp+632+SB_DATA]
mov rdx, [rsp+632+SB_LEN]
call json_parse
test rax, rax
jnz .got_v1
mov edi, STDERR_FD
lea rsi, [rel s_err_json]
mov rdx, [rsp+352+SB_DATA]
xor eax, eax
call dprintf wrt ..plt
mov ebx, 1
jmp .cleanup_exit
.got_v1:
mov r12, rax
cmp qword [r12+JVAL_TYPE], J_ARR
jne .v1_obj
mov rbx, r12
jmp .norm_models
.v1_obj:
mov rdi, r12
lea rsi, [rel s_k_data]
call json_obj_get
test rax, rax
jnz .got_raw_list
mov rdi, r12
lea rsi, [rel s_k_models]
call json_obj_get
.got_raw_list:
mov rbx, rax
.norm_models:
mov rdi, rsp
mov rsi, rbx
mov rdx, [rsp+4800]
mov rcx, [rsp+4816]
mov r8, [rsp+4808]
call normalize_catalog_entries
mov r12, rax
; check empty overwrite guard
cmp qword [r12+JVAL_COUNT], 0
jne .write_out
cmp dword [rsp+4836], 0
jne .write_out
mov rdi, [rsp+32+PPATH_SETTINGS]
call count_configured_models
test rax, rax
jle .write_out
mov rcx, [rsp+352+SB_DATA]
cmp byte [rcx], 0
jne .has_u
mov rcx, [rsp+4864]
.has_u:
mov rdx, rcx
mov rcx, rax
mov r8, [rsp+32+PPATH_SETTINGS]
mov r9, [rsp+32+PPATH_CACHE]
mov edi, STDERR_FD
lea rsi, [rel s_err_keep_existing]
xor eax, eax
call dprintf wrt ..plt
mov ebx, 2
jmp .cleanup_exit
.write_out:
push qword [rsp+4784]
push qword [rsp+4768+8]
mov rdi, rsp
add rdi, 16
mov rsi, r12
lea rdx, [rsp+656+16]
mov rcx, [rsp+32+PPATH_SETTINGS+16]
mov r8, [rsp+4760+16]
mov r9, [rsp+104+RENV_DEF_MOD+16]
call build_settings_payload
add rsp, 16
mov r13, rax
lea rdi, [rsp+328]
call sb_reset
mov rdi, r13
lea rsi, [rsp+328]
mov edx, 2
call json_write
lea rdi, [rsp+328]
mov esi, 10
call sb_append_char
mov rdi, [rsp+32+PPATH_SETTINGS]
mov rsi, [rsp+328+SB_DATA]
mov rdx, [rsp+328+SB_LEN]
mov ecx, 0x1A4
call write_text_atomic
; build cache_payload
mov rdi, rsp
call json_new_obj
mov r14, rax
mov rdi, rsp
mov rsi, r14
lea rdx, [rel s_k_schemaVer]
mov ecx, SCHEMA_VERSION
call json_obj_set_int
mov rdi, rsp
mov rsi, r14
lea rdx, [rel s_k_provId]
mov rcx, [rsp+4864]
call json_obj_set_str
mov rdi, rsp
mov rsi, r14
lea rdx, [rel s_k_genAt]
mov rcx, [rsp+4752]
call json_obj_set_int
mov rdi, rsp
mov rsi, r14
lea rdx, [rel s_k_maxCtxCap]
mov rcx, [rsp+4760]
call json_obj_set_int
mov rdi, rsp
mov rsi, r14
lea rdx, [rel s_k_maxOutCap]
mov rcx, [rsp+4768]
call json_obj_set_int
mov rdi, rsp
mov rsi, r14
lea rdx, [rel s_k_defModel]
mov rcx, [rsp+104+RENV_DEF_MOD]
call json_obj_set_str
mov rdi, rsp
mov rsi, r14
lea rdx, [rel s_k_thinkCache]
mov rcx, [rsp+4784]
call json_obj_set_str
mov rdi, rsp
mov rsi, r14
lea rdx, [rel s_k_upBase]
mov rcx, [rsp+4792]
call json_obj_set_str
mov rdi, rsp
mov rsi, r14
lea rdx, [rel s_k_extraIds]
mov rcx, [rsp+4880]
call json_obj_set
mov rdi, rsp
mov rsi, r14
lea rdx, [rel s_k_extraSig]
mov rcx, [rsp+4888]
call json_obj_set_str
mov rdi, rsp
mov rsi, r14
lea rdx, [rel s_k_incMods]
mov rcx, [rsp+4808]
call json_obj_set
mov rdi, rsp
mov rsi, r14
lea rdx, [rel s_k_excMods]
mov rcx, [rsp+4816]
call json_obj_set
mov rdi, rsp
mov rsi, r14
lea rdx, [rel s_k_inc_raw]
mov rcx, [rsp+104+RENV_INC_MODS]
call json_obj_set_str
mov rdi, rsp
mov rsi, r14
lea rdx, [rel s_k_exc_raw]
mov rcx, [rsp+104+RENV_EXC_MODS]
call json_obj_set_str
mov rdi, rsp
mov rsi, r14
lea rdx, [rel s_k_totV1]
mov rcx, [r12+JVAL_COUNT]
call json_obj_set_int
mov rdi, rsp
mov rsi, r14
lea rdx, [rel s_k_selMods]
mov rcx, r12
call json_obj_set
lea rdi, [rsp+328]
call sb_reset
mov rdi, r14
lea rsi, [rsp+328]
mov edx, 2
call json_write
lea rdi, [rsp+328]
mov esi, 10
call sb_append_char
mov rdi, [rsp+32+PPATH_CACHE]
mov rsi, [rsp+328+SB_DATA]
mov rdx, [rsp+328+SB_LEN]
mov ecx, 0x1A4
call write_text_atomic
cmp dword [rsp+4832], 0
je .live_rep
lea rdi, [rsp+328]
call sb_reset
mov rdi, r12
mov rsi, [rsp+4792]
mov rdx, [rsp+4864]
lea rcx, [rsp+328]
call render_models_table
mov edi, STDOUT_FD
mov rsi, [rsp+328+SB_DATA]
mov rdx, [rsp+328+SB_LEN]
call write wrt ..plt
.live_rep:
mov rdi, [rsp+4840]
test rdi, rdi
jz .chk_warn0
cmp byte [rdi], 0
je .chk_warn0
mov rsi, r14
mov rdx, [rsp+4752]
call write_survey_report
.chk_warn0:
cmp qword [r12+JVAL_COUNT], 0
jne .ret_ok
mov rdx, [rsp+352+SB_DATA]
cmp byte [rdx], 0
jne .w0
mov rdx, [rsp+4864]
.w0:
mov edi, STDERR_FD
lea rsi, [rel s_warn_zero_models]
xor eax, eax
call dprintf wrt ..plt
.ret_ok:
xor ebx, ebx
.cleanup_exit:
lea rdi, [rsp+632]
call sb_free
lea rdi, [rsp+352]
call sb_free
lea rdi, [rsp+328]
call sb_free
mov rdi, rsp
call arena_destroy
mov eax, ebx
add rsp, 12728
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret