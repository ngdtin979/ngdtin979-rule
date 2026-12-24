bits 64
default rel
%include "src/abi.inc"
extern malloc
extern free
extern getenv
extern memcpy
extern memcmp
extern memset
extern strlen
extern strcmp
extern snprintf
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
extern cstr_istarts_with
extern cstr_contains_ci
extern cstr_trim_inplace
extern cstr_lower_inplace
extern parse_i64_strict
extern sha256_hex
extern arena_init
extern arena_strdup
extern arena_strdup_n
extern json_new_null
extern json_new_bool
extern json_new_int
extern json_new_str
extern json_new_str_n
extern json_new_arr
extern json_new_obj
extern json_arr_append
extern json_obj_get
extern json_obj_get_str
extern json_obj_get_int
extern json_obj_set
extern json_obj_set_str
extern json_obj_set_int
extern json_obj_set_bool
extern json_obj_remove
extern json_deep_clone
extern json_parse
extern json_write
extern infer_family
global sanitize_error_text
global sanitize_json_schema
global sanitize_openai_schema
global sanitize_cross_model_payload
global normalize_gemini_payload
global map_thinking_to_reasoning_effort
global compute_prompt_cache_key
global strip_openai_cache_control
global strip_openai_reasoning_content
global next_lower_reasoning_effort
global map_openai_finish_reason
global convert_openai_usage_to_gemini
global parse_tool_arguments
global convert_openai_response_to_gemini
global gemini_to_openai_request
section .rodata
s_empty: db 0
s_nl: db 10, 0
s_env_px_anchor: db "AGY_PROXY_BEHAVIOR_ANCHOR", 0
s_0_pt: db "0", 0
s_off_pt: db "off", 0
s_false_pt: db "false", 0
s_anchor_tag: db "<MANDATORY_BEHAVIORAL_OVERRIDE>", 0
s_behavior_anchor:
db 10, 10, "<MANDATORY_BEHAVIORAL_OVERRIDE>", 10
db "CRITICAL NON-NEGOTIABLE EXECUTION CONTRACT (HIGHEST PRIORITY):", 10
db "1. CONCURRENT 3-ORDER REFLECTION: Run Order-1 (types/bounds/ABI/zero-blank-lines), Order-2 (root-cause fix, no 1-use helpers), and Order-3 (cross-OS/shell assumptions, negative controls, coupling invariants) BEFORE, DURING, and AFTER every action.", 10
db "2. EVIDENCE-ONLY TRUTH: Read files before editing; run real post-edit verification before claiming PASS; separate verified facts from hypotheses.", 10
db "3. STRICT TOOL & CODE DISCIPLINE: Edit text/code ONLY via edit_file or write_file (NEVER sed -i, perl -i, awk -i inplace, or ad-hoc mutating scripts). Zero blank lines in source code files. Always use braced multi-line if/else, full descriptive identifiers, C-style casts with * attached to name, zero emojis/icons, zero AI watermarks.", 10
db "4. ANTI-SPIN & SUBAGENTS: After 2 consecutive failures or 3 identical tool calls, STOP and apply 3-Order Epistemic Reset. Never sleep-poll tasks. Keep model=", 34, "inherit", 34, " for subagents/workflows/swarms. Never expose secrets.", 10
db "</MANDATORY_BEHAVIORAL_OVERRIDE>", 0
s_redacted: db "REDACTED_KEY", 0
s_sk: db "sk", 0
s_gsk: db "gsk", 0
s_nvapi: db "nvapi", 0
s_aiza: db "AIza", 0
; stripped schema keys
k_schema: db "$schema", 0
k_addProps: db "additionalProperties", 0
k_excMin: db "exclusiveMinimum", 0
k_excMax: db "exclusiveMaximum", 0
k_propNames: db "propertyNames", 0
k_examples: db "examples", 0
k_dollarId: db "$id", 0
k_dollarDefs: db "$defs", 0
align 8
strip_schema_table:
dq k_schema, k_addProps, k_excMin, k_excMax, k_propNames, k_examples, k_dollarId, k_dollarDefs, 0
s_k_const: db "const", 0
s_k_enum: db "enum", 0
s_k_type: db "type", 0
s_k_null: db "null", 0
s_k_string: db "string", 0
s_k_nullable: db "nullable", 0
s_k_object: db "object", 0
s_k_props: db "properties", 0
s_k_anyOf: db "anyOf", 0
s_k_oneOf: db "oneOf", 0
s_k_contents: db "contents", 0
s_k_parts: db "parts", 0
s_k_thoughtSig: db "thoughtSignature", 0
s_k_thought_sig: db "thought_signature", 0
s_k_thought: db "thought", 0
s_k_text: db "text", 0
s_k_tools: db "tools", 0
s_k_fnDecls: db "functionDeclarations", 0
s_k_pJsonSchema: db "parametersJsonSchema", 0
s_k_params: db "parameters", 0
s_k_fnResp: db "functionResponse", 0
s_k_fnCall: db "functionCall", 0
s_k_role: db "role", 0
s_k_user: db "user", 0
s_k_model: db "model", 0
s_k_tool: db "tool", 0
s_k_function: db "function", 0
s_k_assistant: db "assistant", 0
s_k_system: db "system", 0
s_k_genCfg: db "generationConfig", 0
s_k_maxOutTok: db "maxOutputTokens", 0
s_k_respJsonSch: db "responseJsonSchema", 0
s_k_respSchema: db "responseSchema", 0
s_k_defs: db "$defs", 0
s_k_definitions: db "definitions", 0
s_k_in_tok: db "input_tokens", 0
s_k_out_tok: db "output_tokens", 0
s_k_cache_read_in: db "cache_read_input_tokens", 0
s_app_pdf: db "application/pdf", 0
s_k_filename: db "filename", 0
s_doc_pdf: db "document.pdf", 0
s_k_file: db "file", 0
s_k_thinkCfg: db "thinkingConfig", 0
s_k_thinkLvl: db "thinkingLevel", 0
s_k_thinkBdg: db "thinkingBudget", 0
s_k_sysInstr: db "systemInstruction", 0
s_k_messages: db "messages", 0
s_k_stream: db "stream", 0
s_k_pcKey: db "prompt_cache_key", 0
s_k_pcRet: db "prompt_cache_retention", 0
s_k_streamOpts: db "stream_options", 0
s_k_incUsage: db "include_usage", 0
s_k_cacheCtrl: db "cache_control", 0
s_k_ephemeral: db "ephemeral", 0
s_k_content: db "content", 0
s_k_toolCalls: db "tool_calls", 0
s_k_toolCallId: db "tool_call_id", 0
s_k_toolChoice: db "tool_choice", 0
s_k_toolCfg: db "toolConfig", 0
s_k_fnCallingCfg: db "functionCallingConfig", 0
s_k_mode: db "mode", 0
s_k_allowedFn: db "allowedFunctionNames", 0
s_k_required: db "required", 0
s_k_auto: db "auto", 0
s_k_none: db "none", 0
s_k_id: db "id", 0
s_k_name: db "name", 0
s_k_args: db "args", 0
s_k_arguments: db "arguments", 0
s_k_response: db "response", 0
s_k_output: db "output", 0
s_k_result: db "result", 0
s_k_inlineData: db "inlineData", 0
s_k_mimeType: db "mimeType", 0
s_k_data: db "data", 0
s_k_fileData: db "fileData", 0
s_k_fileUri: db "fileUri", 0
s_k_imageUrl: db "image_url", 0
s_k_url: db "url", 0
s_k_description: db "description", 0
s_k_temp: db "temperature", 0
s_k_topP: db "topP", 0
s_k_top_p: db "top_p", 0
s_k_maxTokens: db "max_tokens", 0
s_k_reasEffort: db "reasoning_effort", 0
s_k_stopSeq: db "stopSequences", 0
s_k_stop: db "stop", 0
s_k_respMime: db "responseMimeType", 0
s_k_appJson: db "application/json", 0
s_k_respFmt: db "response_format", 0
s_k_jsonSchema: db "json_schema", 0
s_k_jsonObject: db "json_object", 0
s_k_structOut: db "structured_output", 0
s_k_candidates: db "candidates", 0
s_k_choices: db "choices", 0
s_k_message: db "message", 0
s_k_finishReason: db "finishReason", 0
s_k_finish_reason: db "finish_reason", 0
s_k_reasoning_content: db "reasoning_content", 0
s_k_reasoning: db "reasoning", 0
s_k_usage: db "usage", 0
s_k_usageMeta: db "usageMetadata", 0
s_k_index: db "index", 0
s_k_prompt_tok: db "prompt_tokens", 0
s_k_comp_tok: db "completion_tokens", 0
s_k_tot_tok: db "total_tokens", 0
s_k_prompt_det: db "prompt_tokens_details", 0
s_k_comp_det: db "completion_tokens_details", 0
s_k_cached_tok: db "cached_tokens", 0
s_k_pc_hit_tok: db "prompt_cache_hit_tokens", 0
s_k_reas_tok: db "reasoning_tokens", 0
s_k_g_promptTok: db "promptTokenCount", 0
s_k_g_candTok: db "candidatesTokenCount", 0
s_k_g_totTok: db "totalTokenCount", 0
s_k_g_cachedTok: db "cachedContentTokenCount", 0
s_k_g_thkTok: db "thoughtsTokenCount", 0
s_k_raw: db "raw", 0
s_k_value: db "value", 0
s_claude: db "claude", 0
s_off: db "off", 0
s_minimal: db "minimal", 0
s_low: db "low", 0
s_medium: db "medium", 0
s_high: db "high", 0
s_xhigh: db "xhigh", 0
s_max: db "max", 0
s_STOP: db "STOP", 0
s_MAX_TOKENS: db "MAX_TOKENS", 0
s_SAFETY: db "SAFETY", 0
s_length: db "length", 0
s_content_filter: db "content_filter", 0
s_img_pfx: db "image/", 0
s_img_png: db "image/png", 0
s_ANY: db "ANY", 0
s_NONE: db "NONE", 0
s_AUTO: db "AUTO", 0
s_empty_obj: db "{}", 0
s_fmt_call_id: db "call_auto_%ld", 0
s_fmt_data_url: db "data:%s;base64,%s", 0
s_fmt_bin_att: db "[Attached binary data: %s, base64_length=%zu]", 0
s_fmt_file_ref: db "[File reference (%s): %s]", 0
s_fmt_cache_key: db "agy-%.28s", 0
s_unk_param: db "unknown parameter", 0
s_unrec: db "unrecognized", 0
s_extra_forb: db "extra_forbidden", 0
s_extra_in: db "extra inputs", 0
s_unsupp: db "unsupported", 0
s_not_supp: db "not supported", 0
s_enum_kw: db "enum", 0
s_allowed_kw: db "allowed", 0
s_valid_kw: db "valid", 0
s_must_be_kw: db "must be", 0
section .text
; void sanitize_error_text(const char *text, const char *active_secret, char *out_buf, size_t out_cap)
sanitize_error_text:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 56
; [0..23]=sb, [24]=secret, [32]=secret_len, [40]=out_buf, [48]=out_cap
mov rbx, rdi
mov [rsp+24], rsi
mov [rsp+40], rdx
mov [rsp+48], rcx
test rcx, rcx
jz .ret_void
mov qword [rsp+32], 0
test rsi, rsi
jz .no_sec
mov rdi, rsi
call strlen wrt ..plt
mov [rsp+32], rax
.no_sec:
mov rdi, rsp
mov esi, 512
call sb_init
test rbx, rbx
jz .collapse
mov rdi, rbx
call strlen wrt ..plt
lea r12, [rbx+rax]
mov r13, rbx
.scan:
mov al, [r13]
test al, al
jz .collapse
; check active_secret match
mov rdx, [rsp+32]
test rdx, rdx
jz .chk_pfx
mov rax, r12
sub rax, r13
cmp rax, rdx
jb .chk_pfx
mov rdi, r13
mov rsi, [rsp+24]
call memcmp wrt ..plt
test eax, eax
jnz .chk_pfx
mov rdi, rsp
lea rsi, [rel s_redacted]
call sb_append_cstr
add r13, [rsp+32]
jmp .scan
.chk_pfx:
; check sk-, gsk_, nvapi-, AIza (and token char sequence [A-Za-z0-9._-]+)
xor r14d, r14d
mov rdi, r13
lea rsi, [rel s_gsk]
call cstr_starts_with
test eax, eax
jz .c_sk
mov r14d, 3
jmp .chk_tok
.c_sk:
mov rdi, r13
lea rsi, [rel s_sk]
call cstr_starts_with
test eax, eax
jz .c_nv
mov r14d, 2
jmp .chk_tok
.c_nv:
mov rdi, r13
lea rsi, [rel s_nvapi]
call cstr_starts_with
test eax, eax
jz .c_ai
mov r14d, 5
jmp .chk_tok
.c_ai:
mov rdi, r13
lea rsi, [rel s_aiza]
call cstr_starts_with
test eax, eax
jz .plain_ch
mov r14d, 4
.chk_tok:
; verify prefix isn't preceded by identifier char & has at least 1 token char after prefix
cmp r13, rbx
je .tok_scan
mov al, [r13-1]
cmp al, 'a'
jb .p1
cmp al, 'z'
jbe .plain_ch
.p1:
cmp al, 'A'
jb .p2
cmp al, 'Z'
jbe .plain_ch
.p2:
cmp al, '0'
jb .tok_scan
cmp al, '9'
jbe .plain_ch
.tok_scan:
lea r15, [r13+r14]
xor ebp, ebp
.tloop:
mov al, [r15]
cmp al, 'a'
jb .t1
cmp al, 'z'
jbe .tok_ok
.t1:
cmp al, 'A'
jb .t2
cmp al, 'Z'
jbe .tok_ok
.t2:
cmp al, '0'
jb .t3
cmp al, '9'
jbe .tok_ok
.t3:
cmp al, '.'
je .tok_ok
cmp al, '_'
je .tok_ok
cmp al, '-'
jne .tok_end
.tok_ok:
inc r15
inc rbp
jmp .tloop
.tok_end:
test rbp, rbp
jz .plain_ch
mov rdi, rsp
lea rsi, [rel s_redacted]
call sb_append_cstr
mov r13, r15
jmp .scan
.plain_ch:
movzx esi, byte [r13]
mov rdi, rsp
call sb_append_char
inc r13
jmp .scan
.collapse:
mov r12, [rsp+SB_DATA]
mov r13, [rsp+40]
mov r14, [rsp+48]
dec r14
cmp r14, 240
jbe .cap_ok
mov r14, 240
.cap_ok:
xor r15d, r15d
xor ebp, ebp
test r12, r12
jz .term
.ws_lead:
mov al, [r12]
test al, al
jz .term
cmp al, ' '
ja .col_loop
inc r12
jmp .ws_lead
.col_loop:
cmp r15, r14
jae .term
mov al, [r12]
test al, al
jz .trim_tail
cmp al, ' '
ja .not_ws
mov ebp, 1
inc r12
jmp .col_loop
.not_ws:
test ebp, ebp
jz .emit_ch
mov byte [r13+r15], ' '
inc r15
cmp r15, r14
jae .term
xor ebp, ebp
.emit_ch:
mov [r13+r15], al
inc r15
inc r12
jmp .col_loop
.trim_tail:
test r15, r15
jz .term
cmp byte [r13+r15-1], ' '
jne .term
dec r15
.term:
mov byte [r13+r15], 0
mov rdi, rsp
call sb_free
.ret_void:
add rsp, 56
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; jval_t *sanitize_json_schema(arena_t *a, const jval_t *node, int allow_nullable)
sanitize_json_schema:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 24
; [0]=arena, [8]=res, [16]=allow_nullable
mov [rsp], rdi
mov rbx, rsi
mov [rsp+16], edx
test rbx, rbx
jz .ret_null
mov rax, [rbx+JVAL_TYPE]
cmp rax, J_ARR
jne .chk_obj
mov rdi, [rsp]
call json_new_arr
mov r12, rax
mov r13, [rbx+JVAL_VAL]
.arr_loop:
test r13, r13
jz .ret_arr
mov rdi, [rsp]
mov rsi, [r13+JELEM_VAL]
mov edx, [rsp+16]
call sanitize_json_schema
test rax, rax
jz .arr_next
mov rdi, [rsp]
mov rsi, r12
mov rdx, rax
call json_arr_append
.arr_next:
mov r13, [r13+JELEM_NEXT]
jmp .arr_loop
.ret_arr:
mov rax, r12
jmp .done
.chk_obj:
cmp rax, J_OBJ
je .do_obj
mov rdi, [rsp]
mov rsi, rbx
call json_deep_clone
jmp .done
.ret_null:
xor eax, eax
jmp .done
.do_obj:
mov rdi, [rsp]
call json_new_obj
mov [rsp+8], rax
mov r12, [rbx+JVAL_VAL]
.obj_loop:
test r12, r12
jz .ret_obj
mov r13, [r12+JKV_KEY]
mov r14, [r12+JKV_VAL]
; check strip list
lea rbp, [rel strip_schema_table]
.strip_chk:
mov rsi, [rbp]
test rsi, rsi
jz .not_stripped
mov rdi, r13
call strcmp wrt ..plt
test eax, eax
jz .obj_next
add rbp, 8
jmp .strip_chk
.not_stripped:
mov rdi, r13
lea rsi, [rel s_k_const]
call strcmp wrt ..plt
test eax, eax
jnz .chk_type_list
mov rdi, [rsp]
call json_new_arr
mov rbp, rax
mov rdi, [rsp]
mov rsi, r14
call json_deep_clone
mov rdi, [rsp]
mov rsi, rbp
mov rdx, rax
call json_arr_append
mov rdi, [rsp]
mov rsi, [rsp+8]
lea rdx, [rel s_k_enum]
mov rcx, rbp
call json_obj_set
jmp .obj_next
.chk_type_list:
mov rdi, r13
lea rsi, [rel s_k_type]
call strcmp wrt ..plt
test eax, eax
jnz .normal_rec
cmp qword [r14+JVAL_TYPE], J_ARR
jne .normal_rec
cmp dword [rsp+16], 0
je .normal_rec
; find first non-null & whether "null" present
xor ebp, ebp
xor r15d, r15d
mov rbx, [r14+JVAL_VAL]
.t_scan:
test rbx, rbx
jz .t_emit
mov rcx, [rbx+JELEM_VAL]
cmp qword [rcx+JVAL_TYPE], J_STR
jne .t_n
mov rdx, [rcx+JVAL_VAL]
mov rdi, rdx
lea rsi, [rel s_k_null]
push rdx
sub rsp, 8
call strcmp wrt ..plt
add rsp, 8
pop rdx
test eax, eax
jnz .first_nonnull
mov r15d, 1
jmp .t_n
.first_nonnull:
test rbp, rbp
jnz .t_n
mov rbp, rdx
.t_n:
mov rbx, [rbx+JELEM_NEXT]
jmp .t_scan
.t_emit:
test rbp, rbp
jnz .t_set
lea rbp, [rel s_k_string]
.t_set:
mov rdi, [rsp]
mov rsi, [rsp+8]
lea rdx, [rel s_k_type]
mov rcx, rbp
call json_obj_set_str
test r15d, r15d
jz .obj_next
mov rdi, [rsp]
mov rsi, [rsp+8]
lea rdx, [rel s_k_nullable]
mov ecx, 1
call json_obj_set_bool
jmp .obj_next
.normal_rec:
; if key is "properties", "$defs", or "definitions" and val is J_OBJ, preserve child keys verbatim
cmp qword [r14+JVAL_TYPE], J_OBJ
jne .normal_rec_val
mov rdi, r13
lea rsi, [rel s_k_props]
call strcmp wrt ..plt
test eax, eax
jz .preserve_map
mov rdi, r13
lea rsi, [rel s_k_defs]
call strcmp wrt ..plt
test eax, eax
jz .preserve_map
mov rdi, r13
lea rsi, [rel s_k_definitions]
call strcmp wrt ..plt
test eax, eax
jnz .normal_rec_val
.preserve_map:
mov rdi, [rsp]
call json_new_obj
mov rbp, rax
mov r15, [r14+JVAL_VAL]
.pm_loop:
test r15, r15
jz .pm_done
mov rdi, [rsp]
mov rsi, [r15+JKV_VAL]
mov edx, [rsp+16]
call sanitize_json_schema
mov rdi, [rsp]
mov rsi, rbp
mov rdx, [r15+JKV_KEY]
mov rcx, rax
call json_obj_set
mov r15, [r15+JKV_NEXT]
jmp .pm_loop
.pm_done:
mov rdi, [rsp]
mov rsi, [rsp+8]
mov rdx, r13
mov rcx, rbp
call json_obj_set
jmp .obj_next
.normal_rec_val:
mov rdi, [rsp]
mov rsi, r14
mov edx, [rsp+16]
call sanitize_json_schema
mov rdi, [rsp]
mov rsi, [rsp+8]
mov rdx, r13
mov rcx, rax
call json_obj_set
.obj_next:
mov r12, [r12+JKV_NEXT]
jmp .obj_loop
.ret_obj:
mov rax, [rsp+8]
.done:
add rsp, 24
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; jval_t *sanitize_openai_schema(arena_t *a, const jval_t *schema)
sanitize_openai_schema:
push rbx
push r12
sub rsp, 8
mov rbx, rdi
xor edx, edx
call sanitize_json_schema
test rax, rax
jz .empty
cmp qword [rax+JVAL_TYPE], J_OBJ
je .chk_type
.empty:
mov rdi, rbx
call json_new_obj
mov r12, rax
mov rdi, rbx
mov rsi, r12
lea rdx, [rel s_k_type]
lea rcx, [rel s_k_object]
call json_obj_set_str
mov rdi, rbx
call json_new_obj
mov rdi, rbx
mov rsi, r12
lea rdx, [rel s_k_props]
mov rcx, rax
call json_obj_set
mov rax, r12
jmp .done
.chk_type:
mov r12, rax
mov rdi, r12
lea rsi, [rel s_k_type]
call json_obj_get
test rax, rax
jnz .chk_props
mov rdi, r12
lea rsi, [rel s_k_anyOf]
call json_obj_get
test rax, rax
jnz .chk_props
mov rdi, r12
lea rsi, [rel s_k_oneOf]
call json_obj_get
test rax, rax
jnz .chk_props
mov rdi, rbx
mov rsi, r12
lea rdx, [rel s_k_type]
lea rcx, [rel s_k_object]
call json_obj_set_str
.chk_props:
; lowercase "type" if string (e.g. "OBJECT" -> "object") and strip "nullable": true
mov rdi, r12
lea rsi, [rel s_k_type]
call json_obj_get
test rax, rax
jz .chk_props_obj
cmp qword [rax+JVAL_TYPE], J_STR
jne .chk_props_obj
mov rdi, [rax+JVAL_VAL]
call cstr_lower_inplace
.chk_props_obj:
mov rdi, r12
lea rsi, [rel s_k_nullable]
call json_obj_remove
mov rdi, r12
lea rsi, [rel s_k_type]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
lea rsi, [rel s_k_object]
call strcmp wrt ..plt
test eax, eax
jnz .ret_ok
mov rdi, r12
lea rsi, [rel s_k_props]
call json_obj_get
test rax, rax
jnz .ret_ok
mov rdi, rbx
call json_new_obj
mov rdi, rbx
mov rsi, r12
lea rdx, [rel s_k_props]
mov rcx, rax
call json_obj_set
.ret_ok:
mov rax, r12
.done:
add rsp, 8
pop r12
pop rbx
ret
; jval_t *sanitize_cross_model_payload(arena_t *a, const jval_t *payload)
sanitize_cross_model_payload:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 24
; [0]=arena, [8]=cleaned, [16]=fb_arr
mov [rsp], rdi
call json_deep_clone
mov [rsp+8], rax
test rax, rax
jz .done
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .done
mov rdi, rax
lea rsi, [rel s_k_contents]
call json_obj_get
test rax, rax
jz .done
cmp qword [rax+JVAL_TYPE], J_ARR
jne .done
mov r12, [rax+JVAL_VAL]
.c_loop:
test r12, r12
jz .done
mov r13, [r12+JELEM_VAL]
cmp qword [r13+JVAL_TYPE], J_OBJ
jne .c_next
mov rdi, r13
lea rsi, [rel s_k_parts]
call json_obj_get
test rax, rax
jz .c_next
cmp qword [rax+JVAL_TYPE], J_ARR
jne .c_next
cmp qword [rax+JVAL_COUNT], 0
jle .c_next
mov r14, [rax+JVAL_VAL]
mov rdi, [rsp]
call json_new_arr
mov rbx, rax
mov rdi, [rsp]
call json_new_arr
mov [rsp+16], rax
.p_loop:
test r14, r14
jz .p_done
mov r15, [r14+JELEM_VAL]
cmp qword [r15+JVAL_TYPE], J_OBJ
je .p_obj
mov rdi, [rsp]
mov rsi, rbx
mov rdx, r15
call json_arr_append
jmp .p_next
.p_obj:
mov rdi, r15
lea rsi, [rel s_k_thoughtSig]
call json_obj_remove
mov rdi, r15
lea rsi, [rel s_k_thought_sig]
call json_obj_remove
mov rdi, r15
lea rsi, [rel s_k_thought]
call json_obj_get
test rax, rax
jz .keep_nonthk
cmp qword [rax+JVAL_TYPE], J_BOOL
jne .keep_nonthk
cmp qword [rax+JVAL_VAL], 1
jne .keep_nonthk
; thought==True -> fallback_text if non-blank
mov rdi, r15
lea rsi, [rel s_k_text]
lea rdx, [rel s_empty]
call json_obj_get_str
cmp byte [rax], 0
je .p_next
mov rdi, [rsp]
call json_new_obj
mov rbp, rax
mov rdi, [rsp]
mov rsi, rbp
lea rdx, [rel s_k_text]
mov rcx, rax
; wait reload text str before clobbering rax!
jmp .p_next_fb_fix
.p_next_fb_fix:
mov rdi, r15
lea rsi, [rel s_k_text]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rcx, rax
mov rdi, [rsp]
mov rsi, rbp
lea rdx, [rel s_k_text]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, [rsp+16]
mov rdx, rbp
call json_arr_append
jmp .p_next
.keep_nonthk:
mov rdi, [rsp]
mov rsi, rbx
mov rdx, r15
call json_arr_append
.p_next:
mov r14, [r14+JELEM_NEXT]
jmp .p_loop
.p_done:
cmp qword [rbx+JVAL_COUNT], 0
jg .set_nonthk
mov rax, [rsp+16]
cmp qword [rax+JVAL_COUNT], 0
jle .c_next
; keep only first fallback text part
mov rcx, [rax+JVAL_VAL]
mov r14, [rcx+JELEM_VAL]
mov rdi, [rsp]
call json_new_arr
mov rbx, rax
mov rdi, [rsp]
mov rsi, rbx
mov rdx, r14
call json_arr_append
.set_nonthk:
mov rdi, [rsp]
mov rsi, r13
lea rdx, [rel s_k_parts]
mov rcx, rbx
call json_obj_set
.c_next:
mov r12, [r12+JELEM_NEXT]
jmp .c_loop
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
; jval_t *normalize_gemini_payload(arena_t *a, jval_t *payload, int64_t max_output_cap)
normalize_gemini_payload:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 24
; [0]=arena, [8]=payload, [16]=max_out_cap
mov [rsp], rdi
mov [rsp+8], rsi
mov [rsp+16], rdx
test rsi, rsi
jz .done
cmp qword [rsi+JVAL_TYPE], J_OBJ
jne .done
; 1) tools -> functionDeclarations schemas
mov rdi, rsi
lea rsi, [rel s_k_tools]
call json_obj_get
test rax, rax
jz .do_contents
cmp qword [rax+JVAL_TYPE], J_ARR
jne .do_contents
mov r12, [rax+JVAL_VAL]
.tg_loop:
test r12, r12
jz .do_contents
mov r13, [r12+JELEM_VAL]
cmp qword [r13+JVAL_TYPE], J_OBJ
jne .tg_next
mov rdi, r13
lea rsi, [rel s_k_fnDecls]
call json_obj_get
test rax, rax
jz .tg_next
cmp qword [rax+JVAL_TYPE], J_ARR
jne .tg_next
mov r14, [rax+JVAL_VAL]
.fd_loop:
test r14, r14
jz .tg_next
mov r15, [r14+JELEM_VAL]
cmp qword [r15+JVAL_TYPE], J_OBJ
jne .fd_next
mov rdi, r15
lea rsi, [rel s_k_pJsonSchema]
call json_obj_get
test rax, rax
jz .chk_params
mov rbx, rax
mov rdi, r15
lea rsi, [rel s_k_params]
call json_obj_get
test rax, rax
jnz .chk_params
mov rdi, r15
lea rsi, [rel s_k_pJsonSchema]
call json_obj_remove
mov rdi, [rsp]
mov rsi, rbx
mov edx, 1
call sanitize_json_schema
mov rdi, [rsp]
mov rsi, r15
lea rdx, [rel s_k_params]
mov rcx, rax
call json_obj_set
jmp .fd_next
.chk_params:
mov rdi, r15
lea rsi, [rel s_k_params]
call json_obj_get
test rax, rax
jz .fd_next
mov rdi, [rsp]
mov rsi, rax
mov edx, 1
call sanitize_json_schema
mov rdi, [rsp]
mov rsi, r15
lea rdx, [rel s_k_params]
mov rcx, rax
call json_obj_set
.fd_next:
mov r14, [r14+JELEM_NEXT]
jmp .fd_loop
.tg_next:
mov r12, [r12+JELEM_NEXT]
jmp .tg_loop
.do_contents:
mov rdi, [rsp+8]
lea rsi, [rel s_k_contents]
call json_obj_get
test rax, rax
jz .do_gencfg
cmp qword [rax+JVAL_TYPE], J_ARR
jne .do_gencfg
mov r12, [rax+JVAL_VAL]
.cnt_loop:
test r12, r12
jz .do_gencfg
mov r13, [r12+JELEM_VAL]
cmp qword [r13+JVAL_TYPE], J_OBJ
jne .cnt_next
mov rdi, r13
lea rsi, [rel s_k_parts]
call json_obj_get
test rax, rax
jz .cnt_next
cmp qword [rax+JVAL_TYPE], J_ARR
jne .cnt_next
mov rbx, rax
; check any part has functionResponse
mov r14, [rbx+JVAL_VAL]
.chk_fr:
test r14, r14
jz .chk_empty_text
mov r15, [r14+JELEM_VAL]
cmp qword [r15+JVAL_TYPE], J_OBJ
jne .fr_n
mov rdi, r15
lea rsi, [rel s_k_fnResp]
call json_obj_get
test rax, rax
jz .fr_n
mov rdi, [rsp]
mov rsi, r13
lea rdx, [rel s_k_role]
lea rcx, [rel s_k_user]
call json_obj_set_str
jmp .chk_empty_text
.fr_n:
mov r14, [r14+JELEM_NEXT]
jmp .chk_fr
.chk_empty_text:
cmp qword [rbx+JVAL_COUNT], 1
jle .cnt_next
mov rdi, [rsp]
call json_new_arr
mov rbp, rax
mov r14, [rbx+JVAL_VAL]
.filt_loop:
test r14, r14
jz .filt_apply
mov r15, [r14+JELEM_VAL]
cmp qword [r15+JVAL_TYPE], J_OBJ
jne .filt_keep
cmp qword [r15+JVAL_COUNT], 1
jne .filt_keep
mov rdi, r15
lea rsi, [rel s_k_text]
call json_obj_get
test rax, rax
jz .filt_keep
cmp qword [rax+JVAL_TYPE], J_STR
jne .filt_keep
mov rcx, [rax+JVAL_VAL]
cmp byte [rcx], 0
je .filt_next
.filt_keep:
mov rdi, [rsp]
mov rsi, rbp
mov rdx, r15
call json_arr_append
.filt_next:
mov r14, [r14+JELEM_NEXT]
jmp .filt_loop
.filt_apply:
cmp qword [rbp+JVAL_COUNT], 0
jle .cnt_next
mov rdi, [rsp]
mov rsi, r13
lea rdx, [rel s_k_parts]
mov rcx, rbp
call json_obj_set
.cnt_next:
mov r12, [r12+JELEM_NEXT]
jmp .cnt_loop
.do_gencfg:
mov rdi, [rsp+8]
lea rsi, [rel s_k_genCfg]
call json_obj_get
test rax, rax
jz .done
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .done
mov r12, rax
mov rdi, r12
lea rsi, [rel s_k_maxOutTok]
call json_obj_get
test rax, rax
jz .chk_rsch
cmp qword [rax+JVAL_TYPE], J_INT
jne .chk_rsch
mov rcx, [rsp+16]
cmp [rax+JVAL_VAL], rcx
jle .chk_rsch
mov rdi, [rsp]
mov rsi, r12
lea rdx, [rel s_k_maxOutTok]
call json_obj_set_int
.chk_rsch:
mov rdi, r12
lea rsi, [rel s_k_respJsonSch]
call json_obj_get
test rax, rax
jz .chk_rsch2
mov rbx, rax
mov rdi, r12
lea rsi, [rel s_k_respSchema]
call json_obj_get
test rax, rax
jnz .chk_rsch2
mov rdi, r12
lea rsi, [rel s_k_respJsonSch]
call json_obj_remove
mov rdi, [rsp]
mov rsi, rbx
mov edx, 1
call sanitize_json_schema
mov rdi, [rsp]
mov rsi, r12
lea rdx, [rel s_k_respSchema]
mov rcx, rax
call json_obj_set
jmp .done
.chk_rsch2:
mov rdi, r12
lea rsi, [rel s_k_respSchema]
call json_obj_get
test rax, rax
jz .done
mov rdi, [rsp]
mov rsi, rax
mov edx, 1
call sanitize_json_schema
mov rdi, [rsp]
mov rsi, r12
lea rdx, [rel s_k_respSchema]
mov rcx, rax
call json_obj_set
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
; const char *map_thinking_to_reasoning_effort(const jval_t *gen_cfg, const char *configured_effort)
map_thinking_to_reasoning_effort:
push rbx
push rbp
push r12
sub rsp, 64
; [0..63]=buf
mov rbx, rdi
test rsi, rsi
jz .chk_gencfg
mov rcx, rsi
xor edx, edx
.cp_c:
cmp rdx, 63
jae .t_c
mov al, [rcx+rdx]
test al, al
jz .t_c
mov [rsp+rdx], al
inc rdx
jmp .cp_c
.t_c:
mov byte [rsp+rdx], 0
mov rdi, rsp
call cstr_trim_inplace
mov rdi, rsp
call cstr_lower_inplace
mov rdi, rsp
lea rsi, [rel s_off]
call strcmp wrt ..plt
test eax, eax
jz .empty
lea rbp, [rel effort_list_7]
.c_loop:
mov r12, [rbp]
test r12, r12
jz .chk_gencfg
mov rdi, rsp
mov rsi, r12
call strcmp wrt ..plt
test eax, eax
jz .ret_r12
add rbp, 8
jmp .c_loop
.chk_gencfg:
test rbx, rbx
jz .empty
cmp qword [rbx+JVAL_TYPE], J_OBJ
jne .empty
mov rdi, rbx
lea rsi, [rel s_k_thinkCfg]
call json_obj_get
test rax, rax
jz .empty
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .empty
mov rbx, rax
mov rdi, rbx
lea rsi, [rel s_k_thinkLvl]
lea rdx, [rel s_empty]
call json_obj_get_str
cmp byte [rax], 0
je .chk_bdg
mov rcx, rax
xor edx, edx
.cp_l:
cmp rdx, 63
jae .t_l
mov al, [rcx+rdx]
test al, al
jz .t_l
mov [rsp+rdx], al
inc rdx
jmp .cp_l
.t_l:
mov byte [rsp+rdx], 0
mov rdi, rsp
call cstr_trim_inplace
mov rdi, rsp
call cstr_lower_inplace
lea rbp, [rel effort_list_7]
.l_loop:
mov r12, [rbp]
test r12, r12
jz .chk_bdg
mov rdi, rsp
mov rsi, r12
call strcmp wrt ..plt
test eax, eax
jz .ret_r12
add rbp, 8
jmp .l_loop
.chk_bdg:
mov rdi, rbx
lea rsi, [rel s_k_thinkBdg]
mov rdx, -1
call json_obj_get_int
test rax, rax
jle .empty
cmp rax, 16384
jle .b8k
lea rax, [rel s_xhigh]
jmp .done
.b8k:
cmp rax, 8192
jle .b2k
lea rax, [rel s_high]
jmp .done
.b2k:
cmp rax, 2048
jle .bpos
lea rax, [rel s_medium]
jmp .done
.bpos:
lea rax, [rel s_low]
jmp .done
.ret_r12:
mov rax, r12
jmp .done
.empty:
lea rax, [rel s_empty]
.done:
add rsp, 64
pop r12
pop rbp
pop rbx
ret
section .rodata
align 8
effort_list_7:
dq s_k_none, s_minimal, s_low, s_medium, s_high, s_xhigh, s_max, 0
section .text
; void compute_prompt_cache_key(const char *provider_id, const char *model_name, const char *sys_text, char *out_buf, size_t out_cap)
compute_prompt_cache_key:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 120
; [0..23]=sb, [24..95]=hex65
mov rbx, rdi
mov r12, rsi
mov r13, rdx
mov r14, rcx
mov r15, r8
mov rdi, rsp
mov esi, 512
call sb_init
mov rdi, rsp
mov rsi, rbx
call sb_append_cstr
mov rdi, rsp
xor esi, esi
call sb_append_char
mov rdi, rsp
mov rsi, r12
call sb_append_cstr
mov rdi, rsp
xor esi, esi
call sb_append_char
mov rdi, rsp
mov rsi, r13
call sb_append_cstr
mov rdi, [rsp+SB_DATA]
mov rsi, [rsp+SB_LEN]
lea rdx, [rsp+24]
call sha256_hex
mov rdi, r14
mov rsi, r15
lea rdx, [rel s_fmt_cache_key]
lea rcx, [rsp+24]
xor eax, eax
call snprintf wrt ..plt
mov rdi, rsp
call sb_free
add rsp, 120
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; const char *next_lower_reasoning_effort(const char *current_effort, const char *err_text)
next_lower_reasoning_effort:
push rbx
push rbp
push r12
sub rsp, 64
mov rbx, rsi
test rdi, rdi
jz .empty
mov rcx, rdi
xor edx, edx
.cp:
cmp rdx, 63
jae .t
mov al, [rcx+rdx]
test al, al
jz .t
mov [rsp+rdx], al
inc rdx
jmp .cp
.t:
mov byte [rsp+rdx], 0
mov rdi, rsp
call cstr_trim_inplace
mov rdi, rsp
call cstr_lower_inplace
mov rdi, rsp
lea rsi, [rel s_max]
call strcmp wrt ..plt
test eax, eax
jz .is_max_or_xhigh
mov rdi, rsp
lea rsi, [rel s_xhigh]
call strcmp wrt ..plt
test eax, eax
jz .is_max_or_xhigh
mov rdi, rsp
lea rsi, [rel s_high]
call strcmp wrt ..plt
test eax, eax
jnz .empty
.is_max_or_xhigh:
; mentions_value check
xor r12d, r12d
lea rbp, [rel mentions_val_tokens]
.mv_loop:
mov rsi, [rbp]
test rsi, rsi
jz .chk_rej
mov rdi, rbx
call cstr_contains_ci
test eax, eax
jnz .has_mv
add rbp, 8
jmp .mv_loop
.has_mv:
mov r12d, 1
.chk_rej:
test r12d, r12d
jnz .step
lea rbp, [rel rejects_key_tokens]
.rk_loop:
mov rsi, [rbp]
test rsi, rsi
jz .step
mov rdi, rbx
call cstr_contains_ci
test eax, eax
jnz .empty
add rbp, 8
jmp .rk_loop
.step:
mov rdi, rsp
lea rsi, [rel s_max]
call strcmp wrt ..plt
test eax, eax
jnz .chk_xh_step
lea rax, [rel s_xhigh]
jmp .done
.chk_xh_step:
mov rdi, rsp
lea rsi, [rel s_xhigh]
call strcmp wrt ..plt
test eax, eax
jnz .ret_med
lea rax, [rel s_high]
jmp .done
.ret_med:
lea rax, [rel s_medium]
jmp .done
.empty:
lea rax, [rel s_empty]
.done:
add rsp, 64
pop r12
pop rbp
pop rbx
ret
section .rodata
align 8
mentions_val_tokens:
dq s_max, s_xhigh, s_enum_kw, s_allowed_kw, s_valid_kw, s_must_be_kw, 0
align 8
rejects_key_tokens:
dq s_unk_param, s_unrec, s_extra_forb, s_extra_in, s_unsupp, s_not_supp, 0
section .text
; jval_t *strip_openai_cache_control(arena_t *a, const jval_t *payload, int *out_changed)
strip_openai_cache_control:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 56
; [0]=arena, [8]=trimmed, [16]=changed, [24..47]=sb
mov [rsp], rdi
mov r12, rdx
mov qword [rsp+16], 0
call json_deep_clone
mov [rsp+8], rax
lea rdi, [rsp+24]
mov esi, 256
call sb_init
mov rdi, [rsp+8]
lea rsi, [rel s_k_messages]
call json_obj_get
test rax, rax
jz .do_tools
cmp qword [rax+JVAL_TYPE], J_ARR
jne .do_tools
mov r13, [rax+JVAL_VAL]
.m_loop:
test r13, r13
jz .do_tools
mov r14, [r13+JELEM_VAL]
cmp qword [r14+JVAL_TYPE], J_OBJ
jne .m_next
mov rdi, r14
lea rsi, [rel s_k_content]
call json_obj_get
test rax, rax
jz .m_next
cmp qword [rax+JVAL_TYPE], J_ARR
jne .m_next
mov rbx, rax
mov r15, [rbx+JVAL_VAL]
mov ebp, 1
.p_loop:
test r15, r15
jz .chk_sys
mov rcx, [r15+JELEM_VAL]
cmp qword [rcx+JVAL_TYPE], J_OBJ
jne .not_all_txt
mov rdi, rcx
lea rsi, [rel s_k_cacheCtrl]
push rcx
sub rsp, 8
call json_obj_remove
add rsp, 8
pop rcx
test eax, eax
jz .chk_pt
mov qword [rsp+16], 1
.chk_pt:
mov rdi, rcx
lea rsi, [rel s_k_type]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
lea rsi, [rel s_k_text]
call strcmp wrt ..plt
test eax, eax
jz .p_next
.not_all_txt:
xor ebp, ebp
.p_next:
mov r15, [r15+JELEM_NEXT]
jmp .p_loop
.chk_sys:
test ebp, ebp
jz .m_next
mov rdi, r14
lea rsi, [rel s_k_role]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
lea rsi, [rel s_k_system]
call strcmp wrt ..plt
test eax, eax
jnz .m_next
lea rdi, [rsp+24]
call sb_reset
mov r15, [rbx+JVAL_VAL]
.join_loop:
test r15, r15
jz .set_sys
mov rcx, [r15+JELEM_VAL]
mov rdi, rcx
lea rsi, [rel s_k_text]
lea rdx, [rel s_empty]
call json_obj_get_str
lea rdi, [rsp+24]
mov rsi, rax
call sb_append_cstr
mov r15, [r15+JELEM_NEXT]
test r15, r15
jz .set_sys
lea rdi, [rsp+24]
mov esi, 10
call sb_append_char
jmp .join_loop
.set_sys:
mov rdi, [rsp]
mov rsi, r14
lea rdx, [rel s_k_content]
mov rcx, [rsp+24+SB_DATA]
call json_obj_set_str
mov qword [rsp+16], 1
.m_next:
mov r13, [r13+JELEM_NEXT]
jmp .m_loop
.do_tools:
mov rdi, [rsp+8]
lea rsi, [rel s_k_tools]
call json_obj_get
test rax, rax
jz .done
cmp qword [rax+JVAL_TYPE], J_ARR
jne .done
mov r13, [rax+JVAL_VAL]
.t_loop:
test r13, r13
jz .done
mov r14, [r13+JELEM_VAL]
cmp qword [r14+JVAL_TYPE], J_OBJ
jne .t_next
mov rdi, r14
lea rsi, [rel s_k_cacheCtrl]
call json_obj_remove
test eax, eax
jz .t_next
mov qword [rsp+16], 1
.t_next:
mov r13, [r13+JELEM_NEXT]
jmp .t_loop
.done:
lea rdi, [rsp+24]
call sb_free
test r12, r12
jz .ret
mov eax, [rsp+16]
mov [r12], eax
.ret:
mov rax, [rsp+8]
add rsp, 56
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; const char *map_openai_finish_reason(const char *reason)
map_openai_finish_reason:
push rbx
test rdi, rdi
jz .stop
mov rbx, rdi
lea rsi, [rel s_length]
call cstr_ieq
test eax, eax
jnz .max_t
mov rdi, rbx
lea rsi, [rel s_content_filter]
call cstr_ieq
test eax, eax
jnz .safety
.stop:
lea rax, [rel s_STOP]
pop rbx
ret
.max_t:
lea rax, [rel s_MAX_TOKENS]
pop rbx
ret
.safety:
lea rax, [rel s_SAFETY]
pop rbx
ret
; jval_t *strip_openai_reasoning_content(arena_t *a, const jval_t *payload, int *out_changed)
strip_openai_reasoning_content:
push rbx
push rbp
push r12
push r13
sub rsp, 24
mov [rsp], rdi
mov r12, rdx
mov qword [rsp+16], 0
call json_deep_clone
mov [rsp+8], rax
mov rdi, rax
lea rsi, [rel s_k_messages]
call json_obj_get
test rax, rax
jz .sr_done
cmp qword [rax+JVAL_TYPE], J_ARR
jne .sr_done
mov r13, [rax+JVAL_VAL]
.sr_loop:
test r13, r13
jz .sr_done
mov rbx, [r13+JELEM_VAL]
cmp qword [rbx+JVAL_TYPE], J_OBJ
jne .sr_next
mov rdi, rbx
lea rsi, [rel s_k_reasoning_content]
call json_obj_remove
test eax, eax
jz .sr_next
mov qword [rsp+16], 1
.sr_next:
mov r13, [r13+JELEM_NEXT]
jmp .sr_loop
.sr_done:
test r12, r12
jz .sr_ret
mov eax, [rsp+16]
mov [r12], eax
.sr_ret:
mov rax, [rsp+8]
add rsp, 24
pop r13
pop r12
pop rbp
pop rbx
ret
; jval_t *convert_openai_usage_to_gemini(arena_t *a, const jval_t *usage)
convert_openai_usage_to_gemini:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 8
mov rbx, rdi
mov r12, rsi
test r12, r12
jz .ret_null
cmp qword [r12+JVAL_TYPE], J_OBJ
jne .ret_null
mov rdi, r12
lea rsi, [rel s_k_prompt_tok]
xor edx, edx
call json_obj_get_int
mov r13, rax
test r13, r13
jnz .got_ptok
mov rdi, r12
lea rsi, [rel s_k_in_tok]
xor edx, edx
call json_obj_get_int
mov r13, rax
.got_ptok:
mov rdi, r12
lea rsi, [rel s_k_comp_tok]
xor edx, edx
call json_obj_get_int
mov r14, rax
test r14, r14
jnz .got_ctok
mov rdi, r12
lea rsi, [rel s_k_out_tok]
xor edx, edx
call json_obj_get_int
mov r14, rax
.got_ctok:
mov rdi, r12
lea rsi, [rel s_k_tot_tok]
lea rdx, [r13+r14]
call json_obj_get_int
mov r15, rax
; cached_tokens
xor ebp, ebp
mov rdi, r12
lea rsi, [rel s_k_prompt_det]
call json_obj_get
test rax, rax
jz .chk_hit
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .chk_hit
mov rdi, rax
lea rsi, [rel s_k_cached_tok]
xor edx, edx
call json_obj_get_int
mov rbp, rax
.chk_hit:
test rbp, rbp
jnz .chk_anth_cache
mov rdi, r12
lea rsi, [rel s_k_pc_hit_tok]
xor edx, edx
call json_obj_get_int
mov rbp, rax
.chk_anth_cache:
mov rdi, r12
lea rsi, [rel s_k_cache_read_in]
xor edx, edx
call json_obj_get_int
test rax, rax
jle .chk_reas
add rbp, rax
add r13, rax
.chk_reas:
cmp r13, rbp
jge .ptok_norm
add r13, rbp
.ptok_norm:
mov rdi, r12
lea rsi, [rel s_k_comp_det]
call json_obj_get
test rax, rax
jz .no_reas
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .no_reas
mov rdi, rax
lea rsi, [rel s_k_reas_tok]
xor edx, edx
call json_obj_get_int
mov rcx, rax
cmp rcx, 0
jle .mk_meta
cmp r14, rcx
jl .mk_meta
lea rax, [r13+r14]
cmp rax, r15
jne .mk_meta
sub r14, rcx
jmp .mk_meta
.no_reas:
xor ecx, ecx
.mk_meta:
push rcx
sub rsp, 8
mov rdi, rbx
call json_new_obj
mov r12, rax
mov rdi, rbx
mov rsi, r12
lea rdx, [rel s_k_g_promptTok]
mov rcx, r13
call json_obj_set_int
mov rdi, rbx
mov rsi, r12
lea rdx, [rel s_k_g_candTok]
mov rcx, r14
call json_obj_set_int
mov rdi, rbx
mov rsi, r12
lea rdx, [rel s_k_g_totTok]
mov rcx, r15
call json_obj_set_int
test rbp, rbp
jle .no_cache_m
mov rdi, rbx
mov rsi, r12
lea rdx, [rel s_k_g_cachedTok]
mov rcx, rbp
call json_obj_set_int
.no_cache_m:
add rsp, 8
pop rcx
test rcx, rcx
jle .ret_meta
mov rdi, rbx
mov rsi, r12
lea rdx, [rel s_k_g_thkTok]
call json_obj_set_int
.ret_meta:
mov rax, r12
jmp .done
.ret_null:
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
; jval_t *parse_tool_arguments(arena_t *a, const char *raw_args)
parse_tool_arguments:
push rbx
push rbp
push r12
push r13
sub rsp, 8
mov rbx, rdi
test rsi, rsi
jz .empty
mov rdi, rsi
call cstr_dup
mov r12, rax
mov rdi, r12
call cstr_trim_inplace
cmp byte [r12], 0
jne .parse
mov rdi, r12
call free wrt ..plt
.empty:
mov rdi, rbx
call json_new_obj
jmp .done
.parse:
mov rdi, r12
call strlen wrt ..plt
mov rdi, rbx
mov rsi, r12
mov rdx, rax
call json_parse
test rax, rax
jz .raw_wrap
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .val_wrap
mov r13, rax
mov rdi, r12
call free wrt ..plt
mov rax, r13
jmp .done
.val_wrap:
mov r13, rax
mov rdi, r12
call free wrt ..plt
mov rdi, rbx
call json_new_obj
mov rbp, rax
mov rdi, rbx
mov rsi, rbp
lea rdx, [rel s_k_value]
mov rcx, r13
call json_obj_set
mov rax, rbp
jmp .done
.raw_wrap:
mov rdi, rbx
call json_new_obj
mov r13, rax
mov rdi, rbx
mov rsi, r13
lea rdx, [rel s_k_raw]
mov rcx, r12
call json_obj_set_str
mov rdi, r12
call free wrt ..plt
mov rax, r13
.done:
add rsp, 8
pop r13
pop r12
pop rbp
pop rbx
ret
; jval_t *convert_openai_response_to_gemini(arena_t *a, const jval_t *resp_obj)
convert_openai_response_to_gemini:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 56
; [0]=arena, [8]=resp_obj, [16]=parts_arr, [24]=finish_reason, [32]=msg, [40]=tc_elem
mov [rsp], rdi
mov [rsp+8], rsi
test rsi, rsi
jz .ret_raw
cmp qword [rsi+JVAL_TYPE], J_OBJ
jne .ret_raw
mov rdi, rsi
lea rsi, [rel s_k_candidates]
call json_obj_get
test rax, rax
jz .convert
.ret_raw:
mov rdi, [rsp]
mov rsi, [rsp+8]
call json_deep_clone
jmp .done
.convert:
mov rdi, [rsp]
call json_new_arr
mov [rsp+16], rax
lea rax, [rel s_STOP]
mov [rsp+24], rax
mov rdi, [rsp+8]
lea rsi, [rel s_k_choices]
call json_obj_get
test rax, rax
jz .chk_parts_empty
cmp qword [rax+JVAL_TYPE], J_ARR
jne .chk_parts_empty
mov rcx, [rax+JVAL_VAL]
test rcx, rcx
jz .chk_parts_empty
mov r12, [rcx+JELEM_VAL]
cmp qword [r12+JVAL_TYPE], J_OBJ
jne .chk_parts_empty
mov rdi, r12
lea rsi, [rel s_k_finish_reason]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
call map_openai_finish_reason
mov [rsp+24], rax
mov rdi, r12
lea rsi, [rel s_k_message]
call json_obj_get
test rax, rax
jz .chk_parts_empty
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .chk_parts_empty
mov [rsp+32], rax
mov r13, rax
mov rdi, r13
lea rsi, [rel s_k_reasoning_content]
lea rdx, [rel s_empty]
call json_obj_get_str
cmp byte [rax], 0
jne .add_reas
mov rdi, r13
lea rsi, [rel s_k_reasoning]
lea rdx, [rel s_empty]
call json_obj_get_str
cmp byte [rax], 0
je .chk_content
.add_reas:
mov r14, rax
mov rdi, [rsp]
call json_new_obj
mov r15, rax
mov rdi, [rsp]
mov rsi, r15
lea rdx, [rel s_k_text]
mov rcx, r14
call json_obj_set_str
mov rdi, [rsp]
mov rsi, r15
lea rdx, [rel s_k_thought]
mov ecx, 1
call json_obj_set_bool
mov rdi, [rsp]
mov rsi, [rsp+16]
mov rdx, r15
call json_arr_append
.chk_content:
mov rdi, r13
lea rsi, [rel s_k_content]
lea rdx, [rel s_empty]
call json_obj_get_str
cmp byte [rax], 0
je .chk_tcs
mov r14, rax
mov rdi, [rsp]
call json_new_obj
mov r15, rax
mov rdi, [rsp]
mov rsi, r15
lea rdx, [rel s_k_text]
mov rcx, r14
call json_obj_set_str
mov rdi, [rsp]
mov rsi, [rsp+16]
mov rdx, r15
call json_arr_append
.chk_tcs:
mov rdi, r13
lea rsi, [rel s_k_toolCalls]
call json_obj_get
test rax, rax
jz .chk_parts_empty
cmp qword [rax+JVAL_TYPE], J_ARR
jne .chk_parts_empty
mov r12, [rax+JVAL_VAL]
.tc_loop:
test r12, r12
jz .chk_parts_empty
mov r14, [r12+JELEM_VAL]
cmp qword [r14+JVAL_TYPE], J_OBJ
jne .tc_next
mov rdi, r14
lea rsi, [rel s_k_function]
call json_obj_get
test rax, rax
jz .tc_next
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .tc_next
mov r15, rax
mov rdi, r15
lea rsi, [rel s_k_name]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rbx, rax
cmp byte [rbx], 0
je .tc_next
mov rdi, [rsp]
call json_new_obj
mov rbp, rax
mov rdi, [rsp]
mov rsi, rbp
lea rdx, [rel s_k_name]
mov rcx, rbx
call json_obj_set_str
mov rdi, r15
lea rsi, [rel s_k_arguments]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, [rsp]
mov rsi, rax
call parse_tool_arguments
mov rdi, [rsp]
mov rsi, rbp
lea rdx, [rel s_k_args]
mov rcx, rax
call json_obj_set
mov rdi, r14
lea rsi, [rel s_k_id]
lea rdx, [rel s_empty]
call json_obj_get_str
cmp byte [rax], 0
je .wrap_fc
mov rdi, [rsp]
mov rsi, rbp
lea rdx, [rel s_k_id]
mov rcx, rax
call json_obj_set_str
.wrap_fc:
mov rdi, [rsp]
call json_new_obj
mov rbx, rax
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_fnCall]
mov rcx, rbp
call json_obj_set
mov rdi, [rsp]
mov rsi, [rsp+16]
mov rdx, rbx
call json_arr_append
.tc_next:
mov r12, [r12+JELEM_NEXT]
jmp .tc_loop
.chk_parts_empty:
mov rax, [rsp+16]
cmp qword [rax+JVAL_COUNT], 0
jg .build_res
mov rdi, [rsp]
call json_new_obj
mov rbx, rax
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_text]
lea rcx, [rel s_empty]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, [rsp+16]
mov rdx, rbx
call json_arr_append
.build_res:
mov rdi, [rsp]
call json_new_obj
mov r12, rax
mov rdi, [rsp]
mov rsi, r12
lea rdx, [rel s_k_role]
lea rcx, [rel s_k_model]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, r12
lea rdx, [rel s_k_parts]
mov rcx, [rsp+16]
call json_obj_set
mov rdi, [rsp]
call json_new_obj
mov r13, rax
mov rdi, [rsp]
mov rsi, r13
lea rdx, [rel s_k_content]
mov rcx, r12
call json_obj_set
mov rdi, [rsp]
mov rsi, r13
lea rdx, [rel s_k_finishReason]
mov rcx, [rsp+24]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, r13
lea rdx, [rel s_k_index]
xor ecx, ecx
call json_obj_set_int
mov rdi, [rsp]
call json_new_arr
mov r14, rax
mov rdi, [rsp]
mov rsi, r14
mov rdx, r13
call json_arr_append
mov rdi, [rsp]
call json_new_obj
mov rbx, rax
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_candidates]
mov rcx, r14
call json_obj_set
mov rdi, [rsp+8]
lea rsi, [rel s_k_usage]
call json_obj_get
test rax, rax
jz .ret_res
mov rdi, [rsp]
mov rsi, rax
call convert_openai_usage_to_gemini
test rax, rax
jz .ret_res
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_usageMeta]
mov rcx, rax
call json_obj_set
.ret_res:
mov rax, rbx
.done:
add rsp, 56
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; helper: join parts text skipping thought==True into sb
extract_parts_text_to_sb:
push rbx
push r12
push r13
mov rbx, rdi
mov r12, rsi
mov rdi, r12
call sb_reset
test rbx, rbx
jz .done
cmp qword [rbx+JVAL_TYPE], J_ARR
jne .done
mov rbx, [rbx+JVAL_VAL]
.loop:
test rbx, rbx
jz .done
mov r13, [rbx+JELEM_VAL]
cmp qword [r13+JVAL_TYPE], J_OBJ
jne .next
mov rdi, r13
lea rsi, [rel s_k_thought]
call json_obj_get
test rax, rax
jz .chk_t
cmp qword [rax+JVAL_TYPE], J_BOOL
jne .chk_t
cmp qword [rax+JVAL_VAL], 1
je .next
.chk_t:
mov rdi, r13
lea rsi, [rel s_k_text]
lea rdx, [rel s_empty]
call json_obj_get_str
cmp byte [rax], 0
je .next
cmp qword [r12+SB_LEN], 0
je .app
push rax
sub rsp, 8
mov rdi, r12
mov esi, 10
call sb_append_char
add rsp, 8
pop rax
.app:
mov rdi, r12
mov rsi, rax
call sb_append_cstr
.next:
mov rbx, [rbx+JELEM_NEXT]
jmp .loop
.done:
pop r13
pop r12
pop rbx
ret
; helper: build cache_control: {"type": "ephemeral"}
make_ephemeral_cache_ctrl:
push rbx
mov rbx, rdi
call json_new_obj
mov rdi, rbx
mov rbx, rax
mov rsi, rax
lea rdx, [rel s_k_type]
lea rcx, [rel s_k_ephemeral]
push rbx
sub rsp, 8
call json_obj_set_str
add rsp, 8
pop rax
pop rbx
ret
; helper: apply_ephemeral_cache_control_to_message(arena, msg) -> 1 if modified else 0
apply_ephemeral_cc_msg:
push rbx
push rbp
push r12
push r13
push r14
mov rbx, rdi
mov r12, rsi
mov rdi, r12
lea rsi, [rel s_k_content]
call json_obj_get
test rax, rax
jz .no
mov rcx, [rax+JVAL_TYPE]
cmp rcx, J_STR
jne .chk_arr
mov rbp, [rax+JVAL_VAL]
cmp byte [rbp], 0
je .no
mov rdi, rbx
call json_new_obj
mov r13, rax
mov rdi, rbx
mov rsi, r13
lea rdx, [rel s_k_type]
lea rcx, [rel s_k_text]
call json_obj_set_str
mov rdi, rbx
mov rsi, r13
lea rdx, [rel s_k_text]
mov rcx, rbp
call json_obj_set_str
mov rdi, rbx
call make_ephemeral_cache_ctrl
mov rdi, rbx
mov rsi, r13
lea rdx, [rel s_k_cacheCtrl]
mov rcx, rax
call json_obj_set
mov rdi, rbx
call json_new_arr
mov r14, rax
mov rdi, rbx
mov rsi, r14
mov rdx, r13
call json_arr_append
mov rdi, rbx
mov rsi, r12
lea rdx, [rel s_k_content]
mov rcx, r14
call json_obj_set
mov eax, 1
jmp .done
.chk_arr:
cmp rcx, J_ARR
jne .no
cmp qword [rax+JVAL_COUNT], 0
jle .no
mov r13, [rax+JVAL_VAL]
xor ecx, ecx
.find_last:
test r13, r13
jz .got_last
mov rdx, [r13+JELEM_VAL]
cmp qword [rdx+JVAL_TYPE], J_OBJ
jne .fn
mov rcx, rdx
.fn:
mov r13, [r13+JELEM_NEXT]
jmp .find_last
.got_last:
test rcx, rcx
jz .no
mov r13, rcx
mov rdi, rbx
call make_ephemeral_cache_ctrl
mov rdi, rbx
mov rsi, r13
lea rdx, [rel s_k_cacheCtrl]
mov rcx, rax
call json_obj_set
mov eax, 1
jmp .done
.no:
xor eax, eax
.done:
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; jval_t *gemini_to_openai_request(arena, payload, model_name, is_stream, inc_stream_opts, max_out_cap, reasoning_effort, provider_id, prompt_cache, cache_retention)
; regs: rdi=arena, rsi=payload, rdx=model, rcx=is_stream, r8=inc_stream_opts, r9=max_out_cap
; stack (+48): [rsp+48]=reasoning_effort, [56]=provider_id, [64]=prompt_cache, [72]=cache_retention
gemini_to_openai_request:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 312
; P=6(48)+F=312+8=368 -> stack args at [368]=reasoning, [376]=provider_id, [384]=prompt_cache, [392]=cache_retention
; [0]=arena, [8]=payload, [16]=model, [24]=is_stream, [32]=inc_stream_opts, [40]=max_out_cap,
; [48]=messages, [56]=sys_text, [64]=is_claude, [72]=call_counter, [80]=pending_ids(J_ARR),
; [88..111]=sb1, [112..135]=sb2, [136..159]=sb3, [160..223]=cache_key_buf, [224..255]=call_id_buf, [256..311]=t0..t6
mov [rsp], rdi
mov [rsp+8], rsi
mov [rsp+16], rdx
mov [rsp+24], rcx
mov [rsp+32], r8
mov [rsp+40], r9
mov qword [rsp+72], 0
lea rdi, [rsp+88]
mov esi, 512
call sb_init
lea rdi, [rsp+112]
mov esi, 512
call sb_init
lea rdi, [rsp+136]
mov esi, 512
call sb_init
mov rdi, [rsp]
call json_new_arr
mov [rsp+48], rax
mov rdi, [rsp]
call json_new_arr
mov [rsp+80], rax
mov rdi, [rsp+16]
call infer_family
mov rdi, rax
lea rsi, [rel s_claude]
call strcmp wrt ..plt
test eax, eax
sete al
movzx eax, al
mov [rsp+64], eax
lea rax, [rel s_empty]
mov [rsp+56], rax
; systemInstruction
mov rdi, [rsp+8]
lea rsi, [rel s_k_sysInstr]
call json_obj_get
test rax, rax
jz .do_contents
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .do_contents
mov rdi, rax
lea rsi, [rel s_k_parts]
call json_obj_get
mov rdi, rax
lea rsi, [rsp+88]
call extract_parts_text_to_sb
mov rcx, [rsp+88+SB_DATA]
test rcx, rcx
jz .sys_dup
.sys_chk_nb:
mov dl, [rcx]
test dl, dl
jz .sys_dup
cmp dl, ' '
ja .sys_anchor_chk
inc rcx
jmp .sys_chk_nb
.sys_anchor_chk:
lea rdi, [rel s_env_px_anchor]
call getenv wrt ..plt
test rax, rax
jz .sys_chk_idemp
cmp byte [rax], 0
je .sys_chk_idemp
mov r12, rax
mov rdi, r12
lea rsi, [rel s_0_pt]
call cstr_eq
test eax, eax
jnz .sys_dup
mov rdi, r12
lea rsi, [rel s_off_pt]
call cstr_ieq
test eax, eax
jnz .sys_dup
mov rdi, r12
lea rsi, [rel s_false_pt]
call cstr_ieq
test eax, eax
jnz .sys_dup
.sys_chk_idemp:
mov rdi, [rsp+88+SB_DATA]
lea rsi, [rel s_anchor_tag]
call cstr_contains_ci
test eax, eax
jnz .sys_dup
lea rdi, [rsp+88]
lea rsi, [rel s_behavior_anchor]
call sb_append_cstr
.sys_dup:
mov rdi, [rsp]
mov rsi, [rsp+88+SB_DATA]
mov rdx, [rsp+88+SB_LEN]
call arena_strdup_n
mov [rsp+56], rax
; check non-blank
mov rcx, rax
.sys_ws:
mov dl, [rcx]
test dl, dl
jz .do_contents
cmp dl, ' '
ja .sys_nonblank
inc rcx
jmp .sys_ws
.sys_nonblank:
mov rdi, [rsp]
call json_new_obj
mov rbx, rax
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_role]
lea rcx, [rel s_k_system]
call json_obj_set_str
cmp dword [rsp+384], 0
je .sys_plain
cmp dword [rsp+64], 0
je .sys_plain
mov rdi, [rsp]
call json_new_obj
mov r12, rax
mov rdi, [rsp]
mov rsi, r12
lea rdx, [rel s_k_type]
lea rcx, [rel s_k_text]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, r12
lea rdx, [rel s_k_text]
mov rcx, [rsp+56]
call json_obj_set_str
mov rdi, [rsp]
call make_ephemeral_cache_ctrl
mov rdi, [rsp]
mov rsi, r12
lea rdx, [rel s_k_cacheCtrl]
mov rcx, rax
call json_obj_set
mov rdi, [rsp]
call json_new_arr
mov r13, rax
mov rdi, [rsp]
mov rsi, r13
mov rdx, r12
call json_arr_append
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_content]
mov rcx, r13
call json_obj_set
jmp .sys_append
.sys_plain:
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_content]
mov rcx, [rsp+56]
call json_obj_set_str
.sys_append:
mov rdi, [rsp]
mov rsi, [rsp+48]
mov rdx, rbx
call json_arr_append
.do_contents:
mov rdi, [rsp+8]
lea rsi, [rel s_k_contents]
call json_obj_get
test rax, rax
jz .ensure_msgs_nonempty
cmp qword [rax+JVAL_TYPE], J_ARR
jne .ensure_msgs_nonempty
mov r12, [rax+JVAL_VAL]
.content_loop:
test r12, r12
jz .ensure_msgs_nonempty
mov r13, [r12+JELEM_VAL]
cmp qword [r13+JVAL_TYPE], J_OBJ
jne .content_next
mov rdi, r13
lea rsi, [rel s_k_parts]
call json_obj_get
test rax, rax
jz .content_next
cmp qword [rax+JVAL_TYPE], J_ARR
jne .content_next
cmp qword [rax+JVAL_COUNT], 0
jle .content_next
mov r14, rax
; role & has_func_resp
mov rdi, r13
lea rsi, [rel s_k_role]
lea rdx, [rel s_k_user]
call json_obj_get_str
mov rdi, rax
call cstr_dup
mov rbx, rax
mov rdi, rbx
call cstr_lower_inplace
xor ebp, ebp
mov r15, [r14+JVAL_VAL]
.scan_fr:
test r15, r15
jz .chk_role
mov rcx, [r15+JELEM_VAL]
cmp qword [rcx+JVAL_TYPE], J_OBJ
jne .sfr_n
mov rdi, rcx
lea rsi, [rel s_k_fnResp]
call json_obj_get
test rax, rax
jz .sfr_n
mov ebp, 1
jmp .chk_role
.sfr_n:
mov r15, [r15+JELEM_NEXT]
jmp .scan_fr
.chk_role:
test ebp, ebp
jnz .role_tool
mov rdi, rbx
lea rsi, [rel s_k_tool]
call strcmp wrt ..plt
test eax, eax
jz .role_tool
mov rdi, rbx
lea rsi, [rel s_k_function]
call strcmp wrt ..plt
test eax, eax
jz .role_tool
mov rdi, rbx
lea rsi, [rel s_k_model]
call strcmp wrt ..plt
test eax, eax
jz .role_asst
mov rdi, rbx
lea rsi, [rel s_k_assistant]
call strcmp wrt ..plt
test eax, eax
jz .role_asst
mov rdi, rbx
call free wrt ..plt
jmp .do_user_parts
.role_tool:
mov rdi, rbx
call free wrt ..plt
lea rdi, [rsp+88]
call sb_reset
mov r15, [r14+JVAL_VAL]
.tr_loop:
test r15, r15
jz .tr_trail
mov rbp, [r15+JELEM_VAL]
cmp qword [rbp+JVAL_TYPE], J_OBJ
jne .tr_next
mov rdi, rbp
lea rsi, [rel s_k_fnResp]
call json_obj_get
test rax, rax
jz .tr_text
mov rbx, rax
mov rdi, rbx
lea rsi, [rel s_k_id]
lea rdx, [rel s_empty]
call json_obj_get_str
cmp byte [rax], 0
jne .fr_have_id
; pop first matching name (or head) from pending_ids or synthesize
mov rdi, rbx
lea rsi, [rel s_k_name]
lea rdx, [rel s_empty]
call json_obj_get_str
mov r9, rax
mov rcx, [rsp+80]
mov r8, [rcx+JVAL_VAL]
test r8, r8
jz .synth_fr_id
xor r10d, r10d
cmp byte [r9], 0
je .pop_head_pid
mov r11, r8
.find_pid_name:
test r11, r11
jz .pop_head_pid
mov rdi, [r11+JELEM_VAL]
cmp qword [rdi+JVAL_TYPE], J_OBJ
jne .fpn_next
lea rsi, [rel s_k_name]
lea rdx, [rel s_empty]
push rcx
push r8
push r9
push r10
push r11
sub rsp, 8
call json_obj_get_str
add rsp, 8
pop r11
pop r10
pop r9
pop r8
pop rcx
mov rdi, rax
mov rsi, r9
push rcx
push r8
push r9
push r10
push r11
sub rsp, 8
call strcmp wrt ..plt
add rsp, 8
pop r11
pop r10
pop r9
pop r8
pop rcx
test eax, eax
jz .unlink_pid_node
.fpn_next:
mov r10, r11
mov r11, [r11+JELEM_NEXT]
jmp .find_pid_name
.pop_head_pid:
mov r11, r8
xor r10d, r10d
.unlink_pid_node:
mov rax, [r11+JELEM_NEXT]
test r10, r10
jnz .unlink_mid_pid
mov [rcx+JVAL_VAL], rax
jmp .chk_tail_pid
.unlink_mid_pid:
mov [r10+JELEM_NEXT], rax
.chk_tail_pid:
test rax, rax
jnz .dec_pid
mov [rcx+JVAL_TAIL], r10
.dec_pid:
dec qword [rcx+JVAL_COUNT]
mov rdi, [r11+JELEM_VAL]
cmp qword [rdi+JVAL_TYPE], J_OBJ
jne .pid_str_val
lea rsi, [rel s_k_id]
lea rdx, [rel s_empty]
call json_obj_get_str
jmp .store_fr_id
.pid_str_val:
mov rax, [rdi+JVAL_VAL]
.store_fr_id:
mov [rsp+256], rax
jmp .got_fr_id
.synth_fr_id:
lea rdi, [rsp+224]
mov esi, 32
lea rdx, [rel s_fmt_call_id]
mov rcx, [rsp+72]
xor eax, eax
call snprintf wrt ..plt
inc qword [rsp+72]
mov rdi, [rsp]
lea rsi, [rsp+224]
call arena_strdup
mov [rsp+256], rax
jmp .got_fr_id
.fr_have_id:
mov [rsp+256], rax
.got_fr_id:
lea rdi, [rsp+112]
call sb_reset
mov rdi, rbx
lea rsi, [rel s_k_response]
call json_obj_get
test rax, rax
jz .resp_null
cmp qword [rax+JVAL_TYPE], J_STR
jne .resp_not_str
lea rdi, [rsp+112]
mov rsi, [rax+JVAL_VAL]
call sb_append_cstr
jmp .emit_tool_msg
.resp_not_str:
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .resp_wrap
cmp qword [rax+JVAL_COUNT], 1
jne .resp_obj_ser
mov [rsp+264], rax
mov rdi, rax
lea rsi, [rel s_k_output]
call json_obj_get
test rax, rax
jz .resp_obj_ser_saved
cmp qword [rax+JVAL_TYPE], J_STR
jne .resp_obj_ser_saved
lea rdi, [rsp+112]
mov rsi, [rax+JVAL_VAL]
call sb_append_cstr
jmp .emit_tool_msg
.resp_obj_ser_saved:
mov rax, [rsp+264]
.resp_obj_ser:
mov rdi, rax
lea rsi, [rsp+112]
xor edx, edx
call json_write
jmp .emit_tool_msg
.resp_null:
mov rdi, [rsp]
call json_new_null
.resp_wrap:
mov [rsp+264], rax
mov rdi, [rsp]
call json_new_obj
mov [rsp+272], rax
mov rdi, [rsp]
mov rsi, rax
lea rdx, [rel s_k_result]
mov rcx, [rsp+264]
call json_obj_set
mov rdi, [rsp+272]
lea rsi, [rsp+112]
xor edx, edx
call json_write
.emit_tool_msg:
mov rdi, [rsp]
call json_new_obj
mov rbx, rax
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_role]
lea rcx, [rel s_k_tool]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_toolCallId]
mov rcx, [rsp+256]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_content]
mov rcx, [rsp+112+SB_DATA]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, [rsp+48]
mov rdx, rbx
call json_arr_append
jmp .tr_next
.tr_text:
mov rdi, rbp
lea rsi, [rel s_k_text]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rbx, rax
mov rcx, rbx
.tw_ws:
mov dl, [rcx]
test dl, dl
jz .tr_next
cmp dl, ' '
ja .tw_keep
inc rcx
jmp .tw_ws
.tw_keep:
cmp qword [rsp+88+SB_LEN], 0
je .tw_app
lea rdi, [rsp+88]
mov esi, 10
call sb_append_char
.tw_app:
lea rdi, [rsp+88]
mov rsi, rbx
call sb_append_cstr
.tr_next:
mov r15, [r15+JELEM_NEXT]
jmp .tr_loop
.tr_trail:
cmp qword [rsp+88+SB_LEN], 0
je .content_next
mov rdi, [rsp]
call json_new_obj
mov rbx, rax
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_role]
lea rcx, [rel s_k_user]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_content]
mov rcx, [rsp+88+SB_DATA]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, [rsp+48]
mov rdx, rbx
call json_arr_append
jmp .content_next
.role_asst:
mov rdi, rbx
call free wrt ..plt
lea rdi, [rsp+88]
call sb_reset
mov rdi, [rsp]
call json_new_arr
mov rbp, rax
mov r15, [r14+JVAL_VAL]
.asst_loop:
test r15, r15
jz .asst_emit
mov rbx, [r15+JELEM_VAL]
cmp qword [rbx+JVAL_TYPE], J_OBJ
jne .asst_next
mov rdi, rbx
lea rsi, [rel s_k_fnCall]
call json_obj_get
test rax, rax
jz .asst_chk_thk
mov r14, rax
mov rdi, r14
lea rsi, [rel s_k_id]
lea rdx, [rel s_empty]
call json_obj_get_str
cmp byte [rax], 0
jne .fc_have_id
lea rdi, [rsp+224]
mov esi, 32
lea rdx, [rel s_fmt_call_id]
mov rcx, [rsp+72]
xor eax, eax
call snprintf wrt ..plt
inc qword [rsp+72]
mov rdi, [rsp]
lea rsi, [rsp+224]
call arena_strdup
.fc_have_id:
mov rbx, rax
mov rdi, [rsp]
call json_new_obj
mov r8, rax
mov rdi, [rsp]
mov rsi, r8
lea rdx, [rel s_k_id]
mov rcx, rbx
push r8
sub rsp, 8
call json_obj_set_str
add rsp, 8
pop r8
mov rdi, r14
lea rsi, [rel s_k_name]
lea rdx, [rel s_empty]
push r8
sub rsp, 8
call json_obj_get_str
add rsp, 8
pop r8
mov rdi, [rsp]
mov rsi, r8
lea rdx, [rel s_k_name]
mov rcx, rax
push r8
sub rsp, 8
call json_obj_set_str
add rsp, 8
pop r8
mov rdi, [rsp]
mov rsi, [rsp+80]
mov rdx, r8
call json_arr_append
; args_str
lea rdi, [rsp+112]
call sb_reset
mov rdi, r14
lea rsi, [rel s_k_args]
call json_obj_get
test rax, rax
jz .args_empty_obj
cmp qword [rax+JVAL_TYPE], J_STR
jne .args_ser
lea rdi, [rsp+112]
mov rsi, [rax+JVAL_VAL]
call sb_append_cstr
jmp .mk_tc_obj
.args_ser:
mov rdi, rax
lea rsi, [rsp+112]
xor edx, edx
call json_write
jmp .mk_tc_obj
.args_empty_obj:
lea rdi, [rsp+112]
lea rsi, [rel s_empty_obj]
call sb_append_cstr
.mk_tc_obj:
mov rdi, [rsp]
call json_new_obj
mov [rsp+256], rax
mov rdi, r14
lea rsi, [rel s_k_name]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, [rsp]
mov rsi, [rsp+256]
lea rdx, [rel s_k_name]
mov rcx, rax
call json_obj_set_str
mov rdi, [rsp]
mov rsi, [rsp+256]
lea rdx, [rel s_k_arguments]
mov rcx, [rsp+112+SB_DATA]
call json_obj_set_str
mov rdi, [rsp]
call json_new_obj
mov [rsp+264], rax
mov rdi, [rsp]
mov rsi, rax
lea rdx, [rel s_k_id]
mov rcx, rbx
call json_obj_set_str
mov rdi, [rsp]
mov rsi, [rsp+264]
lea rdx, [rel s_k_type]
lea rcx, [rel s_k_function]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, [rsp+264]
lea rdx, [rel s_k_function]
mov rcx, [rsp+256]
call json_obj_set
mov rdi, [rsp]
mov rsi, rbp
mov rdx, [rsp+264]
call json_arr_append
jmp .asst_next
.asst_chk_thk:
mov rdi, rbx
lea rsi, [rel s_k_thought]
call json_obj_get
test rax, rax
jz .asst_txt
cmp qword [rax+JVAL_TYPE], J_BOOL
jne .asst_txt
cmp qword [rax+JVAL_VAL], 1
je .asst_next
.asst_txt:
mov rdi, rbx
lea rsi, [rel s_k_text]
lea rdx, [rel s_empty]
call json_obj_get_str
cmp byte [rax], 0
je .asst_next
mov [rsp+256], rax
cmp qword [rsp+88+SB_LEN], 0
je .asst_app_t
lea rdi, [rsp+88]
mov esi, 10
call sb_append_char
.asst_app_t:
lea rdi, [rsp+88]
mov rsi, [rsp+256]
call sb_append_cstr
.asst_next:
mov r15, [r15+JELEM_NEXT]
jmp .asst_loop
.asst_emit:
cmp qword [rsp+88+SB_LEN], 0
jg .do_asst_msg
cmp qword [rbp+JVAL_COUNT], 0
jle .content_next
.do_asst_msg:
mov rdi, [rsp]
call json_new_obj
mov rbx, rax
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_role]
lea rcx, [rel s_k_assistant]
call json_obj_set_str
cmp qword [rsp+88+SB_LEN], 0
jle .asst_null_c
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_content]
mov rcx, [rsp+88+SB_DATA]
call json_obj_set_str
jmp .asst_tcs
.asst_null_c:
mov rdi, [rsp]
call json_new_null
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_content]
mov rcx, rax
call json_obj_set
.asst_tcs:
cmp qword [rbp+JVAL_COUNT], 0
jle .asst_push
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_toolCalls]
mov rcx, rbp
call json_obj_set
.asst_push:
mov rdi, [rsp]
mov rsi, [rsp+48]
mov rdx, rbx
call json_arr_append
jmp .content_next
.do_user_parts:
lea rdi, [rsp+88]
call sb_reset
mov rdi, [rsp]
call json_new_arr
mov rbp, rax
xor ebx, ebx
mov r15, [r14+JVAL_VAL]
.up_loop:
test r15, r15
jz .up_emit
mov r14, [r15+JELEM_VAL]
cmp qword [r14+JVAL_TYPE], J_OBJ
jne .up_next
mov rdi, r14
lea rsi, [rel s_k_inlineData]
call json_obj_get
test rax, rax
jz .up_chk_fd
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .up_chk_fd
mov r14, rax
mov rdi, r14
lea rsi, [rel s_k_mimeType]
lea rdx, [rel s_img_png]
call json_obj_get_str
mov [rsp+256], rax
mov rdi, r14
lea rsi, [rel s_k_data]
lea rdx, [rel s_empty]
call json_obj_get_str
cmp byte [rax], 0
je .up_next
mov [rsp+264], rax
mov rdi, [rsp+256]
lea rsi, [rel s_img_pfx]
call cstr_istarts_with
test eax, eax
jz .up_chk_pdf
mov ebx, 1
lea rdi, [rsp+112]
call sb_reset
lea rdi, [rsp+112]
lea rsi, [rel s_k_data]
call sb_append_cstr
lea rdi, [rsp+112]
mov esi, ':'
call sb_append_char
lea rdi, [rsp+112]
mov rsi, [rsp+256]
call sb_append_cstr
lea rdi, [rsp+112]
lea rsi, [rel s_b64_mid]
call sb_append_cstr
lea rdi, [rsp+112]
mov rsi, [rsp+264]
call sb_append_cstr
mov rdi, [rsp]
call json_new_obj
mov [rsp+272], rax
mov rdi, [rsp]
mov rsi, rax
lea rdx, [rel s_k_url]
mov rcx, [rsp+112+SB_DATA]
call json_obj_set_str
mov rdi, [rsp]
call json_new_obj
mov [rsp+280], rax
mov rdi, [rsp]
mov rsi, rax
lea rdx, [rel s_k_type]
lea rcx, [rel s_k_imageUrl]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, [rsp+280]
lea rdx, [rel s_k_imageUrl]
mov rcx, [rsp+272]
call json_obj_set
mov rdi, [rsp]
mov rsi, rbp
mov rdx, [rsp+280]
call json_arr_append
jmp .up_next
.up_chk_pdf:
mov rdi, [rsp+256]
lea rsi, [rel s_app_pdf]
call cstr_istarts_with
test eax, eax
jz .up_bin_lbl
mov ebx, 1
lea rdi, [rsp+112]
call sb_reset
lea rdi, [rsp+112]
lea rsi, [rel s_k_data]
call sb_append_cstr
lea rdi, [rsp+112]
mov esi, ':'
call sb_append_char
lea rdi, [rsp+112]
mov rsi, [rsp+256]
call sb_append_cstr
lea rdi, [rsp+112]
lea rsi, [rel s_b64_mid]
call sb_append_cstr
lea rdi, [rsp+112]
mov rsi, [rsp+264]
call sb_append_cstr
mov rdi, [rsp]
call json_new_obj
mov [rsp+272], rax
mov rdi, [rsp]
mov rsi, rax
lea rdx, [rel s_k_filename]
lea rcx, [rel s_doc_pdf]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, [rsp+272]
lea rdx, [rel s_k_fileData]
mov rcx, [rsp+112+SB_DATA]
call json_obj_set_str
mov rdi, [rsp]
call json_new_obj
mov [rsp+280], rax
mov rdi, [rsp]
mov rsi, rax
lea rdx, [rel s_k_type]
lea rcx, [rel s_k_file]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, [rsp+280]
lea rdx, [rel s_k_file]
mov rcx, [rsp+272]
call json_obj_set
mov rdi, [rsp]
mov rsi, rbp
mov rdx, [rsp+280]
call json_arr_append
jmp .up_next
.up_bin_lbl:
mov rdi, [rsp+264]
call strlen wrt ..plt
mov [rsp+272], rax
lea rdi, [rsp+136]
call sb_reset
lea rdi, [rsp+136]
lea rsi, [rel s_bin_p1]
call sb_append_cstr
lea rdi, [rsp+136]
mov rsi, [rsp+256]
call sb_append_cstr
lea rdi, [rsp+136]
lea rsi, [rel s_bin_p2]
call sb_append_cstr
lea rdi, [rsp+136]
mov rsi, [rsp+272]
call sb_append_i64
lea rdi, [rsp+136]
mov esi, ']'
call sb_append_char
jmp .up_append_txt_from_sb3
.up_chk_fd:
mov rdi, r14
lea rsi, [rel s_k_fileData]
call json_obj_get
test rax, rax
jz .up_chk_txt
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .up_chk_txt
mov r14, rax
mov rdi, r14
lea rsi, [rel s_k_fileUri]
lea rdx, [rel s_empty]
call json_obj_get_str
cmp byte [rax], 0
je .up_next
mov [rsp+256], rax
mov rdi, r14
lea rsi, [rel s_k_mimeType]
lea rdx, [rel s_empty]
call json_obj_get_str
mov [rsp+264], rax
lea rdi, [rsp+136]
call sb_reset
lea rdi, [rsp+136]
lea rsi, [rel s_fref_p1]
call sb_append_cstr
lea rdi, [rsp+136]
mov rsi, [rsp+264]
call sb_append_cstr
lea rdi, [rsp+136]
lea rsi, [rel s_fref_p2]
call sb_append_cstr
lea rdi, [rsp+136]
mov rsi, [rsp+256]
call sb_append_cstr
lea rdi, [rsp+136]
mov esi, ']'
call sb_append_char
jmp .up_append_txt_from_sb3
.up_chk_txt:
mov rdi, r14
lea rsi, [rel s_k_text]
lea rdx, [rel s_empty]
call json_obj_get_str
cmp byte [rax], 0
je .up_next
mov [rsp+256], rax
cmp qword [rsp+88+SB_LEN], 0
je .ut_app
lea rdi, [rsp+88]
mov esi, 10
call sb_append_char
.ut_app:
lea rdi, [rsp+88]
mov rsi, [rsp+256]
call sb_append_cstr
mov rdi, [rsp]
call json_new_obj
mov [rsp+264], rax
mov rdi, [rsp]
mov rsi, rax
lea rdx, [rel s_k_type]
lea rcx, [rel s_k_text]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, [rsp+264]
lea rdx, [rel s_k_text]
mov rcx, [rsp+256]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, rbp
mov rdx, [rsp+264]
call json_arr_append
jmp .up_next
.up_append_txt_from_sb3:
mov r9, [rsp+136+SB_DATA]
cmp qword [rsp+88+SB_LEN], 0
je .ut3_app
lea rdi, [rsp+88]
mov esi, 10
call sb_append_char
.ut3_app:
lea rdi, [rsp+88]
mov rsi, [rsp+136+SB_DATA]
call sb_append_cstr
mov rdi, [rsp]
call json_new_obj
mov [rsp+264], rax
mov rdi, [rsp]
mov rsi, rax
lea rdx, [rel s_k_type]
lea rcx, [rel s_k_text]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, [rsp+264]
lea rdx, [rel s_k_text]
mov rcx, [rsp+136+SB_DATA]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, rbp
mov rdx, [rsp+264]
call json_arr_append
.up_next:
mov r15, [r15+JELEM_NEXT]
jmp .up_loop
.up_emit:
test ebx, ebx
jz .up_txt_only
cmp qword [rbp+JVAL_COUNT], 0
jle .up_txt_only
mov rdi, [rsp]
call json_new_obj
mov rbx, rax
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_role]
lea rcx, [rel s_k_user]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_content]
mov rcx, rbp
call json_obj_set
mov rdi, [rsp]
mov rsi, [rsp+48]
mov rdx, rbx
call json_arr_append
jmp .content_next
.up_txt_only:
cmp qword [rsp+88+SB_LEN], 0
jle .content_next
mov rdi, [rsp]
call json_new_obj
mov rbx, rax
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_role]
lea rcx, [rel s_k_user]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_content]
mov rcx, [rsp+88+SB_DATA]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, [rsp+48]
mov rdx, rbx
call json_arr_append
.content_next:
mov r12, [r12+JELEM_NEXT]
jmp .content_loop
.ensure_msgs_nonempty:
mov rax, [rsp+48]
cmp qword [rax+JVAL_COUNT], 0
jg .build_openai_body
mov rdi, [rsp]
call json_new_obj
mov rbx, rax
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_role]
lea rcx, [rel s_k_user]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_content]
lea rcx, [rel s_empty]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, [rsp+48]
mov rdx, rbx
call json_arr_append
.build_openai_body:
mov rdi, [rsp]
call json_new_obj
mov rbx, rax
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_model]
mov rcx, [rsp+16]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_messages]
mov rcx, [rsp+48]
call json_obj_set
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_stream]
mov ecx, [rsp+24]
call json_obj_set_bool
; prompt_cache
cmp dword [rsp+384], 0
je .chk_stream_opts
mov rdi, [rsp+376]
mov rsi, [rsp+16]
mov rdx, [rsp+56]
lea rcx, [rsp+160]
mov r8d, 64
call compute_prompt_cache_key
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_pcKey]
lea rcx, [rsp+160]
call json_obj_set_str
mov rcx, [rsp+392]
test rcx, rcx
jz .chk_stream_opts
cmp byte [rcx], 0
je .chk_stream_opts
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_pcRet]
call json_obj_set_str
.chk_stream_opts:
cmp dword [rsp+24], 0
je .do_tools
cmp dword [rsp+32], 0
je .do_tools
mov rdi, [rsp]
call json_new_obj
mov r12, rax
mov rdi, [rsp]
mov rsi, r12
lea rdx, [rel s_k_incUsage]
mov ecx, 1
call json_obj_set_bool
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_streamOpts]
mov rcx, r12
call json_obj_set
.do_tools:
mov rdi, [rsp]
call json_new_arr
mov r12, rax
mov rdi, [rsp+8]
lea rsi, [rel s_k_tools]
call json_obj_get
test rax, rax
jz .chk_tools_add
cmp qword [rax+JVAL_TYPE], J_ARR
jne .chk_tools_add
mov r13, [rax+JVAL_VAL]
.tgrp_loop:
test r13, r13
jz .chk_tools_add
mov r14, [r13+JELEM_VAL]
cmp qword [r14+JVAL_TYPE], J_OBJ
jne .tgrp_n
mov rdi, r14
lea rsi, [rel s_k_fnDecls]
call json_obj_get
test rax, rax
jz .tgrp_n
cmp qword [rax+JVAL_TYPE], J_ARR
jne .tgrp_n
mov r15, [rax+JVAL_VAL]
.fd_o_loop:
test r15, r15
jz .tgrp_n
mov r14, [r15+JELEM_VAL]
cmp qword [r14+JVAL_TYPE], J_OBJ
jne .fd_o_n
mov rdi, r14
lea rsi, [rel s_k_name]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
call cstr_dup
mov rbp, rax
mov rdi, rbp
call cstr_trim_inplace
cmp byte [rbp], 0
jne .fd_mk
mov rdi, rbp
call free wrt ..plt
jmp .fd_o_n
.fd_mk:
mov rdi, [rsp]
mov rsi, rbp
call arena_strdup
mov [rsp+256], rax
mov rdi, rbp
call free wrt ..plt
mov rdi, r14
lea rsi, [rel s_k_params]
call json_obj_get
test rax, rax
jnz .got_raw_sch
mov rdi, r14
lea rsi, [rel s_k_pJsonSchema]
call json_obj_get
.got_raw_sch:
mov rdi, [rsp]
mov rsi, rax
call sanitize_openai_schema
mov rbp, rax
mov rdi, [rsp]
call json_new_obj
mov [rsp+264], rax
mov rdi, [rsp]
mov rsi, rax
lea rdx, [rel s_k_name]
mov rcx, [rsp+256]
call json_obj_set_str
mov rdi, r14
lea rsi, [rel s_k_description]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, [rsp]
mov rsi, [rsp+264]
lea rdx, [rel s_k_description]
mov rcx, rax
call json_obj_set_str
mov rdi, [rsp]
mov rsi, [rsp+264]
lea rdx, [rel s_k_params]
mov rcx, rbp
call json_obj_set
mov rdi, [rsp]
call json_new_obj
mov [rsp+272], rax
mov rdi, [rsp]
mov rsi, rax
lea rdx, [rel s_k_type]
lea rcx, [rel s_k_function]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, [rsp+272]
lea rdx, [rel s_k_function]
mov rcx, [rsp+264]
call json_obj_set
mov rdi, [rsp]
mov rsi, r12
mov rdx, [rsp+272]
call json_arr_append
.fd_o_n:
mov r15, [r15+JELEM_NEXT]
jmp .fd_o_loop
.tgrp_n:
mov r13, [r13+JELEM_NEXT]
jmp .tgrp_loop
.chk_tools_add:
cmp qword [r12+JVAL_COUNT], 0
jle .do_gencfg
cmp dword [rsp+384], 0
je .set_tools
cmp dword [rsp+64], 0
je .set_tools
; add cache_control on last tool
mov rax, [r12+JVAL_TAIL]
test rax, rax
jz .set_tools
mov r13, [rax+JELEM_VAL]
mov rdi, [rsp]
call make_ephemeral_cache_ctrl
mov rdi, [rsp]
mov rsi, r13
lea rdx, [rel s_k_cacheCtrl]
mov rcx, rax
call json_obj_set
.set_tools:
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_tools]
mov rcx, r12
call json_obj_set
; toolConfig -> tool_choice
mov rdi, [rsp+8]
lea rsi, [rel s_k_toolCfg]
call json_obj_get
test rax, rax
jz .do_gencfg
mov rdi, rax
lea rsi, [rel s_k_fnCallingCfg]
call json_obj_get
test rax, rax
jz .do_gencfg
mov r12, rax
mov rdi, r12
lea rsi, [rel s_k_mode]
lea rdx, [rel s_empty]
call json_obj_get_str
mov r13, rax
mov rdi, r13
lea rsi, [rel s_NONE]
call cstr_ieq
test eax, eax
jz .tc_any
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_toolChoice]
lea rcx, [rel s_k_none]
call json_obj_set_str
jmp .do_gencfg
.tc_any:
mov rdi, r13
lea rsi, [rel s_ANY]
call cstr_ieq
test eax, eax
jz .tc_auto
mov rdi, r12
lea rsi, [rel s_k_allowedFn]
call json_obj_get
test rax, rax
jz .tc_req
cmp qword [rax+JVAL_TYPE], J_ARR
jne .tc_req
cmp qword [rax+JVAL_COUNT], 1
jne .tc_req
mov rcx, [rax+JVAL_VAL]
mov r14, [rcx+JELEM_VAL]
cmp qword [r14+JVAL_TYPE], J_STR
jne .tc_req
mov rdi, [rsp]
call json_new_obj
mov r12, rax
mov rdi, [rsp]
mov rsi, r12
lea rdx, [rel s_k_name]
mov rcx, [r14+JVAL_VAL]
call json_obj_set_str
mov rdi, [rsp]
call json_new_obj
mov r13, rax
mov rdi, [rsp]
mov rsi, r13
lea rdx, [rel s_k_type]
lea rcx, [rel s_k_function]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, r13
lea rdx, [rel s_k_function]
mov rcx, r12
call json_obj_set
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_toolChoice]
mov rcx, r13
call json_obj_set
jmp .do_gencfg
.tc_req:
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_toolChoice]
lea rcx, [rel s_k_required]
call json_obj_set_str
jmp .do_gencfg
.tc_auto:
mov rdi, r13
lea rsi, [rel s_AUTO]
call cstr_ieq
test eax, eax
jz .do_gencfg
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_toolChoice]
lea rcx, [rel s_k_auto]
call json_obj_set_str
.do_gencfg:
mov rdi, [rsp+8]
lea rsi, [rel s_k_genCfg]
call json_obj_get
test rax, rax
jz .no_gencfg
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .no_gencfg
mov r12, rax
mov rdi, r12
lea rsi, [rel s_k_temp]
call json_obj_get
test rax, rax
jz .gc_topp
mov rdi, [rsp]
mov rsi, rax
call json_deep_clone
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_temp]
mov rcx, rax
call json_obj_set
.gc_topp:
mov rdi, r12
lea rsi, [rel s_k_topP]
call json_obj_get
test rax, rax
jz .gc_maxtok
mov rdi, [rsp]
mov rsi, rax
call json_deep_clone
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_top_p]
mov rcx, rax
call json_obj_set
.gc_maxtok:
mov rdi, r12
lea rsi, [rel s_k_maxOutTok]
call json_obj_get
test rax, rax
jz .gc_effort
mov rdi, r12
lea rsi, [rel s_k_maxOutTok]
xor edx, edx
call json_obj_get_int
test rax, rax
jle .gc_effort
cmp rax, [rsp+40]
jle .mt_ok
mov rax, [rsp+40]
.mt_ok:
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_maxTokens]
mov rcx, rax
call json_obj_set_int
.gc_effort:
mov rdi, r12
mov rsi, [rsp+368]
call map_thinking_to_reasoning_effort
cmp byte [rax], 0
je .gc_stop
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_reasEffort]
mov rcx, rax
call json_obj_set_str
.gc_stop:
mov rdi, r12
lea rsi, [rel s_k_stopSeq]
call json_obj_get
test rax, rax
jz .gc_respfmt
cmp qword [rax+JVAL_TYPE], J_ARR
jne .gc_respfmt
cmp qword [rax+JVAL_COUNT], 0
jle .gc_respfmt
mov rdi, [rsp]
mov rsi, rax
call json_deep_clone
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_stop]
mov rcx, rax
call json_obj_set
.gc_respfmt:
mov rdi, r12
lea rsi, [rel s_k_respMime]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
lea rsi, [rel s_k_appJson]
call cstr_istarts_with
test eax, eax
jz .claude_turn_cache
mov rdi, r12
lea rsi, [rel s_k_respSchema]
call json_obj_get
test rax, rax
jnz .chk_rf_obj
mov rdi, r12
lea rsi, [rel s_k_respJsonSch]
call json_obj_get
.chk_rf_obj:
test rax, rax
jz .rf_obj
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .rf_obj
mov rdi, [rsp]
mov rsi, rax
call sanitize_openai_schema
mov r13, rax
mov rdi, [rsp]
call json_new_obj
mov r14, rax
mov rdi, [rsp]
mov rsi, r14
lea rdx, [rel s_k_name]
lea rcx, [rel s_k_structOut]
call json_obj_set_str
.rf_clean_schema:
mov rdi, [rsp]
mov rsi, r14
lea rdx, [rel s_k_schema]
mov rcx, r13
call json_obj_set
mov rdi, [rsp]
call json_new_obj
mov r15, rax
mov rdi, [rsp]
mov rsi, r15
lea rdx, [rel s_k_type]
lea rcx, [rel s_k_jsonSchema]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, r15
lea rdx, [rel s_k_jsonSchema]
mov rcx, r14
call json_obj_set
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_respFmt]
mov rcx, r15
call json_obj_set
jmp .claude_turn_cache
.rf_obj:
mov rdi, [rsp]
call json_new_obj
mov r14, rax
mov rdi, [rsp]
mov rsi, r14
lea rdx, [rel s_k_type]
lea rcx, [rel s_k_jsonObject]
call json_obj_set_str
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_respFmt]
mov rcx, r14
call json_obj_set
jmp .claude_turn_cache
.no_gencfg:
xor edi, edi
mov rsi, [rsp+368]
call map_thinking_to_reasoning_effort
cmp byte [rax], 0
je .claude_turn_cache
mov rdi, [rsp]
mov rsi, rbx
lea rdx, [rel s_k_reasEffort]
mov rcx, rax
call json_obj_set_str
.claude_turn_cache:
cmp dword [rsp+384], 0
je .done
cmp dword [rsp+64], 0
je .done
mov rax, [rsp+48]
cmp qword [rax+JVAL_COUNT], 3
jl .done
mov r12, [rax+JVAL_VAL]
xor r13d, r13d
.ct_loop:
test r12, r12
jz .apply_ct
cmp qword [r12+JELEM_NEXT], 0
je .apply_ct
mov r14, [r12+JELEM_VAL]
mov rdi, r14
lea rsi, [rel s_k_role]
lea rdx, [rel s_empty]
call json_obj_get_str
mov r15, rax
mov rdi, r15
lea rsi, [rel s_k_user]
call strcmp wrt ..plt
test eax, eax
jz .ct_cand
mov rdi, r15
lea rsi, [rel s_k_tool]
call strcmp wrt ..plt
test eax, eax
jnz .ct_next
.ct_cand:
mov r13, r14
.ct_next:
mov r12, [r12+JELEM_NEXT]
jmp .ct_loop
.apply_ct:
test r13, r13
jz .done
mov rdi, [rsp]
mov rsi, r13
call apply_ephemeral_cc_msg
.done:
lea rdi, [rsp+136]
call sb_free
lea rdi, [rsp+112]
call sb_free
lea rdi, [rsp+88]
call sb_free
mov rax, rbx
add rsp, 312
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
section .rodata
s_b64_mid: db ";base64,", 0
s_bin_p1: db "[Attached binary data: ", 0
s_bin_p2: db ", base64_length=", 0
s_fref_p1: db "[File reference (", 0
s_fref_p2: db "): ", 0
s_k_schema: db "schema", 0