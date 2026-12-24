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
extern strchr
extern getenv
extern snprintf
extern gmtime_r
extern strftime
extern signal
extern socket
extern bind
extern listen
extern accept
extern setsockopt
extern recv
extern send
extern shutdown
extern close
extern closesocket_fd
extern htons
extern inet_pton
extern pthread_create
extern pthread_attr_init
extern pthread_attr_setdetachstate
extern pthread_attr_setstacksize
extern pthread_attr_destroy
extern pthread_mutex_init
extern pthread_mutex_lock
extern pthread_mutex_unlock
extern getpid
extern usleep
extern dprintf
extern stat
extern __errno_location
extern sb_init
extern sb_free
extern sb_reset
extern sb_append
extern sb_append_cstr
extern sb_append_char
extern sb_append_i64
extern sb_append_u64_hex
extern cstr_dup
extern cstr_ndup
extern cstr_eq
extern cstr_ieq
extern cstr_starts_with
extern cstr_istarts_with
extern cstr_contains_ci
extern cstr_trim_inplace
extern cstr_lower_inplace
extern url_decode_str
extern parse_i64_strict
extern parse_i64_clamped
extern get_realtime_sec
extern get_monotonic_ms
extern read_file_all
extern arena_init
extern arena_alloc
extern arena_strdup
extern arena_strdup_n
extern arena_destroy
extern json_new_obj
extern json_new_arr
extern json_new_str
extern json_new_str_n
extern json_new_int
extern json_new_bool
extern json_new_raw
extern json_arr_append
extern json_obj_get
extern json_obj_get_str
extern json_obj_get_int
extern json_obj_get_bool
extern json_obj_set
extern json_obj_set_str
extern json_obj_set_int
extern json_obj_set_bool
extern json_obj_remove
extern json_deep_clone
extern json_parse
extern json_write
extern load_all_providers
extern find_provider_manifest
extern get_provider_paths
extern normalize_manifest
extern normalize_upstream_root
extern parse_config_list
extern resolve_provider_env
extern infer_family
extern http_request_sync
extern http_stream_post
extern sanitize_error_text
extern sanitize_cross_model_payload
extern normalize_gemini_payload
extern strip_openai_cache_control
extern strip_openai_reasoning_content
extern next_lower_reasoning_effort
extern map_openai_finish_reason
extern convert_openai_usage_to_gemini
extern parse_tool_arguments
extern convert_openai_response_to_gemini
extern gemini_to_openai_request
global proxy_main
section .rodata
s_empty: db 0
s_vilao: db "vilao", 0
s_auto: db "auto", 0
s_openai: db "openai", 0
s_gemini: db "gemini", 0
s_loopback: db "127.0.0.1", 0
s_localhost: db "localhost", 0
s_googleapis_dom: db "generativelanguage.googleapis.com", 0
s_chat_def: db "/v1/chat/completions", 0
s_auth_def: db "Authorization", 0
s_bearer_def: db "Bearer ", 0
s_post_m: db "POST", 0
s_v1beta_pfx: db "/v1beta/models/", 0
s_v1beta_exact: db "/v1beta/models", 0
s_health_p: db "/health", 0
s_stats_p: db "/stats", 0
s_count_tok: db ":countTokens", 0
s_stream_gc: db ":streamGenerateContent", 0
s_alt_sse: db "alt=sse", 0
s_text_sse: db "text/event-stream", 0
s_app_json: db "application/json", 0
s_dot_dot: db "..", 0
s_lite: db "lite", 0
s_flash: db "flash", 0
s_pro: db "pro", 0
s_gemini_pfx: db "gemini-", 0
s_text: db "text", 0
s_proxy_managed: db "proxy-managed", 0
k_version: db "version", 0
s_agy_ver: db AGY_VERSION_STR, 0
s_err_loopback: db "ERROR: Proxy must bind to loopback only.", 10, 0
s_err_listen: db "ERROR: Proxy failed to bind http://%s:%d", 10, 0
s_fmt_banner: db "agy-proxy (%s) listening on http://%s:%d -> %s (%s)", 10, 0
s_fmt_ts: db "%Y-%m-%dT%H:%M:%SZ", 0
s_fmt_err_log: db "[agy-proxy] %s HTTP %d model=%s orig=%s msg=%s", 10, 0
s_fmt_fo_log: db "[agy-proxy] %s FAILOVER %s reason=%s", 10, 0
s_fmt_last_err1: db "HTTP %d on %s: %s", 0
s_fmt_last_err2: db "HTTP %d on %s", 0
s_fmt_route: db "%s -> %s", 0
s_dash: db "-", 0
s_unknown: db "unknown", 0
s_pri_cool: db "primary_cooldown", 0
s_fmt_http_r: db "http_%ld", 0
s_post_wait_fo: db "post_wait_failover", 0
s_crlf: db 13, 10, 0
s_end_chunks: db "0", 13, 10, 13, 10, 0
s_fmt_http_json_hdr: db "HTTP/1.1 %ld OK", 13, 10, "Content-Type: application/json; charset=utf-8", 13, 10, "Content-Length: %zu", 13, 10, "Connection: close", 13, 10, 13, 10, 0
s_fmt_http_sse_hdr: db "HTTP/1.1 %ld OK", 13, 10, "Content-Type: %s", 13, 10, "Cache-Control: no-cache", 13, 10, "Transfer-Encoding: chunked", 13, 10, "Connection: close", 13, 10, 13, 10, 0
s_ct_sse_utf8: db "text/event-stream; charset=utf-8", 0
s_data_pfx: db "data:", 0
s_done_tok: db "[DONE]", 0
s_sse_pre: db "data: ", 0
s_sse_post: db 10, 10, 0
s_err_trunc: db "Upstream stream ended before completion: connection closed", 0
s_err_trunc_fmt: db "Upstream stream ended before completion: %s", 0
s_err_to_fmt: db "Upstream timeout after %lds", 0
s_err_conn_fmt: db "Upstream connection error (curl %d)", 0
s_err_not_found: db "Not found", 0
s_err_bad_json: db "Invalid JSON request", 0
s_err_bad_body: db "Invalid request body", 0
s_err_no_key: db "API key is not configured", 0
s_hdr_ct_json: db "Content-Type: application/json", 0
s_hdr_acc_sse: db "Accept: text/event-stream", 0
s_hdr_acc_json: db "Accept: application/json", 0
s_hdr_ae_id: db "Accept-Encoding: identity", 0
s_hdr_ua: db "User-Agent: agy-proxy/2.0", 0
s_hdr_conn_ka: db "Connection: keep-alive", 0
s_fmt_xgoog: db "x-goog-api-key: %s", 0
s_fmt_auth_h: db "%s: %s%s", 0
s_fmt_kv_h: db "%s: %s", 0
; JSON key constants
k_status: db "status", 0
k_ok: db "ok", 0
k_provider: db "provider", 0
k_upstream: db "upstream", 0
k_protocol: db "protocol", 0
k_port: db "port", 0
k_up_to: db "upstream_timeout", 0
k_max_out: db "max_output_tokens", 0
k_fo_en: db "failover_enabled", 0
k_fb_mods: db "fallback_models", 0
k_cool_s: db "cooldown_seconds", 0
k_max_rw: db "max_retry_wait", 0
k_retry_dl: db "retry_deadline_seconds", 0
k_strict_sse: db "strict_stream_termination", 0
k_min_int: db "min_interval_ms", 0
k_reas_eff: db "reasoning_effort", 0
k_pcache: db "prompt_cache", 0
k_cret: db "cache_retention", 0
k_pool_lim: db "pool_limit_per_origin", 0
k_req_qsz: db "request_queue_size", 0
k_act_cool: db "active_cooldowns", 0
k_uptime_s: db "uptime_seconds", 0
k_pid: db "pid", 0
k_aliases: db "aliases", 0
k_req_tot: db "requests_total", 0
k_req_ok: db "requests_ok", 0
k_req_err: db "requests_error", 0
k_req_ret: db "requests_retried", 0
k_dl_exc: db "retry_deadline_exceeded", 0
k_rl_wait: db "rate_limit_waits", 0
k_sse_flt: db "sse_comments_filtered", 0
k_str_tr: db "streams_truncated", 0
k_oai_tr: db "openai_translations", 0
k_p_tok: db "prompt_tokens_total", 0
k_o_tok: db "output_tokens_total", 0
k_c_tok: db "cached_tokens_total", 0
k_by_mod: db "by_model", 0
k_al_rts: db "alias_routes", 0
k_fo_rts: db "failover_routes", 0
k_last_err: db "last_error", 0
k_rec_err: db "recent_errors", 0
k_requests: db "requests", 0
k_cached_toks: db "cached_tokens", 0
k_ts: db "timestamp", 0
k_model: db "model", 0
k_orig_mod: db "original_model", 0
k_msg: db "message", 0
k_models: db "models", 0
k_sel_mods: db "selected_models", 0
k_active: db "active", 0
k_mtype: db "model_type", 0
k_id: db "id", 0
k_supp_ep: db "supported_endpoint_types", 0
k_ctx: db "context", 0
k_max_output: db "max_output", 0
k_name: db "name", 0
k_dispName: db "displayName", 0
k_inTokLim: db "inputTokenLimit", 0
k_outTokLim: db "outputTokenLimit", 0
k_suppGenM: db "supportedGenerationMethods", 0
k_genContent: db "generateContent", 0
k_strGenContent: db "streamGenerateContent", 0
k_fmt_models_name: db "models/%s", 0
k_totTokens: db "totalTokens", 0
k_error: db "error", 0
k_code: db "code", 0
k_UNAVAILABLE: db "UNAVAILABLE", 0
k_choices: db "choices", 0
k_delta: db "delta", 0
k_reas_content: db "reasoning_content", 0
k_reasoning: db "reasoning", 0
k_content: db "content", 0
k_tool_calls: db "tool_calls", 0
k_function: db "function", 0
k_arguments: db "arguments", 0
k_index: db "index", 0
k_finish_reason: db "finish_reason", 0
k_usage: db "usage", 0
k_candidates: db "candidates", 0
k_parts: db "parts", 0
k_role: db "role", 0
k_text: db "text", 0
k_thought: db "thought", 0
k_fnCall: db "functionCall", 0
k_args: db "args", 0
k_finishReason: db "finishReason", 0
k_usageMeta: db "usageMetadata", 0
k_g_pTok: db "promptTokenCount", 0
k_g_cTok: db "candidatesTokenCount", 0
k_g_cchTok: db "cachedContentTokenCount", 0
k_g_tTok: db "totalTokenCount", 0
k_genCfg: db "generationConfig", 0
k_thinkCfg: db "thinkingConfig", 0
k_cache_ctrl: db "cache_control", 0
k_pcKey: db "prompt_cache_key", 0
k_pcRet: db "prompt_cache_retention", 0
k_streamOpts: db "stream_options", 0
k_respFmt: db "response_format", 0
k_maxTokens: db "max_tokens", 0
k_temp: db "temperature", 0
k_top_p: db "top_p", 0
k_toolChoice: db "tool_choice", 0
k_stop: db "stop", 0
k_STOP: db "STOP", 0
s_fmt_uptime: db "%ld.%02ld", 0
s_hdr_retry_after: db "Retry-After:", 0
s_hdr_ct_pfx: db "Content-Type:", 0
s_hdr_cl_pfx: db "Content-Length:", 0
s_hdr_te_pfx: db "Transfer-Encoding:", 0
s_hdr_xgoog_pfx: db "x-goog-api-key:", 0
s_hdr_auth_pfx: db "Authorization:", 0
s_bearer_ci: db "bearer ", 0
s_chunked_kw: db "chunked", 0
s_https_mod_pfx: db "/v1beta/models/http", 0
s_models_slash_mid: db "/models/", 0
s_thk_1: db "thinking", 0
s_thk_2: db "thinkingconfig", 0
s_thk_3: db "thinkingbudget", 0
s_thk_4: db "thought_signature", 0
s_thk_5: db "thoughtsignature", 0
; CLI flags
f_provider: db "--provider", 0
f_env_file: db "--env-file", 0
f_cache_file: db "--cache-file", 0
f_host: db "--host", 0
f_port: db "--port", 0
f_upstream: db "--upstream", 0
f_protocol: db "--protocol", 0
s_env_proxy_prov: db "AGY_PROXY_PROVIDER", 0
; tier match tokens
t_flash: db "flash", 0
t_lite: db "lite", 0
t_mini: db "mini", 0
t_haiku: db "haiku", 0
t_fable: db "fable", 0
t_opus: db "opus", 0
t_sonnet: db "sonnet", 0
t_neon: db "neon", 0
t_carbon: db "carbon", 0
t_pro: db "pro", 0
t_gpt5: db "gpt-5", 0
t_o3: db "o3", 0
t_o4: db "o4", 0
t_r1: db "r1", 0
t_reasoner: db "reasoner", 0
t_thinking: db "thinking", 0
t_max: db "max", 0
t_xhigh: db "xhigh", 0
align 8
flash_tokens:
dq t_flash, t_lite, t_mini, t_haiku, t_fable, 0
pro_tokens:
dq t_opus, t_sonnet, t_neon, t_carbon, t_pro, t_gpt5, t_o3, t_o4, t_r1, t_reasoner, t_thinking, t_max, t_xhigh, 0
optional_400_keys:
dq k_pcRet, k_pcKey, k_streamOpts, k_reas_eff, k_respFmt, k_maxTokens, k_temp, k_top_p, k_toolChoice, k_stop, 0
thinking_400_tokens:
dq s_thk_1, s_thk_2, s_thk_3, s_thk_4, s_thk_5, 0
section .bss
align 8
g_cfg_arena: resb ARENA_STRUCT_SIZE
g_provider_id: resb 64
g_api_key: resb 4096
g_upstream_base: resb 512
g_protocol: resb 32
g_chat_path: resb 256
g_auth_hdr: resb 128
g_auth_pfx: resb 128
g_extra_hdrs: resq 1
g_cache_path: resb 4096
g_host: resb 128
g_port: resd 1
g_failover_en: resd 1
g_strict_sse: resd 1
g_prompt_cache: resd 1
g_max_output: resq 1
g_upstream_to: resq 1
g_fallback_arr: resq 1
g_cooldown_sec: resq 1
g_max_retry_wait: resq 1
g_retry_dl: resq 1
g_min_int_ms: resq 1
g_reas_effort: resb 32
g_cache_ret: resb 32
g_tier_lite: resb 256
g_tier_flash: resb 256
g_tier_pro: resb 256
g_start_ms: resq 1
g_shutdown: resd 1
; stats mutex + counters
g_stats_mutex: resb PTHREAD_MUTEX_SIZE
g_req_total: resq 1
g_req_ok: resq 1
g_req_err: resq 1
g_req_ret: resq 1
g_dl_exc: resq 1
g_rl_wait: resq 1
g_sse_flt: resq 1
g_str_tr: resq 1
g_oai_tr: resq 1
g_p_tok: resq 1
g_o_tok: resq 1
g_c_tok: resq 1
g_last_err: resb 320
; recent_errors[20] * 576B: ts(32), model(128), orig(128), msg(280), status(8)
g_rec_errs: resb (20 * 576)
g_rec_count: resd 1
g_rec_head: resd 1
; by_model[64] * 144B: name(128), reqs(8), cached(8)
g_by_model: resb (64 * 144)
; alias_routes[32] * 264B: route(256), cnt(8)
g_alias_rts: resb (32 * 264)
; failover_routes[32] * 264B: route(256), cnt(8)
g_fo_rts: resb (32 * 264)
; catalog snapshot
g_cat_mutex: resb PTHREAD_MUTEX_SIZE
g_cat_arena: resb ARENA_STRUCT_SIZE
g_cat_mtime: resq 1
g_cat_selected: resq 1
g_cat_lite: resb 256
g_cat_flash: resb 256
g_cat_pro: resb 256
; cooldowns[64] * 136B: model(128), until_ms(8)
g_cool_mutex: resb PTHREAD_MUTEX_SIZE
g_cooldowns: resb (64 * 136)
; pacing[64] * 136B: model(128), last_ms(8)
g_pace_mutex: resb PTHREAD_MUTEX_SIZE
g_pacing: resb (64 * 136)
section .data
align 8
g_listen_fd: dq -1
section .text
; small copy helper (dst, src, cap)
p_copy_str:
push rbx
push r12
push r13
mov rbx, rdi
mov r12, rsi
mov r13, rdx
test r13, r13
jz .done
test r12, r12
jz .empty
mov rdi, r12
call strlen wrt ..plt
lea rcx, [r13-1]
cmp rax, rcx
jbe .cp
mov rax, rcx
.cp:
mov r13, rax
mov rdi, rbx
mov rsi, r12
mov rdx, r13
call memcpy wrt ..plt
mov byte [rbx+r13], 0
jmp .done
.empty:
mov byte [rbx], 0
.done:
pop r13
pop r12
pop rbx
ret
; void proxy_signal_handler(int signum)
proxy_signal_handler:
push rbx
sub rsp, 16
call __errno_location wrt ..plt
mov ebx, [rax]
mov [rsp], rax
mov dword [rel g_shutdown], 1
mov rdi, [rel g_listen_fd]
cmp rdi, 0
jl .done
mov esi, SHUT_RDWR
call shutdown wrt ..plt
.done:
mov rax, [rsp]
mov [rax], ebx
add rsp, 16
pop rbx
ret
; int send_all(int fd, const void *buf, size_t len)
send_all:
push rbx
push r12
push r13
push r14
sub rsp, 8
mov ebx, edi
mov r12, rsi
mov r13, rdx
xor r14d, r14d
.loop:
cmp r14, r13
jae .ok
mov edi, ebx
lea rsi, [r12+r14]
mov rdx, r13
sub rdx, r14
xor ecx, ecx
call send wrt ..plt
test rax, rax
js .chk_err
jz .fail
add r14, rax
jmp .loop
.chk_err:
call __errno_location wrt ..plt
cmp dword [rax], 4
je .loop
.fail:
xor eax, eax
jmp .done
.ok:
mov eax, 1
.done:
add rsp, 8
pop r14
pop r13
pop r12
pop rbx
ret
; int send_http_chunk(int fd, const void *buf, size_t len)
send_http_chunk:
push rbx
push r12
push r13
sub rsp, 32
mov ebx, edi
mov r12, rsi
mov r13, rdx
test r13, r13
jz .ok
lea rdi, [rsp]
mov esi, 32
lea rdx, [rel s_fmt_chunk_hdr]
mov rcx, r13
xor eax, eax
call snprintf wrt ..plt
mov edi, ebx
lea rsi, [rsp]
mov edx, eax
call send_all
test eax, eax
jz .fail
mov edi, ebx
mov rsi, r12
mov rdx, r13
call send_all
test eax, eax
jz .fail
mov edi, ebx
lea rsi, [rel s_crlf]
mov edx, 2
call send_all
jmp .done
.ok:
mov eax, 1
jmp .done
.fail:
xor eax, eax
.done:
add rsp, 32
pop r13
pop r12
pop rbx
ret
section .rodata
s_fmt_chunk_hdr: db "%zx", 13, 10, 0
section .text
; void send_json_response(int fd, int64_t status_code, const jval_t *obj)
send_json_response:
push rbx
push rbp
push r12
push r13
sub rsp, 552
; [0..23]=sb, [24..535]=hdr_buf
mov ebx, edi
mov r12, rsi
mov r13, rdx
mov rdi, rsp
mov esi, 512
call sb_init
mov rdi, r13
mov rsi, rsp
xor edx, edx
call json_write
lea rdi, [rsp+24]
mov esi, 512
lea rdx, [rel s_fmt_http_json_hdr]
mov rcx, r12
mov r8, [rsp+SB_LEN]
xor eax, eax
call snprintf wrt ..plt
mov edi, ebx
lea rsi, [rsp+24]
mov rdx, rax
call send_all
mov edi, ebx
mov rsi, [rsp+SB_DATA]
mov rdx, [rsp+SB_LEN]
call send_all
mov rdi, rsp
call sb_free
add rsp, 552
pop r13
pop r12
pop rbp
pop rbx
ret
; void send_raw_json_bytes(int fd, int64_t status_code, const void *buf, size_t len)
send_raw_json_bytes:
push rbx
push rbp
push r12
push r13
sub rsp, 520
mov ebx, edi
mov rbp, rsi
mov r12, rdx
mov r13, rcx
lea rdi, [rsp]
mov esi, 512
lea rdx, [rel s_fmt_http_json_hdr]
mov rcx, rbp
mov r8, r13
xor eax, eax
call snprintf wrt ..plt
mov edi, ebx
lea rsi, [rsp]
mov rdx, rax
call send_all
mov edi, ebx
mov rsi, r12
mov rdx, r13
call send_all
add rsp, 520
pop r13
pop r12
pop rbp
pop rbx
ret
; void format_utc_now(char *buf, size_t cap)
format_utc_now:
push rbx
push r12
sub rsp, 72
; [0..7]=sec, [8..71]=tm
mov rbx, rdi
mov r12, rsi
call get_realtime_sec
mov [rsp], rax
mov rdi, rsp
lea rsi, [rsp+8]
call gmtime_r wrt ..plt
mov rdi, rbx
mov rsi, r12
lea rdx, [rel s_fmt_ts]
lea rcx, [rsp+8]
call strftime wrt ..plt
add rsp, 72
pop r12
pop rbx
ret
; void stats_inc_counter(int64_t *ptr, int64_t delta)
stats_add:
push rbx
push r12
sub rsp, 8
mov rbx, rdi
mov r12, rsi
lea rdi, [rel g_stats_mutex]
call pthread_mutex_lock wrt ..plt
add [rbx], r12
lea rdi, [rel g_stats_mutex]
call pthread_mutex_unlock wrt ..plt
add rsp, 8
pop r12
pop rbx
ret
; void stats_inc_table(void *table, int max_slots, size_t stride, const char *key, size_t key_cap)
stats_inc_route:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 24
mov [rsp], rdi
mov [rsp+8], esi
mov r12, rdx
mov r13, rcx
mov r14, r8
lea rdi, [rel g_stats_mutex]
call pthread_mutex_lock wrt ..plt
mov rbx, [rsp]
xor ebp, ebp
xor r15d, r15d
.find:
cmp ebp, [rsp+8]
jae .done_unlock
cmp byte [rbx], 0
je .insert
mov rdi, rbx
mov rsi, r13
call strcmp wrt ..plt
test eax, eax
jz .inc
add rbx, r12
inc ebp
jmp .find
.insert:
mov rdi, rbx
mov rsi, r13
mov rdx, r14
call p_copy_str
mov qword [rbx+r14], 1
jmp .done_unlock
.inc:
inc qword [rbx+r14]
.done_unlock:
lea rdi, [rel g_stats_mutex]
call pthread_mutex_unlock wrt ..plt
add rsp, 24
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; void record_usage(const char *model, int64_t prompt_tok, int64_t out_tok, int64_t cached_tok)
record_usage:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 8
mov rbx, rdi
mov r12, rsi
mov r13, rdx
mov r14, rcx
lea rdi, [rel g_stats_mutex]
call pthread_mutex_lock wrt ..plt
add [rel g_p_tok], r12
add [rel g_o_tok], r13
add [rel g_c_tok], r14
test rbx, rbx
jz .unlock
cmp byte [rbx], 0
je .unlock
lea rbp, [rel g_by_model]
xor r15d, r15d
.mloop:
cmp r15d, 64
jae .unlock
cmp byte [rbp], 0
je .m_ins
mov rdi, rbp
mov rsi, rbx
call strcmp wrt ..plt
test eax, eax
jz .m_hit
add rbp, 144
inc r15d
jmp .mloop
.m_ins:
mov rdi, rbp
mov rsi, rbx
mov edx, 128
call p_copy_str
.m_hit:
inc qword [rbp+128]
add [rbp+136], r14
.unlock:
lea rdi, [rel g_stats_mutex]
call pthread_mutex_unlock wrt ..plt
add rsp, 8
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; void record_error(const char *model, int status_code, const char *detail, const char *orig_model)
record_error:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 312
; [0..31]=ts, [32..287]=sanitized_msg
mov rbx, rdi
mov r12d, esi
mov r13, rdx
mov r14, rcx
lea rdi, [rsp]
mov esi, 32
call format_utc_now
mov rdi, r13
lea rsi, [rel g_api_key]
lea rdx, [rsp+32]
mov ecx, 256
call sanitize_error_text
lea rdi, [rel g_stats_mutex]
call pthread_mutex_lock wrt ..plt
test rbx, rbx
jnz .m_ok
lea rbx, [rel s_unknown]
.m_ok:
cmp byte [rsp+32], 0
je .msg_e
lea rdi, [rel g_last_err]
mov esi, 320
lea rdx, [rel s_fmt_last_err1]
mov ecx, r12d
mov r8, rbx
lea r9, [rsp+32]
xor eax, eax
call snprintf wrt ..plt
jmp .add_ring
.msg_e:
lea rdi, [rel g_last_err]
mov esi, 320
lea rdx, [rel s_fmt_last_err2]
mov ecx, r12d
mov r8, rbx
xor eax, eax
call snprintf wrt ..plt
.add_ring:
mov eax, [rel g_rec_head]
imul rcx, rax, 576
lea rbp, [rel g_rec_errs]
add rbp, rcx
inc eax
xor edx, edx
mov ecx, 20
div ecx
mov [rel g_rec_head], edx
cmp dword [rel g_rec_count], 20
jae .fill_rec
inc dword [rel g_rec_count]
.fill_rec:
mov rdi, rbp
lea rsi, [rsp]
mov edx, 32
call p_copy_str
lea rdi, [rbp+32]
mov rsi, rbx
mov edx, 128
call p_copy_str
lea rdi, [rbp+160]
mov rsi, r14
test rsi, rsi
jnz .orig_cp
lea rsi, [rel s_empty]
.orig_cp:
mov edx, 128
call p_copy_str
lea rdi, [rbp+288]
lea rsi, [rsp+32]
mov edx, 280
call p_copy_str
mov dword [rbp+568], r12d
lea rdi, [rel g_stats_mutex]
call pthread_mutex_unlock wrt ..plt
mov r8, r14
test r8, r8
jz .o_dash
cmp byte [r8], 0
jne .print_log
.o_dash:
lea r8, [rel s_dash]
.print_log:
lea r9, [rsp+32]
push 0
push r9
mov r9, r8
mov r8, rbx
mov ecx, r12d
lea rdx, [rsp+16]
lea rsi, [rel s_fmt_err_log]
mov edi, STDERR_FD
xor eax, eax
call dprintf wrt ..plt
add rsp, 16
add rsp, 312
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; void record_failover_event(const char *from_model, const char *to_model, const char *reason)
record_failover_event:
push rbx
push rbp
push r12
push r13
sub rsp, 568
; [0..31]=ts, [32..287]=route, [288..543]=reason_clean
mov rbx, rdi
mov rbp, rsi
mov r12, rdx
lea rdi, [rsp]
mov esi, 32
call format_utc_now
lea rdi, [rsp+32]
mov esi, 256
lea rdx, [rel s_fmt_route]
mov rcx, rbx
mov r8, rbp
xor eax, eax
call snprintf wrt ..plt
mov rdi, r12
lea rsi, [rel g_api_key]
lea rdx, [rsp+288]
mov ecx, 256
call sanitize_error_text
lea rdi, [rel g_fo_rts]
mov esi, 32
mov edx, 264
lea rcx, [rsp+32]
mov r8d, 256
call stats_inc_route
mov edi, STDERR_FD
lea rsi, [rel s_fmt_fo_log]
lea rdx, [rsp]
lea rcx, [rsp+32]
lea r8, [rsp+288]
xor eax, eax
call dprintf wrt ..plt
add rsp, 568
pop r13
pop r12
pop rbp
pop rbx
ret
; Cooldowns (ms)
; int64_t get_cooldown_remaining_ms(const char *model)
get_cooldown_remaining_ms:
push rbx
push rbp
push r12
sub rsp, 16
mov rbx, rdi
call get_monotonic_ms
mov rbp, rax
lea rdi, [rel g_cool_mutex]
call pthread_mutex_lock wrt ..plt
lea r12, [rel g_cooldowns]
xor ecx, ecx
.loop:
cmp ecx, 64
jae .zero
cmp byte [r12], 0
je .next
mov rdi, r12
mov rsi, rbx
push rcx
sub rsp, 8
call strcmp wrt ..plt
add rsp, 8
pop rcx
test eax, eax
jz .found
.next:
add r12, 136
inc ecx
jmp .loop
.found:
mov rax, [r12+128]
cmp rax, rbp
jg .rem
mov byte [r12], 0
mov qword [r12+128], 0
.zero:
xor ebx, ebx
jmp .unlock
.rem:
sub rax, rbp
mov rbx, rax
.unlock:
lea rdi, [rel g_cool_mutex]
call pthread_mutex_unlock wrt ..plt
mov rax, rbx
add rsp, 16
pop r12
pop rbp
pop rbx
ret
; void set_model_cooldown_ms(const char *model, int64_t dur_ms)
set_model_cooldown_ms:
push rbx
push rbp
push r12
push r13
sub rsp, 8
test rdi, rdi
jz .done
cmp byte [rdi], 0
je .done
test rsi, rsi
jle .done
mov rbx, rdi
mov rbp, rsi
call get_monotonic_ms
add rbp, rax
lea rdi, [rel g_cool_mutex]
call pthread_mutex_lock wrt ..plt
lea r12, [rel g_cooldowns]
xor r13d, r13d
mov qword [rsp], 0
.loop:
cmp r13d, 64
jae .use_free
cmp byte [r12], 0
jne .chk_m
cmp qword [rsp], 0
jnz .next
mov [rsp], r12
jmp .next
.chk_m:
mov rdi, r12
mov rsi, rbx
call strcmp wrt ..plt
test eax, eax
jz .found
.next:
add r12, 136
inc r13d
jmp .loop
.use_free:
mov rax, [rsp]
test rax, rax
jz .unlock
mov r12, rax
mov rdi, r12
mov rsi, rbx
mov edx, 128
call p_copy_str
mov [r12+128], rbp
jmp .unlock
.found:
cmp rbp, [r12+128]
jle .unlock
mov [r12+128], rbp
.unlock:
lea rdi, [rel g_cool_mutex]
call pthread_mutex_unlock wrt ..plt
.done:
add rsp, 8
pop r13
pop r12
pop rbp
pop rbx
ret
; void clear_model_cooldown(const char *model)
clear_model_cooldown:
push rbx
push r12
push r13
test rdi, rdi
jz .done
cmp byte [rdi], 0
je .done
mov rbx, rdi
lea rdi, [rel g_cool_mutex]
call pthread_mutex_lock wrt ..plt
lea r12, [rel g_cooldowns]
xor r13d, r13d
.loop:
cmp r13d, 64
jae .unlock
cmp byte [r12], 0
je .next
mov rdi, r12
mov rsi, rbx
call strcmp wrt ..plt
test eax, eax
jnz .next
mov byte [r12], 0
mov qword [r12+128], 0
jmp .unlock
.next:
add r12, 136
inc r13d
jmp .loop
.unlock:
lea rdi, [rel g_cool_mutex]
call pthread_mutex_unlock wrt ..plt
.done:
pop r13
pop r12
pop rbx
ret
; void pace_model_request(const char *model, int64_t min_interval_ms)
pace_model_request:
push rbx
push rbp
push r12
push r13
sub rsp, 24
; [0]=free_slot, [8]=wait_ms
test rdi, rdi
jz .done
cmp byte [rdi], 0
je .done
test rsi, rsi
jle .done
mov rbx, rdi
mov rbp, rsi
lea rdi, [rel g_pace_mutex]
call pthread_mutex_lock wrt ..plt
call get_monotonic_ms
mov r13, rax
mov qword [rsp], 0
lea r12, [rel g_pacing]
xor ecx, ecx
mov [rsp+16], rcx
.loop:
mov rcx, [rsp+16]
cmp rcx, 64
jae .not_found
cmp byte [r12], 0
jne .chk
cmp qword [rsp], 0
jne .next
mov [rsp], r12
jmp .next
.chk:
mov rdi, r12
mov rsi, rbx
call strcmp wrt ..plt
test eax, eax
jz .found
.next:
add r12, 136
inc qword [rsp+16]
jmp .loop
.not_found:
mov r12, [rsp]
test r12, r12
jz .no_wait
mov rdi, r12
mov rsi, rbx
mov edx, 128
call p_copy_str
mov [r12+128], r13
.no_wait:
mov qword [rsp+8], 0
jmp .unlock
.found:
mov rax, [r12+128]
add rax, rbp
cmp r13, rax
jge .due_now
sub rax, r13
mov [rsp+8], rax
add [r12+128], rbp
jmp .unlock
.due_now:
mov [r12+128], r13
mov qword [rsp+8], 0
.unlock:
lea rdi, [rel g_pace_mutex]
call pthread_mutex_unlock wrt ..plt
mov rax, [rsp+8]
test rax, rax
jle .done
imul rdi, rax, 1000
call usleep wrt ..plt
.done:
add rsp, 24
pop r13
pop r12
pop rbp
pop rbx
ret
; void refresh_catalog_snapshot(void)
refresh_catalog_snapshot:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 200
; [0..143]=stat, [144..151]=file_buf, [152..159]=file_len, [160..167]=first_txt, [168..175]=last_txt
lea rdi, [rel g_cat_mutex]
call pthread_mutex_lock wrt ..plt
lea rdi, [rel g_cache_path]
lea rsi, [rsp]
call stat wrt ..plt
test eax, eax
jnz .unlock
mov rbx, [rsp+STAT_OFF_MTIME]
cmp rbx, [rel g_cat_mtime]
je .unlock
lea rdi, [rel g_cache_path]
lea rsi, [rsp+152]
call read_file_all
test rax, rax
jz .unlock
mov [rsp+144], rax
; destroy old arena & reinit
lea rdi, [rel g_cat_arena]
call arena_destroy
lea rdi, [rel g_cat_arena]
call arena_init
lea rdi, [rel g_cat_arena]
mov rsi, [rsp+144]
mov rdx, [rsp+152]
call json_parse
mov r12, rax
mov rdi, [rsp+144]
call free wrt ..plt
mov [rel g_cat_mtime], rbx
mov qword [rel g_cat_selected], 0
mov byte [rel g_cat_lite], 0
mov byte [rel g_cat_flash], 0
mov byte [rel g_cat_pro], 0
test r12, r12
jz .unlock
mov rdi, r12
lea rsi, [rel k_sel_mods]
call json_obj_get
test rax, rax
jz .unlock
cmp qword [rax+JVAL_TYPE], J_ARR
jne .unlock
mov [rel g_cat_selected], rax
mov r12, [rax+JVAL_VAL]
mov qword [rsp+160], 0
mov qword [rsp+168], 0
.loop:
test r12, r12
jz .finalize
mov r13, [r12+JELEM_VAL]
mov rdi, r13
lea rsi, [rel k_id]
lea rdx, [rel s_empty]
call json_obj_get_str
mov r14, rax
cmp byte [r14], 0
je .next
mov rdi, r13
lea rsi, [rel k_active]
mov edx, 1
call json_obj_get_bool
test eax, eax
jz .next
mov rdi, r13
lea rsi, [rel k_mtype]
lea rdx, [rel s_empty]
call json_obj_get_str
cmp byte [rax], 0
je .is_text
mov rdi, rax
lea rsi, [rel s_text]
call strcmp wrt ..plt
test eax, eax
jnz .next
.is_text:
cmp qword [rsp+160], 0
jne .set_last
mov [rsp+160], r14
.set_last:
mov [rsp+168], r14
cmp byte [rel g_cat_flash], 0
jne .chk_pro
lea r15, [rel flash_tokens]
.ft_loop:
mov rsi, [r15]
test rsi, rsi
jz .chk_pro
mov rdi, r14
call cstr_contains_ci
test eax, eax
jz .ft_n
lea rdi, [rel g_cat_flash]
mov rsi, r14
mov edx, 256
call p_copy_str
jmp .chk_pro
.ft_n:
add r15, 8
jmp .ft_loop
.chk_pro:
cmp byte [rel g_cat_pro], 0
jne .next
lea r15, [rel pro_tokens]
.pt_loop:
mov rsi, [r15]
test rsi, rsi
jz .next
mov rdi, r14
call cstr_contains_ci
test eax, eax
jz .pt_n
lea rdi, [rel g_cat_pro]
mov rsi, r14
mov edx, 256
call p_copy_str
jmp .next
.pt_n:
add r15, 8
jmp .pt_loop
.next:
mov r12, [r12+JELEM_NEXT]
jmp .loop
.finalize:
cmp byte [rel g_cat_flash], 0
jne .lite_cp
mov rsi, [rsp+160]
test rsi, rsi
jnz .f_set
mov rax, [rel g_cat_selected]
mov rax, [rax+JVAL_VAL]
test rax, rax
jz .lite_cp
mov rdi, [rax+JELEM_VAL]
lea rsi, [rel k_id]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rsi, rax
.f_set:
lea rdi, [rel g_cat_flash]
mov edx, 256
call p_copy_str
.lite_cp:
lea rdi, [rel g_cat_lite]
lea rsi, [rel g_cat_flash]
mov edx, 256
call p_copy_str
cmp byte [rel g_cat_pro], 0
jne .unlock
cmp byte [rel g_cat_flash], 0
je .p_last
lea rsi, [rel g_cat_flash]
jmp .p_set
.p_last:
mov rsi, [rsp+168]
test rsi, rsi
jz .unlock
.p_set:
lea rdi, [rel g_cat_pro]
mov edx, 256
call p_copy_str
.unlock:
lea rdi, [rel g_cat_mutex]
call pthread_mutex_unlock wrt ..plt
add rsp, 200
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; int is_unsafe_model_id(const char *s)
is_unsafe_model_id:
test rdi, rdi
jz .bad
cmp byte [rdi], 0
je .bad
cmp byte [rdi], '/'
je .bad
mov rcx, rdi
.loop:
movzx eax, byte [rcx]
test al, al
jz .ok
cmp al, 32
jb .bad
cmp al, 127
je .bad
cmp al, '.'
jne .next
cmp byte [rcx+1], '.'
je .bad
.next:
inc rcx
jmp .loop
.ok:
xor eax, eax
ret
.bad:
mov eax, 1
ret
; void resolve_tier_alias(const char *tier, char *out_buf, size_t out_cap)
resolve_tier_alias:
push rbx
push r12
push r13
mov rbx, rdi
mov r12, rsi
mov r13, rdx
mov rdi, rbx
lea rsi, [rel s_lite]
call strcmp wrt ..plt
test eax, eax
jnz .chk_f
lea rax, [rel g_tier_lite]
cmp byte [rax], 0
jne .use_exp
call refresh_catalog_snapshot
lea rdi, [rel g_cat_mutex]
call pthread_mutex_lock wrt ..plt
mov rdi, r12
lea rsi, [rel g_cat_lite]
mov rdx, r13
call p_copy_str
lea rdi, [rel g_cat_mutex]
call pthread_mutex_unlock wrt ..plt
jmp .done
.chk_f:
mov rdi, rbx
lea rsi, [rel s_flash]
call strcmp wrt ..plt
test eax, eax
jnz .chk_p
lea rax, [rel g_tier_flash]
cmp byte [rax], 0
jne .use_exp
call refresh_catalog_snapshot
lea rdi, [rel g_cat_mutex]
call pthread_mutex_lock wrt ..plt
mov rdi, r12
lea rsi, [rel g_cat_flash]
mov rdx, r13
call p_copy_str
lea rdi, [rel g_cat_mutex]
call pthread_mutex_unlock wrt ..plt
jmp .done
.chk_p:
lea rax, [rel g_tier_pro]
cmp byte [rax], 0
jne .use_exp
call refresh_catalog_snapshot
lea rdi, [rel g_cat_mutex]
call pthread_mutex_lock wrt ..plt
mov rdi, r12
lea rsi, [rel g_cat_pro]
mov rdx, r13
call p_copy_str
lea rdi, [rel g_cat_mutex]
call pthread_mutex_unlock wrt ..plt
jmp .done
.use_exp:
mov rdi, rax
push rax
sub rsp, 8
call is_unsafe_model_id
add rsp, 8
pop rsi
test eax, eax
jnz .done
mov rdi, r12
mov rdx, r13
call p_copy_str
.done:
pop r13
pop r12
pop rbx
ret
; void parse_v1beta_path(const char *clean_path, char *out_raw_model, size_t rcap, char *out_suffix, size_t scap) -> returns 1 if matched
parse_v1beta_path:
push rbx
push rbp
push r12
push r13
push r14
mov rbx, rdi
mov r12, rsi
mov r13, rdx
mov r14, rcx
mov rbp, r8
lea rsi, [rel s_v1beta_pfx]
call cstr_starts_with
test eax, eax
jz .no
lea rax, [rbx+15]
mov r9, rax
.scan_q:
mov dl, [r9]
test dl, dl
jz .scan_col
cmp dl, '?'
je .scan_col
inc r9
jmp .scan_q
.scan_col:
mov rcx, r9
.back_col:
cmp rcx, rax
jbe .no_col
dec rcx
cmp byte [rcx], ':'
je .got_end
jmp .back_col
.no_col:
mov rcx, r9
.got_end:
mov rdx, rcx
sub rdx, rax
test rdx, rdx
jle .no
cmp rdx, r13
jb .cp_raw
lea rdx, [r13-1]
.cp_raw:
mov rdi, r12
mov rsi, rax
push rcx
push rdx
call memcpy wrt ..plt
pop rdx
pop rcx
mov byte [r12+rdx], 0
mov rdi, r14
mov rsi, rcx
mov rdx, rbp
call p_copy_str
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
; void resolve_request_route(arena, clean_path, out_path_ptr, out_model, out_orig, mcap)
; regs: rdi=arena, rsi=clean_path, rdx=out_path_ptr, rcx=out_model, r8=out_orig, r9=mcap
resolve_request_route:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 1816
; [0..511]=raw_model, [512..1023]=suffix, [1024..1279]=decoded, [1280..1535]=lowered, [1536..1791]=resolved_tier, [1792]=arena, [1800]=out_path_ptr
mov [rsp+1792], rdi
mov rbx, rsi
mov [rsp+1800], rdx
mov r12, rcx
mov r13, r8
mov r14, r9
mov byte [r12], 0
mov byte [r13], 0
mov rdi, rbx
lea rsi, [rsp]
mov edx, 512
lea rcx, [rsp+512]
mov r8d, 512
call parse_v1beta_path
test eax, eax
jz .passthru
lea rdi, [rsp]
lea rsi, [rsp+1024]
mov edx, 256
call url_decode_str
lea rdi, [rsp+1024]
call is_unsafe_model_id
test eax, eax
jnz .passthru
call refresh_catalog_snapshot
; check if decoded in catalog map OR contains '/'
lea rdi, [rsp+1024]
mov esi, '/'
call strchr wrt ..plt
test rax, rax
jnz .direct_model
lea rdi, [rel g_cat_mutex]
call pthread_mutex_lock wrt ..plt
xor ebp, ebp
mov rax, [rel g_cat_selected]
test rax, rax
jz .cat_unlock
mov r15, [rax+JVAL_VAL]
.cat_find:
test r15, r15
jz .cat_unlock
mov rdi, [r15+JELEM_VAL]
lea rsi, [rel k_id]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
lea rsi, [rsp+1024]
call strcmp wrt ..plt
test eax, eax
jz .cat_hit
mov r15, [r15+JELEM_NEXT]
jmp .cat_find
.cat_hit:
mov ebp, 1
.cat_unlock:
lea rdi, [rel g_cat_mutex]
call pthread_mutex_unlock wrt ..plt
test ebp, ebp
jnz .direct_model
; check bare alias or gemini-*
lea rdi, [rsp+1280]
lea rsi, [rsp+1024]
mov edx, 256
call p_copy_str
lea rdi, [rsp+1280]
call cstr_lower_inplace
lea rdi, [rsp+1280]
lea rsi, [rel s_lite]
call strcmp wrt ..plt
test eax, eax
jz .tier_lite
lea rdi, [rsp+1280]
lea rsi, [rel s_flash]
call strcmp wrt ..plt
test eax, eax
jz .tier_flash
lea rdi, [rsp+1280]
lea rsi, [rel s_pro]
call strcmp wrt ..plt
test eax, eax
jz .tier_pro
lea rdi, [rsp+1280]
lea rsi, [rel s_gemini_pfx]
call cstr_starts_with
test eax, eax
jz .direct_model
lea rdi, [rsp+1280]
lea rsi, [rel s_lite]
call cstr_contains_ci
test eax, eax
jnz .tier_lite
lea rdi, [rsp+1280]
lea rsi, [rel s_flash]
call cstr_contains_ci
test eax, eax
jnz .tier_flash
jmp .tier_pro
.tier_lite:
lea rdi, [rel s_lite]
jmp .do_tier
.tier_flash:
lea rdi, [rel s_flash]
jmp .do_tier
.tier_pro:
lea rdi, [rel s_pro]
.do_tier:
lea rsi, [rsp+1536]
mov edx, 256
call resolve_tier_alias
cmp byte [rsp+1536], 0
jne .use_tier
; fallback to first in catalog
lea rdi, [rel g_cat_mutex]
call pthread_mutex_lock wrt ..plt
mov rax, [rel g_cat_selected]
test rax, rax
jz .fb_unlock
mov rax, [rax+JVAL_VAL]
test rax, rax
jz .fb_unlock
mov rdi, [rax+JELEM_VAL]
lea rsi, [rel k_id]
lea rdx, [rel s_empty]
call json_obj_get_str
lea rdi, [rsp+1536]
mov rsi, rax
mov edx, 256
call p_copy_str
.fb_unlock:
lea rdi, [rel g_cat_mutex]
call pthread_mutex_unlock wrt ..plt
.use_tier:
cmp byte [rsp+1536], 0
je .passthru
mov rdi, r12
lea rsi, [rsp+1536]
mov rdx, r14
call p_copy_str
mov rdi, r13
lea rsi, [rsp+1024]
mov rdx, r14
call p_copy_str
; build new path = "/v1beta/models/" + resolved_tier + suffix
mov rdi, [rsp+1792]
mov esi, 1024
call arena_alloc
mov rbp, rax
mov rdi, rbp
mov esi, 1024
lea rdx, [rel s_fmt_v1b]
lea rcx, [rsp+1536]
lea r8, [rsp+512]
xor eax, eax
call snprintf wrt ..plt
mov rax, [rsp+1800]
mov [rax], rbp
jmp .done
.direct_model:
mov rdi, r12
lea rsi, [rsp+1024]
mov rdx, r14
call p_copy_str
.passthru:
mov rax, [rsp+1800]
mov [rax], rbx
.done:
add rsp, 1816
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
section .rodata
s_fmt_v1b: db "/v1beta/models/%s%s", 0
section .text
; const char *resolve_upstream_protocol(const char *model_name)
resolve_upstream_protocol:
push rbx
push r12
push r13
mov rbx, rdi
lea rdi, [rel g_protocol]
lea rsi, [rel s_openai]
call strcmp wrt ..plt
test eax, eax
jz .ret_oai
lea rdi, [rel g_protocol]
lea rsi, [rel s_gemini]
call strcmp wrt ..plt
test eax, eax
jz .ret_gem
call refresh_catalog_snapshot
lea rdi, [rel g_cat_mutex]
call pthread_mutex_lock wrt ..plt
xor r13d, r13d
mov rax, [rel g_cat_selected]
test rax, rax
jz .unlock_proto
mov r12, [rax+JVAL_VAL]
.loop:
test r12, r12
jz .unlock_proto
mov rdi, [r12+JELEM_VAL]
lea rsi, [rel k_id]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
mov rsi, rbx
call strcmp wrt ..plt
test eax, eax
jz .found_item
mov r12, [r12+JELEM_NEXT]
jmp .loop
.found_item:
mov rdi, [r12+JELEM_VAL]
lea rsi, [rel k_supp_ep]
call json_obj_get
test rax, rax
jz .unlock_proto
cmp qword [rax+JVAL_TYPE], J_ARR
jne .unlock_proto
mov r12, [rax+JVAL_VAL]
.ep_loop:
test r12, r12
jz .unlock_proto
mov rcx, [r12+JELEM_VAL]
cmp qword [rcx+JVAL_TYPE], J_STR
jne .ep_n
mov rdi, [rcx+JVAL_VAL]
lea rsi, [rel s_gemini]
call cstr_ieq
test eax, eax
jz .chk_ep_oai
mov r13d, 2
jmp .unlock_proto
.chk_ep_oai:
mov rcx, [r12+JELEM_VAL]
mov rdi, [rcx+JVAL_VAL]
lea rsi, [rel s_openai]
call cstr_ieq
test eax, eax
jz .ep_n
mov r13d, 1
jmp .unlock_proto
.ep_n:
mov r12, [r12+JELEM_NEXT]
jmp .ep_loop
.unlock_proto:
lea rdi, [rel g_cat_mutex]
call pthread_mutex_unlock wrt ..plt
cmp r13d, 2
je .ret_gem
cmp r13d, 1
je .ret_oai
lea rdi, [rel g_upstream_base]
lea rsi, [rel s_googleapis_dom]
call cstr_contains_ci
test eax, eax
jnz .ret_gem
.ret_oai:
lea rax, [rel s_openai]
pop r13
pop r12
pop rbx
ret
.ret_gem:
lea rax, [rel s_gemini]
pop r13
pop r12
pop rbx
ret
; jval_t *build_failover_candidates(arena, primary_model, orig_alias) -> J_ARR of J_STR
build_failover_candidates:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 56
; [0]=arena, [8]=cands, [16]=seen, [24]=primary_fam, [32]=same_fam, [40]=others, [48]=orig_alias
mov [rsp], rdi
mov rbx, rsi
mov [rsp+48], rdx
call json_new_arr
mov [rsp+8], rax
test rbx, rbx
jz .done
cmp byte [rbx], 0
je .done
mov rdi, [rsp]
mov rsi, rbx
call json_new_str
mov rdi, [rsp]
mov rsi, [rsp+8]
mov rdx, rax
call json_arr_append
cmp dword [rel g_failover_en], 0
je .done
mov rdi, [rsp]
call json_new_obj
mov [rsp+16], rax
mov rdi, [rsp]
mov rsi, rax
mov rdx, rbx
mov ecx, 1
call json_obj_set_bool
; explicit fallbacks
mov rax, [rel g_fallback_arr]
xor r12d, r12d
test rax, rax
jz .chk_cat_fb
cmp qword [rax+JVAL_COUNT], 0
jle .chk_cat_fb
mov r12d, 1
mov r13, [rax+JVAL_VAL]
.fb_loop:
test r13, r13
jz .chk_cat_fb
mov rcx, [r13+JELEM_VAL]
cmp qword [rcx+JVAL_TYPE], J_STR
jne .fb_n
mov r14, [rcx+JVAL_VAL]
mov rdi, r14
call is_unsafe_model_id
test eax, eax
jnz .fb_n
mov rdi, [rsp+16]
mov rsi, r14
call json_obj_get
test rax, rax
jnz .fb_n
mov rdi, [rsp]
mov rsi, [rsp+16]
mov rdx, r14
mov ecx, 1
call json_obj_set_bool
mov rdi, [rsp]
mov rsi, r14
call json_new_str
mov rdi, [rsp]
mov rsi, [rsp+8]
mov rdx, rax
call json_arr_append
.fb_n:
mov r13, [r13+JELEM_NEXT]
jmp .fb_loop
.chk_cat_fb:
test r12d, r12d
jnz .done
mov rax, [rsp+48]
test rax, rax
jz .done
cmp byte [rax], 0
je .done
mov rdi, rbx
call infer_family
mov [rsp+24], rax
mov rdi, [rsp]
call json_new_arr
mov [rsp+32], rax
mov rdi, [rsp]
call json_new_arr
mov [rsp+40], rax
call refresh_catalog_snapshot
lea rdi, [rel g_cat_mutex]
call pthread_mutex_lock wrt ..plt
mov rax, [rel g_cat_selected]
test rax, rax
jz .cat_done
mov r13, [rax+JVAL_VAL]
.cat_loop:
test r13, r13
jz .cat_done
mov r14, [r13+JELEM_VAL]
mov rdi, r14
lea rsi, [rel k_id]
lea rdx, [rel s_empty]
call json_obj_get_str
mov r15, rax
mov rdi, r15
call is_unsafe_model_id
test eax, eax
jnz .cat_n
mov rdi, [rsp+16]
mov rsi, r15
call json_obj_get
test rax, rax
jnz .cat_n
mov rdi, r14
lea rsi, [rel k_active]
mov edx, 1
call json_obj_get_bool
test eax, eax
jz .cat_n
mov rdi, r14
lea rsi, [rel k_mtype]
lea rdx, [rel s_empty]
call json_obj_get_str
cmp byte [rax], 0
je .cat_fam
mov rdi, rax
lea rsi, [rel s_text]
call strcmp wrt ..plt
test eax, eax
jnz .cat_n
.cat_fam:
mov rdi, r15
call infer_family
mov rdi, rax
mov rsi, [rsp+24]
call strcmp wrt ..plt
mov rbp, [rsp+40]
test eax, eax
jnz .cat_app
mov rbp, [rsp+32]
.cat_app:
mov rdi, [rsp]
mov rsi, r15
call json_new_str
mov rdi, [rsp]
mov rsi, rbp
mov rdx, rax
call json_arr_append
.cat_n:
mov r13, [r13+JELEM_NEXT]
jmp .cat_loop
.cat_done:
lea rdi, [rel g_cat_mutex]
call pthread_mutex_unlock wrt ..plt
; append up to 3 from same_fam then others
xor ebp, ebp
mov r13, [rsp+32]
mov r13, [r13+JVAL_VAL]
.add_sf:
test r13, r13
jz .add_oth_init
cmp ebp, 3
jge .done
mov rdi, [rsp]
mov rsi, [rsp+8]
mov rdx, [r13+JELEM_VAL]
call json_arr_append
inc ebp
mov r13, [r13+JELEM_NEXT]
jmp .add_sf
.add_oth_init:
mov r13, [rsp+40]
mov r13, [r13+JVAL_VAL]
.add_oth:
test r13, r13
jz .done
cmp ebp, 3
jge .done
mov rdi, [rsp]
mov rsi, [rsp+8]
mov rdx, [r13+JELEM_VAL]
call json_arr_append
inc ebp
mov r13, [r13+JELEM_NEXT]
jmp .add_oth
.done:
mov rax, [rsp+8]
add rsp, 56
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; Stream Context (heap-allocated per streaming attempt inside proxy)
; Layout:
; +0: client_fd (dword), +4: headers_sent (dword), +8: final_emitted (dword), +12: upstream_completed (dword)
; +16: is_openai (dword), +20: is_sse (dword), +24: emitted_any (dword), +28: pending_event_data (dword)
; +32: passthrough_completed (dword), +36: filtered_comments (dword), +40: curl_status (qword), +48: retry_after_hdr (qword)
; +56..79: line_sb (24B), +80..103: err_sb (24B), +104..127: out_sb (24B), +128..151: usage_sb (24B)
; +152..183: pending_finish (32B), +184..311: content_type (128B), +312..343: served_model (32B? wait make 256B -> 312..567),
; +568..: tool_slots[32], each slot = {id[128], strbuf name (24B), strbuf args (24B), dword active} = 184B (rounded: 184B) -> 568 + 32*184 = 6456!
%define SC_CLIENT_FD 0
%define SC_HDR_SENT 4
%define SC_FINAL_EMIT 8
%define SC_UP_COMP 12
%define SC_IS_OAI 16
%define SC_IS_SSE 20
%define SC_EMIT_ANY 24
%define SC_PEND_EV 28
%define SC_PT_COMP 32
%define SC_FILT_CNT 36
%define SC_STATUS 40
%define SC_RETRY_HDR 48
%define SC_LINE_SB 56
%define SC_ERR_SB 80
%define SC_OUT_SB 104
%define SC_USAGE_SB 128
%define SC_PEND_FIN 152
%define SC_CT_BUF 184
%define SC_MODEL_BUF 312
%define SC_TOOL_SLOTS 568
%define SC_TOOL_STRIDE 184
%define SC_CLIENT_CLOSED 6456
%define SC_REQ_EST_TOK 6460
%define SC_OUT_BYTES 6464
%define SC_SIZE 6480
; stream_ctx *sc_create(int client_fd, int is_openai, const char *clean_path, const char *model_name)
sc_create:
push rbx
push rbp
push r12
push r13
sub rsp, 8
mov ebx, edi
mov ebp, esi
mov r12, rdx
mov r13, rcx
mov edi, SC_SIZE
call malloc wrt ..plt
test rax, rax
jz .done
mov [rsp], rax
mov rdi, rax
xor esi, esi
mov edx, SC_SIZE
call memset wrt ..plt
mov rax, [rsp]
mov [rax+SC_CLIENT_FD], ebx
mov [rax+SC_IS_OAI], ebp
lea rdi, [rax+SC_LINE_SB]
mov esi, 2048
call sb_init
mov rax, [rsp]
lea rdi, [rax+SC_ERR_SB]
mov esi, 512
call sb_init
mov rax, [rsp]
lea rdi, [rax+SC_OUT_SB]
mov esi, 2048
call sb_init
mov rax, [rsp]
lea rdi, [rax+SC_USAGE_SB]
mov esi, 256
call sb_init
mov rax, [rsp]
lea rdi, [rax+SC_MODEL_BUF]
mov rsi, r13
mov edx, 256
call p_copy_str
; set default is_sse hint from clean_path alt=sse
mov rdi, r12
lea rsi, [rel s_alt_sse]
call cstr_contains_ci
mov rcx, [rsp]
mov [rcx+SC_IS_SSE], eax
; init 32 tool slots
xor ebx, ebx
.ts_init:
cmp ebx, 32
jae .ret_sc
imul rdx, rbx, SC_TOOL_STRIDE
add rdx, [rsp]
add rdx, SC_TOOL_SLOTS
lea rdi, [rdx+128]
mov esi, 128
call sb_init
imul rdx, rbx, SC_TOOL_STRIDE
add rdx, [rsp]
add rdx, SC_TOOL_SLOTS
lea rdi, [rdx+152]
mov esi, 256
call sb_init
inc ebx
jmp .ts_init
.ret_sc:
mov rax, [rsp]
.done:
add rsp, 8
pop r13
pop r12
pop rbp
pop rbx
ret
sc_destroy:
push rbx
push r12
sub rsp, 8
mov rbx, rdi
test rbx, rbx
jz .done
lea rdi, [rbx+SC_LINE_SB]
call sb_free
lea rdi, [rbx+SC_ERR_SB]
call sb_free
lea rdi, [rbx+SC_OUT_SB]
call sb_free
lea rdi, [rbx+SC_USAGE_SB]
call sb_free
xor r12d, r12d
.ts_free:
cmp r12d, 32
jae .free_self
imul rcx, r12, SC_TOOL_STRIDE
lea rax, [rbx+SC_TOOL_SLOTS+rcx]
lea rdi, [rax+128]
call sb_free
imul rcx, r12, SC_TOOL_STRIDE
lea rax, [rbx+SC_TOOL_SLOTS+rcx]
lea rdi, [rax+152]
call sb_free
inc r12d
jmp .ts_free
.free_self:
mov rdi, rbx
call free wrt ..plt
.done:
add rsp, 8
pop r12
pop rbx
ret
; size_t sc_header_cb(char *ptr, size_t size, size_t nmemb, void *userdata)
sc_header_cb:
push rbx
push rbp
push r12
push r13
sub rsp, 536
; [0..511]=line, [512..527]=val
mov rbx, rsi
imul rbx, rdx
mov r12, rcx
mov rcx, rbx
cmp rcx, 511
jbe .cp
mov rcx, 511
.cp:
mov r13, rcx
mov rsi, rdi
lea rdi, [rsp]
mov rdx, r13
call memcpy wrt ..plt
mov byte [rsp+r13], 0
lea rdi, [rsp]
call cstr_trim_inplace
; parse "HTTP/" status line
lea rdi, [rsp]
lea rsi, [rel s_http_upper]
call cstr_istarts_with
test eax, eax
jz .chk_ra
lea rcx, [rsp]
.find_sp:
mov al, [rcx]
test al, al
jz .done
cmp al, ' '
je .got_sp
inc rcx
jmp .find_sp
.got_sp:
inc rcx
; parse 3-digit integer
xor edx, edx
.dloop:
movzx eax, byte [rcx]
cmp al, '0'
jb .store_st
cmp al, '9'
ja .store_st
imul edx, edx, 10
sub al, '0'
add edx, eax
inc rcx
jmp .dloop
.store_st:
mov [r12+SC_STATUS], rdx
jmp .done
.chk_ra:
lea rdi, [rsp]
lea rsi, [rel s_hdr_retry_after]
call cstr_istarts_with
test eax, eax
jz .chk_ct
lea rdi, [rsp+12]
call cstr_trim_inplace
lea rdi, [rsp+12]
lea rsi, [rsp+512]
call parse_i64_strict
test eax, eax
jz .done
mov rax, [rsp+512]
cmp rax, 120
jle .ra_min
mov eax, 120
.ra_min:
test rax, rax
jns .ra_st
xor eax, eax
.ra_st:
mov [r12+SC_RETRY_HDR], rax
jmp .done
.chk_ct:
lea rdi, [rsp]
lea rsi, [rel s_hdr_ct_pfx]
call cstr_istarts_with
test eax, eax
jz .done
lea rdi, [rsp+13]
call cstr_trim_inplace
lea rdi, [r12+SC_CT_BUF]
lea rsi, [rsp+13]
mov edx, 128
call p_copy_str
.done:
mov rax, rbx
add rsp, 536
pop r13
pop r12
pop rbp
pop rbx
ret
section .rodata
s_http_upper: db "HTTP/", 0
section .text
; void sc_emit_gemini_event(stream_ctx *sc, const jval_t *ev_obj)
sc_emit_gemini_event:
push rbx
push r12
sub rsp, 8
mov rbx, rdi
mov r12, rsi
lea rdi, [rbx+SC_OUT_SB]
call sb_reset
lea rdi, [rbx+SC_OUT_SB]
lea rsi, [rel s_sse_pre]
call sb_append_cstr
mov rdi, r12
lea rsi, [rbx+SC_OUT_SB]
xor edx, edx
call json_write
lea rdi, [rbx+SC_OUT_SB]
lea rsi, [rel s_sse_post]
call sb_append_cstr
mov edi, [rbx+SC_CLIENT_FD]
mov rsi, [rbx+SC_OUT_SB+SB_DATA]
mov rdx, [rbx+SC_OUT_SB+SB_LEN]
call send_http_chunk
test eax, eax
jnz .emit_ok
mov dword [rbx+SC_CLIENT_CLOSED], 1
.emit_ok:
add rsp, 8
pop r12
pop rbx
ret
; jval_t *sc_build_pending_tool_parts(stream_ctx *sc, arena_t *a)
sc_build_pending_tool_parts:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 8
mov rbx, rdi
mov r12, rsi
mov rdi, r12
call json_new_arr
mov r13, rax
xor r14d, r14d
.loop:
cmp r14d, 32
jae .done
imul rcx, r14, SC_TOOL_STRIDE
lea r15, [rbx+SC_TOOL_SLOTS+rcx]
cmp dword [r15+176], 0
je .next
mov rdi, [r15+128+SB_DATA]
test rdi, rdi
jz .clear_slot
call cstr_trim_inplace
mov rdi, [r15+128+SB_DATA]
cmp byte [rdi], 0
je .clear_slot
mov rdi, r12
call json_new_obj
mov rbp, rax
mov rdi, r12
mov rsi, rbp
lea rdx, [rel k_name]
mov rcx, [r15+128+SB_DATA]
call json_obj_set_str
mov rdi, r12
mov rsi, [r15+152+SB_DATA]
call parse_tool_arguments
mov rdi, r12
mov rsi, rbp
lea rdx, [rel k_args]
mov rcx, rax
call json_obj_set
cmp byte [r15], 0
je .wrap
mov rdi, r12
mov rsi, rbp
lea rdx, [rel k_id]
mov rcx, r15
call json_obj_set_str
.wrap:
mov rdi, r12
call json_new_obj
mov r8, rax
mov rdi, r12
mov rsi, r8
lea rdx, [rel k_fnCall]
mov rcx, rbp
push r8
sub rsp, 8
call json_obj_set
add rsp, 8
pop r8
mov rdi, r12
mov rsi, r13
mov rdx, r8
call json_arr_append
.clear_slot:
mov dword [r15+176], 0
mov byte [r15], 0
lea rdi, [r15+128]
call sb_reset
lea rdi, [r15+152]
call sb_reset
.next:
inc r14d
jmp .loop
.done:
mov rax, r13
add rsp, 8
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; void sc_emit_terminal_event(stream_ctx *sc)
sc_emit_terminal_event:
push rbx
push rbp
push r12
push r13
push r14
sub rsp, 32
; [0..31]=arena
mov rbx, rdi
cmp dword [rbx+SC_FINAL_EMIT], 0
jne .done
mov rdi, rsp
call arena_init
mov rdi, rbx
mov rsi, rsp
call sc_build_pending_tool_parts
mov r12, rax
cmp qword [r12+JVAL_COUNT], 0
jg .mk_cand
cmp dword [rbx+SC_EMIT_ANY], 0
jne .mk_cand
mov rdi, rsp
call json_new_obj
mov r13, rax
mov rdi, rsp
mov rsi, r13
lea rdx, [rel k_text]
lea rcx, [rel s_empty]
call json_obj_set_str
mov rdi, rsp
mov rsi, r12
mov rdx, r13
call json_arr_append
.mk_cand:
mov rdi, rsp
call json_new_obj
mov rbp, rax
mov rdi, rsp
mov rsi, rbp
lea rdx, [rel k_role]
lea rcx, [rel k_model]
call json_obj_set_str
mov rdi, rsp
mov rsi, rbp
lea rdx, [rel k_parts]
mov rcx, r12
call json_obj_set
mov rdi, rsp
call json_new_obj
mov r13, rax
mov rdi, rsp
mov rsi, r13
lea rdx, [rel k_content]
mov rcx, rbp
call json_obj_set
lea rcx, [rbx+SC_PEND_FIN]
cmp byte [rcx], 0
jne .fin_ok
lea rcx, [rel k_STOP]
.fin_ok:
mov rdi, rsp
mov rsi, r13
lea rdx, [rel k_finishReason]
call json_obj_set_str
mov rdi, rsp
mov rsi, r13
lea rdx, [rel k_index]
xor ecx, ecx
call json_obj_set_int
mov rdi, rsp
call json_new_arr
mov r12, rax
mov rdi, rsp
mov rsi, r12
mov rdx, r13
call json_arr_append
mov rdi, rsp
call json_new_obj
mov rbp, rax
mov rdi, rsp
mov rsi, rbp
lea rdx, [rel k_candidates]
mov rcx, r12
call json_obj_set
; attach last usageMetadata if captured, or synthesize fallback estimate
cmp qword [rbx+SC_USAGE_SB+SB_LEN], 0
jg .parse_usg_meta
mov eax, [rbx+SC_REQ_EST_TOK]
cmp eax, 1
jae .est_p_ok
mov eax, 1
.est_p_ok:
mov r12d, eax
mov rax, [rbx+SC_OUT_BYTES]
shr rax, 2
cmp rax, 1
jae .est_c_ok
mov eax, 1
.est_c_ok:
mov r13, rax
mov rdi, rsp
call json_new_obj
mov r14, rax
mov rdi, rsp
mov rsi, r14
lea rdx, [rel k_g_pTok]
mov ecx, r12d
call json_obj_set_int
mov rdi, rsp
mov rsi, r14
lea rdx, [rel k_g_cTok]
mov ecx, r13d
call json_obj_set_int
lea rcx, [r12+r13]
mov rdi, rsp
mov rsi, r14
lea rdx, [rel k_g_tTok]
call json_obj_set_int
mov rdi, r14
lea rsi, [rbx+SC_USAGE_SB]
xor edx, edx
call json_write
mov rdi, rsp
mov rsi, rbp
lea rdx, [rel k_usageMeta]
mov rcx, r14
call json_obj_set
jmp .emit
.parse_usg_meta:
mov rdi, rsp
mov rsi, [rbx+SC_USAGE_SB+SB_DATA]
mov rdx, [rbx+SC_USAGE_SB+SB_LEN]
call json_parse
test rax, rax
jz .emit
mov rdi, rsp
mov rsi, rbp
lea rdx, [rel k_usageMeta]
mov rcx, rax
call json_obj_set
.emit:
mov rdi, rbx
mov rsi, rbp
call sc_emit_gemini_event
mov dword [rbx+SC_FINAL_EMIT], 1
mov dword [rbx+SC_EMIT_ANY], 1
mov rdi, rsp
call arena_destroy
.done:
add rsp, 32
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; void sc_process_line(stream_ctx *sc, char *line, size_t len)
sc_process_line:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 56
; [0..31]=arena, [32]=raw_len, [40]=chunk_obj, [48]=choice
mov rbx, rdi
mov r12, rsi
mov [rsp+32], rdx
cmp dword [rbx+SC_IS_OAI], 0
je .passthrough_sse
; trim CR/LF/whitespace
mov rdi, r12
call cstr_trim_inplace
cmp byte [r12], 0
je .done
mov rdi, r12
lea rsi, [rel s_data_pfx]
call cstr_starts_with
test eax, eax
jnz .oai_data
inc dword [rbx+SC_FILT_CNT]
jmp .done
.oai_data:
add r12, 5
mov rdi, r12
call cstr_trim_inplace
cmp byte [r12], 0
je .done
mov rdi, r12
lea rsi, [rel s_done_tok]
call strcmp wrt ..plt
test eax, eax
jnz .oai_parse_chunk
mov dword [rbx+SC_UP_COMP], 1
mov rdi, rbx
call sc_emit_terminal_event
jmp .done
.oai_parse_chunk:
mov rdi, rsp
call arena_init
mov rdi, r12
call strlen wrt ..plt
mov rdi, rsp
mov rsi, r12
mov rdx, rax
call json_parse
test rax, rax
jz .free_a
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .free_a
mov [rsp+40], rax
mov rdi, rax
lea rsi, [rel k_usage]
call json_obj_get
test rax, rax
jz .chk_choices
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .chk_choices
mov rdi, rsp
mov rsi, rax
call convert_openai_usage_to_gemini
test rax, rax
jz .chk_choices
mov r13, rax
lea rdi, [rbx+SC_USAGE_SB]
call sb_reset
mov rdi, r13
lea rsi, [rbx+SC_USAGE_SB]
xor edx, edx
call json_write
.chk_choices:
mov rdi, [rsp+40]
lea rsi, [rel k_choices]
call json_obj_get
test rax, rax
jz .free_a
cmp qword [rax+JVAL_TYPE], J_ARR
jne .free_a
mov rcx, [rax+JVAL_VAL]
test rcx, rcx
jz .free_a
mov r13, [rcx+JELEM_VAL]
cmp qword [r13+JVAL_TYPE], J_OBJ
jne .free_a
mov [rsp+48], r13
mov rdi, r13
lea rsi, [rel k_delta]
call json_obj_get
mov r14, rax
mov rdi, rsp
call json_new_arr
mov r15, rax
test r14, r14
jz .chk_finish
cmp qword [r14+JVAL_TYPE], J_OBJ
jne .chk_finish
; reasoning_content / reasoning
mov rdi, r14
lea rsi, [rel k_reas_content]
lea rdx, [rel s_empty]
call json_obj_get_str
cmp byte [rax], 0
jne .add_reas
mov rdi, r14
lea rsi, [rel k_reasoning]
lea rdx, [rel s_empty]
call json_obj_get_str
cmp byte [rax], 0
je .chk_content
.add_reas:
mov rbp, rax
mov rdi, rsp
call json_new_obj
mov r12, rax
mov rdi, rsp
mov rsi, r12
lea rdx, [rel k_text]
mov rcx, rbp
call json_obj_set_str
mov rdi, rsp
mov rsi, r12
lea rdx, [rel k_thought]
mov ecx, 1
call json_obj_set_bool
mov rdi, rsp
mov rsi, r15
mov rdx, r12
call json_arr_append
.chk_content:
mov rdi, r14
lea rsi, [rel k_content]
lea rdx, [rel s_empty]
call json_obj_get_str
cmp byte [rax], 0
je .chk_tc
mov rbp, rax
mov rdi, rsp
call json_new_obj
mov r12, rax
mov rdi, rsp
mov rsi, r12
lea rdx, [rel k_text]
mov rcx, rbp
call json_obj_set_str
mov rdi, rbp
call strlen wrt ..plt
add [rbx+SC_OUT_BYTES], rax
mov rdi, rsp
mov rsi, r15
mov rdx, r12
call json_arr_append
.chk_tc:
mov rdi, r14
lea rsi, [rel k_tool_calls]
call json_obj_get
test rax, rax
jz .emit_out_parts
cmp qword [rax+JVAL_TYPE], J_ARR
jne .emit_out_parts
mov r14, [rax+JVAL_VAL]
.tc_loop:
test r14, r14
jz .emit_out_parts
mov rbp, [r14+JELEM_VAL]
cmp qword [rbp+JVAL_TYPE], J_OBJ
jne .tc_next
mov rdi, rbp
lea rsi, [rel k_index]
xor edx, edx
call json_obj_get_int
test rax, rax
jns .idx_ok
xor eax, eax
.idx_ok:
cmp rax, 31
jbe .idx_cap
mov eax, 31
.idx_cap:
imul rcx, rax, SC_TOOL_STRIDE
lea r12, [rbx+SC_TOOL_SLOTS+rcx]
mov dword [r12+176], 1
mov rdi, rbp
lea rsi, [rel k_id]
lea rdx, [rel s_empty]
call json_obj_get_str
cmp byte [rax], 0
je .tc_fn
mov rdi, r12
mov rsi, rax
mov edx, 128
call p_copy_str
.tc_fn:
mov rdi, rbp
lea rsi, [rel k_function]
call json_obj_get
test rax, rax
jz .tc_next
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .tc_next
mov rbp, rax
mov rdi, rbp
lea rsi, [rel k_name]
lea rdx, [rel s_empty]
call json_obj_get_str
cmp byte [rax], 0
je .tc_args
lea rdi, [r12+128]
mov rsi, rax
call sb_append_cstr
.tc_args:
mov rdi, rbp
lea rsi, [rel k_arguments]
lea rdx, [rel s_empty]
call json_obj_get_str
cmp byte [rax], 0
je .tc_next
lea rdi, [r12+152]
mov rsi, rax
call sb_append_cstr
.tc_next:
mov r14, [r14+JELEM_NEXT]
jmp .tc_loop
.emit_out_parts:
cmp qword [r15+JVAL_COUNT], 0
jle .chk_finish
mov dword [rbx+SC_EMIT_ANY], 1
mov rdi, rsp
call json_new_obj
mov rbp, rax
mov rdi, rsp
mov rsi, rbp
lea rdx, [rel k_role]
lea rcx, [rel k_model]
call json_obj_set_str
mov rdi, rsp
mov rsi, rbp
lea rdx, [rel k_parts]
mov rcx, r15
call json_obj_set
mov rdi, rsp
call json_new_obj
mov r12, rax
mov rdi, rsp
mov rsi, r12
lea rdx, [rel k_content]
mov rcx, rbp
call json_obj_set
mov rdi, rsp
mov rsi, r12
lea rdx, [rel k_index]
xor ecx, ecx
call json_obj_set_int
mov rdi, rsp
call json_new_arr
mov r13, rax
mov rdi, rsp
mov rsi, r13
mov rdx, r12
call json_arr_append
mov rdi, rsp
call json_new_obj
mov rbp, rax
mov rdi, rsp
mov rsi, rbp
lea rdx, [rel k_candidates]
mov rcx, r13
call json_obj_set
mov rdi, rbx
mov rsi, rbp
call sc_emit_gemini_event
.chk_finish:
mov r13, [rsp+48]
mov rdi, r13
lea rsi, [rel k_finish_reason]
lea rdx, [rel s_empty]
call json_obj_get_str
cmp byte [rax], 0
je .free_a
mov rdi, rax
call map_openai_finish_reason
lea rdi, [rbx+SC_PEND_FIN]
mov rsi, rax
mov edx, 32
call p_copy_str
mov dword [rbx+SC_UP_COMP], 1
mov rdi, rbx
mov rsi, rsp
call sc_build_pending_tool_parts
mov r15, rax
cmp qword [r15+JVAL_COUNT], 0
jle .free_a
mov dword [rbx+SC_EMIT_ANY], 1
mov rdi, rsp
call json_new_obj
mov rbp, rax
mov rdi, rsp
mov rsi, rbp
lea rdx, [rel k_role]
lea rcx, [rel k_model]
call json_obj_set_str
mov rdi, rsp
mov rsi, rbp
lea rdx, [rel k_parts]
mov rcx, r15
call json_obj_set
mov rdi, rsp
call json_new_obj
mov r12, rax
mov rdi, rsp
mov rsi, r12
lea rdx, [rel k_content]
mov rcx, rbp
call json_obj_set
mov rdi, rsp
mov rsi, r12
lea rdx, [rel k_index]
xor ecx, ecx
call json_obj_set_int
mov rdi, rsp
call json_new_arr
mov r13, rax
mov rdi, rsp
mov rsi, r13
mov rdx, r12
call json_arr_append
mov rdi, rsp
call json_new_obj
mov rbp, rax
mov rdi, rsp
mov rsi, rbp
lea rdx, [rel k_candidates]
mov rcx, r13
call json_obj_set
mov rdi, rbx
mov rsi, rbp
call sc_emit_gemini_event
.free_a:
mov rdi, rsp
call arena_destroy
jmp .done
.passthrough_sse:
; trim whitespace copy to check content, preserve original line + '\n' in chunk
mov rdi, r12
call cstr_dup
mov r13, rax
mov rdi, r13
call cstr_trim_inplace
cmp byte [r13], 0
jne .pt_nonempty
mov rdi, r13
call free wrt ..plt
cmp dword [rbx+SC_PEND_EV], 0
je .done
mov dword [rbx+SC_PEND_EV], 0
mov dword [rbx+SC_PT_COMP], 1
jmp .pt_emit_raw
.pt_nonempty:
mov rdi, r13
lea rsi, [rel s_data_pfx]
call cstr_starts_with
test eax, eax
jnz .pt_data
mov rdi, r13
call free wrt ..plt
inc dword [rbx+SC_FILT_CNT]
jmp .done
.pt_data:
lea r14, [r13+5]
mov rdi, r14
call cstr_trim_inplace
cmp byte [r14], 0
je .pt_skip_done
mov rdi, r14
lea rsi, [rel s_done_tok]
call strcmp wrt ..plt
test eax, eax
jnz .pt_peek_usage
.pt_skip_done:
mov rdi, r13
call free wrt ..plt
inc dword [rbx+SC_FILT_CNT]
jmp .done
.pt_peek_usage:
mov dword [rbx+SC_PEND_EV], 1
mov rdi, rsp
call arena_init
mov rdi, r14
call strlen wrt ..plt
mov rdi, rsp
mov rsi, r14
mov rdx, rax
call json_parse
test rax, rax
jz .pt_free_a
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .pt_free_a
mov rdi, rax
lea rsi, [rel k_usageMeta]
call json_obj_get
test rax, rax
jz .pt_free_a
mov r15, rax
lea rdi, [rbx+SC_USAGE_SB]
call sb_reset
mov rdi, r15
lea rsi, [rbx+SC_USAGE_SB]
xor edx, edx
call json_write
.pt_free_a:
mov rdi, rsp
call arena_destroy
mov rdi, r13
call free wrt ..plt
.pt_emit_raw:
lea rdi, [rbx+SC_OUT_SB]
call sb_reset
lea rdi, [rbx+SC_OUT_SB]
mov rsi, r12
mov rdx, [rsp+32]
call sb_append
mov rax, [rsp+32]
test rax, rax
jz .pt_nl
cmp byte [r12+rax-1], 10
je .pt_send
.pt_nl:
lea rdi, [rbx+SC_OUT_SB]
mov esi, 10
call sb_append_char
.pt_send:
mov edi, [rbx+SC_CLIENT_FD]
mov rsi, [rbx+SC_OUT_SB+SB_DATA]
mov rdx, [rbx+SC_OUT_SB+SB_LEN]
call send_http_chunk
.done:
add rsp, 56
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; size_t sc_write_cb(char *ptr, size_t size, size_t nmemb, void *userdata)
sc_write_cb:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 552
; [0..511]=hdr_buf, [512]=nbytes
cmp dword [rcx+SC_CLIENT_CLOSED], 0
jne .abort
mov rbx, rsi
imul rbx, rdx
mov [rsp+512], rbx
mov r12, rdi
mov r13, rcx
mov rax, [r13+SC_STATUS]
cmp rax, 400
jge .err_body
test rax, rax
jz .err_body
; status < 400: ensure headers sent once
cmp dword [r13+SC_HDR_SENT], 0
jne .body_ready
mov dword [r13+SC_HDR_SENT], 1
cmp dword [r13+SC_IS_OAI], 0
je .chk_pt_ct
lea r14, [rel s_ct_sse_utf8]
jmp .send_hdrs
.chk_pt_ct:
lea r14, [r13+SC_CT_BUF]
cmp byte [r14], 0
jne .chk_ct_sse
lea r14, [rel s_ct_sse_utf8]
.chk_ct_sse:
mov rdi, r14
lea rsi, [rel s_text_sse]
call cstr_contains_ci
test eax, eax
jz .chk_json_ct
mov dword [r13+SC_IS_SSE], 1
jmp .send_hdrs
.chk_json_ct:
mov rdi, r14
lea rsi, [rel s_app_json]
call cstr_contains_ci
test eax, eax
jz .send_hdrs
mov dword [r13+SC_IS_SSE], 0
.send_hdrs:
lea rdi, [rsp]
mov esi, 512
lea rdx, [rel s_fmt_http_sse_hdr]
mov rcx, [r13+SC_STATUS]
mov r8, r14
xor eax, eax
call snprintf wrt ..plt
mov edi, [r13+SC_CLIENT_FD]
lea rsi, [rsp]
mov rdx, rax
call send_all
test eax, eax
jz .abort
.body_ready:
cmp dword [r13+SC_IS_OAI], 0
jne .line_mode
cmp dword [r13+SC_IS_SSE], 0
jne .line_mode
; raw non-SSE stream chunk
mov edi, [r13+SC_CLIENT_FD]
mov rsi, r12
mov rdx, rbx
call send_http_chunk
test eax, eax
jz .abort
jmp .ok_ret
.line_mode:
lea rdi, [r13+SC_LINE_SB]
mov rsi, r12
mov rdx, rbx
call sb_append
.next_line:
mov r14, [r13+SC_LINE_SB+SB_DATA]
mov r15, [r13+SC_LINE_SB+SB_LEN]
xor ecx, ecx
.find_nl:
cmp rcx, r15
jae .ok_ret
cmp byte [r14+rcx], 10
je .got_nl
inc rcx
jmp .find_nl
.got_nl:
; line = r14..r14+rcx+1 -> copy cleanly via cstr_ndup
lea rbp, [rcx+1]
mov rdi, r14
mov rsi, rbp
call cstr_ndup
test rax, rax
jz .abort
mov [rsp+520], rax
; shift remaining bytes in line_sb
mov rdx, r15
sub rdx, rbp
test rdx, rdx
jz .zero_sb
mov rdi, r14
lea rsi, [r14+rbp]
mov [rsp+528], rdx
call memmove wrt ..plt
mov rdx, [rsp+528]
.zero_sb:
mov [r13+SC_LINE_SB+SB_LEN], rdx
mov byte [r14+rdx], 0
mov rdi, r13
mov rsi, [rsp+520]
mov rdx, rbp
call sc_process_line
mov rdi, [rsp+520]
call free wrt ..plt
jmp .next_line
.err_body:
lea rdi, [r13+SC_ERR_SB]
mov rsi, r12
mov rdx, rbx
call sb_append
.ok_ret:
mov rax, [rsp+512]
jmp .done
.abort:
xor eax, eax
.done:
add rsp, 552
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; int send_single_attempt(...)
; args: rdi=arena, rsi=upstream_url, rdx=model_name, rcx=bearer_key, r8=req_payload, r9=protocol
; stack (+48): [rsp+48]=is_stream, [56]=clean_path, [64]=strip_depth, [72]=client_fd,
; [80]=out_status, [88]=out_retry_after, [96]=out_err_buf, [104]=out_err_len, [112]=out_body_sb, [120]=out_streamed_flag
send_single_attempt:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 920
; P=6(48)+F=920+8=976 -> stack args at [rsp+976 + 0..72]
; [0..23]=body_sb, [24..55]=arena_inner, [56..311]=hdrs(32*8=256B), [312..823]=err_lower_buf(512B),
; [824..887]=auth_hdr_buf(64? make 824..919? wait API keys can be >64B -> use arena_alloc for auth headers!)
; [824]=url, [832]=model, [840]=bearer, [848]=req_payload, [856]=protocol, [864]=hdr_cnt, [872]=sc_ptr, [880]=curl_rc, [888]=retryable
mov [rsp+824], rsi
mov [rsp+832], rdx
mov [rsp+840], rcx
mov [rsp+848], r8
mov [rsp+856], r9
mov rbx, rdi
mov rdi, rdx
mov rsi, [rel g_min_int_ms]
call pace_model_request
lea rdi, [rsp]
mov esi, 4096
call sb_init
mov rdi, [rsp+848]
mov rsi, rsp
xor edx, edx
call json_write
; build headers list into [rsp+56]
xor r12d, r12d
lea rax, [rel s_hdr_ct_json]
mov [rsp+56+r12*8], rax
inc r12
lea rax, [rel s_hdr_acc_json]
cmp dword [rsp+976], 0
je .acc_ok
lea rax, [rel s_hdr_acc_sse]
.acc_ok:
mov [rsp+56+r12*8], rax
inc r12
lea rax, [rel s_hdr_ae_id]
mov [rsp+56+r12*8], rax
inc r12
lea rax, [rel s_hdr_ua]
mov [rsp+56+r12*8], rax
inc r12
lea rax, [rel s_hdr_conn_ka]
mov [rsp+56+r12*8], rax
inc r12
; extra_headers
mov rax, [rel g_extra_hdrs]
test rax, rax
jz .do_auth_hdr
mov r13, [rax+JVAL_VAL]
.eh_loop:
test r13, r13
jz .do_auth_hdr
cmp r12, 29
jae .do_auth_hdr
mov rcx, [r13+JKV_VAL]
cmp qword [rcx+JVAL_TYPE], J_STR
jne .eh_n
mov rdi, [r13+JKV_KEY]
call strlen wrt ..plt
mov r14, rax
mov rcx, [r13+JKV_VAL]
mov rdi, [rcx+JVAL_VAL]
call strlen wrt ..plt
lea rbp, [r14+rax+8]
mov rsi, rbp
mov rdi, rbx
call arena_alloc
mov r15, rax
mov rdi, r15
mov rsi, rbp
lea rdx, [rel s_fmt_kv_h]
mov rcx, [r13+JKV_KEY]
mov r9, [r13+JKV_VAL]
mov r8, [r9+JVAL_VAL]
xor eax, eax
call snprintf wrt ..plt
mov [rsp+56+r12*8], r15
inc r12
.eh_n:
mov r13, [r13+JKV_NEXT]
jmp .eh_loop
.do_auth_hdr:
mov rdi, [rsp+840]
call strlen wrt ..plt
lea r15, [rax+256]
mov rsi, r15
mov rdi, rbx
call arena_alloc
mov r14, rax
mov rdi, [rsp+856]
lea rsi, [rel s_gemini]
call strcmp wrt ..plt
test eax, eax
jnz .norm_auth
lea rdi, [rel g_auth_hdr]
lea rsi, [rel s_auth_def]
call cstr_ieq
test eax, eax
jz .norm_auth
lea rdi, [rel g_upstream_base]
lea rsi, [rel s_googleapis_dom]
call cstr_contains_ci
test eax, eax
jz .norm_auth
mov rdi, r14
mov rsi, r15
lea rdx, [rel s_fmt_xgoog]
mov rcx, [rsp+840]
xor eax, eax
call snprintf wrt ..plt
jmp .push_auth
.norm_auth:
lea r9, [rel g_auth_hdr]
cmp byte [r9], 0
jne .ah_ok
lea r9, [rel s_auth_def]
.ah_ok:
mov rdi, r14
mov rsi, r15
lea rdx, [rel s_fmt_auth_h]
mov rcx, r9
lea r8, [rel g_auth_pfx]
mov r9, [rsp+840]
xor eax, eax
call snprintf wrt ..plt
.push_auth:
mov [rsp+56+r12*8], r14
inc r12
mov [rsp+864], r12
; branch on is_stream
cmp dword [rsp+976], 0
je .non_stream_req
; streaming attempt via http_stream_post
mov rdi, [rsp+856]
lea rsi, [rel s_openai]
call strcmp wrt ..plt
test eax, eax
sete al
movzx esi, al
mov edi, [rsp+976+24]
mov rdx, [rsp+976+8]
mov rcx, [rsp+832]
call sc_create
mov [rsp+872], rax
mov r15, rax
mov rax, [rsp+SB_LEN]
shr rax, 2
cmp rax, 1
jae .req_est_ok
mov eax, 1
.req_est_ok:
mov [r15+SC_REQ_EST_TOK], eax
mov qword [rsp+880], 0
push 0
lea rax, [r15+SC_RETRY_HDR]
push rax
lea rax, [r15+SC_STATUS]
push rax
lea rax, [rel sc_header_cb]
push rax
lea rax, [rel sc_write_cb]
push rax
push r15
mov rdi, [rsp+824+48]
lea rsi, [rsp+56+48]
mov rdx, [rsp+864+48]
mov rcx, [rsp+SB_DATA+48]
mov r8, [rsp+SB_LEN+48]
mov r9, [rel g_upstream_to]
call http_stream_post
add rsp, 48
mov [rsp+880], eax
; if headers_sent == 1 -> finish streaming cleanly and return success!
cmp dword [r15+SC_HDR_SENT], 0
je .stream_not_sent
; flush trailing line without \n
cmp qword [r15+SC_LINE_SB+SB_LEN], 0
jle .chk_eof_stream
mov rdi, r15
mov rsi, [r15+SC_LINE_SB+SB_DATA]
mov rdx, [r15+SC_LINE_SB+SB_LEN]
call sc_process_line
.chk_eof_stream:
cmp dword [r15+SC_IS_OAI], 0
je .chk_pt_eof
cmp dword [r15+SC_UP_COMP], 0
jne .emit_term_if_needed
cmp byte [r15+SC_PEND_FIN], 0
je .chk_oai_trunc
.emit_term_if_needed:
cmp dword [r15+SC_FINAL_EMIT], 0
jne .send_zero_chunk
mov rdi, r15
call sc_emit_terminal_event
jmp .send_zero_chunk
.chk_oai_trunc:
cmp dword [r15+SC_FINAL_EMIT], 0
jne .send_zero_chunk
cmp dword [rel g_strict_sse], 0
je .send_zero_chunk
mov rdi, rsp
add rdi, 24
call arena_init
lea rdi, [rsp+24]
call json_new_obj
mov r12, rax
lea rdi, [rsp+24]
mov rsi, r12
lea rdx, [rel k_code]
mov ecx, 502
call json_obj_set_int
lea rdi, [rsp+24]
mov rsi, r12
lea rdx, [rel k_status]
lea rcx, [rel k_UNAVAILABLE]
call json_obj_set_str
lea rdi, [rsp+24]
mov rsi, r12
lea rdx, [rel k_msg]
lea rcx, [rel s_err_trunc]
call json_obj_set_str
lea rdi, [rsp+24]
call json_new_obj
mov r13, rax
lea rdi, [rsp+24]
mov rsi, r13
lea rdx, [rel k_error]
mov rcx, r12
call json_obj_set
mov rdi, r15
mov rsi, r13
call sc_emit_gemini_event
lea rdi, [rsp+24]
call arena_destroy
lea rdi, [rel g_str_tr]
mov esi, 1
call stats_add
jmp .send_zero_chunk
.chk_pt_eof:
cmp dword [r15+SC_IS_SSE], 0
je .send_zero_chunk
cmp dword [r15+SC_PEND_EV], 0
je .chk_pt_trunc
mov edi, [r15+SC_CLIENT_FD]
lea rsi, [rel s_crlf]
mov edx, 2
call send_http_chunk
mov dword [r15+SC_PT_COMP], 1
.chk_pt_trunc:
cmp dword [r15+SC_PT_COMP], 0
jne .send_zero_chunk
cmp dword [rel g_strict_sse], 0
je .send_zero_chunk
lea rdi, [rsp+24]
call arena_init
lea rdi, [rsp+24]
call json_new_obj
mov r12, rax
lea rdi, [rsp+24]
mov rsi, r12
lea rdx, [rel k_code]
mov ecx, 502
call json_obj_set_int
lea rdi, [rsp+24]
mov rsi, r12
lea rdx, [rel k_status]
lea rcx, [rel k_UNAVAILABLE]
call json_obj_set_str
lea rdi, [rsp+24]
mov rsi, r12
lea rdx, [rel k_msg]
lea rcx, [rel s_err_trunc]
call json_obj_set_str
lea rdi, [rsp+24]
call json_new_obj
mov r13, rax
lea rdi, [rsp+24]
mov rsi, r13
lea rdx, [rel k_error]
mov rcx, r12
call json_obj_set
mov rdi, r15
mov rsi, r13
call sc_emit_gemini_event
lea rdi, [rsp+24]
call arena_destroy
lea rdi, [rel g_str_tr]
mov esi, 1
call stats_add
.send_zero_chunk:
mov edi, [r15+SC_CLIENT_FD]
lea rsi, [rel s_end_chunks]
mov edx, 5
call send_all
; update stats
cmp dword [r15+SC_IS_OAI], 0
je .skip_oai_st
lea rdi, [rel g_oai_tr]
mov esi, 1
call stats_add
.skip_oai_st:
mov esi, [r15+SC_FILT_CNT]
test esi, esi
jle .skip_flt_st
lea rdi, [rel g_sse_flt]
call stats_add
.skip_flt_st:
cmp qword [r15+SC_USAGE_SB+SB_LEN], 0
jle .skip_usg_st
lea rdi, [rsp+24]
call arena_init
lea rdi, [rsp+24]
mov rsi, [r15+SC_USAGE_SB+SB_DATA]
mov rdx, [r15+SC_USAGE_SB+SB_LEN]
call json_parse
test rax, rax
jz .usg_a_free
mov r12, rax
mov rdi, r12
lea rsi, [rel k_g_pTok]
xor edx, edx
call json_obj_get_int
mov r13, rax
mov rdi, r12
lea rsi, [rel k_g_cTok]
xor edx, edx
call json_obj_get_int
mov r14, rax
mov rdi, r12
lea rsi, [rel k_g_cchTok]
xor edx, edx
call json_obj_get_int
mov rcx, rax
mov rdi, [rsp+832]
mov rsi, r13
mov rdx, r14
call record_usage
.usg_a_free:
lea rdi, [rsp+24]
call arena_destroy
.skip_usg_st:
lea rdi, [rel g_req_ok]
mov esi, 1
call stats_add
mov rax, [rsp+976+72]
mov dword [rax], 1
mov rdi, r15
call sc_destroy
mov eax, 1
jmp .cleanup_body
.stream_not_sent:
; check curl error or http >= 400
mov r12, [r15+SC_STATUS]
mov r13, [r15+SC_RETRY_HDR]
mov r14, [r15+SC_ERR_SB+SB_DATA]
mov rbp, [r15+SC_ERR_SB+SB_LEN]
mov eax, [rsp+880]
test eax, eax
jz .handle_http_err
cmp eax, 28
jne .curl_conn_err
lea rdi, [rsp+312]
mov esi, 512
lea rdx, [rel s_err_to_fmt]
mov rcx, [rel g_upstream_to]
xor eax, eax
call snprintf wrt ..plt
mov r12d, 504
xor r13d, r13d
mov dword [rsp+888], 0
jmp .mk_err_json
.curl_conn_err:
lea rdi, [rsp+312]
mov esi, 512
lea rdx, [rel s_err_conn_fmt]
mov ecx, [rsp+880]
xor eax, eax
call snprintf wrt ..plt
mov r12d, 502
xor r13d, r13d
mov dword [rsp+888], 1
.mk_err_json:
lea rdi, [rsp+24]
call arena_init
lea rdi, [rsp+24]
call json_new_obj
mov r14, rax
lea rdi, [rsp+24]
mov rsi, r14
lea rdx, [rel k_msg]
lea rcx, [rsp+312]
call json_obj_set_str
lea rdi, [rsp+24]
call json_new_obj
mov rbp, rax
lea rdi, [rsp+24]
mov rsi, rbp
lea rdx, [rel k_error]
mov rcx, r14
call json_obj_set
mov rdi, [rsp+976+64]
call sb_reset
mov rdi, rbp
mov rsi, [rsp+976+64]
xor edx, edx
call json_write
lea rdi, [rsp+24]
call arena_destroy
mov rcx, [rsp+976+32]
mov [rcx], r12
mov rcx, [rsp+976+40]
mov [rcx], r13
mov rcx, [rsp+976+48]
mov rax, [rsp+976+64]
mov rdx, [rax+SB_DATA]
mov [rcx], rdx
mov rcx, [rsp+976+56]
mov rdx, [rax+SB_LEN]
mov [rcx], rdx
mov rdi, [rsp+872]
test rdi, rdi
jz .ret_fail_retry
call sc_destroy
.ret_fail_retry:
xor eax, eax
cmp dword [rsp+888], 0
je .cleanup_body
mov eax, -1
jmp .cleanup_body
.non_stream_req:
mov qword [rsp+872], 0
mov rdi, [rsp+976+64]
call sb_reset
mov qword [rsp+888], 0
; [rsp+896]=status, [rsp+904]=retry_after
mov qword [rsp+896], 0
mov qword [rsp+904], 0
mov rdi, [rsp+976+64]
push rdi
lea rax, [rsp+904+8]
push rax
lea rax, [rsp+896+16]
push rax
push qword [rel g_upstream_to]
lea rdi, [rel s_post_m]
mov rsi, [rsp+824+32]
lea rdx, [rsp+56+32]
mov rcx, [rsp+864+32]
mov r8, [rsp+SB_DATA+32]
mov r9, [rsp+SB_LEN+32]
call http_request_sync
add rsp, 32
mov [rsp+880], eax
test eax, eax
jz .ns_chk_st
cmp eax, 28
jne .curl_conn_err
lea rdi, [rsp+312]
mov esi, 512
lea rdx, [rel s_err_to_fmt]
mov rcx, [rel g_upstream_to]
xor eax, eax
call snprintf wrt ..plt
mov r12d, 504
xor r13d, r13d
mov dword [rsp+888], 0
jmp .mk_err_json
.ns_chk_st:
mov r12, [rsp+896]
mov r13, [rsp+904]
mov rax, [rsp+976+64]
mov r14, [rax+SB_DATA]
mov rbp, [rax+SB_LEN]
cmp r12, 400
jge .handle_http_err
mov rcx, [rsp+976+32]
mov [rcx], r12
mov eax, 1
jmp .cleanup_body
.handle_http_err:
; copy error body to out_body_sb if streaming stored it in sc->err_sb
cmp qword [rsp+872], 0
je .err_copied
mov rdi, [rsp+976+64]
call sb_reset
mov rdi, [rsp+976+64]
mov rsi, r14
mov rdx, rbp
call sb_append
mov rdi, [rsp+872]
call sc_destroy
mov qword [rsp+872], 0
.err_copied:
cmp r12, 400
jne .chk_retryable
; lowercase up to 511 bytes into rsp+312
mov rcx, rbp
cmp rcx, 511
jbe .cp_el
mov rcx, 511
.cp_el:
mov [rsp+888], rcx
lea rdi, [rsp+312]
mov rax, [rsp+976+64]
mov rsi, [rax+SB_DATA]
mov rdx, rcx
call memcpy wrt ..plt
mov rcx, [rsp+888]
mov byte [rsp+312+rcx], 0
lea rdi, [rsp+312]
call cstr_lower_inplace
mov rax, [rsp+976+16]
cmp rax, MAX_400_STRIP_DEPTH
jge .not_retryable_400
mov rdi, [rsp+856]
lea rsi, [rel s_openai]
call strcmp wrt ..plt
test eax, eax
jnz .gemini_400_strip
; 1) cache_control
lea rdi, [rsp+312]
lea rsi, [rel k_cache_ctrl]
call cstr_contains_ci
test eax, eax
jz .oai_400_opts
lea rax, [rsp+888]
mov rdi, rbx
mov rsi, [rsp+848]
mov rdx, rax
call strip_openai_cache_control
mov r12, rax
cmp dword [rsp+888], 0
je .oai_400_opts
lea rdi, [rel g_req_ret]
mov esi, 1
call stats_add
; recurse with strip_depth + 1
mov r13, [rsp+976+16]
inc r13
jmp .recurse_trimmed
.oai_400_opts:
lea r15, [rel optional_400_keys]
.opt_loop:
mov r14, [r15]
test r14, r14
jz .not_retryable_400
mov rdi, [rsp+848]
mov rsi, r14
call json_obj_get
test rax, rax
jz .opt_next
lea rdi, [rsp+312]
mov rsi, r14
call cstr_contains_ci
test eax, eax
jnz .opt_hit
mov rdi, r14
lea rsi, [rel k_reas_eff]
call strcmp wrt ..plt
test eax, eax
jnz .opt_next
lea rdi, [rsp+312]
lea rsi, [rel k_reasoning]
call cstr_contains_ci
test eax, eax
jz .opt_next
.opt_hit:
mov rdi, rbx
mov rsi, [rsp+848]
call json_deep_clone
mov r12, rax
mov rdi, r14
lea rsi, [rel k_reas_eff]
call strcmp wrt ..plt
test eax, eax
jnz .pop_opt
mov rdi, r12
lea rsi, [rel k_reas_eff]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
lea rsi, [rsp+312]
call next_lower_reasoning_effort
cmp byte [rax], 0
je .pop_opt
mov rdi, rbx
mov rsi, r12
lea rdx, [rel k_reas_eff]
mov rcx, rax
call json_obj_set_str
jmp .do_opt_rec
.pop_opt:
mov rdi, r12
mov rsi, r14
call json_obj_remove
.do_opt_rec:
lea rdi, [rel g_req_ret]
mov esi, 1
call stats_add
mov r13, [rsp+976+16]
inc r13
jmp .recurse_trimmed
.opt_next:
add r15, 8
jmp .opt_loop
.gemini_400_strip:
lea r15, [rel thinking_400_tokens]
xor ebp, ebp
.gt_loop:
mov rsi, [r15]
test rsi, rsi
jz .not_retryable_400
lea rdi, [rsp+312]
call cstr_contains_ci
test eax, eax
jnz .gt_hit
add r15, 8
jmp .gt_loop
.gt_hit:
mov rdi, rbx
mov rsi, [rsp+848]
call sanitize_cross_model_payload
mov r12, rax
mov rdi, r12
lea rsi, [rel k_genCfg]
call json_obj_get
test rax, rax
jz .not_retryable_400
mov rdi, rax
lea rsi, [rel k_thinkCfg]
call json_obj_remove
test eax, eax
jz .not_retryable_400
lea rdi, [rel g_req_ret]
mov esi, 1
call stats_add
mov r13, [rsp+976+16]
inc r13
.recurse_trimmed:
push qword [rsp+976+72]
push qword [rsp+976+64+8]
push qword [rsp+976+56+16]
push qword [rsp+976+48+24]
push qword [rsp+976+40+32]
push qword [rsp+976+32+40]
push qword [rsp+976+24+48]
push r13
push qword [rsp+976+8+64]
push qword [rsp+976+72]
mov rdi, rbx
mov rsi, [rsp+824+80]
mov rdx, [rsp+832+80]
mov rcx, [rsp+840+80]
mov r8, r12
mov r9, [rsp+856+80]
call send_single_attempt
add rsp, 80
jmp .cleanup_body
.not_retryable_400:
xor eax, eax
mov dword [rsp+888], 0
jmp .set_err_out
.chk_retryable:
xor eax, eax
cmp r12, 429
je .is_ret
cmp r12, 502
je .is_ret
cmp r12, 503
je .is_ret
cmp r12, 504
je .is_ret
jmp .not_ret
.is_ret:
mov eax, 1
.not_ret:
mov [rsp+888], eax
.set_err_out:
mov rcx, [rsp+976+32]
mov [rcx], r12
mov rcx, [rsp+976+40]
mov [rcx], r13
mov rax, [rsp+976+64]
mov rcx, [rsp+976+48]
mov rdx, [rax+SB_DATA]
mov [rcx], rdx
mov rcx, [rsp+976+56]
mov rdx, [rax+SB_LEN]
mov [rcx], rdx
xor eax, eax
cmp dword [rsp+888], 0
je .cleanup_body
mov eax, -1
.cleanup_body:
mov [rsp+888], eax
mov rdi, rsp
call sb_free
mov eax, [rsp+888]
add rsp, 920
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; int attempt_candidate(...)
; args: rdi=arena, rsi=clean_path, rdx=cand, rcx=prim, r8=prim_fam, r9=key
; stack (+48): [0]=gemini_payload, [8]=is_stream, [16]=client_fd, [24]=out_status, [32]=out_ra, [40]=out_err_ptr, [48]=out_err_len, [56]=out_body_sb, [64]=out_streamed, [72]=out_proto_ptr
attempt_candidate:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 120
; P=6(48)+F=120+8=176 -> stack args at [176..248]
; [0]=arena, [8]=clean_path, [16]=cand, [24]=prim, [32]=prim_fam, [40]=key, [48]=proto, [56]=up_url, [64]=req_payload
mov [rsp], rdi
mov [rsp+8], rsi
mov [rsp+16], rdx
mov [rsp+24], rcx
mov [rsp+32], r8
mov [rsp+40], r9
mov rdi, rdx
call resolve_upstream_protocol
mov [rsp+48], rax
mov rcx, [rsp+176+72]
mov [rcx], rax
mov rdi, rax
lea rsi, [rel s_openai]
call strcmp wrt ..plt
test eax, eax
jnz .gem_cand
; url = upstream_base + chat_path
mov rdi, [rsp]
mov esi, 1024
call arena_alloc
mov [rsp+56], rax
mov rdi, rax
mov esi, 1024
lea rdx, [rel s_fmt_2s]
lea rcx, [rel g_upstream_base]
lea r8, [rel g_chat_path]
xor eax, eax
call snprintf wrt ..plt
lea rcx, [rel g_cache_ret]
push rcx
mov eax, [rel g_prompt_cache]
push rax
lea rax, [rel g_provider_id]
push rax
lea rax, [rel g_reas_effort]
push rax
mov rdi, [rsp+32]
mov rsi, [rsp+176+32]
mov rdx, [rsp+16+32]
mov ecx, [rsp+176+8+32]
mov r8d, 1
mov r9, [rel g_max_output]
call gemini_to_openai_request
add rsp, 32
mov [rsp+64], rax
jmp .call_send
.gem_cand:
mov rbx, [rsp+8]
mov rdi, [rsp+16]
mov rsi, [rsp+24]
call strcmp wrt ..plt
test eax, eax
je .gem_same_p
; replace model in path
mov rdi, [rsp]
mov esi, 1024
call arena_alloc
mov rbx, rax
mov rdi, [rsp+8]
lea rsi, [rel s_empty]
; find suffix in clean_path
mov r12, [rsp+8]
add r12, 15
.g_suf:
mov al, [r12]
test al, al
jz .g_path_f
cmp al, ':'
je .g_path_f
cmp al, '?'
je .g_path_f
inc r12
jmp .g_suf
.g_path_f:
mov rdi, rbx
mov esi, 1024
lea rdx, [rel s_fmt_v1b]
mov rcx, [rsp+16]
mov r8, r12
xor eax, eax
call snprintf wrt ..plt
.gem_same_p:
mov rdi, [rsp]
mov esi, 1024
call arena_alloc
mov [rsp+56], rax
mov rdi, rax
mov esi, 1024
lea rdx, [rel s_fmt_2s]
lea rcx, [rel g_upstream_base]
mov r8, rbx
xor eax, eax
call snprintf wrt ..plt
mov rbp, [rsp+176]
mov rdi, [rsp+16]
mov rsi, [rsp+24]
call strcmp wrt ..plt
test eax, eax
je .gem_keep
mov rdi, [rsp+16]
call infer_family
mov rdi, rax
mov rsi, [rsp+32]
call strcmp wrt ..plt
test eax, eax
je .gem_keep
mov rdi, [rsp]
mov rsi, rbp
call sanitize_cross_model_payload
mov rbp, rax
.gem_keep:
mov [rsp+64], rbp
.call_send:
push qword [rsp+176+64]
push qword [rsp+176+56+8]
push qword [rsp+176+48+16]
push qword [rsp+176+40+24]
push qword [rsp+176+32+32]
push qword [rsp+176+24+40]
push qword [rsp+176+16+48]
push 0
push qword [rsp+8+64]
push qword [rsp+176+8+72]
mov rdi, [rsp+80]
mov rsi, [rsp+56+80]
mov rdx, [rsp+16+80]
mov rcx, [rsp+40+80]
mov r8, [rsp+64+80]
mov r9, [rsp+48+80]
call send_single_attempt
add rsp, 80
; return rax=1(ok) or 0(fail, retryable stored inside attempt_candidate? Wait return retryable via [out_ra] or rax=1 ok, 0=non-retryable, -1=retryable!)
; Let's check: wait send_single_attempt doesn't return retryable to attempt_candidate except we can put it in retryable out!
; Check: did send_single_attempt write out_status? Wait [rsp+888] wasn't exported! Export retryable via return value: 1=ok, -1=retryable fail, 0=non-retryable fail!
add rsp, 120
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
section .rodata
s_fmt_2s: db "%s%s", 0
section .text
; Wait: fix send_single_attempt return code so it returns 1=ok, -1=retryable fail, 0=non-retryable fail!
; (Will edit those 2 lines right after write_file OR check carefully in forward_with_resilience!)
; int forward_with_resilience(...)
; args: rdi=arena, rsi=clean_path, rdx=prim_model, rcx=key, r8=payload, r9=is_stream
; stack (+48): [0]=orig_model, [8]=client_fd, [16]=out_status, [24]=out_err_ptr, [32]=out_err_len, [40]=out_body_sb, [48]=out_served_model, [56]=scap, [64]=out_proto, [72]=out_streamed
forward_with_resilience:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 200
; P=6(48)+F=200+8=256 -> stack args at [256..328]
; [0]=arena, [8]=clean_path, [16]=prim_model, [24]=key, [32]=payload, [40]=is_stream,
; [48]=cands(J_ARR), [56]=ready_cands(J_ARR), [64]=prim_fam, [72]=last_status, [80]=last_err_ptr, [88]=last_err_len,
; [96]=last_model, [104]=last_proto, [112]=saw_retryable, [120]=last_ra, [128]=prim_cooling, [136]=waited_ms, [144]=budget_ms,
; [152..183]=reason_buf
mov [rsp], rdi
mov [rsp+8], rsi
mov [rsp+16], rdx
mov [rsp+24], rcx
mov [rsp+32], r8
mov [rsp+40], r9
mov qword [rsp+72], 502
mov qword [rsp+80], 0
mov qword [rsp+88], 0
mov [rsp+96], rdx
lea rax, [rel s_gemini]
mov [rsp+104], rax
mov qword [rsp+112], 0
mov qword [rsp+120], 0
mov rdi, [rsp]
mov rsi, rdx
mov rdx, [rsp+256]
call build_failover_candidates
mov [rsp+48], rax
cmp qword [rax+JVAL_COUNT], 0
jg .have_cands
; raw gemini forward without candidates
sub rsp, 16
mov rdi, [rsp+16]
mov esi, 1024
call arena_alloc
mov rbx, rax
mov rdi, rbx
mov esi, 1024
lea rdx, [rel s_fmt_2s]
lea rcx, [rel g_upstream_base]
mov r8, [rsp+8+16]
xor eax, eax
call snprintf wrt ..plt
add rsp, 16
mov rax, [rsp+256+64]
lea rcx, [rel s_gemini]
mov [rax], rcx
mov rax, [rsp+256+48]
mov byte [rax], 0
push qword [rsp+256+72]
push qword [rsp+256+40+8]
push qword [rsp+256+32+16]
push qword [rsp+256+24+24]
lea rax, [rsp+120+32]
push rax
lea rax, [rsp+72+40]
push rax
push qword [rsp+256+8+48]
push 0
push qword [rsp+8+64]
push qword [rsp+40+72]
mov rdi, [rsp+80]
mov rsi, rbx
lea rdx, [rel s_empty]
mov rcx, [rsp+24+80]
mov r8, [rsp+32+80]
lea r9, [rel s_gemini]
call send_single_attempt
add rsp, 80
cmp eax, 1
sete al
movzx edx, al
mov rax, [rsp+256+16]
mov rcx, [rsp+72]
mov [rax], rcx
mov rax, [rsp+256+24]
mov rcx, [rsp+80]
mov [rax], rcx
mov rax, [rsp+256+32]
mov rcx, [rsp+88]
mov [rax], rcx
mov eax, edx
jmp .done
.have_cands:
mov rdi, [rsp+16]
call infer_family
mov [rsp+64], rax
mov rdi, [rsp+16]
call resolve_upstream_protocol
mov [rsp+104], rax
; ready_cands
mov rdi, [rsp]
call json_new_arr
mov [rsp+56], rax
mov qword [rsp+128], 1
mov rax, [rsp+48]
mov r12, [rax+JVAL_VAL]
.rc_loop:
test r12, r12
jz .rc_done
mov r13, [r12+JELEM_VAL]
mov rdi, [r13+JVAL_VAL]
call get_cooldown_remaining_ms
test rax, rax
jg .rc_next
mov rdi, [rsp]
mov rsi, [rsp+56]
mov rdx, r13
call json_arr_append
mov rdi, [r13+JVAL_VAL]
mov rsi, [rsp+16]
call strcmp wrt ..plt
test eax, eax
jnz .rc_next
mov qword [rsp+128], 0
.rc_next:
mov r12, [r12+JELEM_NEXT]
jmp .rc_loop
.rc_done:
mov rax, [rsp+56]
mov r12, [rax+JVAL_VAL]
.cand_loop:
test r12, r12
jz .after_cands
mov r13, [r12+JELEM_VAL]
mov r14, [r13+JVAL_VAL]
lea rax, [rsp+104]
push rax
push qword [rsp+256+72+8]
push qword [rsp+256+40+16]
lea rax, [rsp+88+24]
push rax
lea rax, [rsp+80+32]
push rax
lea rax, [rsp+120+40]
push rax
lea rax, [rsp+72+48]
push rax
push qword [rsp+256+8+56]
push qword [rsp+40+64]
push qword [rsp+32+72]
mov rdi, [rsp+80]
mov rsi, [rsp+8+80]
mov rdx, r14
mov rcx, [rsp+16+80]
mov r8, [rsp+64+80]
mov r9, [rsp+24+80]
call attempt_candidate
add rsp, 80
cmp eax, 1
je .cand_success
mov [rsp+96], r14
test eax, eax
jz .non_ret_cand
mov qword [rsp+112], 1
mov rax, [rsp+72]
cmp rax, 429
jne .chk_multi_trans
mov rax, [rsp+120]
test rax, rax
jg .ra_set
mov rax, [rel g_cooldown_sec]
.ra_set:
cmp rax, 1
jge .ra_min
mov eax, 1
.ra_min:
cmp rax, 120
jle .ra_cap
mov eax, 120
.ra_cap:
imul rsi, rax, 1000
mov rdi, r14
call set_model_cooldown_ms
mov rax, [rsp+56]
cmp qword [rax+JVAL_COUNT], 1
jg .cand_next
jmp .after_cands
.chk_multi_trans:
mov rax, [rsp+56]
cmp qword [rax+JVAL_COUNT], 1
jle .after_cands
; sleep 1.5s and retry once
mov edi, 1500000
call usleep wrt ..plt
lea rdi, [rel g_req_ret]
mov esi, 1
call stats_add
lea rax, [rsp+104]
push rax
push qword [rsp+256+72+8]
push qword [rsp+256+40+16]
lea rax, [rsp+88+24]
push rax
lea rax, [rsp+80+32]
push rax
lea rax, [rsp+120+40]
push rax
lea rax, [rsp+72+48]
push rax
push qword [rsp+256+8+56]
push qword [rsp+40+64]
push qword [rsp+32+72]
mov rdi, [rsp+80]
mov rsi, [rsp+8+80]
mov rdx, r14
mov rcx, [rsp+16+80]
mov r8, [rsp+64+80]
mov r9, [rsp+24+80]
call attempt_candidate
add rsp, 80
cmp eax, 1
je .cand_success
mov [rsp+96], r14
test eax, eax
jz .cand_next
mov qword [rsp+112], 1
mov rax, [rsp+72]
cmp rax, 429
jne .cool_20
mov rax, [rsp+120]
test rax, rax
jg .ra2_ok
mov rax, [rel g_cooldown_sec]
.ra2_ok:
cmp rax, 120
jle .ra2_min
mov eax, 120
.ra2_min:
cmp rax, 1
jge .ra2_set
mov eax, 1
.ra2_set:
imul rsi, rax, 1000
jmp .do_set_c2
.cool_20:
mov rax, [rel g_cooldown_sec]
cmp rax, 20
jle .c20_ms
mov eax, 20
.c20_ms:
imul rsi, rax, 1000
.do_set_c2:
mov rdi, r14
call set_model_cooldown_ms
jmp .cand_next
.non_ret_cand:
mov rdi, r14
mov rsi, [rsp+16]
call strcmp wrt ..plt
test eax, eax
jz .fail_out
.cand_next:
mov r12, [r12+JELEM_NEXT]
jmp .cand_loop
.cand_success:
mov rdi, r14
call clear_model_cooldown
mov rdi, r14
mov rsi, [rsp+16]
call strcmp wrt ..plt
test eax, eax
je .set_suc_out
lea rdx, [rel s_pri_cool]
cmp qword [rsp+128], 0
jne .log_fo
lea rdi, [rsp+152]
mov esi, 32
lea rdx, [rel s_fmt_http_r]
mov rcx, [rsp+72]
xor eax, eax
call snprintf wrt ..plt
lea rdx, [rsp+152]
.log_fo:
mov rdi, [rsp+16]
mov rsi, r14
call record_failover_event
.set_suc_out:
mov rax, [rsp+256+16]
mov rcx, [rsp+72]
mov [rax], rcx
mov rdi, [rsp+256+48]
mov rsi, r14
mov rdx, [rsp+256+56]
call p_copy_str
mov rcx, [rsp+256+64]
mov rax, [rsp+104]
mov [rcx], rax
mov eax, 1
jmp .done
.after_cands:
cmp qword [rsp+112], 0
jne .backoff_phase
mov rax, [rsp+56]
cmp qword [rax+JVAL_COUNT], 0
jg .fail_out
.backoff_phase:
; wait_budget_ms = min(g_max_retry_wait, g_retry_dl) * 1000
mov rax, [rel g_max_retry_wait]
cmp rax, [rel g_retry_dl]
jle .wb_ok
mov rax, [rel g_retry_dl]
.wb_ok:
imul rax, rax, 1000
mov [rsp+144], rax
mov qword [rsp+136], 0
; schedule steps in ms: 1500, 3500 (or 4000, 10000, 20000 if 429 or no ready_cands)
lea r12, [rel trans_delays_ms]
cmp qword [rsp+72], 429
je .use_rl_sched
mov rax, [rsp+56]
cmp qword [rax+JVAL_COUNT], 0
jne .sched_loop
.use_rl_sched:
lea r12, [rel rl_delays_ms]
.sched_loop:
mov r13, [r12]
test r13, r13
jz .fail_out
mov rbx, [rsp+144]
sub rbx, [rsp+136]
cmp rbx, 500
jle .fail_out
; target = min cooldown candidate
mov rax, [rsp+48]
mov r14, [rax+JVAL_VAL]
mov rbp, [r14+JELEM_VAL]
mov rbp, [rbp+JVAL_VAL]
mov rdi, rbp
call get_cooldown_remaining_ms
mov r15, rax
mov r14, [r14+JELEM_NEXT]
.min_cool:
test r14, r14
jz .got_target
mov rcx, [r14+JELEM_VAL]
mov rcx, [rcx+JVAL_VAL]
push rcx
sub rsp, 8
mov rdi, rcx
call get_cooldown_remaining_ms
add rsp, 8
pop rcx
cmp rax, r15
jge .mc_next
mov r15, rax
mov rbp, rcx
.mc_next:
mov r14, [r14+JELEM_NEXT]
jmp .min_cool
.got_target:
; rbp = target_model, r15 = cooldown_left_ms
mov rax, [rsp+120]
imul rax, rax, 1000
test rax, rax
jg .des_ok
test r15, r15
jle .use_base_d
cmp r15, rbx
jg .use_base_d
mov rax, r15
jmp .des_ok
.use_base_d:
mov rax, r13
.des_ok:
; jitter 300ms
add rax, 300
cmp rax, rbx
jle .sl_min
lea rdi, [rel g_dl_exc]
mov esi, 1
call stats_add
jmp .fail_out
.sl_min:
cmp rax, 500
jge .do_sleep
mov eax, 500
.do_sleep:
add [rsp+136], rax
imul rdi, rax, 1000
call usleep wrt ..plt
lea rdi, [rel g_req_ret]
mov esi, 1
call stats_add
cmp qword [rsp+72], 429
je .inc_rl
mov rax, [rsp+56]
cmp qword [rax+JVAL_COUNT], 0
jne .retry_target
.inc_rl:
lea rdi, [rel g_rl_wait]
mov esi, 1
call stats_add
.retry_target:
lea rax, [rsp+104]
push rax
push qword [rsp+256+72+8]
push qword [rsp+256+40+16]
lea rax, [rsp+88+24]
push rax
lea rax, [rsp+80+32]
push rax
lea rax, [rsp+120+40]
push rax
lea rax, [rsp+72+48]
push rax
push qword [rsp+256+8+56]
push qword [rsp+40+64]
push qword [rsp+32+72]
mov rdi, [rsp+80]
mov rsi, [rsp+8+80]
mov rdx, rbp
mov rcx, [rsp+16+80]
mov r8, [rsp+64+80]
mov r9, [rsp+24+80]
call attempt_candidate
add rsp, 80
cmp eax, 1
jne .retry_failed
mov rdi, rbp
call clear_model_cooldown
mov rdi, rbp
mov rsi, [rsp+16]
call strcmp wrt ..plt
test eax, eax
je .pw_out
mov rdi, [rsp+16]
mov rsi, rbp
lea rdx, [rel s_post_wait_fo]
call record_failover_event
.pw_out:
mov rax, [rsp+256+16]
mov rcx, [rsp+72]
mov [rax], rcx
mov rdi, [rsp+256+48]
mov rsi, rbp
mov rdx, [rsp+256+56]
call p_copy_str
mov rcx, [rsp+256+64]
mov rax, [rsp+104]
mov [rcx], rax
mov eax, 1
jmp .done
.retry_failed:
mov [rsp+96], rbp
test eax, eax
jz .fail_out
cmp qword [rsp+72], 429
jne .sched_next
mov rax, [rsp+120]
test rax, rax
jg .ra3_ok
mov rax, [rel g_cooldown_sec]
.ra3_ok:
cmp rax, 120
jle .ra3_min
mov eax, 120
.ra3_min:
cmp rax, 1
jge .ra3_set
mov eax, 1
.ra3_set:
imul rsi, rax, 1000
mov rdi, rbp
call set_model_cooldown_ms
.sched_next:
add r12, 8
jmp .sched_loop
.fail_out:
mov rax, [rsp+256+16]
mov rcx, [rsp+72]
mov [rax], rcx
mov rax, [rsp+256+24]
mov rcx, [rsp+80]
mov [rax], rcx
mov rax, [rsp+256+32]
mov rcx, [rsp+88]
mov [rax], rcx
mov rdi, [rsp+256+48]
mov rsi, [rsp+96]
mov rdx, [rsp+256+56]
call p_copy_str
mov rcx, [rsp+256+64]
mov rax, [rsp+104]
mov [rcx], rax
xor eax, eax
.done:
add rsp, 200
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
section .rodata
align 8
trans_delays_ms:
dq 1500, 3500, 0
rl_delays_ms:
dq 4000, 10000, 20000, 0
section .text
; Helper: read full HTTP request from client_fd -> method, path, headers(J_OBJ lowercased keys), body_sb
read_http_request:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 584
; [0..23]=raw_sb, [24..535]=tmp_chunk, [536]=fd, [544]=arena, [552]=out_method, [560]=out_path, [568]=out_hdrs, [576]=out_body_sb
mov [rsp+536], edi
mov [rsp+544], rsi
mov [rsp+552], rdx
mov [rsp+560], rcx
mov [rsp+568], r8
mov [rsp+576], r9
mov rdi, rsp
mov esi, 2048
call sb_init
; read until \r\n\r\n or \n\n (up to 65536 bytes of headers)
.hdr_read:
cmp qword [rsp+SB_LEN], 65536
jae .bad
mov edi, [rsp+536]
lea rsi, [rsp+24]
mov edx, 512
xor ecx, ecx
call recv wrt ..plt
test rax, rax
js .chk_eintr
jz .bad
mov rdx, rax
mov rdi, rsp
lea rsi, [rsp+24]
call sb_append
; scan for \r\n\r\n or \n\n
mov rbx, [rsp+SB_DATA]
mov r12, [rsp+SB_LEN]
xor ecx, ecx
.scan_eoh:
cmp rcx, r12
jae .hdr_read
lea rax, [rcx+3]
cmp rax, r12
jae .chk_nn
cmp dword [rbx+rcx], 0x0A0D0A0D
jne .chk_nn
lea r13, [rcx+4]
jmp .got_eoh
.chk_nn:
lea rax, [rcx+1]
cmp rax, r12
jae .next_eoh
cmp word [rbx+rcx], 0x0A0A
jne .next_eoh
lea r13, [rcx+2]
jmp .got_eoh
.next_eoh:
inc rcx
jmp .scan_eoh
.chk_eintr:
call __errno_location wrt ..plt
cmp dword [rax], 4
je .hdr_read
jmp .bad
.got_eoh:
; r13 = header end offset in raw_sb! Parse request line & headers
mov byte [rbx+r13-1], 0
; find first \n
mov r14, rbx
.find_l1:
mov al, [r14]
test al, al
jz .bad
cmp al, 10
je .got_l1
inc r14
jmp .find_l1
.got_l1:
mov byte [r14], 0
lea r15, [r14+1]
; parse METHOD PATH HTTP/...
mov rdi, rbx
call cstr_trim_inplace
mov rcx, rbx
.m_end:
mov al, [rcx]
test al, al
jz .bad
cmp al, ' '
je .got_m
inc rcx
jmp .m_end
.got_m:
mov byte [rcx], 0
mov r12, rcx
mov rdi, [rsp+552]
mov rsi, rbx
mov edx, 16
call p_copy_str
inc r12
.p_sp:
cmp byte [r12], ' '
jne .p_start
inc r12
jmp .p_sp
.p_start:
mov rdx, r12
.p_end:
mov al, [r12]
test al, al
jz .got_p
cmp al, ' '
je .got_p
inc r12
jmp .p_end
.got_p:
mov byte [r12], 0
mov rdi, [rsp+560]
mov rsi, rdx
mov edx, 2048
call p_copy_str
; parse header lines into J_OBJ (lowercased key)
mov rdi, [rsp+544]
call json_new_obj
mov rbp, rax
mov rax, [rsp+568]
mov [rax], rbp
.hl_loop:
lea rax, [rbx+r13]
cmp r15, rax
jae .read_body
mov rcx, r15
.hl_eol:
cmp rcx, rax
jae .hl_last
cmp byte [rcx], 10
je .hl_found
inc rcx
jmp .hl_eol
.hl_last:
jmp .read_body
.hl_found:
mov byte [rcx], 0
mov r14, r15
lea r15, [rcx+1]
mov rdi, r14
call cstr_trim_inplace
cmp byte [r14], 0
je .hl_loop
; find ':'
mov rcx, r14
.col_loop:
mov al, [rcx]
test al, al
jz .hl_loop
cmp al, ':'
je .got_col
inc rcx
jmp .col_loop
.got_col:
mov byte [rcx], 0
inc rcx
mov rdi, r14
push rcx
sub rsp, 8
call cstr_lower_inplace
add rsp, 8
pop rcx
mov rdi, rcx
push rcx
sub rsp, 8
call cstr_trim_inplace
add rsp, 8
pop rcx
mov rdi, [rsp+544]
mov rsi, rbp
mov rdx, r14
call json_obj_set_str
jmp .hl_loop
.read_body:
mov rdi, [rsp+576]
call sb_reset
mov rbx, [rsp+SB_DATA]
mov r12, [rsp+SB_LEN]
sub r12, r13
add rbx, r13
; rbx[0..r12] is already-received body prefix!
mov rdi, rbp
lea rsi, [rel k_hdr_te]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
lea rsi, [rel s_chunked_kw]
call cstr_contains_ci
test eax, eax
jnz .body_chunked
mov rdi, rbp
lea rsi, [rel k_hdr_cl]
lea rdx, [rel s_empty]
call json_obj_get_str
cmp byte [rax], 0
jne .has_cl
; empty body -> "{}" for POST safety
mov rdi, [rsp+576]
lea rsi, [rel s_empty_json_obj]
call sb_append_cstr
jmp .ok_ret
.has_cl:
lea rsi, [rsp+24]
mov rdi, rax
call parse_i64_strict
test eax, eax
jz .bad
mov r14, [rsp+24]
cmp r14, 0
jl .bad
cmp r14, 67108864
ja .bad
test r14, r14
jnz .cl_non0
mov rdi, [rsp+576]
lea rsi, [rel s_empty_json_obj]
call sb_append_cstr
jmp .ok_ret
.cl_non0:
mov rdx, r12
cmp rdx, r14
jbe .cp_cl_pfx
mov rdx, r14
.cp_cl_pfx:
mov rdi, [rsp+576]
mov rsi, rbx
call sb_append
.cl_loop:
mov rcx, [rsp+576]
mov rcx, [rcx+SB_LEN]
cmp rcx, r14
jae .ok_ret
mov rdx, r14
sub rdx, rcx
cmp rdx, 512
jbe .cl_r
mov edx, 512
.cl_r:
mov edi, [rsp+536]
lea rsi, [rsp+24]
xor ecx, ecx
call recv wrt ..plt
test rax, rax
js .cl_eintr
jz .bad
mov rdi, [rsp+576]
lea rsi, [rsp+24]
mov rdx, rax
call sb_append
jmp .cl_loop
.cl_eintr:
call __errno_location wrt ..plt
cmp dword [rax], 4
je .cl_loop
jmp .bad
.body_chunked:
; put initial unread bytes in a local chunk work sb or append as needed using raw_sb!
; Shift remaining bytes in raw_sb to offset 0 so raw_sb holds buffered unread chunk stream!
test r12, r12
jz .chk_zero_rem
mov rdi, [rsp+SB_DATA]
mov rsi, rbx
mov rdx, r12
call memmove wrt ..plt
.chk_zero_rem:
mov [rsp+SB_LEN], r12
.chunk_loop:
; ensure at least one \n in raw_sb
.read_sz_line:
mov rbx, [rsp+SB_DATA]
mov r12, [rsp+SB_LEN]
xor ecx, ecx
.find_cnl:
cmp rcx, r12
jae .need_more_sz
cmp byte [rbx+rcx], 10
je .got_sz_line
inc rcx
jmp .find_cnl
.need_more_sz:
cmp r12, 65536
jae .bad
mov edi, [rsp+536]
lea rsi, [rsp+24]
mov edx, 512
xor ecx, ecx
call recv wrt ..plt
test rax, rax
js .csz_eintr
jz .bad
mov rdx, rax
mov rdi, rsp
lea rsi, [rsp+24]
call sb_append
jmp .read_sz_line
.csz_eintr:
call __errno_location wrt ..plt
cmp dword [rax], 4
je .read_sz_line
jmp .bad
.got_sz_line:
lea r13, [rcx+1]
; parse hex chunk size from rbx[0..rcx]
mov byte [rbx+rcx], 0
xor r14d, r14d
xor r8d, r8d
mov rdx, rbx
.hex_l:
mov al, [rdx]
cmp al, 0
je .hex_done
cmp al, ';'
je .hex_done
cmp al, 13
je .hex_done
cmp al, ' '
jbe .hex_sp
cmp al, '0'
jb .bad
cmp al, '9'
jbe .hd
or al, 32
cmp al, 'a'
jb .bad
cmp al, 'f'
ja .bad
sub al, ('a' - 10)
jmp .hadd
.hd:
sub al, '0'
.hadd:
inc r8d
cmp r8d, 8
ja .bad
shl r14, 4
movzx eax, al
or r14, rax
.hex_sp:
inc rdx
jmp .hex_l
.hex_done:
test r8d, r8d
jz .bad
cmp r14, 67108864
ja .bad
; consume r13 bytes from raw_sb
sub r12, r13
test r12, r12
jz .z_rsb
mov rdi, rbx
lea rsi, [rbx+r13]
mov rdx, r12
call memmove wrt ..plt
.z_rsb:
mov [rsp+SB_LEN], r12
test r14, r14
jz .ok_ret
mov rcx, [rsp+576]
mov rax, [rcx+SB_LEN]
add rax, r14
cmp rax, 67108864
ja .bad
; ensure raw_sb has >= r14 + 2 bytes (data + \r\n)
.need_cdata:
mov r12, [rsp+SB_LEN]
lea rcx, [r14+2]
cmp r12, rcx
jae .consume_cdata
mov edi, [rsp+536]
lea rsi, [rsp+24]
mov edx, 512
xor ecx, ecx
call recv wrt ..plt
test rax, rax
js .cd_eintr
jz .bad
mov rdx, rax
mov rdi, rsp
lea rsi, [rsp+24]
call sb_append
jmp .need_cdata
.cd_eintr:
call __errno_location wrt ..plt
cmp dword [rax], 4
je .need_cdata
jmp .bad
.consume_cdata:
mov rdi, [rsp+576]
mov rsi, [rsp+SB_DATA]
mov rdx, r14
call sb_append
mov rbx, [rsp+SB_DATA]
mov r12, [rsp+SB_LEN]
lea r13, [r14+2]
sub r12, r13
test r12, r12
jz .z_cd
mov rdi, rbx
lea rsi, [rbx+r13]
mov rdx, r12
call memmove wrt ..plt
.z_cd:
mov [rsp+SB_LEN], r12
jmp .chunk_loop
.ok_ret:
mov eax, 1
jmp .cleanup
.bad:
xor eax, eax
.cleanup:
mov [rsp+536], eax
mov rdi, rsp
call sb_free
mov eax, [rsp+536]
add rsp, 584
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
section .rodata
k_hdr_te: db "transfer-encoding", 0
k_hdr_cl: db "content-length", 0
s_empty_json_obj: db "{}", 0
s_hdr_xgoog_lc: db "x-goog-api-key", 0
s_hdr_auth_lc: db "authorization", 0
section .text
; void *client_worker_thread(void *arg_fd_ptr)
client_worker_thread:
push rbx
push rbp
push r12
push r13
push r14
push r15
ALLOC_STACK 3368
; P=6(48)+F=3368 -> rsp % 16 == 0!
; [0..31]=arena, [32..55]=body_sb, [56..71]=method, [72..2119]=path, [2120]=hdrs_obj,
; [2128]=norm_path, [2136]=route_path, [2144..2399]=model_name, [2400..2655]=orig_model,
; [2656..2911]=served_model, [2912]=bearer_key, [2920]=payload, [2928]=is_stream,
; [2936]=out_status, [2944]=out_err_ptr, [2952]=out_err_len, [2960]=out_proto, [2968]=out_streamed,
; [2976..2999]=res_body_sb, [3000..3255]=route_key, [3256]=client_fd, [3264..3327]=uptime_buf
mov ebx, [rdi]
mov [rsp+3256], ebx
call free wrt ..plt
mov rdi, rsp
call arena_init
lea rdi, [rsp+32]
mov esi, 2048
call sb_init
lea rdi, [rsp+2976]
mov esi, 2048
call sb_init
mov qword [rsp+2968], 0
mov edi, [rsp+3256]
mov rsi, rsp
lea rdx, [rsp+56]
lea rcx, [rsp+72]
lea r8, [rsp+2120]
lea r9, [rsp+32]
call read_http_request
test eax, eax
jz .close_done
lea rdi, [rsp+56]
lea rsi, [rel s_post_m]
call strcmp wrt ..plt
test eax, eax
je .handle_post
; GET handlers
lea rdi, [rsp+72]
lea rsi, [rel s_health_p]
call strcmp wrt ..plt
test eax, eax
je .get_health
lea rdi, [rsp+72]
lea rsi, [rel s_stats_p]
call strcmp wrt ..plt
test eax, eax
je .get_stats
lea rdi, [rsp+72]
lea rsi, [rel s_v1beta_exact]
call cstr_starts_with
test eax, eax
jnz .get_models
; 404
mov rdi, rsp
call json_new_obj
mov rbx, rax
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_msg]
lea rcx, [rel s_err_not_found]
call json_obj_set_str
mov rdi, rsp
call json_new_obj
mov r12, rax
mov rdi, rsp
mov rsi, r12
lea rdx, [rel k_error]
mov rcx, rbx
call json_obj_set
mov edi, [rsp+3256]
mov esi, 404
mov rdx, r12
call send_json_response
jmp .close_done
.get_health:
mov rdi, rsp
call json_new_obj
mov rbx, rax
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_status]
lea rcx, [rel k_ok]
call json_obj_set_str
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_version]
lea rcx, [rel s_agy_ver]
call json_obj_set_str
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_provider]
lea rcx, [rel g_provider_id]
call json_obj_set_str
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_upstream]
lea rcx, [rel g_upstream_base]
call json_obj_set_str
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_protocol]
lea rcx, [rel g_protocol]
call json_obj_set_str
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_port]
mov ecx, [rel g_port]
call json_obj_set_int
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_up_to]
mov rcx, [rel g_upstream_to]
call json_obj_set_int
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_max_out]
mov rcx, [rel g_max_output]
call json_obj_set_int
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_fo_en]
mov ecx, [rel g_failover_en]
call json_obj_set_bool
mov rcx, [rel g_fallback_arr]
test rcx, rcx
jnz .h_fb
mov rdi, rsp
call json_new_arr
mov rcx, rax
.h_fb:
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_fb_mods]
call json_obj_set
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_cool_s]
mov rcx, [rel g_cooldown_sec]
call json_obj_set_int
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_max_rw]
mov rcx, [rel g_max_retry_wait]
call json_obj_set_int
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_retry_dl]
mov rcx, [rel g_retry_dl]
call json_obj_set_int
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_strict_sse]
mov ecx, [rel g_strict_sse]
call json_obj_set_bool
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_min_int]
mov rcx, [rel g_min_int_ms]
call json_obj_set_int
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_reas_eff]
lea rcx, [rel g_reas_effort]
call json_obj_set_str
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_pcache]
mov ecx, [rel g_prompt_cache]
call json_obj_set_bool
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_cret]
lea rcx, [rel g_cache_ret]
call json_obj_set_str
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_pool_lim]
mov ecx, PROXY_POOL_LIMIT
call json_obj_set_int
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_req_qsz]
mov ecx, PROXY_BACKLOG
call json_obj_set_int
; active_cooldowns obj
mov rdi, rsp
call json_new_obj
mov r12, rax
call get_monotonic_ms
mov r13, rax
lea rdi, [rel g_cool_mutex]
call pthread_mutex_lock wrt ..plt
lea r14, [rel g_cooldowns]
xor r15d, r15d
.h_cool_l:
cmp r15d, 64
jae .h_cool_u
cmp byte [r14], 0
je .h_cool_n
mov rcx, [r14+128]
sub rcx, r13
jle .h_cool_cl
mov rax, rcx
xor edx, edx
mov rcx, 1000
div rcx
mov rdi, rsp
mov rsi, r12
mov rdx, r14
mov rcx, rax
call json_obj_set_int
jmp .h_cool_n
.h_cool_cl:
mov byte [r14], 0
.h_cool_n:
add r14, 136
inc r15d
jmp .h_cool_l
.h_cool_u:
lea rdi, [rel g_cool_mutex]
call pthread_mutex_unlock wrt ..plt
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_act_cool]
mov rcx, r12
call json_obj_set
; uptime_seconds as J_RAW
call get_monotonic_ms
sub rax, [rel g_start_ms]
xor edx, edx
mov rcx, 1000
div rcx
mov rcx, rdx
xor edx, edx
mov r8, rax
mov rax, rcx
mov rcx, 10
div rcx
mov r9, rax
lea rdi, [rsp+3264]
mov esi, 64
lea rdx, [rel s_fmt_uptime]
mov rcx, r8
mov r8, r9
xor eax, eax
call snprintf wrt ..plt
mov rdi, rsp
lea rsi, [rsp+3264]
mov edx, eax
call json_new_raw
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_uptime_s]
mov rcx, rax
call json_obj_set
call getpid wrt ..plt
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_pid]
mov ecx, eax
call json_obj_set_int
; aliases
mov rdi, rsp
call json_new_obj
mov r12, rax
lea rdi, [rel s_lite]
lea rsi, [rsp+3000]
mov edx, 256
call resolve_tier_alias
mov rdi, rsp
mov rsi, r12
lea rdx, [rel s_lite]
lea rcx, [rsp+3000]
call json_obj_set_str
lea rdi, [rel s_flash]
lea rsi, [rsp+3000]
mov edx, 256
call resolve_tier_alias
mov rdi, rsp
mov rsi, r12
lea rdx, [rel s_flash]
lea rcx, [rsp+3000]
call json_obj_set_str
lea rdi, [rel s_pro]
lea rsi, [rsp+3000]
mov edx, 256
call resolve_tier_alias
mov rdi, rsp
mov rsi, r12
lea rdx, [rel s_pro]
lea rcx, [rsp+3000]
call json_obj_set_str
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_aliases]
mov rcx, r12
call json_obj_set
mov edi, [rsp+3256]
mov esi, 200
mov rdx, rbx
call send_json_response
jmp .close_done
.get_stats:
mov rdi, rsp
call json_new_obj
mov rbx, rax
lea rdi, [rel g_stats_mutex]
call pthread_mutex_lock wrt ..plt
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_req_tot]
mov rcx, [rel g_req_total]
call json_obj_set_int
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_req_ok]
mov rcx, [rel g_req_ok]
call json_obj_set_int
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_req_err]
mov rcx, [rel g_req_err]
call json_obj_set_int
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_req_ret]
mov rcx, [rel g_req_ret]
call json_obj_set_int
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_dl_exc]
mov rcx, [rel g_dl_exc]
call json_obj_set_int
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_rl_wait]
mov rcx, [rel g_rl_wait]
call json_obj_set_int
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_sse_flt]
mov rcx, [rel g_sse_flt]
call json_obj_set_int
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_str_tr]
mov rcx, [rel g_str_tr]
call json_obj_set_int
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_oai_tr]
mov rcx, [rel g_oai_tr]
call json_obj_set_int
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_p_tok]
mov rcx, [rel g_p_tok]
call json_obj_set_int
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_o_tok]
mov rcx, [rel g_o_tok]
call json_obj_set_int
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_c_tok]
mov rcx, [rel g_c_tok]
call json_obj_set_int
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_last_err]
lea rcx, [rel g_last_err]
call json_obj_set_str
; failover_routes obj
mov rdi, rsp
call json_new_obj
mov r12, rax
lea r13, [rel g_fo_rts]
xor r14d, r14d
.s_fo_l:
cmp r14d, 32
jae .s_fo_set
cmp byte [r13], 0
je .s_fo_n
mov rdi, rsp
mov rsi, r12
mov rdx, r13
mov rcx, [r13+256]
call json_obj_set_int
.s_fo_n:
add r13, 264
inc r14d
jmp .s_fo_l
.s_fo_set:
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_fo_rts]
mov rcx, r12
call json_obj_set
; alias_routes obj
mov rdi, rsp
call json_new_obj
mov r12, rax
lea r13, [rel g_alias_rts]
xor r14d, r14d
.s_al_l:
cmp r14d, 32
jae .s_al_set
cmp byte [r13], 0
je .s_al_n
mov rdi, rsp
mov rsi, r12
mov rdx, r13
mov rcx, [r13+256]
call json_obj_set_int
.s_al_n:
add r13, 264
inc r14d
jmp .s_al_l
.s_al_set:
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_al_rts]
mov rcx, r12
call json_obj_set
; by_model obj
mov rdi, rsp
call json_new_obj
mov r12, rax
lea r13, [rel g_by_model]
xor r14d, r14d
.s_bm_l:
cmp r14d, 64
jae .s_bm_set
cmp byte [r13], 0
je .s_bm_n
mov rdi, rsp
call json_new_obj
mov r15, rax
mov rdi, rsp
mov rsi, r15
lea rdx, [rel k_requests]
mov rcx, [r13+128]
call json_obj_set_int
mov rdi, rsp
mov rsi, r15
lea rdx, [rel k_cached_toks]
mov rcx, [r13+136]
call json_obj_set_int
mov rdi, rsp
mov rsi, r12
mov rdx, r13
mov rcx, r15
call json_obj_set
.s_bm_n:
add r13, 144
inc r14d
jmp .s_bm_l
.s_bm_set:
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_by_mod]
mov rcx, r12
call json_obj_set
; recent_errors arr
mov rdi, rsp
call json_new_arr
mov r12, rax
mov r14d, [rel g_rec_count]
mov r15d, [rel g_rec_head]
sub r15d, r14d
jns .s_re_l
add r15d, 20
.s_re_l:
test r14d, r14d
jle .s_re_set
imul rcx, r15, 576
lea r13, [rel g_rec_errs]
add r13, rcx
mov rdi, rsp
call json_new_obj
mov rbp, rax
mov rdi, rsp
mov rsi, rbp
lea rdx, [rel k_ts]
mov rcx, r13
call json_obj_set_str
mov rdi, rsp
mov rsi, rbp
lea rdx, [rel k_model]
lea rcx, [r13+32]
call json_obj_set_str
mov rdi, rsp
mov rsi, rbp
lea rdx, [rel k_orig_mod]
lea rcx, [r13+160]
call json_obj_set_str
mov rdi, rsp
mov rsi, rbp
lea rdx, [rel k_status]
mov ecx, [r13+568]
call json_obj_set_int
mov rdi, rsp
mov rsi, rbp
lea rdx, [rel k_msg]
lea rcx, [r13+288]
call json_obj_set_str
mov rdi, rsp
mov rsi, r12
mov rdx, rbp
call json_arr_append
inc r15d
cmp r15d, 20
jl .s_re_n
xor r15d, r15d
.s_re_n:
dec r14d
jmp .s_re_l
.s_re_set:
lea rdi, [rel g_stats_mutex]
call pthread_mutex_unlock wrt ..plt
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_rec_err]
mov rcx, r12
call json_obj_set
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_provider]
lea rcx, [rel g_provider_id]
call json_obj_set_str
mov edi, [rsp+3256]
mov esi, 200
mov rdx, rbx
call send_json_response
jmp .close_done
.get_models:
call refresh_catalog_snapshot
mov rdi, rsp
call json_new_arr
mov rbx, rax
lea rdi, [rel g_cat_mutex]
call pthread_mutex_lock wrt ..plt
mov rax, [rel g_cat_selected]
test rax, rax
jz .gm_unlock
mov r12, [rax+JVAL_VAL]
.gm_loop:
test r12, r12
jz .gm_unlock
mov r13, [r12+JELEM_VAL]
mov rdi, r13
lea rsi, [rel k_id]
lea rdx, [rel s_empty]
call json_obj_get_str
mov r14, rax
cmp byte [r14], 0
je .gm_next
mov rdi, rsp
call json_new_obj
mov r15, rax
lea rdi, [rsp+3000]
mov esi, 256
lea rdx, [rel k_fmt_models_name]
mov rcx, r14
xor eax, eax
call snprintf wrt ..plt
mov rdi, rsp
mov rsi, r15
lea rdx, [rel k_name]
lea rcx, [rsp+3000]
call json_obj_set_str
mov rdi, rsp
mov rsi, r15
lea rdx, [rel k_dispName]
mov rcx, r14
call json_obj_set_str
mov rdi, r13
lea rsi, [rel k_ctx]
xor edx, edx
call json_obj_get_int
test rax, rax
jg .gm_ctx_ok
mov eax, 256000
.gm_ctx_ok:
mov rdi, rsp
mov rsi, r15
lea rdx, [rel k_inTokLim]
mov rcx, rax
call json_obj_set_int
mov rdi, r13
lea rsi, [rel k_max_output]
xor edx, edx
call json_obj_get_int
mov rbp, [rel g_max_output]
test rax, rax
jle .gm_mo_ok
cmp rax, rbp
jg .gm_mo_ok
mov rbp, rax
.gm_mo_ok:
mov rdi, rsp
mov rsi, r15
lea rdx, [rel k_outTokLim]
mov rcx, rbp
call json_obj_set_int
mov rdi, rsp
call json_new_arr
mov rbp, rax
mov rdi, rsp
lea rsi, [rel k_genContent]
call json_new_str
mov rdi, rsp
mov rsi, rbp
mov rdx, rax
call json_arr_append
mov rdi, rsp
lea rsi, [rel k_strGenContent]
call json_new_str
mov rdi, rsp
mov rsi, rbp
mov rdx, rax
call json_arr_append
mov rdi, rsp
mov rsi, r15
lea rdx, [rel k_suppGenM]
mov rcx, rbp
call json_obj_set
mov rdi, rsp
mov rsi, rbx
mov rdx, r15
call json_arr_append
.gm_next:
mov r12, [r12+JELEM_NEXT]
jmp .gm_loop
.gm_unlock:
lea rdi, [rel g_cat_mutex]
call pthread_mutex_unlock wrt ..plt
mov rdi, rsp
call json_new_obj
mov r12, rax
mov rdi, rsp
mov rsi, r12
lea rdx, [rel k_models]
mov rcx, rbx
call json_obj_set
mov edi, [rsp+3256]
mov esi, 200
mov rdx, r12
call send_json_response
jmp .close_done
.handle_post:
; normalize_path: if starts with "/v1beta/models/http" and has "/models/" -> rewrite
lea rbx, [rsp+72]
mov rdi, rbx
lea rsi, [rel s_https_mod_pfx]
call cstr_starts_with
test eax, eax
jz .chk_count_tok
lea rcx, [rbx+15]
.np_loop:
mov al, [rcx]
test al, al
jz .chk_count_tok
mov rdi, rcx
lea rsi, [rel s_models_slash_mid]
push rcx
sub rsp, 8
call cstr_starts_with
add rsp, 8
pop rcx
test eax, eax
jnz .np_found
inc rcx
jmp .np_loop
.np_found:
lea r12, [rcx+8]
mov rdi, rsp
mov esi, 2048
call arena_alloc
mov rbx, rax
mov rdi, rbx
mov esi, 2048
lea rdx, [rel s_fmt_v1b]
mov rcx, r12
lea r8, [rel s_empty]
xor eax, eax
call snprintf wrt ..plt
.chk_count_tok:
mov [rsp+2128], rbx
mov rdi, rbx
lea rsi, [rel s_count_tok]
call cstr_contains_ci
test eax, eax
jz .parse_post_json
mov rax, [rsp+32+SB_LEN]
xor edx, edx
mov rcx, 4
div rcx
cmp rax, 1
jae .ct_ok
mov eax, 1
.ct_ok:
mov r12, rax
mov rdi, rsp
call json_new_obj
mov rbx, rax
mov rdi, rsp
mov rsi, rbx
lea rdx, [rel k_totTokens]
mov rcx, r12
call json_obj_set_int
mov edi, [rsp+3256]
mov esi, 200
mov rdx, rbx
call send_json_response
jmp .close_done
.parse_post_json:
mov rdi, rsp
mov rsi, [rsp+32+SB_DATA]
mov rdx, [rsp+32+SB_LEN]
call json_parse
test rax, rax
jnz .norm_post_json
lea rdi, [rel g_req_total]
mov esi, 1
call stats_add
lea rdi, [rel g_req_err]
mov esi, 1
call stats_add
lea rdi, [rel s_unknown]
mov esi, 400
lea rdx, [rel s_err_bad_json]
xor ecx, ecx
call record_error
mov edi, [rsp+3256]
mov esi, 400
lea rdx, [rel s_err_bad_json]
call send_simple_err
jmp .close_done
.norm_post_json:
mov rdi, rsp
mov rsi, rax
mov rdx, [rel g_max_output]
call normalize_gemini_payload
mov [rsp+2920], rax
mov rdi, rsp
mov rsi, [rsp+2128]
lea rdx, [rsp+2136]
lea rcx, [rsp+2144]
lea r8, [rsp+2400]
mov r9d, 256
call resolve_request_route
lea rdi, [rel g_req_total]
mov esi, 1
call stats_add
cmp byte [rsp+2400], 0
je .auth_check
lea rdi, [rsp+3000]
mov esi, 256
lea rdx, [rel s_fmt_route]
lea rcx, [rsp+2400]
lea r8, [rsp+2144]
xor eax, eax
call snprintf wrt ..plt
lea rdi, [rel g_alias_rts]
mov esi, 32
mov edx, 264
lea rcx, [rsp+3000]
mov r8d, 256
call stats_inc_route
.auth_check:
mov rdi, [rsp+2120]
lea rsi, [rel s_hdr_xgoog_lc]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rbx, rax
cmp byte [rbx], 0
je .chk_bearer_h
mov rdi, rbx
lea rsi, [rel s_proxy_managed]
call strcmp wrt ..plt
test eax, eax
jnz .got_bearer
.chk_bearer_h:
mov rdi, [rsp+2120]
lea rsi, [rel s_hdr_auth_lc]
lea rdx, [rel s_empty]
call json_obj_get_str
mov r12, rax
mov rdi, r12
lea rsi, [rel s_bearer_ci]
call cstr_istarts_with
test eax, eax
jz .use_server_k
lea rbx, [r12+7]
mov rdi, rbx
call cstr_dup
mov r13, rax
mov rdi, r13
call cstr_trim_inplace
mov rdi, r13
lea rsi, [rel s_proxy_managed]
call strcmp wrt ..plt
test eax, eax
je .free_r13_srv
mov rdi, rsp
mov rsi, r13
call arena_strdup
mov rbx, rax
mov rdi, r13
call free wrt ..plt
cmp byte [rbx], 0
jne .got_bearer
jmp .use_server_k
.free_r13_srv:
mov rdi, r13
call free wrt ..plt
.use_server_k:
lea rbx, [rel g_api_key]
.got_bearer:
cmp byte [rbx], 0
jne .call_forward
lea rdi, [rel g_req_err]
mov esi, 1
call stats_add
lea rdi, [rsp+2144]
mov esi, 401
lea rdx, [rel s_err_no_key]
lea rcx, [rsp+2400]
call record_error
mov edi, [rsp+3256]
mov esi, 401
lea rdx, [rel s_err_no_key]
call send_simple_err
jmp .close_done
.call_forward:
mov [rsp+2912], rbx
mov rdi, [rsp+2136]
lea rsi, [rel s_stream_gc]
call cstr_contains_ci
mov [rsp+2928], eax
lea rax, [rsp+2968]
push rax
lea rax, [rsp+2960+8]
push rax
push 256
lea rax, [rsp+2656+24]
push rax
lea rax, [rsp+2976+32]
push rax
lea rax, [rsp+2952+40]
push rax
lea rax, [rsp+2944+48]
push rax
lea rax, [rsp+2936+56]
push rax
push qword [rsp+3256+64]
lea rax, [rsp+2400+72]
push rax
lea rdi, [rsp+80]
mov rsi, [rsp+2136+80]
lea rdx, [rsp+2144+80]
mov rcx, [rsp+2912+80]
mov r8, [rsp+2920+80]
mov r9d, [rsp+2928+80]
call forward_with_resilience
add rsp, 80
test eax, eax
jnz .fwd_ok
cmp dword [rsp+2968], 0
jne .close_done
lea rdi, [rel g_req_err]
mov esi, 1
call stats_add
lea rdi, [rsp+2656]
cmp byte [rdi], 0
jne .rec_e
lea rdi, [rsp+2144]
cmp byte [rdi], 0
jne .rec_e
lea rdi, [rel s_unknown]
.rec_e:
mov esi, [rsp+2936]
mov rdx, [rsp+2944]
lea rcx, [rsp+2400]
call record_error
mov rsi, [rsp+2936]
test rsi, rsi
jg .st_nz
mov esi, 502
.st_nz:
mov edi, [rsp+3256]
mov rdx, [rsp+2944]
mov rcx, [rsp+2952]
call send_raw_json_bytes
jmp .close_done
.fwd_ok:
cmp dword [rsp+2968], 0
jne .close_done
; non-streaming response in res_body_sb (rsp+2976)
mov rdi, [rsp+2960]
lea rsi, [rel s_openai]
call strcmp wrt ..plt
test eax, eax
jnz .ns_gemini_pass
mov rdi, rsp
mov rsi, [rsp+2976+SB_DATA]
mov rdx, [rsp+2976+SB_LEN]
call json_parse
test rax, rax
jz .ns_raw_pass
mov rdi, rsp
mov rsi, rax
call convert_openai_response_to_gemini
mov rbx, rax
lea rdi, [rel g_oai_tr]
mov esi, 1
call stats_add
mov rdi, rbx
lea rsi, [rel k_usageMeta]
call json_obj_get
test rax, rax
jz .send_conv
mov r12, rax
mov rdi, r12
lea rsi, [rel k_g_pTok]
xor edx, edx
call json_obj_get_int
mov r13, rax
mov rdi, r12
lea rsi, [rel k_g_cTok]
xor edx, edx
call json_obj_get_int
mov r14, rax
mov rdi, r12
lea rsi, [rel k_g_cchTok]
xor edx, edx
call json_obj_get_int
mov rcx, rax
lea rdi, [rsp+2656]
mov rsi, r13
mov rdx, r14
call record_usage
.send_conv:
lea rdi, [rel g_req_ok]
mov esi, 1
call stats_add
mov edi, [rsp+3256]
mov rsi, [rsp+2936]
mov rdx, rbx
call send_json_response
jmp .close_done
.ns_gemini_pass:
mov rdi, rsp
mov rsi, [rsp+2976+SB_DATA]
mov rdx, [rsp+2976+SB_LEN]
call json_parse
test rax, rax
jz .ns_raw_pass
mov rdi, rax
lea rsi, [rel k_usageMeta]
call json_obj_get
test rax, rax
jz .ns_raw_pass
mov r12, rax
mov rdi, r12
lea rsi, [rel k_g_pTok]
xor edx, edx
call json_obj_get_int
mov r13, rax
mov rdi, r12
lea rsi, [rel k_g_cTok]
xor edx, edx
call json_obj_get_int
mov r14, rax
mov rdi, r12
lea rsi, [rel k_g_cchTok]
xor edx, edx
call json_obj_get_int
mov rcx, rax
lea rdi, [rsp+2656]
mov rsi, r13
mov rdx, r14
call record_usage
.ns_raw_pass:
lea rdi, [rel g_req_ok]
mov esi, 1
call stats_add
mov edi, [rsp+3256]
mov rsi, [rsp+2936]
mov rdx, [rsp+2976+SB_DATA]
mov rcx, [rsp+2976+SB_LEN]
call send_raw_json_bytes
.close_done:
mov edi, [rsp+3256]
mov esi, SHUT_RDWR
call shutdown wrt ..plt
mov edi, [rsp+3256]
call closesocket_fd
lea rdi, [rsp+2976]
call sb_free
lea rdi, [rsp+32]
call sb_free
mov rdi, rsp
call arena_destroy
xor eax, eax
add rsp, 3368
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; void send_simple_err(int fd, int status, const char *msg)
send_simple_err:
push rbx
push rbp
push r12
push r13
sub rsp, 40
mov ebx, edi
mov r12d, esi
mov r13, rdx
mov rdi, rsp
call arena_init
mov rdi, rsp
call json_new_obj
mov rbp, rax
mov rdi, rsp
mov rsi, rbp
lea rdx, [rel k_msg]
mov rcx, r13
call json_obj_set_str
mov rdi, rsp
call json_new_obj
mov r13, rax
mov rdi, rsp
mov rsi, r13
lea rdx, [rel k_error]
mov rcx, rbp
call json_obj_set
mov edi, ebx
mov esi, r12d
mov rdx, r13
call send_json_response
mov rdi, rsp
call arena_destroy
add rsp, 40
pop r13
pop r12
pop rbp
pop rbx
ret
; int proxy_main(int argc, char **argv)
proxy_main:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 488
; [0..71]=ppaths, [72..295]=resolved_env, [296..351]=pthread_attr, [352..367]=sockaddr_in,
; [368..371]=optval(1), [376]=manifests, [384]=mcount, [392]=tid, [400]=ov_host, [408]=ov_port, [416]=ov_up, [424]=ov_proto,
; [432]=arg_prov, [440]=arg_env, [448]=arg_cache
mov ebx, edi
mov r12, rsi
xor eax, eax
mov [rsp+400], rax
mov [rsp+408], rax
mov [rsp+416], rax
mov [rsp+424], rax
mov [rsp+440], rax
mov [rsp+448], rax
lea rdi, [rel s_env_proxy_prov]
call getenv wrt ..plt
test rax, rax
jnz .got_def_p
lea rax, [rel s_vilao]
.got_def_p:
mov [rsp+432], rax
mov r13d, 1
.arg_loop:
cmp r13d, ebx
jge .args_done
mov r14, [r12+r13*8]
lea r15d, [r13d+1]
cmp r15d, ebx
jge .arg_next
mov r15, [r12+r15*8]
mov rdi, r14
lea rsi, [rel f_provider]
call strcmp wrt ..plt
test eax, eax
jnz .f2
mov [rsp+432], r15
jmp .arg_step2
.f2:
mov rdi, r14
lea rsi, [rel f_env_file]
call strcmp wrt ..plt
test eax, eax
jnz .f3
mov [rsp+440], r15
jmp .arg_step2
.f3:
mov rdi, r14
lea rsi, [rel f_cache_file]
call strcmp wrt ..plt
test eax, eax
jnz .f4
mov [rsp+448], r15
jmp .arg_step2
.f4:
mov rdi, r14
lea rsi, [rel f_host]
call strcmp wrt ..plt
test eax, eax
jnz .f5
mov [rsp+400], r15
jmp .arg_step2
.f5:
mov rdi, r14
lea rsi, [rel f_port]
call strcmp wrt ..plt
test eax, eax
jnz .f6
mov [rsp+408], r15
jmp .arg_step2
.f6:
mov rdi, r14
lea rsi, [rel f_upstream]
call strcmp wrt ..plt
test eax, eax
jnz .f7
mov [rsp+416], r15
jmp .arg_step2
.f7:
mov rdi, r14
lea rsi, [rel f_protocol]
call strcmp wrt ..plt
test eax, eax
jnz .arg_next
mov [rsp+424], r15
.arg_step2:
inc r13d
.arg_next:
inc r13d
jmp .arg_loop
.args_done:
; init global arena & mutexes
lea rdi, [rel g_cfg_arena]
call arena_init
lea rdi, [rel g_cat_arena]
call arena_init
mov qword [rel g_cat_mtime], -1
lea rdi, [rel g_stats_mutex]
xor esi, esi
call pthread_mutex_init wrt ..plt
lea rdi, [rel g_cat_mutex]
xor esi, esi
call pthread_mutex_init wrt ..plt
lea rdi, [rel g_cool_mutex]
xor esi, esi
call pthread_mutex_init wrt ..plt
lea rdi, [rel g_pace_mutex]
xor esi, esi
call pthread_mutex_init wrt ..plt
call get_monotonic_ms
mov [rel g_start_ms], rax
; resolve config
lea rdi, [rel g_cfg_arena]
lea rsi, [rsp+376]
lea rdx, [rsp+384]
call load_all_providers
mov rdi, [rsp+376]
mov rsi, [rsp+384]
mov rdx, [rsp+432]
call find_provider_manifest
test rax, rax
jnz .got_manifest
lea rdi, [rel g_cfg_arena]
mov esi, PM_SIZE
call arena_alloc
mov rbx, rax
lea rdi, [rel g_cfg_arena]
xor esi, esi
mov rdx, [rsp+432]
mov rcx, rbx
call normalize_manifest
jmp .have_manifest
.got_manifest:
mov rbx, rax
.have_manifest:
lea rdi, [rel g_cfg_arena]
mov rsi, rbx
mov rdx, rsp
call get_provider_paths
mov rdx, [rsp+440]
test rdx, rdx
jnz .ep_ok
mov rdx, [rsp+PPATH_ENV_FILE]
.ep_ok:
lea rdi, [rel g_cfg_arena]
mov rsi, rbx
lea rcx, [rsp+72]
call resolve_provider_env
; copy config globals
lea rdi, [rel g_provider_id]
mov rsi, rbx
mov edx, 64
call p_copy_str
lea rdi, [rel g_api_key]
mov rsi, [rsp+72+RENV_API_KEY]
mov edx, 512
call p_copy_str
mov rsi, [rsp+416]
test rsi, rsi
jnz .norm_up_ov
mov rsi, [rsp+72+RENV_UPSTREAM]
.norm_up_ov:
lea rdi, [rel g_cfg_arena]
lea rdx, [rel s_vilao_up_str]
call normalize_upstream_root
lea rdi, [rel g_upstream_base]
mov rsi, rax
mov edx, 512
call p_copy_str
mov rsi, [rsp+424]
test rsi, rsi
jnz .proto_ov
mov rsi, [rsp+72+RENV_PROTO]
.proto_ov:
lea rdi, [rel g_protocol]
mov edx, 32
call p_copy_str
lea rdi, [rel g_protocol]
call cstr_lower_inplace
lea rdi, [rel g_chat_path]
lea rsi, [rbx+PM_CHAT_PATH]
mov edx, 256
call p_copy_str
cmp byte [rel g_chat_path], 0
jne .cp_sl
lea rdi, [rel g_chat_path]
lea rsi, [rel s_chat_def]
mov edx, 256
call p_copy_str
.cp_sl:
lea rdi, [rel g_auth_hdr]
lea rsi, [rbx+PM_AUTH_HDR]
mov edx, 128
call p_copy_str
lea rdi, [rel g_auth_pfx]
lea rsi, [rbx+PM_AUTH_PFX]
mov edx, 128
call p_copy_str
mov rax, [rbx+PM_EXTRA_HDRS]
mov [rel g_extra_hdrs], rax
mov rsi, [rsp+448]
test rsi, rsi
jnz .cp_cache_p
mov rsi, [rsp+PPATH_CACHE]
.cp_cache_p:
lea rdi, [rel g_cache_path]
mov edx, 4096
call p_copy_str
mov rsi, [rsp+400]
test rsi, rsi
jnz .host_ov
mov rsi, [rsp+72+RENV_HOST]
.host_ov:
lea rdi, [rel g_host]
mov edx, 128
call p_copy_str
; verify loopback only
lea rdi, [rel g_host]
lea rsi, [rel s_loopback]
call strcmp wrt ..plt
test eax, eax
jz .host_ok
lea rdi, [rel g_host]
lea rsi, [rel s_localhost]
call strcmp wrt ..plt
test eax, eax
jz .host_ok
mov edi, STDERR_FD
lea rsi, [rel s_err_loopback]
xor eax, eax
call dprintf wrt ..plt
mov eax, 1
jmp .done
.host_ok:
mov rdi, [rsp+408]
test rdi, rdi
jnz .p_ov
mov rdi, [rsp+72+RENV_PORT]
.p_ov:
mov esi, 18789
mov edx, 1024
mov ecx, 65535
call parse_i64_clamped
mov [rel g_port], eax
mov rdi, [rsp+72+RENV_MAX_OUT]
mov esi, MAX_OUTPUT_DEFAULT
mov edx, 1024
mov ecx, MAX_OUTPUT_MAX
call parse_i64_clamped
mov [rel g_max_output], rax
mov rdi, [rsp+72+RENV_TIMEOUT]
mov esi, 300
mov edx, 30
mov ecx, 900
call parse_i64_clamped
mov [rel g_upstream_to], rax
mov rdi, [rsp+72+RENV_FAILOVER]
call parse_bool_p
mov [rel g_failover_en], eax
lea rdi, [rel g_cfg_arena]
mov rsi, [rsp+72+RENV_FALLBACKS]
call parse_config_list
mov [rel g_fallback_arr], rax
mov rdi, [rsp+72+RENV_COOLDOWN]
mov esi, 60
mov edx, 5
mov ecx, 300
call parse_i64_clamped
mov [rel g_cooldown_sec], rax
mov rdi, [rsp+72+RENV_MAX_WAIT]
mov esi, 45
mov edx, 5
mov ecx, 120
call parse_i64_clamped
mov [rel g_max_retry_wait], rax
mov rdi, [rsp+72+RENV_DEADLINE]
mov esi, 10
xor edx, edx
mov ecx, 120
call parse_i64_clamped
mov [rel g_retry_dl], rax
mov rdi, [rsp+72+RENV_STRICT_SSE]
call parse_bool_p
mov [rel g_strict_sse], eax
mov rdi, [rsp+72+RENV_MIN_INT]
xor esi, esi
xor edx, edx
mov ecx, 10000
call parse_i64_clamped
mov [rel g_min_int_ms], rax
lea rdi, [rel g_reas_effort]
mov rsi, [rsp+72+RENV_REASONING]
mov edx, 32
call p_copy_str
mov rdi, [rsp+72+RENV_CACHE]
call parse_bool_p
mov [rel g_prompt_cache], eax
lea rdi, [rel g_cache_ret]
mov rsi, [rsp+72+RENV_RETENTION]
mov edx, 32
call p_copy_str
lea rdi, [rel g_tier_lite]
mov rsi, [rsp+72+RENV_TIER_LITE]
mov edx, 256
call p_copy_str
lea rdi, [rel g_tier_flash]
mov rsi, [rsp+72+RENV_TIER_FLASH]
mov edx, 256
call p_copy_str
lea rdi, [rel g_tier_pro]
mov rsi, [rsp+72+RENV_TIER_PRO]
mov edx, 256
call p_copy_str
; signals & socket
mov edi, SIGPIPE
mov esi, SIG_IGN
call signal wrt ..plt
mov edi, SIGTERM
lea rsi, [rel proxy_signal_handler]
call signal wrt ..plt
mov edi, SIGINT
lea rsi, [rel proxy_signal_handler]
call signal wrt ..plt
mov edi, AF_INET
mov esi, SOCK_STREAM
xor edx, edx
call socket wrt ..plt
cmp rax, -1
je .sock_err
mov [rel g_listen_fd], rax
mov rbx, rax
mov dword [rsp+368], 1
mov edi, ebx
mov esi, SOL_SOCKET
mov edx, SO_REUSEADDR
lea rcx, [rsp+368]
mov r8d, 4
call setsockopt wrt ..plt
mov qword [rsp+352], 0
mov qword [rsp+360], 0
mov word [rsp+352], AF_INET
mov edi, [rel g_port]
call htons wrt ..plt
mov word [rsp+354], ax
mov edi, AF_INET
lea rsi, [rel s_loopback]
lea rdx, [rsp+356]
call inet_pton wrt ..plt
mov edi, ebx
lea rsi, [rsp+352]
mov edx, 16
call bind wrt ..plt
test eax, eax
js .sock_err_close
mov edi, ebx
mov esi, PROXY_BACKLOG
call listen wrt ..plt
test eax, eax
js .sock_err_close
; print banner cleanly to stdout
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_banner]
lea rdx, [rel g_provider_id]
lea rcx, [rel g_host]
mov r8d, [rel g_port]
lea r9, [rel g_upstream_base]
lea rax, [rel g_protocol]
push 0
push rax
xor eax, eax
call dprintf wrt ..plt
add rsp, 16
lea rdi, [rsp+296]
call pthread_attr_init wrt ..plt
lea rdi, [rsp+296]
mov esi, PTHREAD_CREATE_DETACHED
call pthread_attr_setdetachstate wrt ..plt
lea rdi, [rsp+296]
mov esi, PTHREAD_STACK_SIZE
call pthread_attr_setstacksize wrt ..plt
.accept_loop:
cmp dword [rel g_shutdown], 0
jne .shutdown_clean
mov edi, [rel g_listen_fd]
test edi, edi
js .shutdown_clean
xor esi, esi
xor edx, edx
call accept wrt ..plt
test eax, eax
js .acc_err
mov r12d, eax
mov dword [rsp+368], 1
mov edi, r12d
mov esi, IPPROTO_TCP
mov edx, TCP_NODELAY
lea rcx, [rsp+368]
mov r8d, 4
call setsockopt wrt ..plt
mov edi, 8
call malloc wrt ..plt
test rax, rax
jz .drop_fd
mov [rsp+456], rax
mov [rax], r12d
lea rdi, [rsp+392]
lea rsi, [rsp+296]
lea rdx, [rel client_worker_thread]
mov rcx, rax
call pthread_create wrt ..plt
test eax, eax
jz .accept_loop
mov rdi, [rsp+456]
call free wrt ..plt
.drop_fd:
mov edi, r12d
call close wrt ..plt
jmp .accept_loop
.acc_err:
call __errno_location wrt ..plt
cmp dword [rax], 4
je .accept_loop
.shutdown_clean:
lea rdi, [rsp+296]
call pthread_attr_destroy wrt ..plt
mov edi, [rel g_listen_fd]
test edi, edi
jle .ok_0
call close wrt ..plt
.ok_0:
xor eax, eax
jmp .done
.sock_err_close:
mov edi, ebx
call close wrt ..plt
.sock_err:
mov edi, STDERR_FD
lea rsi, [rel s_err_listen]
lea rdx, [rel g_host]
mov ecx, [rel g_port]
xor eax, eax
call dprintf wrt ..plt
mov eax, 1
.done:
add rsp, 488
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
parse_bool_p:
push rbx
mov rbx, rdi
test rbx, rbx
jz .t
cmp byte [rbx], 0
je .t
lea rsi, [rel s_b0]
call cstr_eq
test eax, eax
jnz .f
mov rdi, rbx
lea rsi, [rel s_bfalse]
call cstr_ieq
test eax, eax
jnz .f
mov rdi, rbx
lea rsi, [rel s_bno]
call cstr_ieq
test eax, eax
jnz .f
mov rdi, rbx
lea rsi, [rel s_boff]
call cstr_ieq
test eax, eax
jnz .f
.t:
mov eax, 1
pop rbx
ret
.f:
xor eax, eax
pop rbx
ret
section .rodata
s_b0: db "0", 0
s_bfalse: db "false", 0
s_bno: db "no", 0
s_boff: db "off", 0
s_vilao_up_str: db "https://api.vilao.ai", 0