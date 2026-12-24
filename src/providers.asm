bits 64
default rel
%include "src/abi.inc"
extern malloc
extern free
extern memcpy
extern memset
extern strlen
extern strcmp
extern snprintf
extern strchr
extern getenv
extern opendir
extern readdir
extern closedir
extern unlink
extern chmod
extern socket
extern bind
extern closesocket_fd
extern htons
extern inet_pton
extern sb_init
extern sb_free
extern sb_reset
extern sb_append
extern sb_append_cstr
extern sb_append_char
extern cstr_dup
extern cstr_ndup
extern cstr_eq
extern cstr_ieq
extern cstr_starts_with
extern cstr_istarts_with
extern cstr_ends_with
extern cstr_trim_inplace
extern cstr_lower_inplace
extern parse_i64_strict
extern get_home_dir
extern path_join
extern mkdir_p
extern is_regular_file
extern is_directory
extern read_file_all
extern write_text_atomic
extern remove_tree_rf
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
global get_config_root
global get_base_agy_settings_path
global get_provider_paths
global validate_provider_id
global normalize_upstream_root
global load_env_file
global normalize_manifest
global load_all_providers
global find_provider_manifest
global get_default_provider_id
global set_default_provider_id
global ordered_provider_ids
global is_local_port_free
global allocate_proxy_port
global parse_config_list
global resolve_provider_env
global write_provider_env_values
global resolve_config_key_name
global validate_config_entry
global update_provider_config
global resolve_provider_config_view
global save_provider_key
global clear_provider_key
global add_custom_provider
global remove_custom_provider
global is_sync_config_key
global is_proxy_config_key
section .rodata
s_env_prov_home: db "AGY_PROVIDERS_HOME", 0
s_env_def_prov: db "AGY_DEFAULT_PROVIDER", 0
s_cfg_sub: db ".config/agy-providers", 0
s_prov_d: db "providers.d", 0
s_cfg_json: db "config.json", 0
s_state_sub: db "state", 0
s_base_settings_rel: db ".gemini/antigravity-cli/settings.json", 0
s_google: db "google", 0
s_google_desc: db "Google Account (native)", 0
s_native: db "native", 0
s_oauth: db "oauth", 0
s_vilao: db "vilao", 0
s_vilao_desc: db "Vilao AI Gateway", 0
s_vilao_up: db "https://api.vilao.ai", 0
s_vilao_docs: db "https://vilao.ai/vi/docs/quickstart", 0
s_vilao_keyvar: db "VILAO_API_KEY", 0
s_vilao_basevar: db "VILAO_UPSTREAM_BASE", 0
s_vilao_kpfx: db "sk-", 0
s_proxy: db "proxy", 0
s_direct_gemini: db "direct_gemini", 0
s_auto: db "auto", 0
s_openai: db "openai", 0
s_gemini: db "gemini", 0
s_models_p: db "/v1/models", 0
s_chat_p: db "/v1/chat/completions", 0
s_auth_hdr: db "Authorization", 0
s_bearer_sp: db "Bearer ", 0
s_empty: db 0
s_v1_suf: db "/v1", 0
s_dot_json: db ".json", 0
s_loopback: db "127.0.0.1", 0
s_localhost: db "localhost", 0
s_env_fn: db "env", 0
s_settings_fn: db "settings.json", 0
s_cache_fn: db "models_cache.json", 0
s_report_fn: db "MODELS_SURVEY.md", 0
s_sessions_fn: db "sessions", 0
s_pid_fn: db "proxy.pid", 0
s_log_fn: db "proxy.log", 0
s_autostart_fn: db "proxy.autostart", 0
s_def_prov_key: db "default_provider", 0
s_http_pfx: db "http://", 0
s_https_pfx: db "https://", 0
s_fmt_manifest_fn: db "%s/%s.json", 0
s_fmt_env_kv_sq: db "%s='%s'", 10, 0
s_fmt_env_kv_dq: db "%s=", 34, "%s", 34, 10, 0
s_fmt_agy_kvar: db "AGY_%s_API_KEY", 0
s_fmt_agy_bvar: db "AGY_%s_UPSTREAM_BASE", 0
s_fmt_unk_prov: db "Unknown provider: %s", 0
s_fmt_bad_id: db "Provider id must match ^[a-z0-9][a-z0-9._-]{0,31}$", 0
s_fmt_builtin_ow: db "Cannot overwrite built-in provider '%s'.", 0
s_fmt_builtin_rm: db "Cannot remove built-in provider '%s'.", 0
s_fmt_custom_missing: db "Custom provider '%s' does not exist.", 0
s_k_id: db "id", 0
s_k_label: db "label", 0
s_k_desc: db "description", 0
s_k_kind: db "kind", 0
s_k_builtin: db "builtin", 0
s_k_port: db "default_port", 0
s_k_upstream: db "upstream_base", 0
s_k_proto: db "upstream_protocol", 0
s_k_mpath: db "models_path", 0
s_k_cpath: db "chat_path", 0
s_k_ahdr: db "auth_header", 0
s_k_apfx: db "auth_prefix", 0
s_k_kpfx: db "key_prefix", 0
s_k_ekvar: db "env_key_var", 0
s_k_ebvar: db "env_base_var", 0
s_k_docs: db "docs_url", 0
s_k_ehdrs: db "extra_headers", 0
s_k_static: db "static_models", 0
s_k_authtype: db "auth_type", 0
; env lookup keys
k_AGY_PROVIDER_API_KEY: db "AGY_PROVIDER_API_KEY", 0
k_VILAO_API_KEY: db "VILAO_API_KEY", 0
k_API_KEY: db "API_KEY", 0
k_AGY_PROVIDER_UPSTREAM_BASE: db "AGY_PROVIDER_UPSTREAM_BASE", 0
k_UPSTREAM_BASE: db "UPSTREAM_BASE", 0
k_AGY_PROXY_HOST: db "AGY_PROXY_HOST", 0
k_AGY_PROXY_PORT: db "AGY_PROXY_PORT", 0
k_AGY_PROXY_PROTOCOL: db "AGY_PROXY_PROTOCOL", 0
k_AGY_MAX_CONTEXT: db "AGY_MAX_CONTEXT", 0
k_AGY_MAX_OUTPUT_TOKENS: db "AGY_MAX_OUTPUT_TOKENS", 0
k_AGY_UPSTREAM_TIMEOUT: db "AGY_UPSTREAM_TIMEOUT", 0
k_AGY_FAILOVER: db "AGY_FAILOVER", 0
k_AGY_FALLBACK_MODELS: db "AGY_FALLBACK_MODELS", 0
k_AGY_COOLDOWN_SECONDS: db "AGY_COOLDOWN_SECONDS", 0
k_AGY_MAX_RETRY_WAIT: db "AGY_MAX_RETRY_WAIT", 0
k_AGY_RETRY_DEADLINE_SECONDS: db "AGY_RETRY_DEADLINE_SECONDS", 0
k_AGY_STRICT_STREAM_TERMINATION: db "AGY_STRICT_STREAM_TERMINATION", 0
k_AGY_MIN_INTERVAL_MS: db "AGY_MIN_INTERVAL_MS", 0
k_AGY_SYNC_TTL_SECONDS: db "AGY_SYNC_TTL_SECONDS", 0
k_AGY_SYNC_TIMEOUT_SECONDS: db "AGY_SYNC_TIMEOUT_SECONDS", 0
k_AGY_EXTRA_MODELS: db "AGY_EXTRA_MODELS", 0
k_AGY_INCLUDE_MODELS: db "AGY_INCLUDE_MODELS", 0
k_AGY_EXCLUDE_MODELS: db "AGY_EXCLUDE_MODELS", 0
k_AGY_DEFAULT_MODEL: db "AGY_DEFAULT_MODEL", 0
k_AGY_REASONING_EFFORT: db "AGY_REASONING_EFFORT", 0
k_AGY_PROMPT_CACHE: db "AGY_PROMPT_CACHE", 0
k_AGY_CACHE_RETENTION: db "AGY_CACHE_RETENTION", 0
k_AGY_TIER_LITE_MODEL: db "AGY_TIER_LITE_MODEL", 0
k_AGY_TIER_FLASH_MODEL: db "AGY_TIER_FLASH_MODEL", 0
k_AGY_TIER_PRO_MODEL: db "AGY_TIER_PRO_MODEL", 0
v_1000000: db "1000000", 0
v_131072: db "131072", 0
v_300: db "300", 0
v_1: db "1", 0
v_0: db "0", 0
v_60: db "60", 0
v_45: db "45", 0
v_10: db "10", 0
v_max: db "max", 0
v_default_src: db "default", 0
v_env_src: db "env", 0
v_envfile_src: db "env_file", 0
v_manifest_src: db "manifest", 0
v_key_placeholder1: db "sk-YOUR_API_KEY", 0
v_key_placeholder2: db "YOUR_API_KEY", 0
; config aliases
a_upstream: db "upstream", 0
a_upstream_base: db "upstream_base", 0
a_host: db "host", 0
a_proxy_host: db "proxy_host", 0
a_port: db "port", 0
a_proxy_port: db "proxy_port", 0
a_protocol: db "protocol", 0
a_proxy_protocol: db "proxy_protocol", 0
a_max_context: db "max_context", 0
a_max_output: db "max_output", 0
a_max_output_tokens: db "max_output_tokens", 0
a_timeout: db "timeout", 0
a_upstream_timeout: db "upstream_timeout", 0
a_failover: db "failover", 0
a_fallback_models: db "fallback_models", 0
a_cooldown: db "cooldown", 0
a_cooldown_seconds: db "cooldown_seconds", 0
a_max_retry_wait: db "max_retry_wait", 0
a_retry_deadline: db "retry_deadline", 0
a_retry_deadline_seconds: db "retry_deadline_seconds", 0
a_strict_stream: db "strict_stream", 0
a_strict_stream_termination: db "strict_stream_termination", 0
a_min_interval_ms: db "min_interval_ms", 0
a_sync_ttl: db "sync_ttl", 0
a_sync_ttl_seconds: db "sync_ttl_seconds", 0
a_sync_timeout: db "sync_timeout", 0
a_sync_timeout_seconds: db "sync_timeout_seconds", 0
a_extra_models: db "extra_models", 0
a_include_models: db "include_models", 0
a_exclude_models: db "exclude_models", 0
a_default_model: db "default_model", 0
a_model: db "model", 0
a_reasoning_effort: db "reasoning_effort", 0
a_prompt_cache: db "prompt_cache", 0
a_cache_retention: db "cache_retention", 0
a_tier_lite: db "tier_lite", 0
a_tier_lite_model: db "tier_lite_model", 0
a_tier_flash: db "tier_flash", 0
a_tier_flash_model: db "tier_flash_model", 0
a_tier_pro: db "tier_pro", 0
a_tier_pro_model: db "tier_pro_model", 0
align 8
config_alias_table:
dq a_upstream, k_AGY_PROVIDER_UPSTREAM_BASE
dq a_upstream_base, k_AGY_PROVIDER_UPSTREAM_BASE
dq a_host, k_AGY_PROXY_HOST
dq a_proxy_host, k_AGY_PROXY_HOST
dq a_port, k_AGY_PROXY_PORT
dq a_proxy_port, k_AGY_PROXY_PORT
dq a_protocol, k_AGY_PROXY_PROTOCOL
dq a_proxy_protocol, k_AGY_PROXY_PROTOCOL
dq a_max_context, k_AGY_MAX_CONTEXT
dq a_max_output, k_AGY_MAX_OUTPUT_TOKENS
dq a_max_output_tokens, k_AGY_MAX_OUTPUT_TOKENS
dq a_timeout, k_AGY_UPSTREAM_TIMEOUT
dq a_upstream_timeout, k_AGY_UPSTREAM_TIMEOUT
dq a_failover, k_AGY_FAILOVER
dq a_fallback_models, k_AGY_FALLBACK_MODELS
dq a_cooldown, k_AGY_COOLDOWN_SECONDS
dq a_cooldown_seconds, k_AGY_COOLDOWN_SECONDS
dq a_max_retry_wait, k_AGY_MAX_RETRY_WAIT
dq a_retry_deadline, k_AGY_RETRY_DEADLINE_SECONDS
dq a_retry_deadline_seconds, k_AGY_RETRY_DEADLINE_SECONDS
dq a_strict_stream, k_AGY_STRICT_STREAM_TERMINATION
dq a_strict_stream_termination, k_AGY_STRICT_STREAM_TERMINATION
dq a_min_interval_ms, k_AGY_MIN_INTERVAL_MS
dq a_sync_ttl, k_AGY_SYNC_TTL_SECONDS
dq a_sync_ttl_seconds, k_AGY_SYNC_TTL_SECONDS
dq a_sync_timeout, k_AGY_SYNC_TIMEOUT_SECONDS
dq a_sync_timeout_seconds, k_AGY_SYNC_TIMEOUT_SECONDS
dq a_extra_models, k_AGY_EXTRA_MODELS
dq a_include_models, k_AGY_INCLUDE_MODELS
dq a_exclude_models, k_AGY_EXCLUDE_MODELS
dq a_default_model, k_AGY_DEFAULT_MODEL
dq a_model, k_AGY_DEFAULT_MODEL
dq a_reasoning_effort, k_AGY_REASONING_EFFORT
dq a_prompt_cache, k_AGY_PROMPT_CACHE
dq a_cache_retention, k_AGY_CACHE_RETENTION
dq a_tier_lite, k_AGY_TIER_LITE_MODEL
dq a_tier_lite_model, k_AGY_TIER_LITE_MODEL
dq a_tier_flash, k_AGY_TIER_FLASH_MODEL
dq a_tier_flash_model, k_AGY_TIER_FLASH_MODEL
dq a_tier_pro, k_AGY_TIER_PRO_MODEL
dq a_tier_pro_model, k_AGY_TIER_PRO_MODEL
dq 0, 0
align 8
int_bounds_table:
dq k_AGY_PROXY_PORT, 1024, 65535
dq k_AGY_MAX_CONTEXT, 64000, 2000000
dq k_AGY_MAX_OUTPUT_TOKENS, 1024, 262144
dq k_AGY_UPSTREAM_TIMEOUT, 30, 900
dq k_AGY_COOLDOWN_SECONDS, 5, 300
dq k_AGY_MAX_RETRY_WAIT, 5, 120
dq k_AGY_RETRY_DEADLINE_SECONDS, 0, 120
dq k_AGY_MIN_INTERVAL_MS, 0, 10000
dq k_AGY_SYNC_TTL_SECONDS, 0, 86400
dq k_AGY_SYNC_TIMEOUT_SECONDS, 3, 120
dq 0, 0, 0
; choice strings
c_true: db "true", 0
c_false: db "false", 0
c_yes: db "yes", 0
c_no: db "no", 0
c_on: db "on", 0
c_off: db "off", 0
c_none: db "none", 0
c_minimal: db "minimal", 0
c_low: db "low", 0
c_medium: db "medium", 0
c_high: db "high", 0
c_xhigh: db "xhigh", 0
c_in_memory: db "in_memory", 0
c_24h: db "24h", 0
s_fmt_secret_err: db "Use 'agy provider set-key %s' or 'clear-key' to manage '%s'.", 0
s_fmt_unk_key: db "Unknown configuration key '%s'.", 0
s_fmt_empty_key: db "Configuration key cannot be empty.", 0
s_fmt_ctrl_err: db "Invalid control character in value for %s.", 0
s_fmt_bad_url: db "Invalid upstream URL for %s: '%s'", 0
s_fmt_bad_bool: db "%s must be boolean (0/1/true/false), got '%s'.", 0
s_fmt_bad_choice: db "%s must be one of allowed choices, got '%s'.", 0
s_fmt_bad_int: db "%s must be an integer between %ld and %ld.", 0
s_fmt_bad_extra_json: db "AGY_EXTRA_MODELS must be valid JSON array or object.", 0
s_fmt_bad_key: db "Invalid or empty API key.", 0
s_fmt_key_pfx: db "API key for '%s' must start with '%s'.", 0
s_fmt_key_fmt: db "API key format is invalid.", 0
s_fmt_native_no_cfg: db "Provider '%s' uses native OAuth and has no proxy/model env config.", 0
s_fmt_native_no_key: db "Provider '%s' uses native OAuth, not an API key.", 0
s_sec_api_key: db "_API_KEY", 0
s_sec_key: db "_KEY", 0
s_sec_secret: db "_SECRET", 0
s_sec_token: db "_TOKEN", 0
s_sec_password: db "_PASSWORD", 0
s_str_secret: db "SECRET", 0
s_str_token: db "TOKEN", 0
s_str_password: db "PASSWORD", 0
s_str_key: db "KEY", 0
s_str_models_suf: db "_MODELS", 0
section .text
; helper: copy cstr safely into fixed dst buffer
copy_cstr_buf:
push rbx
push r12
push r13
mov rbx, rdi
mov r12, rsi
mov r13, rdx
test r12, r12
jz .empty
test r13, r13
jbe .done
mov rdi, r12
call strlen wrt ..plt
mov rcx, rax
lea rdx, [r13-1]
cmp rcx, rdx
jbe .cp
mov rcx, rdx
.cp:
mov rdi, rbx
mov rsi, r12
mov rdx, rcx
mov r12, rcx
call memcpy wrt ..plt
mov byte [rbx+r12], 0
jmp .done
.empty:
test r13, r13
jz .done
mov byte [rbx], 0
.done:
pop r13
pop r12
pop rbx
ret
; void get_config_root(char *dst, size_t cap)
get_config_root:
push rbx
push r12
sub rsp, 8
mov rbx, rdi
mov r12, rsi
lea rdi, [rel s_env_prov_home]
call getenv wrt ..plt
test rax, rax
jz .def
mov rdi, rax
call strlen wrt ..plt
test rax, rax
jz .def
lea rdi, [rel s_env_prov_home]
call getenv wrt ..plt
mov rdi, rbx
mov rsi, rax
mov rdx, r12
call copy_cstr_buf
mov rdi, rbx
call cstr_trim_inplace
cmp byte [rbx], 0
jne .done
.def:
call get_home_dir
mov rdi, rbx
mov rsi, r12
mov rdx, rax
lea rcx, [rel s_cfg_sub]
call path_join
.done:
add rsp, 8
pop r12
pop rbx
ret
; void get_base_agy_settings_path(char *dst, size_t cap)
get_base_agy_settings_path:
push rbx
push r12
sub rsp, 8
mov rbx, rdi
mov r12, rsi
call get_home_dir
mov rdi, rbx
mov rsi, r12
mov rdx, rax
lea rcx, [rel s_base_settings_rel]
call path_join
add rsp, 8
pop r12
pop rbx
ret
; void get_provider_paths(arena_t *a, const char *provider_id, provider_paths_t *out)
get_provider_paths:
push rbx
push rbp
push r12
push r13
ALLOC_STACK 8216
mov rbx, rdi
mov r12, rsi
mov r13, rdx
lea rdi, [rsp]
mov esi, 4096
call get_config_root
lea rdi, [rsp+4096]
mov esi, 4096
lea rdx, [rsp]
lea rcx, [rel s_state_sub]
call path_join
lea rdi, [rsp]
mov esi, 4096
lea rdx, [rsp+4096]
mov rcx, r12
call path_join
mov rdi, rbx
lea rsi, [rsp]
call arena_strdup
mov [r13+PPATH_STATE_DIR], rax
; helper loop for subpaths
lea rdi, [rsp+4096]
mov esi, 4096
lea rdx, [rsp]
lea rcx, [rel s_env_fn]
call path_join
mov rdi, rbx
lea rsi, [rsp+4096]
call arena_strdup
mov [r13+PPATH_ENV_FILE], rax
lea rdi, [rsp+4096]
mov esi, 4096
lea rdx, [rsp]
lea rcx, [rel s_settings_fn]
call path_join
mov rdi, rbx
lea rsi, [rsp+4096]
call arena_strdup
mov [r13+PPATH_SETTINGS], rax
lea rdi, [rsp+4096]
mov esi, 4096
lea rdx, [rsp]
lea rcx, [rel s_cache_fn]
call path_join
mov rdi, rbx
lea rsi, [rsp+4096]
call arena_strdup
mov [r13+PPATH_CACHE], rax
lea rdi, [rsp+4096]
mov esi, 4096
lea rdx, [rsp]
lea rcx, [rel s_report_fn]
call path_join
mov rdi, rbx
lea rsi, [rsp+4096]
call arena_strdup
mov [r13+PPATH_REPORT], rax
lea rdi, [rsp+4096]
mov esi, 4096
lea rdx, [rsp]
lea rcx, [rel s_sessions_fn]
call path_join
mov rdi, rbx
lea rsi, [rsp+4096]
call arena_strdup
mov [r13+PPATH_SESSIONS], rax
lea rdi, [rsp+4096]
mov esi, 4096
lea rdx, [rsp]
lea rcx, [rel s_pid_fn]
call path_join
mov rdi, rbx
lea rsi, [rsp+4096]
call arena_strdup
mov [r13+PPATH_PID], rax
lea rdi, [rsp+4096]
mov esi, 4096
lea rdx, [rsp]
lea rcx, [rel s_log_fn]
call path_join
mov rdi, rbx
lea rsi, [rsp+4096]
call arena_strdup
mov [r13+PPATH_LOG], rax
lea rdi, [rsp+4096]
mov esi, 4096
lea rdx, [rsp]
lea rcx, [rel s_autostart_fn]
call path_join
mov rdi, rbx
lea rsi, [rsp+4096]
call arena_strdup
mov [r13+PPATH_AUTOSTART], rax
add rsp, 8216
pop r13
pop r12
pop rbp
pop rbx
ret
; int validate_provider_id(const char *id)
validate_provider_id:
push rbx
sub rsp, 64
test rdi, rdi
jz .no
mov rsi, rdi
lea rdi, [rsp]
mov edx, 64
call copy_cstr_buf
lea rdi, [rsp]
call cstr_trim_inplace
mov al, [rsp]
cmp al, 'a'
jb .chk_d0
cmp al, 'z'
jbe .first_ok
.chk_d0:
cmp al, '0'
jb .no
cmp al, '9'
ja .no
.first_ok:
lea rcx, [rsp+1]
mov edx, 1
.loop:
mov al, [rcx]
test al, al
jz .ok
cmp edx, 32
jae .no
cmp al, 'a'
jb .chk_up
cmp al, 'z'
jbe .next
.chk_up:
cmp al, '0'
jb .chk_sym
cmp al, '9'
jbe .next
.chk_sym:
cmp al, '.'
je .next
cmp al, '_'
je .next
cmp al, '-'
jne .no
.next:
inc rcx
inc edx
jmp .loop
.ok:
mov eax, 1
jmp .done
.no:
xor eax, eax
.done:
add rsp, 64
pop rbx
ret
; char *normalize_upstream_root(arena_t *a, const char *raw_url, const char *def_base)
normalize_upstream_root:
push rbx
push r12
push r13
sub rsp, 1024
mov rbx, rdi
mov r12, rdx
test rsi, rsi
jz .use_def
lea rdi, [rsp]
mov edx, 1024
call copy_cstr_buf
lea rdi, [rsp]
call cstr_trim_inplace
.strip_sl1:
lea rdi, [rsp]
call strlen wrt ..plt
test rax, rax
jz .use_def
cmp byte [rsp+rax-1], '/'
jne .chk_v1
mov byte [rsp+rax-1], 0
jmp .strip_sl1
.chk_v1:
lea rdi, [rsp]
lea rsi, [rel s_v1_suf]
call cstr_ends_with
test eax, eax
jz .dup_out
lea rdi, [rsp]
call strlen wrt ..plt
sub rax, 3
mov byte [rsp+rax], 0
.strip_sl2:
lea rdi, [rsp]
call strlen wrt ..plt
test rax, rax
jz .use_def
cmp byte [rsp+rax-1], '/'
jne .dup_out
mov byte [rsp+rax-1], 0
jmp .strip_sl2
.dup_out:
cmp byte [rsp], 0
je .use_def
mov rdi, rbx
lea rsi, [rsp]
call arena_strdup
jmp .done
.use_def:
mov rdi, rbx
mov rsi, r12
test rsi, rsi
jnz .d
lea rsi, [rel s_empty]
.d:
call arena_strdup
.done:
add rsp, 1024
pop r13
pop r12
pop rbx
ret
; jval_t *load_env_file(arena_t *a, const char *env_path)
load_env_file:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 40
; [0]=arena, [8]=obj, [16]=file_buf, [24]=file_len
mov [rsp], rdi
mov r12, rsi
call json_new_obj
mov [rsp+8], rax
test r12, r12
jz .ret_obj
mov rdi, r12
call is_regular_file
test eax, eax
jz .ret_obj
mov rdi, r12
lea rsi, [rsp+24]
call read_file_all
test rax, rax
jz .ret_obj
mov [rsp+16], rax
mov rbx, rax
mov r12, [rsp+24]
add r12, rbx
; skip optional UTF-8 BOM EF BB BF
cmp qword [rsp+24], 3
jb .line_loop
cmp byte [rbx], 0xEF
jne .line_loop
cmp byte [rbx+1], 0xBB
jne .line_loop
cmp byte [rbx+2], 0xBF
jne .line_loop
add rbx, 3
.line_loop:
cmp rbx, r12
jae .free_buf
mov r13, rbx
.find_eol:
cmp r13, r12
jae .got_eol
cmp byte [r13], 10
je .got_eol
inc r13
jmp .find_eol
.got_eol:
mov r14, rbx
mov r15, r13
lea rbx, [r13+1]
.trim_l:
cmp r14, r15
jae .line_loop
cmp byte [r14], ' '
ja .trim_r
inc r14
jmp .trim_l
.trim_r:
cmp r15, r14
jbe .line_loop
cmp byte [r15-1], ' '
ja .chk_comment
dec r15
jmp .trim_r
.chk_comment:
cmp byte [r14], '#'
je .line_loop
; strip optional leading "export " or "export\t"
mov rdx, r15
sub rdx, r14
cmp rdx, 7
jb .find_eq_start
cmp dword [r14], 0x6F707865
jne .find_eq_start
cmp word [r14+4], 0x7472
jne .find_eq_start
mov al, [r14+6]
cmp al, ' '
je .skip_exp
cmp al, 9
jne .find_eq_start
.skip_exp:
add r14, 7
.exp_ws:
cmp r14, r15
jae .line_loop
cmp byte [r14], ' '
ja .find_eq_start
inc r14
jmp .exp_ws
.find_eq_start:
; find '='
mov rbp, r14
.find_eq:
cmp rbp, r15
jae .line_loop
cmp byte [rbp], '='
je .got_eq
inc rbp
jmp .find_eq
.got_eq:
; key = r14..rbp trimmed right; val = rbp+1..r15 trimmed left
mov r8, rbp
.k_tr:
cmp r8, r14
jbe .line_loop
cmp byte [r8-1], ' '
ja .got_key
dec r8
jmp .k_tr
.got_key:
mov rdi, [rsp]
mov rsi, r14
mov rdx, r8
sub rdx, r14
call arena_strdup_n
mov r14, rax
lea r8, [rbp+1]
.v_tl:
cmp r8, r15
jae .empty_val
cmp byte [r8], ' '
ja .got_val
inc r8
jmp .v_tl
.got_val:
mov rax, r15
sub rax, r8
cmp rax, 2
jb .unq_val
mov cl, [r8]
cmp cl, "'"
je .sq_val
cmp cl, '"'
je .dq_val
.unq_val:
; strip inline " #..." or "\t#..."
mov r9, r8
.unq_hash:
cmp r9, r15
jae .unq_tr
cmp byte [r9], '#'
jne .unq_hn
cmp r9, r8
je .unq_cut
mov al, [r9-1]
cmp al, ' '
je .unq_cut
cmp al, 9
je .unq_cut
.unq_hn:
inc r9
jmp .unq_hash
.unq_cut:
mov r15, r9
.unq_tr:
cmp r15, r8
jbe .empty_val
cmp byte [r15-1], ' '
ja .mk_val
dec r15
jmp .unq_tr
.sq_val:
inc r8
mov r9, r8
.sq_scan:
cmp r9, r15
jae .mk_val
cmp byte [r9], "'"
je .sq_end
inc r9
jmp .sq_scan
.sq_end:
mov r15, r9
jmp .mk_val
.dq_val:
lea rbp, [r8+1]
mov rdx, r15
sub rdx, rbp
lea rdi, [rdx+1]
call malloc wrt ..plt
test rax, rax
jnz .dq_buf_ok
mov r8, rbp
jmp .mk_val
.dq_buf_ok:
mov r13, rax
xor ecx, ecx
.dq_scan:
cmp rbp, r15
jae .dq_done
mov al, [rbp]
cmp al, '"'
je .dq_done
cmp al, '\'
jne .dq_emit
inc rbp
cmp rbp, r15
jae .dq_done
mov al, [rbp]
cmp al, 'n'
jne .dq_er
mov al, 10
jmp .dq_emit
.dq_er:
cmp al, 'r'
jne .dq_et
mov al, 13
jmp .dq_emit
.dq_et:
cmp al, 't'
jne .dq_emit
mov al, 9
.dq_emit:
mov [r13+rcx], al
inc rcx
inc rbp
jmp .dq_scan
.dq_done:
mov byte [r13+rcx], 0
mov rdi, [rsp]
mov rsi, r13
mov rdx, rcx
call json_new_str_n
mov rbp, rax
mov rdi, r13
call free wrt ..plt
mov rax, rbp
jmp .set_kv
.mk_val:
mov rdx, r15
sub rdx, r8
mov rdi, [rsp]
mov rsi, r8
call json_new_str_n
jmp .set_kv
.empty_val:
mov rdi, [rsp]
lea rsi, [rel s_empty]
xor edx, edx
call json_new_str_n
.set_kv:
mov rdi, [rsp]
mov rsi, [rsp+8]
mov rdx, r14
mov rcx, rax
call json_obj_set
jmp .line_loop
.free_buf:
mov rdi, [rsp+16]
call free wrt ..plt
.ret_obj:
mov rax, [rsp+8]
add rsp, 40
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; void init_builtin_manifest(const char *id, provider_manifest_t *m)
init_builtin_manifest:
push rbx
push r12
sub rsp, 8
mov rbx, rdi
mov r12, rsi
mov rdi, r12
xor esi, esi
mov edx, PM_SIZE
call memset wrt ..plt
mov rdi, rbx
lea rsi, [rel s_google]
call cstr_eq
test eax, eax
jz .chk_vilao
lea rdi, [r12+PM_ID]
lea rsi, [rel s_google]
mov edx, 64
call copy_cstr_buf
lea rdi, [r12+PM_LABEL]
lea rsi, [rel s_google]
mov edx, 128
call copy_cstr_buf
lea rdi, [r12+PM_DESC]
lea rsi, [rel s_google_desc]
mov edx, 256
call copy_cstr_buf
lea rdi, [r12+PM_KIND]
lea rsi, [rel s_native]
mov edx, 32
call copy_cstr_buf
mov dword [r12+PM_BUILTIN], 1
jmp .done
.chk_vilao:
mov rdi, rbx
lea rsi, [rel s_vilao]
call cstr_eq
test eax, eax
jz .done
lea rdi, [r12+PM_ID]
lea rsi, [rel s_vilao]
mov edx, 64
call copy_cstr_buf
lea rdi, [r12+PM_LABEL]
lea rsi, [rel s_vilao]
mov edx, 128
call copy_cstr_buf
lea rdi, [r12+PM_DESC]
lea rsi, [rel s_vilao_desc]
mov edx, 256
call copy_cstr_buf
lea rdi, [r12+PM_KIND]
lea rsi, [rel s_proxy]
mov edx, 32
call copy_cstr_buf
mov dword [r12+PM_BUILTIN], 1
mov dword [r12+PM_PORT], 18789
lea rdi, [r12+PM_UPSTREAM]
lea rsi, [rel s_vilao_up]
mov edx, 512
call copy_cstr_buf
lea rdi, [r12+PM_PROTO]
lea rsi, [rel s_auto]
mov edx, 32
call copy_cstr_buf
lea rdi, [r12+PM_MODELS_PATH]
lea rsi, [rel s_models_p]
mov edx, 256
call copy_cstr_buf
lea rdi, [r12+PM_CHAT_PATH]
lea rsi, [rel s_chat_p]
mov edx, 256
call copy_cstr_buf
lea rdi, [r12+PM_AUTH_HDR]
lea rsi, [rel s_auth_hdr]
mov edx, 128
call copy_cstr_buf
lea rdi, [r12+PM_AUTH_PFX]
lea rsi, [rel s_bearer_sp]
mov edx, 128
call copy_cstr_buf
lea rdi, [r12+PM_KEY_PFX]
lea rsi, [rel s_vilao_kpfx]
mov edx, 64
call copy_cstr_buf
lea rdi, [r12+PM_ENV_KEY_VAR]
lea rsi, [rel s_vilao_keyvar]
mov edx, 128
call copy_cstr_buf
lea rdi, [r12+PM_ENV_BASE_VAR]
lea rsi, [rel s_vilao_basevar]
mov edx, 128
call copy_cstr_buf
lea rdi, [r12+PM_DOCS_URL]
lea rsi, [rel s_vilao_docs]
mov edx, 256
call copy_cstr_buf
.done:
add rsp, 8
pop r12
pop rbx
ret
; void make_upper_slug(const char *id, char *dst, size_t cap)
make_upper_slug:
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
cmp al, 'a'
jb .chk_dig
cmp al, 'z'
ja .chk_dig
sub al, 32
jmp .emit
.chk_dig:
cmp al, 'A'
jb .chk_n
cmp al, 'Z'
jbe .emit
.chk_n:
cmp al, '0'
jb .uscore
cmp al, '9'
jbe .emit
.uscore:
cmp ecx, 0
je .skip
cmp byte [rsi+rcx-1], '_'
je .skip
mov al, '_'
.emit:
mov [rsi+rcx], al
inc rcx
.skip:
inc rdi
jmp .loop
.term:
cmp ecx, 0
je .z
cmp byte [rsi+rcx-1], '_'
jne .z
dec rcx
.z:
mov byte [rsi+rcx], 0
.done:
ret
; void normalize_manifest(arena_t *a, const jval_t *raw_obj, const char *provider_id, provider_manifest_t *out)
normalize_manifest:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 392
; [0..63]=upper_slug, [64..191]=tmp, [192..255]=id_buf
mov rbx, rdi
mov r12, rsi
mov r13, rdx
mov r14, rcx
mov rdi, r13
mov rsi, r14
call init_builtin_manifest
lea rdi, [r14+PM_ID]
mov rsi, r13
mov edx, 64
call copy_cstr_buf
lea rdi, [r14+PM_ID]
call cstr_lower_inplace
lea rdi, [r14+PM_ID]
lea rsi, [rel s_google]
call cstr_eq
mov r15d, eax
test r15d, r15d
jnz .chk_vilao_flag
lea rdi, [r14+PM_ID]
lea rsi, [rel s_vilao]
call cstr_eq
.chk_vilao_flag:
mov [r14+PM_BUILTIN], eax
test r12, r12
jz .apply_defaults
cmp qword [r12+JVAL_TYPE], J_OBJ
jne .apply_defaults
; extract string fields if present
mov rdi, r12
lea rsi, [rel s_k_label]
lea rdx, [r14+PM_LABEL]
call json_obj_get_str
lea rdi, [r14+PM_LABEL]
mov rsi, rax
mov edx, 128
call copy_cstr_buf
mov rdi, r12
lea rsi, [rel s_k_desc]
lea rdx, [r14+PM_DESC]
call json_obj_get_str
lea rdi, [r14+PM_DESC]
mov rsi, rax
mov edx, 256
call copy_cstr_buf
mov rdi, r12
lea rsi, [rel s_k_kind]
lea rdx, [r14+PM_KIND]
call json_obj_get_str
lea rdi, [r14+PM_KIND]
mov rsi, rax
mov edx, 32
call copy_cstr_buf
lea rdi, [r14+PM_KIND]
call cstr_trim_inplace
lea rdi, [r14+PM_KIND]
call cstr_lower_inplace
mov rdi, r12
lea rsi, [rel s_k_port]
mov edx, [r14+PM_PORT]
call json_obj_get_int
mov [r14+PM_PORT], eax
mov rdi, r12
lea rsi, [rel s_k_docs]
lea rdx, [r14+PM_DOCS_URL]
call json_obj_get_str
lea rdi, [r14+PM_DOCS_URL]
mov rsi, rax
mov edx, 256
call copy_cstr_buf
.apply_defaults:
cmp byte [r14+PM_LABEL], 0
jne .chk_desc
lea rdi, [r14+PM_LABEL]
lea rsi, [r14+PM_ID]
mov edx, 128
call copy_cstr_buf
.chk_desc:
cmp byte [r14+PM_DESC], 0
jne .chk_kind
lea rdi, [r14+PM_DESC]
lea rsi, [r14+PM_LABEL]
mov edx, 256
call copy_cstr_buf
.chk_kind:
lea rdi, [r14+PM_KIND]
lea rsi, [rel s_native]
call cstr_eq
test eax, eax
jnz .done
lea rdi, [r14+PM_KIND]
lea rsi, [rel s_direct_gemini]
call cstr_eq
test eax, eax
jnz .non_native
lea rdi, [r14+PM_KIND]
lea rsi, [rel s_proxy]
mov edx, 32
call copy_cstr_buf
.non_native:
; upstream_base
test r12, r12
jz .norm_up
mov rdi, r12
lea rsi, [rel s_k_upstream]
lea rdx, [r14+PM_UPSTREAM]
call json_obj_get_str
mov rsi, rax
jmp .do_norm_up
.norm_up:
lea rsi, [r14+PM_UPSTREAM]
.do_norm_up:
mov rdi, rbx
lea rdx, [r14+PM_UPSTREAM]
call normalize_upstream_root
lea rdi, [r14+PM_UPSTREAM]
mov rsi, rax
mov edx, 512
call copy_cstr_buf
; upstream_protocol
cmp byte [r14+PM_PROTO], 0
jne .chk_raw_proto
lea rdi, [r14+PM_PROTO]
lea rsi, [rel s_auto]
mov edx, 32
call copy_cstr_buf
.chk_raw_proto:
test r12, r12
jz .models_p
mov rdi, r12
lea rsi, [rel s_k_proto]
lea rdx, [r14+PM_PROTO]
call json_obj_get_str
lea rdi, [r14+PM_PROTO]
mov rsi, rax
mov edx, 32
call copy_cstr_buf
lea rdi, [r14+PM_PROTO]
call cstr_lower_inplace
.models_p:
cmp byte [r14+PM_MODELS_PATH], 0
jne .chk_raw_mp
lea rdi, [r14+PM_MODELS_PATH]
lea rsi, [rel s_models_p]
mov edx, 256
call copy_cstr_buf
.chk_raw_mp:
test r12, r12
jz .chat_p
mov rdi, r12
lea rsi, [rel s_k_mpath]
call json_obj_get
test rax, rax
jz .chat_p
cmp qword [rax+JVAL_TYPE], J_STR
jne .chat_p
lea rdi, [r14+PM_MODELS_PATH]
mov rsi, [rax+JVAL_VAL]
mov edx, 256
call copy_cstr_buf
.chat_p:
cmp byte [r14+PM_CHAT_PATH], 0
jne .chk_raw_cp
lea rdi, [r14+PM_CHAT_PATH]
lea rsi, [rel s_chat_p]
mov edx, 256
call copy_cstr_buf
.chk_raw_cp:
test r12, r12
jz .auth_h
mov rdi, r12
lea rsi, [rel s_k_cpath]
call json_obj_get
test rax, rax
jz .auth_h
cmp qword [rax+JVAL_TYPE], J_STR
jne .auth_h
lea rdi, [r14+PM_CHAT_PATH]
mov rsi, [rax+JVAL_VAL]
mov edx, 256
call copy_cstr_buf
.auth_h:
cmp byte [r14+PM_AUTH_HDR], 0
jne .chk_raw_ah
lea rdi, [r14+PM_AUTH_HDR]
lea rsi, [rel s_auth_hdr]
mov edx, 128
call copy_cstr_buf
.chk_raw_ah:
test r12, r12
jz .auth_p
mov rdi, r12
lea rsi, [rel s_k_ahdr]
lea rdx, [r14+PM_AUTH_HDR]
call json_obj_get_str
lea rdi, [r14+PM_AUTH_HDR]
mov rsi, rax
mov edx, 128
call copy_cstr_buf
.auth_p:
test r12, r12
jz .chk_ap_def
mov rdi, r12
lea rsi, [rel s_k_apfx]
call json_obj_get
test rax, rax
jz .chk_ap_def
cmp qword [rax+JVAL_TYPE], J_STR
jne .chk_ap_def
lea rdi, [r14+PM_AUTH_PFX]
mov rsi, [rax+JVAL_VAL]
mov edx, 128
call copy_cstr_buf
jmp .key_p
.chk_ap_def:
cmp dword [r14+PM_BUILTIN], 0
jne .key_p
lea rdi, [r14+PM_AUTH_HDR]
lea rsi, [rel s_auth_hdr]
call cstr_ieq
test eax, eax
jz .empty_ap
lea rdi, [r14+PM_AUTH_PFX]
lea rsi, [rel s_bearer_sp]
mov edx, 128
call copy_cstr_buf
jmp .key_p
.empty_ap:
mov byte [r14+PM_AUTH_PFX], 0
.key_p:
test r12, r12
jz .env_vars
mov rdi, r12
lea rsi, [rel s_k_kpfx]
lea rdx, [r14+PM_KEY_PFX]
call json_obj_get_str
lea rdi, [r14+PM_KEY_PFX]
mov rsi, rax
mov edx, 64
call copy_cstr_buf
.env_vars:
lea rdi, [r14+PM_ID]
lea rsi, [rsp]
mov edx, 64
call make_upper_slug
cmp byte [r14+PM_ENV_KEY_VAR], 0
jne .chk_raw_ekv
lea rdi, [r14+PM_ENV_KEY_VAR]
mov esi, 128
lea rdx, [rel s_fmt_agy_kvar]
lea rcx, [rsp]
xor eax, eax
call snprintf wrt ..plt
.chk_raw_ekv:
test r12, r12
jz .ebv
mov rdi, r12
lea rsi, [rel s_k_ekvar]
lea rdx, [r14+PM_ENV_KEY_VAR]
call json_obj_get_str
lea rdi, [r14+PM_ENV_KEY_VAR]
mov rsi, rax
mov edx, 128
call copy_cstr_buf
.ebv:
cmp byte [r14+PM_ENV_BASE_VAR], 0
jne .chk_raw_ebv
lea rdi, [r14+PM_ENV_BASE_VAR]
mov esi, 128
lea rdx, [rel s_fmt_agy_bvar]
lea rcx, [rsp]
xor eax, eax
call snprintf wrt ..plt
.chk_raw_ebv:
test r12, r12
jz .json_sub
mov rdi, r12
lea rsi, [rel s_k_ebvar]
lea rdx, [r14+PM_ENV_BASE_VAR]
call json_obj_get_str
lea rdi, [r14+PM_ENV_BASE_VAR]
mov rsi, rax
mov edx, 128
call copy_cstr_buf
.json_sub:
test r12, r12
jz .done
mov rdi, r12
lea rsi, [rel s_k_ehdrs]
call json_obj_get
test rax, rax
jz .chk_stat
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .chk_stat
mov [r14+PM_EXTRA_HDRS], rax
.chk_stat:
mov rdi, r12
lea rsi, [rel s_k_static]
call json_obj_get
test rax, rax
jz .done
cmp qword [rax+JVAL_TYPE], J_ARR
jne .done
mov [r14+PM_STATIC_MODELS], rax
.done:
add rsp, 392
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; int load_all_providers(arena_t *a, provider_manifest_t **out_arr, size_t *out_count)
load_all_providers:
push rbx
push rbp
push r12
push r13
push r14
push r15
ALLOC_STACK 8248
; [0..4095]=pdir, [4096..8191]=fpath, [8192]=arr_ptr, [8200]=cnt, [8208]=cap, [8216]=dirp, [8224]=flen
mov rbx, rdi
mov r12, rsi
mov r13, rdx
mov qword [rsp+8200], 2
mov qword [rsp+8208], 16
mov rdi, rbx
mov esi, (16 * PM_SIZE)
call arena_alloc
mov [rsp+8192], rax
mov rdi, rbx
xor esi, esi
lea rdx, [rel s_google]
mov rcx, rax
call normalize_manifest
mov rdi, rbx
xor esi, esi
lea rdx, [rel s_vilao]
mov rcx, [rsp+8192]
add rcx, PM_SIZE
call normalize_manifest
lea rdi, [rsp+4096]
mov esi, 4096
call get_config_root
lea rdi, [rsp]
mov esi, 4096
lea rdx, [rsp+4096]
lea rcx, [rel s_prov_d]
call path_join
lea rdi, [rsp]
call is_directory
test eax, eax
jz .finish
lea rdi, [rsp]
call opendir wrt ..plt
test rax, rax
jz .finish
mov [rsp+8216], rax
.dir_loop:
mov rdi, [rsp+8216]
call readdir wrt ..plt
test rax, rax
jz .dir_done
lea r14, [rax+DIRENT_OFF_NAME]
mov rdi, r14
lea rsi, [rel s_dot_json]
call cstr_ends_with
test eax, eax
jz .dir_loop
mov rdi, r14
call strlen wrt ..plt
sub rax, 5
cmp rax, 0
jle .dir_loop
cmp rax, 32
ja .dir_loop
mov rdi, rbx
mov rsi, r14
mov rdx, rax
call arena_strdup_n
mov r15, rax
mov rdi, r15
call cstr_lower_inplace
mov rdi, r15
call validate_provider_id
test eax, eax
jz .dir_loop
lea rdi, [rsp+4096]
mov esi, 4096
lea rdx, [rsp]
mov rcx, r14
call path_join
lea rdi, [rsp+4096]
lea rsi, [rsp+8224]
call read_file_all
test rax, rax
jz .dir_loop
mov rbp, rax
mov rdi, rbx
mov rsi, rbp
mov rdx, [rsp+8224]
call json_parse
mov [rsp+8240], rax
mov rdi, rbp
call free wrt ..plt
mov rax, [rsp+8240]
test rax, rax
jz .dir_loop
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .dir_loop
; check if id already exists in array
xor r14d, r14d
.find_slot:
cmp r14, [rsp+8200]
jae .append_slot
imul rax, r14, PM_SIZE
add rax, [rsp+8192]
mov [rsp+8232], rax
mov rdi, rax
mov rsi, r15
call cstr_eq
test eax, eax
jz .next_slot
mov rax, [rsp+8232]
jmp .overwrite_slot
.next_slot:
inc r14
jmp .find_slot
.append_slot:
mov rax, [rsp+8200]
cmp rax, [rsp+8208]
jb .do_app
mov rcx, [rsp+8208]
shl rcx, 1
mov [rsp+8208], rcx
imul rsi, rcx, PM_SIZE
mov rdi, rbx
call arena_alloc
mov rdi, rax
mov rsi, [rsp+8192]
imul rdx, [rsp+8200], PM_SIZE
mov [rsp+8192], rax
call memcpy wrt ..plt
.do_app:
imul rax, [rsp+8200], PM_SIZE
add rax, [rsp+8192]
inc qword [rsp+8200]
.overwrite_slot:
mov rdi, rbx
mov rsi, [rsp+8240]
mov rdx, r15
mov rcx, rax
call normalize_manifest
jmp .dir_loop
.dir_done:
mov rdi, [rsp+8216]
call closedir wrt ..plt
.finish:
mov rax, [rsp+8192]
mov [r12], rax
mov rax, [rsp+8200]
mov [r13], rax
mov eax, 1
add rsp, 8248
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; provider_manifest_t *find_provider_manifest(provider_manifest_t *arr, size_t count, const char *id)
find_provider_manifest:
push rbx
push r12
push r13
sub rsp, 64
test rsi, rsi
jz .none
test rdx, rdx
jz .none
mov rbx, rdi
mov r12, rsi
mov rdi, rsp
mov rsi, rdx
mov edx, 64
call copy_cstr_buf
mov rdi, rsp
call cstr_trim_inplace
mov rdi, rsp
call cstr_lower_inplace
xor r13d, r13d
.loop:
cmp r13, r12
jae .none
mov rdi, rbx
mov rsi, rsp
call cstr_eq
test eax, eax
jnz .found
add rbx, PM_SIZE
inc r13
jmp .loop
.found:
mov rax, rbx
jmp .done
.none:
xor eax, eax
.done:
add rsp, 64
pop r13
pop r12
pop rbx
ret
; void get_default_provider_id(provider_manifest_t *arr, size_t count, char *out_buf, size_t out_cap)
get_default_provider_id:
push rbx
push rbp
push r12
push r13
push r14
push r15
ALLOC_STACK 8248
; [0..4095]=cfg_root, [4096..8191]=cfg_path, [8192..8239]=arena/len
mov rbx, rdi
mov r12, rsi
mov r13, rdx
mov r14, rcx
lea rdi, [rel s_env_def_prov]
call getenv wrt ..plt
test rax, rax
jz .chk_cfg_file
mov rdi, rbx
mov rsi, r12
mov rdx, rax
call find_provider_manifest
test rax, rax
jz .chk_cfg_file
mov rdi, r13
mov rsi, rax
mov rdx, r14
call copy_cstr_buf
jmp .done
.chk_cfg_file:
lea rdi, [rsp]
mov esi, 4096
call get_config_root
lea rdi, [rsp+4096]
mov esi, 4096
lea rdx, [rsp]
lea rcx, [rel s_cfg_json]
call path_join
lea rdi, [rsp+4096]
call is_regular_file
test eax, eax
jz .use_google
lea rdi, [rsp+4096]
lea rsi, [rsp+8224]
call read_file_all
test rax, rax
jz .use_google
mov r15, rax
lea rdi, [rsp+8192]
call arena_init
lea rdi, [rsp+8192]
mov rsi, r15
mov rdx, [rsp+8224]
call json_parse
mov rbp, rax
mov rdi, r15
call free wrt ..plt
test rbp, rbp
jz .destroy_fb
cmp qword [rbp+JVAL_TYPE], J_OBJ
jne .destroy_fb
mov rdi, rbp
lea rsi, [rel s_def_prov_key]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rbx
mov rsi, r12
mov rdx, rax
call find_provider_manifest
test rax, rax
jz .destroy_fb
mov rdi, r13
mov rsi, rax
mov rdx, r14
call copy_cstr_buf
lea rdi, [rsp+8192]
call arena_destroy
jmp .done
.destroy_fb:
lea rdi, [rsp+8192]
call arena_destroy
.use_google:
mov rdi, r13
lea rsi, [rel s_google]
mov rdx, r14
call copy_cstr_buf
.done:
add rsp, 8248
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; int set_default_provider_id(arena_t *a, const char *provider_id, char *out_id, size_t out_cap, char *err_buf, size_t err_cap)
set_default_provider_id:
push rbx
push rbp
push r12
push r13
push r14
push r15
ALLOC_STACK 8344
; [0..4095]=cfg_root, [4096..8191]=cfg_path, [8192..8255]=id_buf, [8256]=manifests, [8264]=count, [8272]=len, [8280..8303]=sb
mov rbx, rdi
mov r12, rsi
mov r13, rdx
mov r14, rcx
mov r15, r8
mov [rsp+8320], r9
mov rdi, rbx
lea rsi, [rsp+8256]
lea rdx, [rsp+8264]
call load_all_providers
mov rdi, [rsp+8256]
mov rsi, [rsp+8264]
mov rdx, r12
call find_provider_manifest
test rax, rax
jnz .found
mov rdi, r15
mov rsi, [rsp+8320]
lea rdx, [rel s_fmt_unk_prov]
mov rcx, r12
xor eax, eax
call snprintf wrt ..plt
xor eax, eax
jmp .done
.found:
mov r12, rax
lea rdi, [rsp]
mov esi, 4096
call get_config_root
lea rdi, [rsp+4096]
mov esi, 4096
lea rdx, [rsp]
lea rcx, [rel s_cfg_json]
call path_join
mov rdi, rbx
call json_new_obj
mov rbp, rax
lea rdi, [rsp+4096]
call is_regular_file
test eax, eax
jz .set_key
lea rdi, [rsp+4096]
lea rsi, [rsp+8272]
call read_file_all
test rax, rax
jz .set_key
mov [rsp+8312], rax
mov rdi, rbx
mov rsi, rax
mov rdx, [rsp+8272]
call json_parse
mov [rsp+8304], rax
mov rdi, [rsp+8312]
call free wrt ..plt
mov rax, [rsp+8304]
test rax, rax
jz .set_key
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .set_key
mov rbp, rax
.set_key:
mov rdi, rbx
mov rsi, rbp
lea rdx, [rel s_def_prov_key]
mov rcx, r12
call json_obj_set_str
lea rdi, [rsp+8280]
mov esi, 256
call sb_init
mov rdi, rbp
lea rsi, [rsp+8280]
mov edx, 2
call json_write
lea rdi, [rsp+8280]
mov esi, 10
call sb_append_char
lea rdi, [rsp+4096]
mov rsi, [rsp+8280+SB_DATA]
mov rdx, [rsp+8280+SB_LEN]
mov ecx, 0x1A4
call write_text_atomic
mov r15d, eax
lea rdi, [rsp+8280]
call sb_free
test r15d, r15d
jz .done_0
mov rdi, r13
mov rsi, r12
mov rdx, r14
call copy_cstr_buf
mov eax, 1
jmp .done
.done_0:
xor eax, eax
.done:
add rsp, 8344
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; size_t ordered_provider_ids(provider_manifest_t *arr, size_t count, const char **out_ids)
ordered_provider_ids:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 88
; [0..63]=def_id, [64]=out_cnt, [72]=custom_start
mov rbx, rdi
mov r12, rsi
mov r13, rdx
lea rdx, [rsp]
mov ecx, 64
call get_default_provider_id
mov qword [rsp+64], 0
; add default if exists
mov rdi, rbx
mov rsi, r12
lea rdx, [rsp]
call find_provider_manifest
test rax, rax
jz .add_builtins
mov rcx, [rsp+64]
mov [r13+rcx*8], rax
inc qword [rsp+64]
.add_builtins:
mov rdi, rbx
mov rsi, r12
lea rdx, [rel s_google]
call find_provider_manifest
test rax, rax
jz .try_vilao
mov r14, rax
mov rdi, r14
lea rsi, [rsp]
call cstr_eq
test eax, eax
jnz .try_vilao
mov rcx, [rsp+64]
mov [r13+rcx*8], r14
inc qword [rsp+64]
.try_vilao:
mov rdi, rbx
mov rsi, r12
lea rdx, [rel s_vilao]
call find_provider_manifest
test rax, rax
jz .collect_custom
mov r14, rax
mov rdi, r14
lea rsi, [rsp]
call cstr_eq
test eax, eax
jnz .collect_custom
mov rcx, [rsp+64]
mov [r13+rcx*8], r14
inc qword [rsp+64]
.collect_custom:
mov rax, [rsp+64]
mov [rsp+72], rax
xor r14d, r14d
.cust_loop:
cmp r14, r12
jae .sort_custom
imul rax, r14, PM_SIZE
lea r15, [rbx+rax]
; check not already in out_ids[0..out_cnt)
xor ebp, ebp
.dup_chk:
cmp rbp, [rsp+64]
jae .add_cust
mov rdi, [r13+rbp*8]
mov rsi, r15
call cstr_eq
test eax, eax
jnz .next_cust
inc rbp
jmp .dup_chk
.add_cust:
mov rcx, [rsp+64]
mov [r13+rcx*8], r15
inc qword [rsp+64]
.next_cust:
inc r14
jmp .cust_loop
.sort_custom:
mov r14, [rsp+72]
.outer_sort:
mov rcx, [rsp+64]
cmp r14, rcx
jae .ret_cnt
lea r15, [r14+1]
.inner_sort:
cmp r15, [rsp+64]
jae .outer_next
mov rdi, [r13+r14*8]
mov rsi, [r13+r15*8]
call strcmp wrt ..plt
test eax, eax
jle .inner_next
mov r8, [r13+r14*8]
mov r9, [r13+r15*8]
mov [r13+r14*8], r9
mov [r13+r15*8], r8
.inner_next:
inc r15
jmp .inner_sort
.outer_next:
inc r14
jmp .outer_sort
.ret_cnt:
mov rax, [rsp+64]
add rsp, 88
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; int is_local_port_free(int port)
is_local_port_free:
push rbx
sub rsp, 32
mov ebx, edi
mov edi, AF_INET
mov esi, SOCK_STREAM
xor edx, edx
call socket wrt ..plt
cmp rax, -1
je .no_sock
mov r8, rax
mov qword [rsp], 0
mov qword [rsp+8], 0
mov word [rsp], AF_INET
mov edi, ebx
push r8
sub rsp, 8
call htons wrt ..plt
add rsp, 8
pop r8
mov word [rsp+2], ax
mov edi, AF_INET
lea rsi, [rel s_loopback]
lea rdx, [rsp+4]
push r8
sub rsp, 8
call inet_pton wrt ..plt
add rsp, 8
pop r8
mov rdi, r8
lea rsi, [rsp]
mov edx, 16
push r8
sub rsp, 8
call bind wrt ..plt
mov ebx, eax
add rsp, 8
pop r8
mov rdi, r8
call closesocket_fd
test ebx, ebx
sete al
movzx eax, al
jmp .done
.no_sock:
xor eax, eax
.done:
add rsp, 32
pop rbx
ret
; int allocate_proxy_port(provider_manifest_t *arr, size_t count)
allocate_proxy_port:
push rbx
push r12
push r13
mov rbx, rdi
mov r12, rsi
mov r13d, 18789
.cand_loop:
cmp r13d, 19999
jge .ret_port
xor ecx, ecx
mov rdx, rbx
.used_loop:
cmp rcx, r12
jae .chk_bind
cmp dword [rdx+PM_PORT], r13d
je .next_cand
add rdx, PM_SIZE
inc rcx
jmp .used_loop
.chk_bind:
mov edi, r13d
call is_local_port_free
test eax, eax
jnz .ret_port
.next_cand:
inc r13d
jmp .cand_loop
.ret_port:
mov eax, r13d
pop r13
pop r12
pop rbx
ret
; jval_t *parse_config_list(arena_t *a, const char *raw_val)
parse_config_list:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 24
; [0]=arena, [8]=res_arr
mov [rsp], rdi
mov rbx, rsi
call json_new_arr
mov [rsp+8], rax
test rbx, rbx
jz .done
mov rdi, rbx
call cstr_dup
test rax, rax
jz .done
mov r12, rax
mov rdi, r12
call cstr_trim_inplace
cmp byte [r12], 0
je .free_copy
cmp byte [r12], '['
jne .split_comma
mov rdi, r12
call strlen wrt ..plt
mov rdi, [rsp]
mov rsi, r12
mov rdx, rax
call json_parse
test rax, rax
jz .split_comma
cmp qword [rax+JVAL_TYPE], J_ARR
jne .split_comma
mov rbp, [rax+JVAL_VAL]
.jarr_loop:
test rbp, rbp
jz .free_copy
mov r13, [rbp+JELEM_VAL]
cmp qword [r13+JVAL_TYPE], J_STR
jne .jarr_next
mov rdi, [r13+JVAL_VAL]
call cstr_dup
test rax, rax
jz .jarr_next
mov r14, rax
mov rdi, r14
call cstr_trim_inplace
cmp byte [r14], 0
je .jarr_free_s
; dedup check in res_arr
mov r15, [rsp+8]
mov r8, [r15+JVAL_VAL]
.j_dedup:
test r8, r8
jz .j_add
mov r9, [r8+JELEM_VAL]
mov rdi, [r9+JVAL_VAL]
mov rsi, r14
push r8
sub rsp, 8
call strcmp wrt ..plt
add rsp, 8
pop r8
test eax, eax
jz .jarr_free_s
mov r8, [r8+JELEM_NEXT]
jmp .j_dedup
.j_add:
mov rdi, [rsp]
mov rsi, r14
call json_new_str
mov rdi, [rsp]
mov rsi, [rsp+8]
mov rdx, rax
call json_arr_append
.jarr_free_s:
mov rdi, r14
call free wrt ..plt
.jarr_next:
mov rbp, [rbp+JELEM_NEXT]
jmp .jarr_loop
.split_comma:
mov r13, r12
.c_loop:
cmp byte [r13], 0
je .free_copy
mov r14, r13
.find_comma:
mov al, [r14]
test al, al
jz .tok_end
cmp al, ','
je .tok_end
inc r14
jmp .find_comma
.tok_end:
mov rbp, r14
cmp byte [r14], ','
jne .last_tok
mov byte [r14], 0
inc r14
.last_tok:
mov rdi, r13
call cstr_trim_inplace
cmp byte [r13], 0
je .c_next
mov r15, [rsp+8]
mov r8, [r15+JVAL_VAL]
.c_dedup:
test r8, r8
jz .c_add
mov r9, [r8+JELEM_VAL]
mov rdi, [r9+JVAL_VAL]
mov rsi, r13
push r8
sub rsp, 8
call strcmp wrt ..plt
add rsp, 8
pop r8
test eax, eax
jz .c_next
mov r8, [r8+JELEM_NEXT]
jmp .c_dedup
.c_add:
mov rdi, [rsp]
mov rsi, r13
call json_new_str
mov rdi, [rsp]
mov rsi, [rsp+8]
mov rdx, rax
call json_arr_append
.c_next:
mov r13, r14
jmp .c_loop
.free_copy:
mov rdi, r12
call free wrt ..plt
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
; internal lookup_key3(arena, file_obj, k1, k2, k3, default_val, out_source_opt) -> arena-duped trimmed str
lookup_key3:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 40
; [0]=arena, [8]=file_obj, [16]=def, [24]=out_src, [32..39]=temp
mov [rsp], rdi
mov [rsp+8], rsi
mov r12, rdx
mov r13, rcx
mov r14, r8
mov [rsp+16], r9
mov rax, [rsp+96]
mov [rsp+24], rax
; check env k1, k2, k3
lea rbp, [rel s_empty]
mov rdi, r12
call check_env_nonempty
test rax, rax
jnz .from_env
mov rdi, r13
call check_env_nonempty
test rax, rax
jnz .from_env
mov rdi, r14
call check_env_nonempty
test rax, rax
jnz .from_env
; check file_obj k1, k2, k3
mov r15, [rsp+8]
test r15, r15
jz .use_def
mov rdi, r15
mov rsi, r12
call check_file_nonempty
test rax, rax
jnz .from_file
mov rdi, r15
mov rsi, r13
call check_file_nonempty
test rax, rax
jnz .from_file
mov rdi, r15
mov rsi, r14
call check_file_nonempty
test rax, rax
jnz .from_file
.use_def:
mov rcx, [rsp+24]
test rcx, rcx
jz .dup_def
lea rax, [rel v_default_src]
mov [rcx], rax
.dup_def:
mov rdi, [rsp]
mov rsi, [rsp+16]
call arena_strdup
jmp .done
.from_env:
mov r15, rax
mov rcx, [rsp+24]
test rcx, rcx
jz .dup_trim
lea rdx, [rel v_env_src]
mov [rcx], rdx
jmp .dup_trim
.from_file:
mov r15, rax
mov rcx, [rsp+24]
test rcx, rcx
jz .dup_trim
lea rdx, [rel v_envfile_src]
mov [rcx], rdx
.dup_trim:
mov rdi, r15
call cstr_dup
mov rbx, rax
mov rdi, rbx
call cstr_trim_inplace
mov rdi, [rsp]
mov rsi, rbx
call arena_strdup
mov r15, rax
mov rdi, rbx
call free wrt ..plt
mov rax, r15
.done:
add rsp, 40
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
check_env_nonempty:
push rbx
test rdi, rdi
jz .no
cmp byte [rdi], 0
je .no
call getenv wrt ..plt
test rax, rax
jz .no
mov rbx, rax
.ws:
mov al, [rbx]
test al, al
jz .no
cmp al, ' '
ja .ok
inc rbx
jmp .ws
.ok:
mov rax, rbx
pop rbx
ret
.no:
xor eax, eax
pop rbx
ret
check_file_nonempty:
push rbx
test rsi, rsi
jz .no
cmp byte [rsi], 0
je .no
lea rdx, [rel s_empty]
call json_obj_get_str
mov rbx, rax
.ws:
mov al, [rbx]
test al, al
jz .no
cmp al, ' '
ja .ok
inc rbx
jmp .ws
.ok:
mov rax, rbx
pop rbx
ret
.no:
xor eax, eax
pop rbx
ret
; void resolve_provider_env(arena_t *a, const provider_manifest_t *m, const char *env_path_opt, resolved_env_t *out)
resolve_provider_env:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 136
; [0..15]=outgoing stack arg area, [16..87]=ppaths, [88]=arena, [96]=manifest, [104]=out, [112..127]=port_str
mov [rsp+88], rdi
mov [rsp+96], rsi
mov [rsp+104], rcx
mov r15, rdx
mov qword [rsp], 0
mov rdi, [rsp+104]
xor esi, esi
mov edx, RENV_SIZE
call memset wrt ..plt
test r15, r15
jz .load_def_path
cmp byte [r15], 0
jne .do_load_env
.load_def_path:
mov rdi, [rsp+88]
mov rsi, [rsp+96]
lea rdx, [rsp+16]
call get_provider_paths
mov r15, [rsp+16+PPATH_ENV_FILE]
.do_load_env:
mov rdi, [rsp+88]
mov rsi, r15
call load_env_file
mov r14, rax
mov r13, [rsp+104]
mov [r13+RENV_FILE_OBJS], r14
mov r12, [rsp+96]
; api_key
mov qword [rsp], 0
mov rdi, [rsp+88]
mov rsi, r14
lea rdx, [rel k_AGY_PROVIDER_API_KEY]
lea rcx, [r12+PM_ENV_KEY_VAR]
lea r8, [rel k_API_KEY]
lea r9, [rel s_empty]
call lookup_key3
mov rbx, rax
mov rdi, rbx
lea rsi, [rel v_key_placeholder1]
call cstr_eq
test eax, eax
jnz .blank_key
mov rdi, rbx
lea rsi, [rel v_key_placeholder2]
call cstr_eq
test eax, eax
jz .set_key
.blank_key:
lea rbx, [rel s_empty]
.set_key:
mov [r13+RENV_API_KEY], rbx
; upstream_base -> normalized
mov qword [rsp], 0
mov rdi, [rsp+88]
mov rsi, r14
lea rdx, [rel k_AGY_PROVIDER_UPSTREAM_BASE]
lea rcx, [r12+PM_ENV_BASE_VAR]
lea r8, [rel k_UPSTREAM_BASE]
lea r9, [r12+PM_UPSTREAM]
call lookup_key3
mov rdi, [rsp+88]
mov rsi, rax
lea rdx, [r12+PM_UPSTREAM]
call normalize_upstream_root
mov [r13+RENV_UPSTREAM], rax
; proxy_host
mov qword [rsp], 0
mov rdi, [rsp+88]
mov rsi, r14
lea rdx, [rel k_AGY_PROXY_HOST]
xor ecx, ecx
xor r8d, r8d
lea r9, [rel s_loopback]
call lookup_key3
mov [r13+RENV_HOST], rax
; proxy_port
mov eax, [r12+PM_PORT]
test eax, eax
jg .p_ok
mov eax, 18789
.p_ok:
lea rdi, [rsp+112]
mov esi, 16
lea rdx, [rel fmt_d]
mov ecx, eax
xor eax, eax
call snprintf wrt ..plt
mov qword [rsp], 0
mov rdi, [rsp+88]
mov rsi, r14
lea rdx, [rel k_AGY_PROXY_PORT]
xor ecx, ecx
xor r8d, r8d
lea r9, [rsp+112]
call lookup_key3
mov [r13+RENV_PORT], rax
; protocol -> lowercased & validated
mov qword [rsp], 0
mov rdi, [rsp+88]
mov rsi, r14
lea rdx, [rel k_AGY_PROXY_PROTOCOL]
xor ecx, ecx
xor r8d, r8d
lea r9, [r12+PM_PROTO]
call lookup_key3
mov rbx, rax
mov rdi, rbx
call cstr_lower_inplace
mov rdi, rbx
lea rsi, [rel s_auto]
call cstr_eq
test eax, eax
jnz .proto_ok
mov rdi, rbx
lea rsi, [rel s_openai]
call cstr_eq
test eax, eax
jnz .proto_ok
mov rdi, rbx
lea rsi, [rel s_gemini]
call cstr_eq
test eax, eax
jnz .proto_ok
lea rbx, [rel s_auto]
.proto_ok:
mov [r13+RENV_PROTO], rbx
; remaining scalar keys
%macro RESOLVE_K1 3
mov qword [rsp], 0
mov rdi, [rsp+88]
mov rsi, r14
lea rdx, [rel %1]
xor ecx, ecx
xor r8d, r8d
lea r9, [rel %2]
call lookup_key3
mov [r13+%3], rax
%endmacro
RESOLVE_K1 k_AGY_MAX_CONTEXT, v_1000000, RENV_MAX_CTX
RESOLVE_K1 k_AGY_MAX_OUTPUT_TOKENS, v_131072, RENV_MAX_OUT
RESOLVE_K1 k_AGY_UPSTREAM_TIMEOUT, v_300, RENV_TIMEOUT
RESOLVE_K1 k_AGY_FAILOVER, v_1, RENV_FAILOVER
RESOLVE_K1 k_AGY_FALLBACK_MODELS, s_empty, RENV_FALLBACKS
RESOLVE_K1 k_AGY_COOLDOWN_SECONDS, v_60, RENV_COOLDOWN
RESOLVE_K1 k_AGY_MAX_RETRY_WAIT, v_45, RENV_MAX_WAIT
RESOLVE_K1 k_AGY_RETRY_DEADLINE_SECONDS, v_10, RENV_DEADLINE
RESOLVE_K1 k_AGY_STRICT_STREAM_TERMINATION, v_1, RENV_STRICT_SSE
RESOLVE_K1 k_AGY_MIN_INTERVAL_MS, v_0, RENV_MIN_INT
RESOLVE_K1 k_AGY_SYNC_TTL_SECONDS, v_300, RENV_SYNC_TTL
RESOLVE_K1 k_AGY_SYNC_TIMEOUT_SECONDS, v_10, RENV_SYNC_TO
RESOLVE_K1 k_AGY_EXTRA_MODELS, s_empty, RENV_EXTRA_MODS
RESOLVE_K1 k_AGY_INCLUDE_MODELS, s_empty, RENV_INC_MODS
RESOLVE_K1 k_AGY_EXCLUDE_MODELS, s_empty, RENV_EXC_MODS
RESOLVE_K1 k_AGY_DEFAULT_MODEL, s_empty, RENV_DEF_MOD
RESOLVE_K1 k_AGY_REASONING_EFFORT, v_max, RENV_REASONING
mov rdi, [r13+RENV_REASONING]
call cstr_lower_inplace
RESOLVE_K1 k_AGY_PROMPT_CACHE, v_1, RENV_CACHE
RESOLVE_K1 k_AGY_CACHE_RETENTION, s_empty, RENV_RETENTION
mov rdi, [r13+RENV_RETENTION]
call cstr_lower_inplace
RESOLVE_K1 k_AGY_TIER_LITE_MODEL, s_empty, RENV_TIER_LITE
RESOLVE_K1 k_AGY_TIER_FLASH_MODEL, s_empty, RENV_TIER_FLASH
RESOLVE_K1 k_AGY_TIER_PRO_MODEL, s_empty, RENV_TIER_PRO
add rsp, 136
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
section .rodata
fmt_d: db "%d", 0
section .text
; int write_provider_env_values(arena_t *a, const provider_manifest_t *m, const jval_t *values_obj, const char *env_path_opt)
write_provider_env_values:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 104
; [0..71]=ppaths, [72..95]=sb
mov rbx, rdi
mov r12, rdx
mov r13, rcx
lea rdx, [rsp]
call get_provider_paths
test r13, r13
jz .def_ep
cmp byte [r13], 0
jne .got_ep
.def_ep:
mov r13, [rsp+PPATH_ENV_FILE]
.got_ep:
mov rdi, [rsp+PPATH_STATE_DIR]
mov esi, 0x1C0
call mkdir_p
mov rdi, [rsp+PPATH_STATE_DIR]
mov esi, 0x1C0
call chmod wrt ..plt
lea rdi, [rsp+72]
mov esi, 1024
call sb_init
test r12, r12
jz .write_out
mov r14, [r12+JVAL_VAL]
.kv_loop:
test r14, r14
jz .write_out
mov rbp, [r14+JKV_KEY]
test rbp, rbp
jz .kv_next
cmp byte [rbp], 0
je .kv_next
mov r15, [r14+JKV_VAL]
test r15, r15
jz .kv_next
cmp qword [r15+JVAL_TYPE], J_STR
jne .kv_next
mov r15, [r15+JVAL_VAL]
cmp byte [r15], 0
je .kv_next
; decide single quote vs double quote: single quote if no '\'' and (endswith _MODELS or contains '"' or startswith '[')
mov rdi, r15
mov esi, "'"
call strchr wrt ..plt
test rax, rax
jnz .use_dq
mov rdi, rbp
lea rsi, [rel s_str_models_suf]
call cstr_ends_with
test eax, eax
jnz .use_sq
cmp byte [r15], '['
je .use_sq
mov rdi, r15
mov esi, '"'
call strchr wrt ..plt
test rax, rax
jz .use_dq
.use_sq:
lea rdi, [rsp+72]
mov rsi, rbp
call sb_append_cstr
lea rdi, [rsp+72]
mov esi, '='
call sb_append_char
lea rdi, [rsp+72]
mov esi, "'"
call sb_append_char
lea rdi, [rsp+72]
mov rsi, r15
call sb_append_cstr
lea rdi, [rsp+72]
mov esi, "'"
call sb_append_char
lea rdi, [rsp+72]
mov esi, 10
call sb_append_char
jmp .kv_next
.use_dq:
lea rdi, [rsp+72]
mov rsi, rbp
call sb_append_cstr
lea rdi, [rsp+72]
mov esi, '='
call sb_append_char
lea rdi, [rsp+72]
mov esi, '"'
call sb_append_char
.dq_loop:
movzx eax, byte [r15]
test al, al
jz .dq_close
cmp al, '\'
je .dq_esc_bs
cmp al, '"'
je .dq_esc_q
cmp al, 10
je .dq_esc_nl
cmp al, 13
je .dq_esc_cr
jmp .dq_ch
.dq_esc_bs:
lea rdi, [rsp+72]
mov esi, '\'
call sb_append_char
mov eax, '\'
jmp .dq_ch
.dq_esc_q:
lea rdi, [rsp+72]
mov esi, '\'
call sb_append_char
mov eax, '"'
jmp .dq_ch
.dq_esc_nl:
lea rdi, [rsp+72]
mov esi, '\'
call sb_append_char
mov eax, 'n'
jmp .dq_ch
.dq_esc_cr:
lea rdi, [rsp+72]
mov esi, '\'
call sb_append_char
mov eax, 'r'
.dq_ch:
lea rdi, [rsp+72]
mov esi, eax
call sb_append_char
inc r15
jmp .dq_loop
.dq_close:
lea rdi, [rsp+72]
mov esi, '"'
call sb_append_char
lea rdi, [rsp+72]
mov esi, 10
call sb_append_char
.kv_next:
mov r14, [r14+JKV_NEXT]
jmp .kv_loop
.write_out:
mov rdi, r13
mov rsi, [rsp+72+SB_DATA]
mov rdx, [rsp+72+SB_LEN]
mov ecx, 0x180
call write_text_atomic
mov r15d, eax
mov rdi, r13
mov esi, 0x180
call chmod wrt ..plt
lea rdi, [rsp+72]
call sb_free
mov eax, r15d
add rsp, 104
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; int is_sync_config_key(const char *canonical_key)
is_sync_config_key:
push rbx
mov rbx, rdi
lea rcx, [rel sync_keys_list]
.loop:
mov rsi, [rcx]
test rsi, rsi
jz .no
mov rdi, rbx
push rcx
sub rsp, 8
call strcmp wrt ..plt
add rsp, 8
pop rcx
test eax, eax
jz .yes
add rcx, 8
jmp .loop
.yes:
mov eax, 1
pop rbx
ret
.no:
xor eax, eax
pop rbx
ret
; int is_proxy_config_key(const char *canonical_key)
is_proxy_config_key:
push rbx
mov rbx, rdi
lea rcx, [rel proxy_keys_list]
.loop:
mov rsi, [rcx]
test rsi, rsi
jz .no
mov rdi, rbx
push rcx
sub rsp, 8
call strcmp wrt ..plt
add rsp, 8
pop rcx
test eax, eax
jz .yes
add rcx, 8
jmp .loop
.yes:
mov eax, 1
pop rbx
ret
.no:
xor eax, eax
pop rbx
ret
section .rodata
align 8
sync_keys_list:
dq k_AGY_PROVIDER_UPSTREAM_BASE, k_AGY_MAX_CONTEXT, k_AGY_MAX_OUTPUT_TOKENS
dq k_AGY_EXTRA_MODELS, k_AGY_INCLUDE_MODELS, k_AGY_EXCLUDE_MODELS
dq k_AGY_DEFAULT_MODEL, k_AGY_REASONING_EFFORT, k_AGY_SYNC_TIMEOUT_SECONDS, 0
align 8
proxy_keys_list:
dq k_AGY_PROVIDER_UPSTREAM_BASE, k_AGY_PROXY_HOST, k_AGY_PROXY_PORT, k_AGY_PROXY_PROTOCOL
dq k_AGY_UPSTREAM_TIMEOUT, k_AGY_MAX_OUTPUT_TOKENS, k_AGY_FAILOVER, k_AGY_FALLBACK_MODELS
dq k_AGY_COOLDOWN_SECONDS, k_AGY_MAX_RETRY_WAIT, k_AGY_RETRY_DEADLINE_SECONDS
dq k_AGY_STRICT_STREAM_TERMINATION, k_AGY_MIN_INTERVAL_MS, k_AGY_REASONING_EFFORT
dq k_AGY_PROMPT_CACHE, k_AGY_CACHE_RETENTION, k_AGY_TIER_LITE_MODEL
dq k_AGY_TIER_FLASH_MODEL, k_AGY_TIER_PRO_MODEL, 0
section .text
; int resolve_config_key_name(manifest, raw_key, out_buf, out_cap, err_buf, err_cap)
resolve_config_key_name:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 264
; [0..127]=upper, [128..255]=lower
mov rbx, rdi
mov r12, rdx
mov r13, rcx
mov r14, r8
mov r15, r9
test rsi, rsi
jz .empty_err
lea rdi, [rsp]
mov edx, 128
call copy_cstr_buf
lea rdi, [rsp]
call cstr_trim_inplace
cmp byte [rsp], 0
jne .not_empty
.empty_err:
mov rdi, r14
mov rsi, r15
lea rdx, [rel s_fmt_empty_key]
xor eax, eax
call snprintf wrt ..plt
xor eax, eax
jmp .done
.not_empty:
lea rdi, [rsp+128]
lea rsi, [rsp]
mov edx, 128
call copy_cstr_buf
lea rdi, [rsp+128]
call cstr_lower_inplace
; uppercase rsp
lea rcx, [rsp]
.up_loop:
mov al, [rcx]
test al, al
jz .chk_secret
cmp al, 'a'
jb .up_n
cmp al, 'z'
ja .up_n
sub al, 32
mov [rcx], al
.up_n:
inc rcx
jmp .up_loop
.chk_secret:
lea rdi, [rsp]
lea rsi, [rel k_API_KEY]
call cstr_eq
test eax, eax
jnz .is_secret
lea rdi, [rsp]
lea rsi, [rel k_AGY_PROVIDER_API_KEY]
call cstr_eq
test eax, eax
jnz .is_secret
cmp byte [rbx+PM_ENV_KEY_VAR], 0
je .chk_sec_suf
lea rdi, [rsp]
lea rsi, [rbx+PM_ENV_KEY_VAR]
call cstr_eq
test eax, eax
jnz .is_secret
.chk_sec_suf:
lea rdi, [rsp]
lea rsi, [rel s_sec_api_key]
call cstr_ends_with
test eax, eax
jnz .is_secret
lea rdi, [rsp]
lea rsi, [rel s_sec_key]
call cstr_ends_with
test eax, eax
jnz .is_secret
lea rdi, [rsp]
lea rsi, [rel s_sec_secret]
call cstr_ends_with
test eax, eax
jnz .is_secret
lea rdi, [rsp]
lea rsi, [rel s_sec_token]
call cstr_ends_with
test eax, eax
jnz .is_secret
lea rdi, [rsp]
lea rsi, [rel s_sec_password]
call cstr_ends_with
test eax, eax
jnz .is_secret
lea rdi, [rsp]
lea rsi, [rel s_str_secret]
call cstr_eq
test eax, eax
jnz .is_secret
lea rdi, [rsp]
lea rsi, [rel s_str_token]
call cstr_eq
test eax, eax
jnz .is_secret
lea rdi, [rsp]
lea rsi, [rel s_str_password]
call cstr_eq
test eax, eax
jnz .is_secret
lea rdi, [rsp]
lea rsi, [rel s_str_key]
call cstr_eq
test eax, eax
jz .chk_alias
.is_secret:
mov rdi, r14
mov rsi, r15
lea rdx, [rel s_fmt_secret_err]
mov rcx, rbx
lea r8, [rsp]
xor eax, eax
call snprintf wrt ..plt
xor eax, eax
jmp .done
.chk_alias:
lea rbp, [rel config_alias_table]
.alias_loop:
mov rsi, [rbp]
test rsi, rsi
jz .chk_bvar
lea rdi, [rsp+128]
call strcmp wrt ..plt
test eax, eax
jz .hit_alias
add rbp, 16
jmp .alias_loop
.hit_alias:
mov rdi, r12
mov rsi, [rbp+8]
mov rdx, r13
call copy_cstr_buf
mov eax, 1
jmp .done
.chk_bvar:
cmp byte [rbx+PM_ENV_BASE_VAR], 0
je .chk_canonical
lea rdi, [rsp]
lea rsi, [rbx+PM_ENV_BASE_VAR]
call strcmp wrt ..plt
test eax, eax
jnz .chk_canonical
mov rdi, r12
lea rsi, [rel k_AGY_PROVIDER_UPSTREAM_BASE]
mov rdx, r13
call copy_cstr_buf
mov eax, 1
jmp .done
.chk_canonical:
lea rbp, [rel config_alias_table]
.can_loop:
mov rsi, [rbp+8]
test rsi, rsi
jz .unk_err
lea rdi, [rsp]
call strcmp wrt ..plt
test eax, eax
jz .hit_alias
add rbp, 16
jmp .can_loop
.unk_err:
mov rdi, r14
mov rsi, r15
lea rdx, [rel s_fmt_unk_key]
lea rcx, [rsp]
xor eax, eax
call snprintf wrt ..plt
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
; int validate_config_entry(arena_t *a, const provider_manifest_t *m, const char *target_key, const char *raw_val, char *out_buf, size_t out_cap, char *err_buf, size_t err_cap)
validate_config_entry:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 40
; stack args after 6 pushes + 40 = 88 -> [rsp+96]=err_buf, [rsp+104]=err_cap
; [0..23]=tmp_sb, [24..31]=int_val
mov rbx, rdi
mov r12, rdx
mov r13, r8
mov r14, r9
mov rdi, r13
mov rsi, rcx
mov rdx, r14
call copy_cstr_buf
mov rdi, r13
call cstr_trim_inplace
; reject control chars < 32 or 127
mov rcx, r13
.ctrl_loop:
movzx eax, byte [rcx]
test al, al
jz .chk_upstream
cmp al, 32
jb .bad_ctrl
cmp al, 127
je .bad_ctrl
inc rcx
jmp .ctrl_loop
.bad_ctrl:
mov rdi, [rsp+96]
mov rsi, [rsp+104]
lea rdx, [rel s_fmt_ctrl_err]
mov rcx, r12
xor eax, eax
call snprintf wrt ..plt
xor eax, eax
jmp .done
.chk_upstream:
mov rdi, r12
lea rsi, [rel k_AGY_PROVIDER_UPSTREAM_BASE]
call strcmp wrt ..plt
test eax, eax
jnz .chk_bool
mov rdi, rbx
mov rsi, r13
lea rdx, [rel s_empty]
call normalize_upstream_root
mov r15, rax
mov rdi, r15
lea rsi, [rel s_http_pfx]
call cstr_istarts_with
test eax, eax
jnz .up_ok
mov rdi, r15
lea rsi, [rel s_https_pfx]
call cstr_istarts_with
test eax, eax
jnz .up_ok
mov rdi, [rsp+96]
mov rsi, [rsp+104]
lea rdx, [rel s_fmt_bad_url]
mov rcx, r12
mov r8, r13
xor eax, eax
call snprintf wrt ..plt
xor eax, eax
jmp .done
.up_ok:
mov rdi, r13
mov rsi, r15
mov rdx, r14
call copy_cstr_buf
mov eax, 1
jmp .done
.chk_bool:
mov rdi, r12
lea rsi, [rel k_AGY_FAILOVER]
call strcmp wrt ..plt
test eax, eax
jz .do_bool
mov rdi, r12
lea rsi, [rel k_AGY_STRICT_STREAM_TERMINATION]
call strcmp wrt ..plt
test eax, eax
jz .do_bool
mov rdi, r12
lea rsi, [rel k_AGY_PROMPT_CACHE]
call strcmp wrt ..plt
test eax, eax
jnz .chk_choices
.do_bool:
mov rdi, r13
call cstr_lower_inplace
mov rdi, r13
lea rsi, [rel v_1]
call strcmp wrt ..plt
test eax, eax
jz .b_true
mov rdi, r13
lea rsi, [rel c_true]
call strcmp wrt ..plt
test eax, eax
jz .b_true
mov rdi, r13
lea rsi, [rel c_yes]
call strcmp wrt ..plt
test eax, eax
jz .b_true
mov rdi, r13
lea rsi, [rel c_on]
call strcmp wrt ..plt
test eax, eax
jz .b_true
mov rdi, r13
lea rsi, [rel v_0]
call strcmp wrt ..plt
test eax, eax
jz .b_false
mov rdi, r13
lea rsi, [rel c_false]
call strcmp wrt ..plt
test eax, eax
jz .b_false
mov rdi, r13
lea rsi, [rel c_no]
call strcmp wrt ..plt
test eax, eax
jz .b_false
mov rdi, r13
lea rsi, [rel c_off]
call strcmp wrt ..plt
test eax, eax
jz .b_false
mov rdi, [rsp+96]
mov rsi, [rsp+104]
lea rdx, [rel s_fmt_bad_bool]
mov rcx, r12
mov r8, r13
xor eax, eax
call snprintf wrt ..plt
xor eax, eax
jmp .done
.b_true:
mov rdi, r13
lea rsi, [rel v_1]
mov rdx, r14
call copy_cstr_buf
mov eax, 1
jmp .done
.b_false:
mov rdi, r13
lea rsi, [rel v_0]
mov rdx, r14
call copy_cstr_buf
mov eax, 1
jmp .done
.chk_choices:
mov rdi, r12
lea rsi, [rel k_AGY_PROXY_HOST]
call strcmp wrt ..plt
test eax, eax
jnz .chk_proto_c
mov rdi, r13
call cstr_lower_inplace
mov rdi, r13
lea rsi, [rel s_loopback]
call strcmp wrt ..plt
test eax, eax
jz .ok_ret1
mov rdi, r13
lea rsi, [rel s_localhost]
call strcmp wrt ..plt
test eax, eax
jz .ok_ret1
jmp .bad_choice
.chk_proto_c:
mov rdi, r12
lea rsi, [rel k_AGY_PROXY_PROTOCOL]
call strcmp wrt ..plt
test eax, eax
jnz .chk_effort_c
mov rdi, r13
call cstr_lower_inplace
mov rdi, r13
lea rsi, [rel s_auto]
call strcmp wrt ..plt
test eax, eax
jz .ok_ret1
mov rdi, r13
lea rsi, [rel s_openai]
call strcmp wrt ..plt
test eax, eax
jz .ok_ret1
mov rdi, r13
lea rsi, [rel s_gemini]
call strcmp wrt ..plt
test eax, eax
jz .ok_ret1
jmp .bad_choice
.chk_effort_c:
mov rdi, r12
lea rsi, [rel k_AGY_REASONING_EFFORT]
call strcmp wrt ..plt
test eax, eax
jnz .chk_ret_c
mov rdi, r13
call cstr_lower_inplace
cmp byte [r13], 0
je .ok_ret1
lea rbp, [rel effort_choices]
.eff_loop:
mov rsi, [rbp]
test rsi, rsi
jz .bad_choice
mov rdi, r13
call strcmp wrt ..plt
test eax, eax
jz .ok_ret1
add rbp, 8
jmp .eff_loop
.chk_ret_c:
mov rdi, r12
lea rsi, [rel k_AGY_CACHE_RETENTION]
call strcmp wrt ..plt
test eax, eax
jnz .chk_int_bounds
mov rdi, r13
call cstr_lower_inplace
cmp byte [r13], 0
je .ok_ret1
mov rdi, r13
lea rsi, [rel c_in_memory]
call strcmp wrt ..plt
test eax, eax
jz .ok_ret1
mov rdi, r13
lea rsi, [rel c_24h]
call strcmp wrt ..plt
test eax, eax
jz .ok_ret1
.bad_choice:
mov rdi, [rsp+96]
mov rsi, [rsp+104]
lea rdx, [rel s_fmt_bad_choice]
mov rcx, r12
mov r8, r13
xor eax, eax
call snprintf wrt ..plt
xor eax, eax
jmp .done
.chk_int_bounds:
lea rbp, [rel int_bounds_table]
.ib_loop:
mov rsi, [rbp]
test rsi, rsi
jz .chk_extra_json
mov rdi, r12
call strcmp wrt ..plt
test eax, eax
jz .ib_found
add rbp, 24
jmp .ib_loop
.ib_found:
mov rdi, r13
lea rsi, [rsp+24]
call parse_i64_strict
test eax, eax
jz .bad_int
mov rax, [rsp+24]
cmp rax, [rbp+8]
jl .bad_int
cmp rax, [rbp+16]
jg .bad_int
mov rdi, r13
mov rsi, r14
lea rdx, [rel fmt_ld]
mov rcx, rax
xor eax, eax
call snprintf wrt ..plt
mov eax, 1
jmp .done
.bad_int:
mov rdi, [rsp+96]
mov rsi, [rsp+104]
lea rdx, [rel s_fmt_bad_int]
mov rcx, r12
mov r8, [rbp+8]
mov r9, [rbp+16]
xor eax, eax
call snprintf wrt ..plt
xor eax, eax
jmp .done
.chk_extra_json:
mov rdi, r12
lea rsi, [rel k_AGY_EXTRA_MODELS]
call strcmp wrt ..plt
test eax, eax
jnz .ok_ret1
cmp byte [r13], 0
je .ok_ret1
mov rdi, r13
call strlen wrt ..plt
mov rdi, rbx
mov rsi, r13
mov rdx, rax
call json_parse
test rax, rax
jz .bad_extra
mov rcx, [rax+JVAL_TYPE]
cmp rcx, J_ARR
je .ok_ret1
cmp rcx, J_OBJ
je .ok_ret1
.bad_extra:
mov rdi, [rsp+96]
mov rsi, [rsp+104]
lea rdx, [rel s_fmt_bad_extra_json]
xor eax, eax
call snprintf wrt ..plt
xor eax, eax
jmp .done
.ok_ret1:
mov eax, 1
.done:
add rsp, 40
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
section .rodata
fmt_ld: db "%ld", 0
align 8
effort_choices:
dq s_auto, c_off, c_none, c_minimal, c_low, c_medium, c_high, c_xhigh, v_max, 0
section .text
; int update_provider_config(arena, manifest, up_keys, up_vals, up_cnt, unset_keys, unset_cnt, out_env_file, out_needs_sync, out_needs_restart, err_buf, err_cap)
; args: rdi=arena, rsi=manifest, rdx=up_keys, rcx=up_vals, r8=up_cnt, r9=unset_keys
; stack args (+96): [0]=unset_cnt, [8]=out_env_file, [16]=out_needs_sync, [24]=out_needs_restart, [32]=err_buf, [40]=err_cap
update_provider_config:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 840
; stack args at [rsp+896 + 0..40] -> [896]=unset_cnt, [904]=out_env_file, [912]=out_needs_sync, [920]=out_needs_restart, [928]=err_buf, [936]=err_cap
; locals: [0..71]=ppaths, [72]=arena, [80]=manifest, [88]=up_keys, [96]=up_vals, [104]=up_cnt, [112]=unset_keys,
; [120]=preserved_obj, [128]=env_base_var, [136]=needs_sync, [144]=needs_restart,
; [152..279]=canonical, [280..839]=cleaned_val (or 4096? use arena!)
mov [rsp+72], rdi
mov [rsp+80], rsi
mov [rsp+88], rdx
mov [rsp+96], rcx
mov [rsp+104], r8
mov [rsp+112], r9
mov qword [rsp+136], 0
mov qword [rsp+144], 0
lea rdi, [rsi+PM_KIND]
lea rsi, [rel s_native]
call cstr_eq
test eax, eax
jz .non_native
mov rdi, [rsp+928]
mov rsi, [rsp+936]
lea rdx, [rel s_fmt_native_no_cfg]
mov rax, [rsp+80]
mov rcx, rax
xor eax, eax
call snprintf wrt ..plt
xor eax, eax
jmp .done
.non_native:
mov rdi, [rsp+72]
mov rsi, [rsp+80]
lea rdx, [rsp]
call get_provider_paths
mov rdi, [rsp+72]
mov rsi, [rsp+PPATH_ENV_FILE]
call load_env_file
mov [rsp+120], rax
mov rax, [rsp+80]
lea rcx, [rax+PM_ENV_BASE_VAR]
cmp byte [rcx], 0
jne .bvar_ok
lea rcx, [rel k_UPSTREAM_BASE]
.bvar_ok:
mov [rsp+128], rcx
; process unsets
xor r12d, r12d
.unset_loop:
cmp r12, [rsp+896]
jae .up_loop_start
mov rax, [rsp+112]
mov rsi, [rax+r12*8]
mov rdi, [rsp+80]
lea rdx, [rsp+152]
mov ecx, 128
mov r8, [rsp+928]
mov r9, [rsp+936]
call resolve_config_key_name
test eax, eax
jz .fail
lea rdi, [rsp+152]
lea rsi, [rel k_AGY_PROVIDER_UPSTREAM_BASE]
call strcmp wrt ..plt
test eax, eax
jnz .unset_normal
mov rdi, [rsp+120]
lea rsi, [rel k_AGY_PROVIDER_UPSTREAM_BASE]
call json_obj_remove
mov rdi, [rsp+120]
lea rsi, [rel k_UPSTREAM_BASE]
call json_obj_remove
mov rdi, [rsp+120]
mov rsi, [rsp+128]
call json_obj_remove
jmp .unset_flags
.unset_normal:
mov rdi, [rsp+120]
lea rsi, [rsp+152]
call json_obj_remove
.unset_flags:
lea rdi, [rsp+152]
call is_sync_config_key
test eax, eax
jz .u_chk_p
mov qword [rsp+136], 1
.u_chk_p:
lea rdi, [rsp+152]
call is_proxy_config_key
test eax, eax
jz .u_next
mov qword [rsp+144], 1
.u_next:
inc r12
jmp .unset_loop
.up_loop_start:
xor r12d, r12d
.up_loop:
cmp r12, [rsp+104]
jae .save_env
mov rax, [rsp+88]
mov rsi, [rax+r12*8]
mov rdi, [rsp+80]
lea rdx, [rsp+152]
mov ecx, 128
mov r8, [rsp+928]
mov r9, [rsp+936]
call resolve_config_key_name
test eax, eax
jz .fail
mov rax, [rsp+96]
mov rcx, [rax+r12*8]
; allocate buffer for cleaned value >= strlen(raw_val) + 64 in arena
mov r13, rcx
mov rdi, rcx
call strlen wrt ..plt
lea r14, [rax+64]
mov rdi, [rsp+72]
mov rsi, r14
call arena_alloc
mov r15, rax
push qword [rsp+936]
push qword [rsp+928+8]
mov rdi, [rsp+72+16]
mov rsi, [rsp+80+16]
lea rdx, [rsp+152+16]
mov rcx, r13
mov r8, r15
mov r9, r14
call validate_config_entry
add rsp, 16
test eax, eax
jz .fail
lea rdi, [rsp+152]
lea rsi, [rel k_AGY_PROVIDER_UPSTREAM_BASE]
call strcmp wrt ..plt
test eax, eax
jnz .set_normal
mov rdi, [rsp+120]
lea rsi, [rel k_AGY_PROVIDER_UPSTREAM_BASE]
call json_obj_remove
mov rdi, [rsp+120]
lea rsi, [rel k_UPSTREAM_BASE]
call json_obj_remove
mov rdi, [rsp+72]
mov rsi, [rsp+120]
mov rdx, [rsp+128]
mov rcx, r15
call json_obj_set_str
jmp .set_flags
.set_normal:
cmp byte [r15], 0
jne .set_val
mov rdi, [rsp+120]
lea rsi, [rsp+152]
call json_obj_remove
jmp .set_flags
.set_val:
mov rdi, [rsp+72]
mov rsi, [rsp+120]
lea rdx, [rsp+152]
mov rcx, r15
call json_obj_set_str
.set_flags:
lea rdi, [rsp+152]
call is_sync_config_key
test eax, eax
jz .s_chk_p
mov qword [rsp+136], 1
.s_chk_p:
lea rdi, [rsp+152]
call is_proxy_config_key
test eax, eax
jz .s_next
mov qword [rsp+144], 1
.s_next:
inc r12
jmp .up_loop
.save_env:
mov rdi, [rsp+72]
mov rsi, [rsp+80]
mov rdx, [rsp+120]
mov rcx, [rsp+PPATH_ENV_FILE]
call write_provider_env_values
test eax, eax
jz .fail
mov rax, [rsp+904]
test rax, rax
jz .skip_ef
mov rcx, [rsp+PPATH_ENV_FILE]
mov [rax], rcx
.skip_ef:
mov rax, [rsp+912]
test rax, rax
jz .skip_ns
mov rcx, [rsp+136]
mov [rax], rcx
.skip_ns:
mov rax, [rsp+920]
test rax, rax
jz .ok_ret
mov rcx, [rsp+144]
mov [rax], rcx
.ok_ret:
mov eax, 1
jmp .done
.fail:
xor eax, eax
.done:
add rsp, 840
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; int resolve_provider_config_view(arena, manifest, out_keys_26, out_vals_26, out_srcs_26, out_resolved)
resolve_provider_config_view:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 56
mov [rsp], rdi
mov [rsp+8], rsi
mov [rsp+16], rdx
mov [rsp+24], rcx
mov [rsp+32], r8
mov [rsp+40], r9
xor edx, edx
mov rcx, r9
call resolve_provider_env
mov r12, [rsp+40]
mov r13, [r12+RENV_FILE_OBJS]
mov r14, [rsp+8]
xor ebx, ebx
.row_loop:
lea rbp, [rel cfg_view_specs]
imul rax, rbx, 24
add rbp, rax
mov r15, [rbp]
test r15, r15
jz .done
mov rax, [rsp+16]
mov [rax+rbx*8], r15
mov rcx, [rbp+8]
mov rdx, [r12+rcx]
mov rax, [rsp+24]
mov [rax+rbx*8], rdx
; determine source: env -> env_file -> manifest (for specific 3 keys) -> default
mov rdi, r15
call check_env_nonempty
test rax, rax
jnz .src_env
cmp qword [rbp+16], 0
je .chk_file
lea r8, [rel k_AGY_PROVIDER_UPSTREAM_BASE]
mov rdi, r15
mov rsi, r8
call strcmp wrt ..plt
test eax, eax
jnz .chk_file
lea rdi, [r14+PM_ENV_BASE_VAR]
call check_env_nonempty
test rax, rax
jnz .src_env
lea rdi, [rel k_UPSTREAM_BASE]
call check_env_nonempty
test rax, rax
jnz .src_env
.chk_file:
test r13, r13
jz .chk_manifest
mov rdi, r13
mov rsi, r15
call check_file_nonempty
test rax, rax
jnz .src_envfile
cmp qword [rbp+16], 0
je .chk_manifest
lea r8, [rel k_AGY_PROVIDER_UPSTREAM_BASE]
mov rdi, r15
mov rsi, r8
call strcmp wrt ..plt
test eax, eax
jnz .chk_manifest
mov rdi, r13
lea rsi, [r14+PM_ENV_BASE_VAR]
call check_file_nonempty
test rax, rax
jnz .src_envfile
mov rdi, r13
lea rsi, [rel k_UPSTREAM_BASE]
call check_file_nonempty
test rax, rax
jnz .src_envfile
.chk_manifest:
cmp qword [rbp+16], 1
jne .src_def
lea rax, [rel v_manifest_src]
jmp .store_src
.src_env:
lea rax, [rel v_env_src]
jmp .store_src
.src_envfile:
lea rax, [rel v_envfile_src]
jmp .store_src
.src_def:
lea rax, [rel v_default_src]
.store_src:
mov rcx, [rsp+32]
mov [rcx+rbx*8], rax
inc rbx
jmp .row_loop
.done:
mov eax, ebx
add rsp, 56
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
section .rodata
align 8
cfg_view_specs:
dq k_AGY_PROVIDER_UPSTREAM_BASE, RENV_UPSTREAM, 1
dq k_AGY_PROXY_HOST, RENV_HOST, 0
dq k_AGY_PROXY_PORT, RENV_PORT, 1
dq k_AGY_PROXY_PROTOCOL, RENV_PROTO, 1
dq k_AGY_MAX_CONTEXT, RENV_MAX_CTX, 0
dq k_AGY_MAX_OUTPUT_TOKENS, RENV_MAX_OUT, 0
dq k_AGY_INCLUDE_MODELS, RENV_INC_MODS, 0
dq k_AGY_EXCLUDE_MODELS, RENV_EXC_MODS, 0
dq k_AGY_EXTRA_MODELS, RENV_EXTRA_MODS, 0
dq k_AGY_DEFAULT_MODEL, RENV_DEF_MOD, 0
dq k_AGY_UPSTREAM_TIMEOUT, RENV_TIMEOUT, 0
dq k_AGY_MIN_INTERVAL_MS, RENV_MIN_INT, 0
dq k_AGY_FAILOVER, RENV_FAILOVER, 0
dq k_AGY_FALLBACK_MODELS, RENV_FALLBACKS, 0
dq k_AGY_RETRY_DEADLINE_SECONDS, RENV_DEADLINE, 0
dq k_AGY_MAX_RETRY_WAIT, RENV_MAX_WAIT, 0
dq k_AGY_COOLDOWN_SECONDS, RENV_COOLDOWN, 0
dq k_AGY_STRICT_STREAM_TERMINATION, RENV_STRICT_SSE, 0
dq k_AGY_REASONING_EFFORT, RENV_REASONING, 0
dq k_AGY_PROMPT_CACHE, RENV_CACHE, 0
dq k_AGY_CACHE_RETENTION, RENV_RETENTION, 0
dq k_AGY_TIER_LITE_MODEL, RENV_TIER_LITE, 0
dq k_AGY_TIER_FLASH_MODEL, RENV_TIER_FLASH, 0
dq k_AGY_TIER_PRO_MODEL, RENV_TIER_PRO, 0
dq k_AGY_SYNC_TTL_SECONDS, RENV_SYNC_TTL, 0
dq k_AGY_SYNC_TIMEOUT_SECONDS, RENV_SYNC_TO, 0
dq 0, 0, 0
section .text
; stack (+56): [416]=out_base, [424]=err_buf, [432]=err_cap
save_provider_key:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 360
; [0..71]=ppaths, [72..295]=resolved, [296]=arena, [304]=manifest, [312]=cleaned_key, [320]=upstream_ov, [328]=out_env, [336]=out_len
mov [rsp+296], rdi
mov [rsp+304], rsi
mov r12, rdx
mov [rsp+320], rcx
mov [rsp+328], r8
mov [rsp+336], r9
lea rdi, [rsi+PM_KIND]
lea rsi, [rel s_native]
call cstr_eq
test eax, eax
jz .clean_key
mov rdi, [rsp+424]
mov rsi, [rsp+432]
lea rdx, [rel s_fmt_native_no_key]
mov rcx, [rsp+304]
xor eax, eax
call snprintf wrt ..plt
xor eax, eax
jmp .done
.clean_key:
test r12, r12
jz .bad_empty
mov rdi, r12
call strlen wrt ..plt
lea rsi, [rax+16]
mov rdi, [rsp+296]
call arena_alloc
mov rbx, rax
xor ecx, ecx
.strip_cr:
mov al, [r12]
test al, al
jz .term_k
cmp al, 10
je .skip_k
cmp al, 13
je .skip_k
mov [rbx+rcx], al
inc rcx
.skip_k:
inc r12
jmp .strip_cr
.term_k:
mov byte [rbx+rcx], 0
mov rdi, rbx
call cstr_trim_inplace
mov [rsp+312], rbx
cmp byte [rbx], 0
je .bad_empty
mov rdi, rbx
lea rsi, [rel v_key_placeholder1]
call cstr_eq
test eax, eax
jnz .bad_empty
mov rdi, rbx
lea rsi, [rel v_key_placeholder2]
call cstr_eq
test eax, eax
jz .chk_pfx
.bad_empty:
mov rdi, [rsp+424]
mov rsi, [rsp+432]
lea rdx, [rel s_fmt_bad_key]
xor eax, eax
call snprintf wrt ..plt
xor eax, eax
jmp .done
.chk_pfx:
mov r13, [rsp+304]
cmp byte [r13+PM_KEY_PFX], 0
je .chk_len
mov rdi, rbx
lea rsi, [r13+PM_KEY_PFX]
call cstr_starts_with
test eax, eax
jnz .chk_len
mov rdi, [rsp+424]
mov rsi, [rsp+432]
lea rdx, [rel s_fmt_key_pfx]
mov rcx, r13
lea r8, [r13+PM_KEY_PFX]
xor eax, eax
call snprintf wrt ..plt
xor eax, eax
jmp .done
.chk_len:
mov rdi, rbx
call strlen wrt ..plt
mov rbp, rax
cmp rbp, 8
jb .bad_fmt
mov rcx, rbx
.fmt_loop:
movzx eax, byte [rcx]
test al, al
jz .persist
cmp al, 32
jbe .bad_fmt
cmp al, 127
je .bad_fmt
inc rcx
jmp .fmt_loop
.bad_fmt:
mov rdi, [rsp+424]
mov rsi, [rsp+432]
lea rdx, [rel s_fmt_key_fmt]
xor eax, eax
call snprintf wrt ..plt
xor eax, eax
jmp .done
.persist:
mov rdi, [rsp+296]
mov rsi, r13
lea rdx, [rsp]
call get_provider_paths
mov rdi, [rsp+296]
mov rsi, r13
mov rdx, [rsp+PPATH_ENV_FILE]
lea rcx, [rsp+72]
call resolve_provider_env
; determine upstream_base
mov r14, [rsp+320]
test r14, r14
jz .use_res_up
cmp byte [r14], 0
je .use_res_up
mov rcx, r14
.up_ctl:
mov al, [rcx]
test al, al
jz .up_ctl_ok
cmp al, 32
jb .bad_fmt
cmp al, 127
je .bad_fmt
inc rcx
jmp .up_ctl
.up_ctl_ok:
mov rdi, r14
lea rsi, [rel s_http_pfx]
call cstr_istarts_with
test eax, eax
jnz .norm_up
mov rdi, r14
lea rsi, [rel s_https_pfx]
call cstr_istarts_with
test eax, eax
jnz .norm_up
jmp .bad_fmt
.use_res_up:
mov r14, [rsp+72+RENV_UPSTREAM]
.norm_up:
mov rdi, [rsp+296]
mov rsi, r14
lea rdx, [r13+PM_UPSTREAM]
call normalize_upstream_root
mov r14, rax
; preserved = resolved.file_values (J_OBJ)
mov r15, [rsp+72+RENV_FILE_OBJS]
mov rax, [rsp+320]
test rax, rax
jz .set_kv
cmp byte [rax], 0
je .set_kv
mov rdi, r15
lea rsi, [rel k_AGY_PROVIDER_UPSTREAM_BASE]
call json_obj_remove
.set_kv:
lea rdx, [r13+PM_ENV_KEY_VAR]
cmp byte [rdx], 0
jne .kv1
lea rdx, [rel k_API_KEY]
.kv1:
mov rdi, [rsp+296]
mov rsi, r15
mov rcx, [rsp+312]
call json_obj_set_str
lea rdx, [r13+PM_ENV_BASE_VAR]
cmp byte [rdx], 0
jne .kv2
lea rdx, [rel k_UPSTREAM_BASE]
.kv2:
mov rdi, [rsp+296]
mov rsi, r15
mov rcx, r14
call json_obj_set_str
; setdefault AGY_PROXY_HOST & AGY_PROXY_PORT
mov rdi, r15
lea rsi, [rel k_AGY_PROXY_HOST]
call json_obj_get
test rax, rax
jnz .chk_port_def
mov rdi, [rsp+296]
mov rsi, r15
lea rdx, [rel k_AGY_PROXY_HOST]
mov rcx, [rsp+72+RENV_HOST]
call json_obj_set_str
.chk_port_def:
mov rdi, r15
lea rsi, [rel k_AGY_PROXY_PORT]
call json_obj_get
test rax, rax
jnz .write_file
mov rdi, [rsp+296]
mov rsi, r15
lea rdx, [rel k_AGY_PROXY_PORT]
mov rcx, [rsp+72+RENV_PORT]
call json_obj_set_str
.write_file:
mov rdi, [rsp+296]
mov rsi, r13
mov rdx, r15
mov rcx, [rsp+PPATH_ENV_FILE]
call write_provider_env_values
test eax, eax
jz .fail0
mov rax, [rsp+328]
test rax, rax
jz .s1
mov rcx, [rsp+PPATH_ENV_FILE]
mov [rax], rcx
.s1:
mov rax, [rsp+336]
test rax, rax
jz .s2
mov [rax], rbp
.s2:
mov rax, [rsp+416]
test rax, rax
jz .ok1
mov [rax], r14
.ok1:
mov eax, 1
jmp .done
.fail0:
xor eax, eax
.done:
add rsp, 360
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; int clear_provider_key(const provider_manifest_t *m)
clear_provider_key:
push rbx
push r12
sub rsp, 120
; [0..31]=arena, [32..103]=ppaths
mov rbx, rdi
mov rdi, rsp
call arena_init
mov rdi, rsp
mov rsi, rbx
lea rdx, [rsp+32]
call get_provider_paths
mov rdi, [rsp+32+PPATH_ENV_FILE]
call is_regular_file
test eax, eax
jz .no
mov rdi, rsp
mov rsi, [rsp+32+PPATH_ENV_FILE]
call load_env_file
mov r12, rax
test r12, r12
jz .do_unlink
mov rdi, r12
lea rsi, [rel k_AGY_PROVIDER_API_KEY]
call json_obj_remove
mov rdi, r12
lea rsi, [rel k_API_KEY]
call json_obj_remove
mov rdi, r12
lea rsi, [rel k_VILAO_API_KEY]
call json_obj_remove
lea rsi, [rbx+PM_ENV_KEY_VAR]
cmp byte [rsi], 0
je .chk_rem
mov rdi, r12
call json_obj_remove
.chk_rem:
cmp qword [r12+JVAL_COUNT], 0
jle .do_unlink
mov rdi, rsp
mov rsi, rbx
mov rdx, r12
mov rcx, [rsp+32+PPATH_ENV_FILE]
call write_provider_env_values
mov ebx, eax
jmp .done
.do_unlink:
mov rdi, [rsp+32+PPATH_ENV_FILE]
call unlink wrt ..plt
mov ebx, 1
jmp .done
.no:
xor ebx, ebx
.done:
mov rdi, rsp
call arena_destroy
mov eax, ebx
add rsp, 120
pop r12
pop rbx
ret
; int add_custom_provider(arena, provider_id, manifest_obj, out_manifest, out_path_ptr, err_buf, err_cap)
; stack (+48): [48]=err_cap
add_custom_provider:
push rbx
push rbp
push r12
push r13
push r14
push r15
ALLOC_STACK 8312
; [0..4095]=cfg_root, [4096..8191]=target_path, [8192..8255]=norm_id, [8256]=manifests, [8264]=count, [8272..8295]=sb
; stack (+56): [8368]=err_cap
mov rbx, rdi
mov r12, rdx
mov r13, rcx
mov r14, r8
mov r15, r9
lea rdi, [rsp+8192]
mov edx, 64
call copy_cstr_buf
lea rdi, [rsp+8192]
call cstr_trim_inplace
lea rdi, [rsp+8192]
call cstr_lower_inplace
lea rdi, [rsp+8192]
call validate_provider_id
test eax, eax
jnz .id_ok
mov rdi, r15
mov rsi, [rsp+8368]
lea rdx, [rel s_fmt_bad_id]
xor eax, eax
call snprintf wrt ..plt
xor eax, eax
jmp .done
.id_ok:
lea rdi, [rsp+8192]
lea rsi, [rel s_google]
call strcmp wrt ..plt
test eax, eax
jz .builtin_err
lea rdi, [rsp+8192]
lea rsi, [rel s_vilao]
call strcmp wrt ..plt
test eax, eax
jnz .load_exist
.builtin_err:
mov rdi, r15
mov rsi, [rsp+8368]
lea rdx, [rel s_fmt_builtin_ow]
lea rcx, [rsp+8192]
xor eax, eax
call snprintf wrt ..plt
xor eax, eax
jmp .done
.load_exist:
mov rdi, rbx
lea rsi, [rsp+8256]
lea rdx, [rsp+8264]
call load_all_providers
mov rdi, rbx
mov rsi, r12
call json_deep_clone
mov rbp, rax
; determine port if kind == proxy and default_port missing
mov rdi, rbp
lea rsi, [rel s_k_kind]
lea rdx, [rel s_proxy]
call json_obj_get_str
mov rdi, rax
lea rsi, [rel s_proxy]
call cstr_ieq
test eax, eax
jz .norm
mov rdi, rbp
lea rsi, [rel s_k_port]
xor edx, edx
call json_obj_get_int
test rax, rax
jnz .norm
mov rdi, [rsp+8256]
mov rsi, [rsp+8264]
lea rdx, [rsp+8192]
call find_provider_manifest
test rax, rax
jz .alloc_port
mov ecx, [rax+PM_PORT]
test ecx, ecx
jg .set_port
.alloc_port:
mov rdi, [rsp+8256]
mov rsi, [rsp+8264]
call allocate_proxy_port
mov ecx, eax
.set_port:
mov rdi, rbx
mov rsi, rbp
lea rdx, [rel s_k_port]
call json_obj_set_int
.norm:
mov rdi, rbx
mov rsi, rbp
lea rdx, [rsp+8192]
mov rcx, r13
call normalize_manifest
; serialize normalized manifest object to target_path
mov rdi, rbx
call json_new_obj
mov rbp, rax
mov rdi, rbx
mov rsi, rbp
lea rdx, [rel s_k_id]
mov rcx, r13
call json_obj_set_str
mov rdi, rbx
mov rsi, rbp
lea rdx, [rel s_k_label]
lea rcx, [r13+PM_LABEL]
call json_obj_set_str
mov rdi, rbx
mov rsi, rbp
lea rdx, [rel s_k_desc]
lea rcx, [r13+PM_DESC]
call json_obj_set_str
mov rdi, rbx
mov rsi, rbp
lea rdx, [rel s_k_kind]
lea rcx, [r13+PM_KIND]
call json_obj_set_str
mov rdi, rbx
mov rsi, rbp
lea rdx, [rel s_k_builtin]
xor ecx, ecx
call json_obj_set_bool
mov rdi, rbx
mov rsi, rbp
lea rdx, [rel s_k_upstream]
lea rcx, [r13+PM_UPSTREAM]
call json_obj_set_str
mov rdi, rbx
mov rsi, rbp
lea rdx, [rel s_k_proto]
lea rcx, [r13+PM_PROTO]
call json_obj_set_str
mov rdi, rbx
mov rsi, rbp
lea rdx, [rel s_k_mpath]
lea rcx, [r13+PM_MODELS_PATH]
call json_obj_set_str
mov rdi, rbx
mov rsi, rbp
lea rdx, [rel s_k_cpath]
lea rcx, [r13+PM_CHAT_PATH]
call json_obj_set_str
mov rdi, rbx
mov rsi, rbp
lea rdx, [rel s_k_ahdr]
lea rcx, [r13+PM_AUTH_HDR]
call json_obj_set_str
mov rdi, rbx
mov rsi, rbp
lea rdx, [rel s_k_apfx]
lea rcx, [r13+PM_AUTH_PFX]
call json_obj_set_str
mov rdi, rbx
mov rsi, rbp
lea rdx, [rel s_k_kpfx]
lea rcx, [r13+PM_KEY_PFX]
call json_obj_set_str
mov rdi, rbx
mov rsi, rbp
lea rdx, [rel s_k_ekvar]
lea rcx, [r13+PM_ENV_KEY_VAR]
call json_obj_set_str
mov rdi, rbx
mov rsi, rbp
lea rdx, [rel s_k_ebvar]
lea rcx, [r13+PM_ENV_BASE_VAR]
call json_obj_set_str
mov rdi, rbx
mov rsi, rbp
lea rdx, [rel s_k_docs]
lea rcx, [r13+PM_DOCS_URL]
call json_obj_set_str
cmp dword [r13+PM_PORT], 0
jle .skip_jport
mov rdi, rbx
mov rsi, rbp
lea rdx, [rel s_k_port]
mov ecx, [r13+PM_PORT]
call json_obj_set_int
.skip_jport:
mov rcx, [r13+PM_EXTRA_HDRS]
test rcx, rcx
jnz .set_eh
mov rdi, rbx
call json_new_obj
mov rcx, rax
.set_eh:
mov rdi, rbx
mov rsi, rbp
lea rdx, [rel s_k_ehdrs]
call json_obj_set
mov rcx, [r13+PM_STATIC_MODELS]
test rcx, rcx
jnz .set_sm
mov rdi, rbx
call json_new_arr
mov rcx, rax
.set_sm:
mov rdi, rbx
mov rsi, rbp
lea rdx, [rel s_k_static]
call json_obj_set
lea rdi, [rsp+4096]
mov esi, 4096
call get_config_root
lea rdi, [rsp]
mov esi, 4096
lea rdx, [rsp+4096]
lea rcx, [rel s_prov_d]
call path_join
lea rdi, [rsp+4096]
mov esi, 4096
lea rdx, [rel s_fmt_manifest_fn]
lea rcx, [rsp]
lea r8, [rsp+8192]
xor eax, eax
call snprintf wrt ..plt
lea rdi, [rsp+8272]
mov esi, 1024
call sb_init
mov rdi, rbp
lea rsi, [rsp+8272]
mov edx, 2
call json_write
lea rdi, [rsp+8272]
mov esi, 10
call sb_append_char
lea rdi, [rsp+4096]
mov rsi, [rsp+8272+SB_DATA]
mov rdx, [rsp+8272+SB_LEN]
mov ecx, 0x1A4
call write_text_atomic
mov r15d, eax
lea rdi, [rsp+8272]
call sb_free
test r15d, r15d
jz .fail0
test r14, r14
jz .ok1
mov rdi, rbx
lea rsi, [rsp+4096]
call arena_strdup
mov [r14], rax
.ok1:
mov eax, 1
jmp .done
.fail0:
xor eax, eax
.done:
add rsp, 8312
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; int remove_custom_provider(arena, raw_id, out_path_ptr, err_buf, err_cap)
remove_custom_provider:
push rbx
push rbp
push r12
push r13
push r14
push r15
ALLOC_STACK 8344
; [0..4095]=cfg_root, [4096..8191]=manifest_path, [8192..8255]=id_buf, [8256..8327]=ppaths, [8328]=def_buf? reuse 0..4095 after
mov rbx, rdi
mov r12, rdx
mov r13, rcx
mov r14, r8
lea rdi, [rsp+8192]
mov edx, 64
call copy_cstr_buf
lea rdi, [rsp+8192]
call cstr_trim_inplace
lea rdi, [rsp+8192]
call cstr_lower_inplace
lea rdi, [rsp+8192]
lea rsi, [rel s_google]
call strcmp wrt ..plt
test eax, eax
jz .builtin_err
lea rdi, [rsp+8192]
lea rsi, [rel s_vilao]
call strcmp wrt ..plt
test eax, eax
jnz .chk_exists
.builtin_err:
mov rdi, r13
mov rsi, r14
lea rdx, [rel s_fmt_builtin_rm]
lea rcx, [rsp+8192]
xor eax, eax
call snprintf wrt ..plt
xor eax, eax
jmp .done
.chk_exists:
lea rdi, [rsp]
mov esi, 4096
call get_config_root
lea rdi, [rsp+4096]
mov esi, 4096
lea rdx, [rsp]
lea rcx, [rel s_prov_d]
call path_join
lea rdi, [rsp]
mov esi, 4096
lea rdx, [rel s_fmt_manifest_fn]
lea rcx, [rsp+4096]
lea r8, [rsp+8192]
xor eax, eax
call snprintf wrt ..plt
lea rdi, [rsp]
call is_regular_file
test eax, eax
jnz .do_rm
mov rdi, r13
mov rsi, r14
lea rdx, [rel s_fmt_custom_missing]
lea rcx, [rsp+8192]
xor eax, eax
call snprintf wrt ..plt
xor eax, eax
jmp .done
.do_rm:
lea rsi, [rsp+8256]
lea rdx, [rsp+8264]
mov rdi, rbx
call load_all_providers
mov rdi, [rsp+8256]
mov rsi, [rsp+8264]
lea rdx, [rsp+4096]
mov ecx, 64
call get_default_provider_id
lea rdi, [rsp]
call unlink wrt ..plt
lea rdi, [rsp+4096]
lea rsi, [rsp+8192]
call strcmp wrt ..plt
test eax, eax
jnz .rm_state
mov rdi, rbx
lea rsi, [rel s_google]
lea rdx, [rsp+4096]
mov ecx, 64
mov r8, r13
mov r9, r14
call set_default_provider_id
.rm_state:
; state_dir via config_root/state/<id>
lea rdi, [rsp+4096]
mov esi, 4096
call get_config_root
mov rdi, rbx
lea rsi, [rsp+4096]
call arena_strdup
mov r15, rax
lea rdi, [rsp+4096]
mov esi, 4096
mov rdx, r15
lea rcx, [rel s_state_sub]
call path_join
mov rdi, rbx
lea rsi, [rsp+4096]
call arena_strdup
mov rdx, rax
lea rdi, [rsp+4096]
mov esi, 4096
lea rcx, [rsp+8192]
call path_join
lea rdi, [rsp+4096]
call is_directory
test eax, eax
jz .ret_ok
lea rdi, [rsp+4096]
call remove_tree_rf
.ret_ok:
test r12, r12
jz .ok1
mov rdi, rbx
lea rsi, [rsp]
call arena_strdup
mov [r12], rax
.ok1:
mov eax, 1
.done:
add rsp, 8344
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret