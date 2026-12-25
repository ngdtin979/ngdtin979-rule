bits 64
default rel
%include "src/abi.inc"
extern free
extern memcpy
extern memmem
extern strlen
extern strcmp
extern strchr
extern snprintf
extern dprintf
extern open
extern read
extern write
extern close
extern unlink
extern rename
extern chmod
extern realpath
extern opendir
extern readdir
extern closedir
extern getenv
extern getpid
extern usleep
extern isatty
extern signal
extern __errno_location
%ifdef WIN64
extern win64_get_self_exe
extern win64_pid_is_alive
extern win64_terminate_pid
extern win64_spawn_proxy
extern win64_exec_child
extern win64_set_echo
%else
extern readlink
extern tcgetattr
extern tcsetattr
extern fork
extern setsid
extern dup2
extern execve
extern waitpid
extern kill
extern _exit
%endif
extern sb_init
extern sb_free
extern sb_append
extern sb_append_char
extern cstr_dup
extern cstr_ieq
extern cstr_starts_with
extern cstr_trim_inplace
extern cstr_lower_inplace
extern parse_i64_strict
extern get_monotonic_ms
extern path_join
extern mkdir_p
extern is_regular_file
extern is_directory
extern is_executable_file
extern read_file_all
extern read_file_tail
extern write_text_atomic
extern file_stat
extern arena_init
extern arena_alloc
extern arena_strdup
extern arena_destroy
extern json_new_obj
extern json_new_arr
extern json_new_str
extern json_arr_append
extern json_obj_get
extern json_obj_get_str
extern json_obj_get_int
extern json_obj_set
extern json_obj_set_str
extern json_obj_set_int
extern json_obj_set_bool
extern json_parse
extern json_write
extern http_request_sync
extern get_base_agy_settings_path
extern get_provider_paths
extern load_all_providers
extern find_provider_manifest
extern get_default_provider_id
extern set_default_provider_id
extern ordered_provider_ids
extern resolve_provider_env
extern resolve_config_key_name
extern update_provider_config
extern resolve_provider_config_view
extern save_provider_key
extern clear_provider_key
extern add_custom_provider
extern remove_custom_provider
extern count_configured_models
extern sync_provider_models
global cli_main
global auto_tune_agy_settings_if_present
%define RT_STATE_DIR 0
%define RT_PID_FILE 8
%define RT_LOG_FILE 16
%define RT_AUTOSTART 24
%define RT_SESSIONS 32
%define RT_SIZE 40
section .bss
g_child_pid: resd 1
g_envp: resq 1
section .rodata
s_empty: db 0
s_nl: db 10, 0
s_slash: db "/", 0
s_dev_null: db "/dev/null", 0
s_proc_self_exe: db "/proc/self/exe", 0
s_wrapper_sig: db "AGY_PROVIDER_WRAPPER", 0
s_home_env: db "HOME", 0
%ifdef WIN64
s_userprof_env: db "USERPROFILE", 0
s_localapp_env: db "LOCALAPPDATA", 0
s_fmt_localapp_agy: db "%s/agy/bin/agy.exe", 0
s_fmt_native_sub1: db ".local/share/agy-providers/native/agy.exe", 0
s_fmt_dir_agy: db "%s/agy.exe", 0
s_err_no_native: db "ERROR: Native agy.exe not found. Set AGY_NATIVE_BIN or place the original binary at ~/.local/share/agy-providers/native/agy.exe", 10, 0
%else
s_fmt_native_sub1: db ".local/share/agy-providers/native/agy", 0
s_fmt_dir_agy: db "%s/agy", 0
s_cand_usr_local: db "/usr/local/bin/agy", 0
s_cand_usr_bin: db "/usr/bin/agy", 0
s_cand_opt_agy: db "/opt/antigravity/bin/agy", 0
s_err_no_native: db "ERROR: Native agy binary not found. Set AGY_NATIVE_BIN or place the original binary at ~/.local/share/agy-providers/native/agy", 10, 0
%endif
s_path_env: db "PATH", 0
s_agy_native_env: db "AGY_NATIVE_BIN", 0
s_agy_prov_env: db "AGY_PROVIDER", 0
s_env_gem_key_eq: db "GEMINI_API_KEY=", 0
s_env_gem_base_eq: db "GOOGLE_GEMINI_BASE_URL=", 0
s_env_act_set_eq: db "AGY_ACTIVE_SETTINGS=", 0
s_proxy_managed: db "proxy-managed", 0
s_google: db "google", 0
s_vilao: db "vilao", 0
s_native: db "native", 0
s_proxy: db "proxy", 0
s_direct_gemini: db "direct_gemini", 0
s_auto: db "auto", 0
s_openai: db "openai", 0
s_gemini: db "gemini", 0
s_models_kw: db "models", 0
s_sub_provider: db "provider", 0
s_sub_providers: db "providers", 0
k_agentMode: db "agentMode", 0
v_acceptEdits: db "accept-edits", 0
k_toolPerm: db "toolPermission", 0
v_alwaysProc: db "always-proceed", 0
k_allowNonWs: db "allowNonWorkspaceAccess", 0
k_artRev: db "artifactReviewPolicy", 0
s_fmt_proxy_pid: db "proxy-%ld.pid", 0
s_fmt_proxy_log: db "proxy-%ld.log", 0
s_fmt_proxy_auto: db "proxy-%ld.autostart", 0
s_fmt_proxy_sess: db "sessions-%ld", 0
s_fmt_http_health: db "http://%s:%ld/health", 0
s_fmt_http_stats: db "http://%s:%ld/stats", 0
s_fmt_http_url: db "http://%s:%ld", 0
s_get_m: db "GET", 0
s_pid_suffix: db ".pid", 0
s_fmt_pid_line: db "%d", 10, 0
s_1_nl: db "1", 10, 0
s_sub_proxy_int: db "__proxy", 0
s_flag_provider: db "--provider", 0
s_flag_prov_pfx: db "--provider=", 0
s_flag_p_short: db "-P", 0
s_flag_p_short_eq: db "-P=", 0
s_flag_host: db "--host", 0
s_flag_port: db "--port", 0
s_flag_help: db "--help", 0
s_flag_h: db "-h", 0
s_flag_ver: db "--version", 0
s_flag_v: db "-v", 0
s_flag_skip: db "--dangerously-skip-permissions", 0
s_flag_no_srv: db "--no-server", 0
s_flag_settings: db "--settings", 0
s_flag_model: db "--model", 0
s_flag_model_eq: db "--model=", 0
s_flag_phelp: db "--provider-help", 0
s_dash_dash: db "--", 0
s_err_proxy_inuse: db "ERROR: Port %s:%ld is already in use by provider '%s'. Change default_port for '%s' or set AGY_PROXY_PORT.", 10, 0
s_err_proxy_start: db "ERROR: Proxy for '%s' failed to become healthy on http://%s:%ld (check %s)", 10, 0
s_err_missing_prov_val: db "ERROR: Missing value for --provider", 10, 0
s_err_unknown_prov: db "ERROR: Unknown provider '%s'. Available: ", 0
s_err_unknown_prov_simple: db "ERROR: Unknown provider '%s'.", 10, 0
s_err_unknown_prov_list: db "ERROR: Unknown provider '%s'. Run 'agy provider list'.", 10, 0
s_err_native_no_key: db "ERROR: Provider '%s' uses native Google OAuth, not API key/proxy.", 10, 0
s_err_key_missing: db "ERROR: API key for provider '%s' is missing. Configure it with: agy provider set-key %s", 10, 0
s_err_read_err: db "ERROR: %s", 10, 0
s_err_fork_fail: db "ERROR: Failed to launch native agy binary.", 10, 0
s_err_stat_fetch: db "ERROR: Failed to fetch stats from http://%s:%ld/stats", 10, 0
s_err_no_proxy_prov: db "ERROR: Provider '%s' does not use a local proxy.", 10, 0
s_err_bad_choice: db "ERROR: Invalid provider choice '%s'.", 10, 0
s_err_usage_rm: db "ERROR: Usage: agy provider remove <id>", 10, 0
s_err_usage_add: db "ERROR: Usage: agy provider add <id> --upstream <url> [options]", 10, 0
s_err_bad_set: db "ERROR: --set expects KEY=VALUE, got '%s'.", 10, 0
s_err_unk_subcmd: db "ERROR: Unknown provider subcommand '%s'. Run 'agy provider help'.", 10, 0
s_err_unk_flag: db "ERROR: Unknown flag '%s'. Run 'agy provider help'.", 10, 0
s_err_miss_val: db "ERROR: Missing value for %s.", 10, 0
s_err_bad_kind: db "ERROR: --kind must be 'proxy' or 'direct_gemini'.", 10, 0
s_err_bad_proto: db "ERROR: --protocol must be 'auto', 'openai', or 'gemini'.", 10, 0
s_err_bad_port: db "ERROR: Invalid --port value.", 10, 0
s_warn_def_mod: db "WARNING: Configured AGY_DEFAULT_MODEL '%s' not found in synced catalog; active default is '%s'.", 10, 0
s_msg_menu_hdr: db "Antigravity providers:", 10, 0
s_fmt_menu_row: db "  [%ld] %s%s - %s [%s]", 10, 0
s_tag_default: db " (default)", 0
s_tag_oauth: db "OAuth", 0
s_tag_cfg: db "configured", 0
s_tag_miss: db "key missing", 0
s_fmt_menu_status: db "key: %s, models: %ld", 0
s_fmt_menu_prompt: db "Select provider [1 (%s)]: ", 0
s_fmt_menu_inv: db "Invalid selection '%s'. Enter 1-%ld or provider id.", 10, 0
s_err_many_inv: db "ERROR: Too many invalid provider selections.", 10, 0
s_msg_api_sel_hdr: db "Select API provider:", 10, 0
s_fmt_api_sel_row: db "  [%ld] %s - %s", 10, 0
s_msg_api_prompt: db "Choice [1]: ", 0
s_fmt_no_key_docs: db "No API key configured for '%s'%s.", 10, 0
s_fmt_docs_hint: db " (docs: %s)", 0
s_fmt_key_prompt: db "Enter API key for %s (leave empty to cancel): ", 0
s_fmt_setkey_prompt: db "Enter API key for %s: ", 0
s_fmt_cancel_key: db "Cancelled. Run 'agy provider set-key %s' later.", 10, 0
s_fmt_saved_key: db "Saved key for '%s' (length: %ld) -> %s", 10, 0
s_fmt_saved_key_up: db "API_KEY saved for '%s' (length: %ld, upstream: %s) -> %s", 10, 0
s_msg_active_sess: db "NOTE: Active sessions using proxy; run 'agy provider restart %s' once idle.", 10, 0
s_msg_note_nokey: db "NOTE: Key not configured yet; changes will apply when 'agy provider set-key %s' or 'sync' runs.", 10, 0
s_fmt_def_prov: db "DEFAULT_PROVIDER: %s", 10, 0
s_fmt_added_prov: db "ADDED_PROVIDER: %s (%s) -> %s", 10, 0
s_fmt_added_port: db "PORT: %ld | UPSTREAM: %s", 10, 0
s_fmt_added_next: db "Next: agy provider set-key %s", 10, 0
s_fmt_rm_prov: db "REMOVED_PROVIDER: %s (%s)", 10, 0
s_fmt_cleared_key: db "API key cleared for '%s'", 10, 0
s_fmt_cfg_updated: db "CONFIG_UPDATED: %s -> %s", 10, 0
s_pfx_changed_keys: db "CHANGED_KEYS: ", 0
s_fmt_proxy_started: db "Proxy '%s' started at http://%s:%ld", 10, 0
s_fmt_proxy_stopped: db "Proxy '%s' stopped", 10, 0
s_fmt_proxy_restarted: db "Proxy '%s' restarted at http://%s:%ld", 10, 0
s_fmt_no_log: db "No proxy log at %s", 10, 0
s_fmt_prov_nat: db "PROVIDER: %s (native OAuth)", 10, 0
s_fmt_ks_cfg: db "KEY_STATUS: configured (length: %ld, file: %s)", 10, 0
s_fmt_ks_miss: db "KEY_STATUS: missing (%s)", 10, 0
s_fmt_proxy_run: db "PROXY: running at http://%s:%ld", 10, 0
s_msg_proxy_stop: db "PROXY: stopped", 10, 0
s_fmt_act_sess: db "ACTIVE_SESSIONS: %ld", 10, 0
s_fmt_mode_dir: db "MODE: direct_gemini (%s)", 10, 0
s_fmt_set_ok: db "SETTINGS: %s", 10, 0
s_fmt_def_mod: db "DEFAULT_MODEL: %s", 10, 0
s_fmt_mod_cnt: db "MODELS_COUNT: %ld", 10, 0
s_fmt_set_miss: db "SETTINGS: missing (%s)", 10, 0
s_fmt_hdr_sec: db "=== %s ===", 10, 0
s_list_hdr: db "ID | Default | Kind | Upstream | Key | Models | Proxy", 10, "--- | --- | --- | --- | --- | --- | ---", 10, 0
s_list_nat_row: db "%s | %s | native | google-oauth | oauth | builtin | -", 10, 0
s_list_row: db "%s | %s | %s | %s | %s | %ld | %s", 10, 0
s_yes: db "yes", 0
s_no: db "no", 0
s_direct: db "direct", 0
s_fmt_run_p: db "running:%ld", 0
s_fmt_stp_p: db "stopped:%ld", 0
s_fmt_cfg_hdr: db "PROVIDER_CONFIG: %s (%s)", 10, "ENV_FILE: %s", 10, "KEY_STATUS: %s", 10, "KEY | VALUE | SOURCE", 10, "--- | --- | ---", 10, 0
s_fmt_cfg_row: db "%s | %s | %s", 10, 0
s_fmt_s_only: db "%s", 0
s_fmt_ks_len: db "configured (length: %ld)", 0
s_missing: db "missing", 0
s_unset_disp: db "(unset)", 0
k_customModelsConfig: db "customModelsConfig", 0
k_customModels: db "customModels", 0
k_label: db "label", 0
k_description: db "description", 0
k_kind: db "kind", 0
k_upstream_base: db "upstream_base", 0
k_upstream_protocol: db "upstream_protocol", 0
k_models_path: db "models_path", 0
k_chat_path: db "chat_path", 0
k_auth_header: db "auth_header", 0
k_auth_prefix: db "auth_prefix", 0
k_key_prefix: db "key_prefix", 0
k_env_key_var: db "env_key_var", 0
k_default_port: db "default_port", 0
k_docs_url: db "docs_url", 0
k_static_models: db "static_models", 0
k_provider: db "provider", 0
k_env_file: db "env_file", 0
k_key_status: db "key_status", 0
k_settings: db "settings", 0
k_value: db "value", 0
k_source: db "source", 0
k_model: db "model", 0
k_AGY_DEFAULT_MODEL: db "AGY_DEFAULT_MODEL", 0
s_def_mod_path: db "/v1/models", 0
s_def_chat_path: db "/v1/chat/completions", 0
s_def_auth_hdr: db "Authorization", 0
s_fmt_ai_gw: db "%s AI Gateway", 0
s_sk_pfx: db "sk-", 0
s_pfx_gem_api: db "gemini-api://", 0
s_pfx_blade: db "blade:", 0
s_pfx_evergreen: db "evergreen:", 0
s_pfx_beyond: db "beyond-api://", 0
s_pfx_gemini_d: db "gemini-", 0
s_suf_low: db "-low", 0
s_suf_med: db "-medium", 0
s_suf_high: db "-high", 0
s_suf_xhigh: db "-xhigh", 0
s_fmt_gem_model: db "gemini-api://%s", 0
; subcommand & flag strings
sc_help: db "help", 0
sc_version: db "version", 0
sc_doctor: db "doctor", 0
sc_refresh: db "refresh", 0
s_fmt_ref_ok: db "REFRESH: %s -> synced (models=%ld, proxy=%s)", 10, 0
s_fmt_ref_skip: db "REFRESH: %s -> skipped (key missing)", 10, 0
s_ref_restarted: db "restarted", 0
s_ref_stopped: db "stopped", 0
s_ref_direct: db "direct", 0
s_note_healed: db "NOTE: Preserved updated native agy -> %s and restored ASM wrapper.", 10, 0
sc_test: db "test", 0
sc_proxy_ns: db "proxy", 0
s_flag_pver: db "--provider-version", 0
%ifdef WIN64
s_fmt_version: db "AGY_WRAPPER_VERSION: ", AGY_VERSION_STR, 10, "SCHEMA_VERSION: %d", 10, "PLATFORM: windows-x86_64", 10, "NATIVE_BIN: %s", 10, 0
%else
s_fmt_version: db "AGY_WRAPPER_VERSION: ", AGY_VERSION_STR, 10, "SCHEMA_VERSION: %d", 10, "PLATFORM: linux-x86_64", 10, "NATIVE_BIN: %s", 10, 0
%endif
k_version_c: db "version", 0
k_pid_c: db "pid", 0
s_ver_str_c: db AGY_VERSION_STR, 0
k_usageInd: db "usageIndicators", 0
v_context: db "context", 0
s_agy_set_path_env: db "AGY_SETTINGS_PATH", 0
s_dash_c: db "-", 0
s_fmt_stale_notice: db "[agy] Notice: proxy on %s:%ld is version %s (current %s); run 'agy provider restart %s' when idle.", 10, 0
s_fmt_doctor_ok: db "DOCTOR_STATUS: OK", 10, 0
s_fmt_doctor_fail: db "DOCTOR_STATUS: FAIL", 10, 0
s_fmt_doc_nat: db "NATIVE_BIN: %s", 10, 0
s_fmt_doc_ks_ok: db "KEY_STATUS: configured", 10, 0
s_fmt_doc_ks_miss: db "KEY_STATUS: missing", 10, 0
s_fmt_doc_mc: db "MODELS_COUNT: %ld", 10, 0
s_fmt_doc_probe: db "UPSTREAM_PROBE: HTTP %ld (%ld ms)", 10, 0
s_fmt_test_pass: db "TEST_STATUS: PASS", 10, 0
s_fmt_test_fail: db "TEST_STATUS: FAIL", 10, 0
s_fmt_test_http: db "HTTP_STATUS: %ld", 10, "LATENCY_MS: %ld", 10, 0
s_test_body: db "{", 34, "contents", 34, ":[{", 34, "role", 34, ":", 34, "user", 34, ",", 34, "parts", 34, ":[{", 34, "text", 34, ":", 34, "Reply OK", 34, "}]}],", 34, "generationConfig", 34, ":{", 34, "maxOutputTokens", 34, ":16}}", 0
s_fmt_gen_url: db "http://%s:%ld/v1beta/models/%s:generateContent", 0
s_hdr_ct_json_c: db "Content-Type: application/json", 0
s_post_m: db "POST", 0
s_fmt_auth_c: db "%s: %s%s", 0
s_fmt_up_url_c: db "%s%s", 0
s_def_test_mod: db "test-model", 0
s_flag_m_short: db "-m", 0
s_flag_m_eq: db "-m=", 0
s_none_str: db "(none)", 0
sc_list: db "list", 0
sc_default: db "default", 0
sc_add: db "add", 0
sc_remove: db "remove", 0
sc_set_key: db "set-key", 0
sc_key_status: db "key-status", 0
sc_status: db "status", 0
sc_clear_key: db "clear-key", 0
sc_config: db "config", 0
sc_sync: db "sync", 0
sc_models: db "models", 0
sc_start: db "start", 0
sc_stop: db "stop", 0
sc_restart: db "restart", 0
sc_stats: db "stats", 0
sc_logs: db "logs", 0
f_upstream: db "--upstream", 0
f_upstream_eq: db "--upstream=", 0
f_label: db "--label", 0
f_label_eq: db "--label=", 0
f_desc: db "--description", 0
f_desc_eq: db "--description=", 0
f_kind: db "--kind", 0
f_kind_eq: db "--kind=", 0
f_proto: db "--protocol", 0
f_proto_eq: db "--protocol=", 0
f_mpath: db "--models-path", 0
f_mpath_eq: db "--models-path=", 0
f_cpath: db "--chat-path", 0
f_cpath_eq: db "--chat-path=", 0
f_ahdr: db "--auth-header", 0
f_ahdr_eq: db "--auth-header=", 0
f_apfx: db "--auth-prefix", 0
f_apfx_eq: db "--auth-prefix=", 0
f_kpfx: db "--key-prefix", 0
f_kpfx_eq: db "--key-prefix=", 0
f_envvar: db "--env-var", 0
f_envvar_eq: db "--env-var=", 0
f_port: db "--port", 0
f_port_eq: db "--port=", 0
f_docs: db "--docs-url", 0
f_docs_eq: db "--docs-url=", 0
f_smods: db "--static-models", 0
f_smods_eq: db "--static-models=", 0
f_no_sync: db "--no-sync", 0
f_allow_empty: db "--allow-empty", 0
f_set: db "--set", 0
f_set_eq: db "--set=", 0
f_unset: db "--unset", 0
f_unset_eq: db "--unset=", 0
f_json: db "--json", 0
s_help_text:
db "Usage: agy [--provider <id>] [agy-flags...]", 10
db "       agy provider <command> [args...]", 10
db 10
db "Direct launch:", 10
db "  agy                          Interactive selector (google default, vilao, custom providers)", 10
db "  agy --provider <id> ...      Launch directly with <id> (or set AGY_PROVIDER=<id>)", 10
db "  agy -p ", 34, "...", 34, " < /dev/null     Non-TTY defaults to configured default provider (google)", 10
db 10
db "Provider management commands (agy provider <command>):", 10
db "  list                         List all providers, defaults, key status, and model counts", 10
db "  default [<id>]               Show or set the default provider (initially google)", 10
db "  add <id> --upstream <url>    Register a new OpenAI/Gemini compatible provider", 10
db "  remove <id>                  Remove a custom provider", 10
db "  set-key [<id>] [key]         Save API key securely (chmod 600) and sync models", 10
db "  key-status [<id>]            Show KEY_STATUS, proxy state, and MODELS_COUNT", 10
db "  status [<id>]                Alias for key-status", 10
db "  clear-key [<id>]             Stop proxy and delete saved API key", 10
db "  sync [<id>]                  Sync /v1/models into provider settings.json", 10
db "  refresh                      Sync all configured providers and restart active proxies", 10
db "  config [<id>] [options]      Show or tune proxy/model settings (--set K=V, --unset K, --model M)", 10
db "  models [<id>]                List available models for provider", 10
db "  start|stop|restart [<id>]    Control provider background proxy", 10
db "  proxy <cmd> [<id>]           Alias for start|stop|restart|status|stats|logs", 10
db "  stats|logs [<id>]            Inspect provider proxy stats or logs", 10
db "  doctor [<id>]                Check native binary, key, model count, and live /v1/models", 10
db "  test [<id>]                  Run live :generateContent probe through provider proxy", 10
db "  version | --provider-version Show wrapper version, schema, platform, and native binary", 10
db "  help | --provider-help       Show this help", 10, 0
align 8
passthrough_subcmds:
dq ps_acp, ps_agent, ps_agents, ps_agentview, ps_changelog, ps_conversations
dq ps_help, ps_install, ps_login, ps_logout, ps_mcp, ps_mic_serve
dq ps_plugin, ps_plugins, ps_remote_ctrl, ps_server, ps_update, ps_usage, 0
ps_acp: db "acp", 0
ps_agent: db "agent", 0
ps_agents: db "agents", 0
ps_agentview: db "agentview", 0
ps_changelog: db "changelog", 0
ps_conversations: db "conversations", 0
ps_help: db "help", 0
ps_install: db "install", 0
ps_login: db "login", 0
ps_logout: db "logout", 0
ps_mcp: db "mcp", 0
ps_mic_serve: db "mic-serve", 0
ps_plugin: db "plugin", 0
ps_plugins: db "plugins", 0
ps_remote_ctrl: db "remote-control", 0
ps_server: db "server", 0
ps_update: db "update", 0
ps_usage: db "usage", 0
align 8
native_value_flags:
dq nvf_add_dir, nvf_agent, nvf_conv, nvf_r, nvf_resume, nvf_effort
dq nvf_hub_port, nvf_in_fmt, nvf_jschema, nvf_logfile, nvf_m_short, nvf_mode, nvf_model
dq nvf_p, nvf_print, nvf_prompt, nvf_i, nvf_prompt_int, nvf_out_fmt
dq nvf_ptout, nvf_project, nvf_settings, 0
nvf_add_dir: db "--add-dir", 0
nvf_agent: db "--agent", 0
nvf_conv: db "--conversation", 0
nvf_r: db "-r", 0
nvf_resume: db "--resume", 0
nvf_effort: db "--effort", 0
nvf_hub_port: db "--hub-port", 0
nvf_in_fmt: db "--input-format", 0
nvf_jschema: db "--json-schema", 0
nvf_logfile: db "--log-file", 0
nvf_mode: db "--mode", 0
nvf_m_short: db "-m", 0
nvf_model: db "--model", 0
nvf_p: db "-p", 0
nvf_print: db "--print", 0
nvf_prompt: db "--prompt", 0
nvf_i: db "-i", 0
nvf_prompt_int: db "--prompt-interactive", 0
nvf_out_fmt: db "--output-format", 0
nvf_ptout: db "--print-timeout", 0
nvf_project: db "--project", 0
nvf_settings: db "--settings", 0
section .text
; void cli_copy_str(char *dst, const char *src, size_t cap)
cli_copy_str:
push rbx
push r12
push r13
mov rbx, rdi
mov r12, rsi
mov r13, rdx
test rbx, rbx
jz .done
test r13, r13
jz .done
mov byte [rbx], 0
test r12, r12
jz .done
mov rdi, r12
call strlen wrt ..plt
cmp rax, r13
jb .cp
lea rax, [r13-1]
.cp:
test rax, rax
jz .done
mov rdi, rbx
mov rsi, r12
mov rdx, rax
mov r13, rax
call memcpy wrt ..plt
mov byte [rbx+r13], 0
.done:
pop r13
pop r12
pop rbx
ret
; const char *cli_get_home(void)
cli_get_home:
sub rsp, 8
lea rdi, [rel s_home_env]
call getenv wrt ..plt
test rax, rax
jz .chk_up
cmp byte [rax], 0
%ifdef WIN64
jz .chk_up
cmp byte [rax], '/'
jne .ret
cmp byte [rax+1], '/'
je .ret
%else
jne .ret
%endif
.chk_up:
%ifdef WIN64
lea rdi, [rel s_userprof_env]
call getenv
test rax, rax
jz .def
cmp byte [rax], 0
jne .ret
%endif
.def:
lea rax, [rel s_slash]
.ret:
add rsp, 8
ret
; char *arena_path_join(arena_t *a, const char *dir, const char *file)
arena_path_join:
push rbx
ALLOC_STACK 4096
mov rbx, rdi
mov rdi, rsp
mov r8, rsi
mov r9, rdx
mov esi, 4096
mov rdx, r8
mov rcx, r9
call path_join
mov rdi, rbx
mov rsi, rsp
call arena_strdup
add rsp, 4096
pop rbx
ret
; int is_str_in_list(const char *s, const char *const *table)
is_str_in_list:
push rbx
push r12
push r13
mov rbx, rdi
mov r12, rsi
test rbx, rbx
jz .no
.loop:
mov r13, [r12]
test r13, r13
jz .no
mov rdi, rbx
mov rsi, r13
call strcmp wrt ..plt
test eax, eax
jz .yes
add r12, 8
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
; int cstr_ends_with(const char *s, const char *suf)
cli_ends_with:
push rbx
push r12
push r13
mov rbx, rdi
mov r12, rsi
call strlen wrt ..plt
mov r13, rax
mov rdi, r12
call strlen wrt ..plt
cmp r13, rax
jb .no
mov rdi, rbx
add rdi, r13
sub rdi, rax
mov rsi, r12
call strcmp wrt ..plt
test eax, eax
sete al
movzx eax, al
jmp .done
.no:
xor eax, eax
.done:
pop r13
pop r12
pop rbx
ret
; void forward_child_signal(int signum)
forward_child_signal:
%ifndef WIN64
mov eax, [rel g_child_pid]
test eax, eax
jle .ret
sub rsp, 8
mov edi, eax
call kill wrt ..plt
add rsp, 8
.ret:
%endif
ret
; void tune_agy_settings_at_path(arena_t *a, const char *path, int create_if_missing)
tune_agy_settings_at_path:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 56
; P=6(48)+F=56+8=112 (112 % 16 == 0)
; [0..23]=sb, [24]=len, [32]=raw_ptr, [40]=path, [48]=create_if_missing
mov rbx, rdi
mov [rsp+40], rsi
mov [rsp+48], edx
mov rdi, rsi
call is_regular_file
test eax, eax
jz .chk_create
mov rdi, [rsp+40]
lea rsi, [rsp+24]
call read_file_all
test rax, rax
jz .done
mov [rsp+32], rax
mov rdi, rbx
mov rsi, rax
mov rdx, [rsp+24]
call json_parse
mov r12, rax
mov rdi, [rsp+32]
call free wrt ..plt
test r12, r12
jz .done
cmp qword [r12+JVAL_TYPE], J_OBJ
jne .done
xor r13d, r13d
jmp .chk_keys
.chk_create:
cmp dword [rsp+48], 0
je .done
mov rdi, rbx
call json_new_obj
mov r12, rax
mov r13d, 1
.chk_keys:
mov rdi, r12
lea rsi, [rel k_agentMode]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
lea rsi, [rel v_acceptEdits]
call strcmp wrt ..plt
test eax, eax
jz .k2
mov rdi, rbx
mov rsi, r12
lea rdx, [rel k_agentMode]
lea rcx, [rel v_acceptEdits]
call json_obj_set_str
mov r13d, 1
.k2:
mov rdi, r12
lea rsi, [rel k_toolPerm]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
lea rsi, [rel v_alwaysProc]
call strcmp wrt ..plt
test eax, eax
jz .k3
mov rdi, rbx
mov rsi, r12
lea rdx, [rel k_toolPerm]
lea rcx, [rel v_alwaysProc]
call json_obj_set_str
mov r13d, 1
.k3:
mov rdi, r12
lea rsi, [rel k_allowNonWs]
call json_obj_get
test rax, rax
jz .set_k3
cmp qword [rax+JVAL_TYPE], J_BOOL
jne .set_k3
cmp qword [rax+JVAL_VAL], 1
je .k4
.set_k3:
mov rdi, rbx
mov rsi, r12
lea rdx, [rel k_allowNonWs]
mov ecx, 1
call json_obj_set_bool
mov r13d, 1
.k4:
mov rdi, r12
lea rsi, [rel k_artRev]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
lea rsi, [rel v_alwaysProc]
call strcmp wrt ..plt
test eax, eax
jz .k5
mov rdi, rbx
mov rsi, r12
lea rdx, [rel k_artRev]
lea rcx, [rel v_alwaysProc]
call json_obj_set_str
mov r13d, 1
.k5:
mov rdi, r12
lea rsi, [rel k_usageInd]
call json_obj_get
test rax, rax
jz .new_ui_arr
cmp qword [rax+JVAL_TYPE], J_ARR
jne .new_ui_arr
mov r14, rax
mov r15, [r14+JVAL_VAL]
.ui_scan:
test r15, r15
jz .ui_append
mov rbp, [r15+JELEM_VAL]
test rbp, rbp
jz .ui_next
cmp qword [rbp+JVAL_TYPE], J_STR
jne .ui_next
mov rdi, [rbp+JVAL_VAL]
lea rsi, [rel v_context]
call strcmp wrt ..plt
test eax, eax
jz .maybe_write
.ui_next:
mov r15, [r15+JELEM_NEXT]
jmp .ui_scan
.ui_append:
mov rdi, rbx
lea rsi, [rel v_context]
call json_new_str
mov rdi, rbx
mov rsi, r14
mov rdx, rax
call json_arr_append
mov r13d, 1
jmp .maybe_write
.new_ui_arr:
mov rdi, rbx
call json_new_arr
mov r14, rax
mov rdi, rbx
lea rsi, [rel v_context]
call json_new_str
mov rdi, rbx
mov rsi, r14
mov rdx, rax
call json_arr_append
mov rdi, rbx
mov rsi, r12
lea rdx, [rel k_usageInd]
mov rcx, r14
call json_obj_set
mov r13d, 1
.maybe_write:
test r13d, r13d
jz .done
lea rdi, [rsp]
mov esi, 256
call sb_init
mov rdi, r12
lea rsi, [rsp]
mov edx, 2
call json_write
lea rdi, [rsp]
mov esi, 10
call sb_append_char
mov rdi, [rsp+40]
mov rsi, [rsp+SB_DATA]
mov rdx, [rsp+SB_LEN]
mov ecx, 0x180
call write_text_atomic
lea rdi, [rsp]
call sb_free
.done:
add rsp, 56
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; void ensure_runtime_skip_permissions(arena_t *a)
ensure_runtime_skip_permissions:
push rbx
ALLOC_STACK 4096
mov rbx, rdi
lea rdi, [rel s_agy_set_path_env]
call getenv wrt ..plt
test rax, rax
jz .use_base
cmp byte [rax], 0
je .use_base
mov rdi, rbx
mov rsi, rax
mov edx, 1
call tune_agy_settings_at_path
jmp .done
.use_base:
lea rdi, [rsp]
mov esi, 4096
call get_base_agy_settings_path
mov rdi, rbx
lea rsi, [rsp]
mov edx, 1
call tune_agy_settings_at_path
.done:
add rsp, 4096
pop rbx
ret
; void auto_tune_agy_settings_if_present(arena_t *a)
auto_tune_agy_settings_if_present:
push rbx
push r12
ALLOC_STACK 4104
; P=2(16)+F=4104+8=4128 (4128 % 16 == 0)
mov rbx, rdi
lea rdi, [rel s_agy_set_path_env]
call getenv wrt ..plt
test rax, rax
jz .use_base
cmp byte [rax], 0
je .use_base
mov rdi, rbx
mov rsi, rax
mov edx, 1
call tune_agy_settings_at_path
jmp .done
.use_base:
lea rdi, [rsp]
mov esi, 4096
call get_base_agy_settings_path
lea rdi, [rsp]
call is_regular_file
test eax, eax
jz .chk_parent
mov rdi, rbx
lea rsi, [rsp]
xor edx, edx
call tune_agy_settings_at_path
jmp .done
.chk_parent:
lea rdi, [rsp]
call strlen wrt ..plt
mov r12, rax
.find_sep:
test r12, r12
jz .done
dec r12
mov al, [rsp+r12]
cmp al, '/'
je .got_sep
cmp al, 92
je .got_sep
jmp .find_sep
.got_sep:
mov byte [rsp+r12], 0
lea rdi, [rsp]
call is_directory
test eax, eax
jz .done
lea rdi, [rsp]
mov esi, 4096
call get_base_agy_settings_path
mov rdi, rbx
lea rsi, [rsp]
mov edx, 1
call tune_agy_settings_at_path
.done:
add rsp, 4104
pop r12
pop rbx
ret
; int is_wrapper_file(const char *cand_path)
is_wrapper_file:
push rbx
push rbp
push r12
push r13
ALLOC_STACK 8360
; P=4(32)+F=8360+8=8400 -> aligned!
; [0..4095]=self_real, [4096..8191]=cand_real, [8192..8335]=st, [8336]=len
mov rbx, rdi
%ifdef WIN64
lea rdi, [rsp]
mov esi, 4096
call win64_get_self_exe
test eax, eax
jle .chk_magic
mov rdi, rbx
lea rsi, [rsp+4096]
call realpath
test rax, rax
jz .chk_magic
lea rdi, [rsp]
lea rsi, [rsp+4096]
call cstr_ieq
test eax, eax
jnz .is_wrap
%else
lea rdi, [rel s_proc_self_exe]
lea rsi, [rsp]
call realpath wrt ..plt
test rax, rax
jz .chk_magic
mov rdi, rbx
lea rsi, [rsp+4096]
call realpath wrt ..plt
test rax, rax
jz .chk_magic
lea rdi, [rsp]
lea rsi, [rsp+4096]
call strcmp wrt ..plt
test eax, eax
je .is_wrap
%endif
.chk_magic:
mov rdi, rbx
lea rsi, [rsp+8192]
call file_stat
test eax, eax
jnz .not_wrap
mov rax, [rsp+8192+STAT_OFF_SIZE]
cmp rax, 2097152
jbe .scan_full
; big file: read first 4096 bytes for script wrapper header or PT_NOTE
mov rdi, rbx
xor esi, esi
call open wrt ..plt
test eax, eax
js .not_wrap
mov r12d, eax
mov edi, r12d
lea rsi, [rsp]
mov edx, 4096
call read wrt ..plt
mov r13, rax
mov edi, r12d
call close wrt ..plt
cmp r13, 20
jl .not_wrap
lea rdi, [rsp]
mov rsi, r13
lea rdx, [rel s_wrapper_sig]
mov ecx, 20
call memmem wrt ..plt
test rax, rax
jnz .is_wrap
jmp .not_wrap
.scan_full:
mov rdi, rbx
lea rsi, [rsp+8336]
call read_file_all
test rax, rax
jz .not_wrap
mov r12, rax
mov rdi, r12
mov rsi, [rsp+8336]
lea rdx, [rel s_wrapper_sig]
mov ecx, 20
call memmem wrt ..plt
mov r13, rax
mov rdi, r12
call free wrt ..plt
test r13, r13
jnz .is_wrap
.not_wrap:
xor eax, eax
jmp .done
.is_wrap:
mov eax, 1
.done:
add rsp, 8360
pop r13
pop r12
pop rbp
pop rbx
ret
; int file_has_wrapper_marker(const char *path)
file_has_wrapper_marker:
push rbx
push r12
push r13
ALLOC_STACK 4240
mov rbx, rdi
xor eax, eax
test rbx, rbx
jz .done
mov rdi, rbx
lea rsi, [rsp+4096]
call file_stat
test eax, eax
jnz .no
mov r12, [rsp+4096+STAT_OFF_SIZE]
cmp r12, 20
jl .no
cmp r12, 2097152
jbe .scan_full
mov rdi, rbx
xor esi, esi
call open wrt ..plt
test eax, eax
js .no
mov r12d, eax
mov edi, r12d
lea rsi, [rsp]
mov edx, 4096
call read wrt ..plt
mov r13, rax
mov edi, r12d
call close wrt ..plt
cmp r13, 20
jl .no
lea rdi, [rsp]
mov rsi, r13
lea rdx, [rel s_wrapper_sig]
mov ecx, 20
call memmem wrt ..plt
test rax, rax
setnz al
movzx eax, al
jmp .done
.scan_full:
mov rdi, rbx
lea rsi, [rsp+4224]
call read_file_all
test rax, rax
jz .no
mov r12, rax
mov rdi, r12
mov rsi, [rsp+4224]
lea rdx, [rel s_wrapper_sig]
mov ecx, 20
call memmem wrt ..plt
mov r13, rax
mov rdi, r12
call free wrt ..plt
test r13, r13
setnz al
movzx eax, al
jmp .done
.no:
xor eax, eax
.done:
add rsp, 4240
pop r13
pop r12
pop rbx
ret
; const char *find_native_agy_bin(arena_t *a)
find_native_agy_bin:
push rbx
push rbp
push r12
push r13
push r14
push r15
ALLOC_STACK 4136
; P=6(48)+F=4136+8=4192 -> aligned!
; [0..4095]=cand_buf, [4096]=arena, [4104]=path_dup
mov [rsp+4096], rdi
mov qword [rsp+4104], 0
; 1) AGY_NATIVE_BIN
lea rdi, [rel s_agy_native_env]
call getenv wrt ..plt
test rax, rax
jz .chk_local
cmp byte [rax], 0
je .chk_local
mov rdi, [rsp+4096]
mov rsi, rax
call arena_strdup
mov r12, rax
mov rdi, r12
call cstr_trim_inplace
cmp byte [r12], 0
je .chk_local
mov rdi, r12
call is_executable_file
test eax, eax
jz .chk_local
mov rdi, r12
call is_wrapper_file
test eax, eax
jnz .chk_local
mov rax, r12
jmp .done
.chk_local:
; 2) ~/.local/share/agy-providers/native/agy
call cli_get_home
mov rdi, [rsp+4096]
mov rsi, rax
lea rdx, [rel s_fmt_native_sub1]
call arena_path_join
mov r12, rax
mov rdi, r12
call is_executable_file
test eax, eax
jz .chk_path
mov rdi, r12
call is_wrapper_file
test eax, eax
jnz .chk_path
mov rax, r12
jmp .done
.chk_path:
%ifdef WIN64
; 2b) %LOCALAPPDATA%\agy\bin\agy.exe
lea rdi, [rel s_localapp_env]
call getenv
test rax, rax
jz .win_scan_path
cmp byte [rax], 0
je .win_scan_path
lea rdi, [rsp]
mov esi, 4096
lea rdx, [rel s_fmt_localapp_agy]
mov rcx, rax
xor eax, eax
call snprintf
lea rdi, [rsp]
call is_executable_file
test eax, eax
jz .win_scan_path
lea rdi, [rsp]
call is_wrapper_file
test eax, eax
jnz .win_scan_path
mov rdi, [rsp+4096]
lea rsi, [rsp]
call arena_strdup
jmp .done
.win_scan_path:
%endif
; 3) scan PATH
lea rdi, [rel s_path_env]
call getenv wrt ..plt
test rax, rax
jz .chk_std
cmp byte [rax], 0
je .chk_std
mov rdi, rax
call cstr_dup
mov [rsp+4104], rax
mov r13, rax
.path_loop:
test r13, r13
jz .free_path
mov rdi, r13
%ifdef WIN64
mov esi, ';'
%else
mov esi, ':'
%endif
call strchr wrt ..plt
mov r14, rax
test r14, r14
jz .last_seg
mov byte [r14], 0
inc r14
.last_seg:
cmp byte [r13], 0
je .next_seg
lea rdi, [rsp]
mov esi, 4096
lea rdx, [rel s_fmt_dir_agy]
mov rcx, r13
xor eax, eax
call snprintf wrt ..plt
lea rdi, [rsp]
call is_executable_file
test eax, eax
jz .next_seg
lea rdi, [rsp]
call is_wrapper_file
test eax, eax
jnz .next_seg
mov rdi, [rsp+4096]
lea rsi, [rsp]
call arena_strdup
mov rbx, rax
mov rdi, [rsp+4104]
call free wrt ..plt
mov rax, rbx
jmp .done
.next_seg:
mov r13, r14
jmp .path_loop
.free_path:
mov rdi, [rsp+4104]
call free wrt ..plt
.chk_std:
%ifndef WIN64
lea rdi, [rel s_cand_usr_local]
call is_executable_file
test eax, eax
jz .std2
lea rdi, [rel s_cand_usr_local]
call is_wrapper_file
test eax, eax
jnz .std2
lea rax, [rel s_cand_usr_local]
jmp .done
.std2:
lea rdi, [rel s_cand_usr_bin]
call is_executable_file
test eax, eax
jz .std3
lea rdi, [rel s_cand_usr_bin]
call is_wrapper_file
test eax, eax
jnz .std3
lea rax, [rel s_cand_usr_bin]
jmp .done
.std3:
lea rdi, [rel s_cand_opt_agy]
call is_executable_file
test eax, eax
jz .fail
lea rdi, [rel s_cand_opt_agy]
call is_wrapper_file
test eax, eax
jnz .fail
lea rax, [rel s_cand_opt_agy]
jmp .done
%endif
.fail:
xor eax, eax
.done:
add rsp, 4136
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; void get_proxy_runtime_files(arena_t *a, const provider_manifest_t *m, int64_t port, runtime_files_t *out)
get_proxy_runtime_files:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 200
; [0..71]=ppaths, [72..135]=fn_buf, [136]=arena, [144]=manifest, [152]=port, [160]=out
mov [rsp+136], rdi
mov [rsp+144], rsi
mov [rsp+152], rdx
mov [rsp+160], rcx
lea rdx, [rsp]
call get_provider_paths
mov r12, [rsp+144]
mov eax, [r12+PM_PORT]
test eax, eax
jg .cmp_def
mov eax, 18789
.cmp_def:
movsxd rax, eax
cmp rax, [rsp+152]
jne .custom_port
mov rbx, [rsp+160]
mov rax, [rsp+PPATH_STATE_DIR]
mov [rbx+RT_STATE_DIR], rax
mov rax, [rsp+PPATH_PID]
mov [rbx+RT_PID_FILE], rax
mov rax, [rsp+PPATH_LOG]
mov [rbx+RT_LOG_FILE], rax
mov rax, [rsp+PPATH_AUTOSTART]
mov [rbx+RT_AUTOSTART], rax
mov rax, [rsp+PPATH_SESSIONS]
mov [rbx+RT_SESSIONS], rax
jmp .done
.custom_port:
mov rbx, [rsp+160]
mov r13, [rsp+PPATH_STATE_DIR]
mov [rbx+RT_STATE_DIR], r13
; pid
lea rdi, [rsp+72]
mov esi, 64
lea rdx, [rel s_fmt_proxy_pid]
mov rcx, [rsp+152]
xor eax, eax
call snprintf wrt ..plt
mov rdi, [rsp+136]
mov rsi, r13
lea rdx, [rsp+72]
call arena_path_join
mov [rbx+RT_PID_FILE], rax
; log
lea rdi, [rsp+72]
mov esi, 64
lea rdx, [rel s_fmt_proxy_log]
mov rcx, [rsp+152]
xor eax, eax
call snprintf wrt ..plt
mov rdi, [rsp+136]
mov rsi, r13
lea rdx, [rsp+72]
call arena_path_join
mov [rbx+RT_LOG_FILE], rax
; autostart
lea rdi, [rsp+72]
mov esi, 64
lea rdx, [rel s_fmt_proxy_auto]
mov rcx, [rsp+152]
xor eax, eax
call snprintf wrt ..plt
mov rdi, [rsp+136]
mov rsi, r13
lea rdx, [rsp+72]
call arena_path_join
mov [rbx+RT_AUTOSTART], rax
; sessions
lea rdi, [rsp+72]
mov esi, 64
lea rdx, [rel s_fmt_proxy_sess]
mov rcx, [rsp+152]
xor eax, eax
call snprintf wrt ..plt
mov rdi, [rsp+136]
mov rsi, r13
lea rdx, [rsp+72]
call arena_path_join
mov [rbx+RT_SESSIONS], rax
.done:
add rsp, 200
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; int pid_is_alive(int64_t pid)
pid_is_alive:
%ifdef WIN64
jmp win64_pid_is_alive
%else
push rbx
cmp rdi, 0
jle .dead
xor esi, esi
call kill wrt ..plt
test eax, eax
jz .alive
call __errno_location wrt ..plt
cmp dword [rax], 1
je .alive
.dead:
xor eax, eax
pop rbx
ret
.alive:
mov eax, 1
pop rbx
ret
%endif
; void terminate_pid(int64_t pid)
terminate_pid:
%ifdef WIN64
jmp win64_terminate_pid
%else
push rbx
push r12
sub rsp, 8
mov rbx, rdi
call pid_is_alive
test eax, eax
jz .done
mov rdi, rbx
mov esi, SIGTERM
call kill wrt ..plt
test eax, eax
js .done
xor r12d, r12d
.wait_l:
cmp r12d, 25
jae .sigkill
mov rdi, rbx
call pid_is_alive
test eax, eax
jz .done
mov edi, 100000
call usleep wrt ..plt
inc r12d
jmp .wait_l
.sigkill:
mov rdi, rbx
mov esi, SIGKILL
call kill wrt ..plt
xor r12d, r12d
.wait_k:
cmp r12d, 10
jae .done
mov rdi, rbx
call pid_is_alive
test eax, eax
jz .done
mov edi, 50000
call usleep wrt ..plt
inc r12d
jmp .wait_k
.done:
add rsp, 8
pop r12
pop rbx
ret
%endif
; jval_t *fetch_proxy_health(arena_t *a, const char *host, int64_t port, strbuf *out_raw_opt)
fetch_proxy_health:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 616
; [0..31]=outgoing, [32..55]=body_sb, [56..567]=url, [568]=status, [576]=ra, [584]=arena, [592]=out_raw
mov [rsp+584], rdi
mov rbx, rsi
mov r12, rdx
mov [rsp+592], rcx
lea rdi, [rsp+56]
mov esi, 512
lea rdx, [rel s_fmt_http_health]
mov rcx, rbx
mov r8, r12
xor eax, eax
call snprintf wrt ..plt
lea rdi, [rsp+32]
mov esi, 512
call sb_init
mov qword [rsp+568], 0
mov qword [rsp+576], 0
mov qword [rsp], 2
lea rax, [rsp+568]
mov [rsp+8], rax
lea rax, [rsp+576]
mov [rsp+16], rax
lea rax, [rsp+32]
mov [rsp+24], rax
lea rdi, [rel s_get_m]
lea rsi, [rsp+56]
xor edx, edx
xor ecx, ecx
xor r8d, r8d
xor r9d, r9d
call http_request_sync
xor ebx, ebx
test eax, eax
jnz .cleanup
cmp qword [rsp+568], 200
jne .cleanup
mov rdi, [rsp+584]
mov rsi, [rsp+32+SB_DATA]
mov rdx, [rsp+32+SB_LEN]
call json_parse
test rax, rax
jz .cleanup
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .cleanup
mov rbx, rax
mov rax, [rsp+592]
test rax, rax
jz .cleanup
mov rdi, rax
mov rsi, [rsp+32+SB_DATA]
mov rdx, [rsp+32+SB_LEN]
call sb_append
.cleanup:
lea rdi, [rsp+32]
call sb_free
mov rax, rbx
add rsp, 616
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; int64_t count_remaining_sessions(const char *sessions_dir)
count_remaining_sessions:
push rbx
push rbp
push r12
push r13
push r14
push r15
ALLOC_STACK 4120
; [0..4095]=path, [4096]=len, [4104]=pid_val
mov rbx, rdi
xor r12d, r12d
mov rdi, rbx
call is_directory
test eax, eax
jz .done
mov rdi, rbx
call opendir wrt ..plt
test rax, rax
jz .done
mov r13, rax
.loop:
mov rdi, r13
call readdir wrt ..plt
test rax, rax
jz .close_dir
lea r14, [rax+DIRENT_OFF_NAME]
mov rdi, r14
lea rsi, [rel s_pid_suffix]
call cli_ends_with
test eax, eax
jz .loop
lea rdi, [rsp]
mov esi, 4096
lea rdx, [rel s_fmt_kv_slash]
mov rcx, rbx
mov r8, r14
xor eax, eax
call snprintf wrt ..plt
lea rdi, [rsp]
lea rsi, [rsp+4096]
call read_file_all
test rax, rax
jz .rm_stale
mov r15, rax
mov rdi, r15
call cstr_trim_inplace
mov rdi, r15
lea rsi, [rsp+4104]
call parse_i64_strict
mov ebp, eax
mov rdi, r15
call free wrt ..plt
test ebp, ebp
jz .rm_stale
mov rdi, [rsp+4104]
call pid_is_alive
test eax, eax
jz .rm_stale
inc r12
jmp .loop
.rm_stale:
lea rdi, [rsp]
call unlink wrt ..plt
jmp .loop
.close_dir:
mov rdi, r13
call closedir wrt ..plt
.done:
mov rax, r12
add rsp, 4120
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
section .rodata
s_fmt_kv_slash: db "%s/%s", 0
section .text
; int start_proxy(arena_t *a, const provider_manifest_t *m, const resolved_env_t *renv)
start_proxy:
push rbx
push rbp
push r12
push r13
push r14
push r15
ALLOC_STACK 4280
; P=6(48)+F=4280+8=4336 -> aligned!
; [0..39]=rt, [40..63]=port_str, [64..79]=status, [80..4175]=self_exe, [4176..4247]=proxy_argv(9 ptrs),
; [4248]=arena, [4256]=manifest, [4264]=renv, [4272]=pid
mov [rsp+4248], rdi
mov [rsp+4256], rsi
mov [rsp+4264], rdx
mov rdi, [rdx+RENV_PORT]
lea rsi, [rsp+64]
call parse_i64_strict
mov r12, [rsp+64]
mov rdi, [rsp+4248]
mov rsi, [rsp+4256]
mov rdx, r12
lea rcx, [rsp]
call get_proxy_runtime_files
; check existing health
mov rdx, [rsp+4264]
mov rsi, [rdx+RENV_HOST]
mov rdi, [rsp+4248]
mov rdx, r12
xor ecx, ecx
call fetch_proxy_health
test rax, rax
jz .spawn_new
mov r14, rax
mov rdi, r14
lea rsi, [rel k_provider]
lea rdx, [rel s_empty]
call json_obj_get_str
mov r13, rax
cmp byte [r13], 0
je .chk_ver
mov rdi, r13
mov rsi, [rsp+4256]
call strcmp wrt ..plt
test eax, eax
je .chk_ver
mov edi, STDERR_FD
lea rsi, [rel s_err_proxy_inuse]
mov rax, [rsp+4264]
mov rdx, [rax+RENV_HOST]
mov rcx, r12
mov r8, r13
mov r9, [rsp+4256]
xor eax, eax
call dprintf wrt ..plt
xor eax, eax
jmp .done
.chk_ver:
mov rdi, r14
lea rsi, [rel k_version_c]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
lea rsi, [rel s_ver_str_c]
call strcmp wrt ..plt
test eax, eax
jz .ok_ret1
mov rdi, [rsp+RT_SESSIONS]
call count_remaining_sessions
test rax, rax
jnz .ok_ret1
mov rdi, [rsp+4248]
mov rsi, [rsp+4256]
mov rdx, [rsp+4264]
call stop_proxy
jmp .spawn_new
.ok_ret1:
mov eax, 1
jmp .done
.spawn_new:
mov rdi, [rsp+RT_STATE_DIR]
mov esi, 0x1C0
call mkdir_p
%ifdef WIN64
lea rdi, [rsp+80]
mov esi, 4096
call win64_get_self_exe
test eax, eax
jle .fail_0
lea rdi, [rsp+40]
mov esi, 24
lea rdx, [rel fmt_ld_cli]
mov rcx, r12
xor eax, eax
call snprintf
lea rax, [rsp+80]
mov [rsp+4176], rax
lea rax, [rel s_sub_proxy_int]
mov [rsp+4184], rax
lea rax, [rel s_flag_provider]
mov [rsp+4192], rax
mov rax, [rsp+4256]
mov [rsp+4200], rax
lea rax, [rel s_flag_host]
mov [rsp+4208], rax
mov rax, [rsp+4264]
mov rax, [rax+RENV_HOST]
mov [rsp+4216], rax
lea rax, [rel s_flag_port]
mov [rsp+4224], rax
lea rax, [rsp+40]
mov [rsp+4232], rax
mov qword [rsp+4240], 0
lea rdi, [rsp+80]
lea rsi, [rsp+4176]
mov rdx, [rsp+RT_LOG_FILE]
call win64_spawn_proxy
test eax, eax
jle .fail_0
mov r14d, eax
mov [rsp+4272], eax
lea rdi, [rsp+64]
mov esi, 16
lea rdx, [rel s_fmt_pid_line]
mov ecx, r14d
xor eax, eax
call snprintf
mov r15, rax
mov rdi, [rsp+RT_PID_FILE]
lea rsi, [rsp+64]
mov rdx, r15
mov ecx, 0x180
call write_text_atomic
xor r15d, r15d
.win_poll_loop:
cmp r15d, 50
jae .poll_fail
mov edi, r14d
call win64_pid_is_alive
test eax, eax
jz .poll_fail
mov rdi, [rsp+4248]
mov rdx, [rsp+4264]
mov rsi, [rdx+RENV_HOST]
mov rdx, r12
xor ecx, ecx
call fetch_proxy_health
test rax, rax
jnz .ok_ret1
mov edi, 100000
call usleep
inc r15d
jmp .win_poll_loop
.poll_fail:
mov edi, STDERR_FD
lea rsi, [rel s_err_proxy_start]
mov rdx, [rsp+4256]
mov rax, [rsp+4264]
mov rcx, [rax+RENV_HOST]
mov r8, r12
mov r9, [rsp+RT_LOG_FILE]
xor eax, eax
call dprintf
xor eax, eax
jmp .done
.fail_0:
xor eax, eax
jmp .done
%else
mov rdi, [rsp+RT_STATE_DIR]
mov esi, 0x1C0
call chmod wrt ..plt
mov rdi, [rsp+RT_LOG_FILE]
mov esi, O_WRONLY | O_CREAT | O_APPEND
mov edx, 0x180
call open wrt ..plt
test eax, eax
js .fail_0
mov r13d, eax
lea rdi, [rel s_proc_self_exe]
lea rsi, [rsp+80]
mov edx, 4095
call readlink wrt ..plt
test rax, rax
jle .close_fail
mov byte [rsp+80+rax], 0
lea rdi, [rsp+40]
mov esi, 24
lea rdx, [rel fmt_ld_cli]
mov rcx, r12
xor eax, eax
call snprintf wrt ..plt
lea rax, [rsp+80]
mov [rsp+4176], rax
lea rax, [rel s_sub_proxy_int]
mov [rsp+4184], rax
lea rax, [rel s_flag_provider]
mov [rsp+4192], rax
mov rax, [rsp+4256]
mov [rsp+4200], rax
lea rax, [rel s_flag_host]
mov [rsp+4208], rax
mov rax, [rsp+4264]
mov rax, [rax+RENV_HOST]
mov [rsp+4216], rax
lea rax, [rel s_flag_port]
mov [rsp+4224], rax
lea rax, [rsp+40]
mov [rsp+4232], rax
mov qword [rsp+4240], 0
call fork wrt ..plt
test eax, eax
js .close_fail
jz .in_child
; parent
mov r14d, eax
mov [rsp+4272], eax
mov edi, r13d
call close wrt ..plt
lea rdi, [rsp+64]
mov esi, 16
lea rdx, [rel s_fmt_pid_line]
mov ecx, r14d
xor eax, eax
call snprintf wrt ..plt
mov r15, rax
mov rdi, [rsp+RT_PID_FILE]
lea rsi, [rsp+64]
mov rdx, r15
mov ecx, 0x180
call write_text_atomic
xor r15d, r15d
.poll_loop:
cmp r15d, 50
jae .poll_fail
mov edi, r14d
lea rsi, [rsp+64]
mov edx, WNOHANG
call waitpid wrt ..plt
test eax, eax
jnz .poll_fail
mov rdi, [rsp+4248]
mov rdx, [rsp+4264]
mov rsi, [rdx+RENV_HOST]
mov rdx, r12
xor ecx, ecx
call fetch_proxy_health
test rax, rax
jnz .ok_ret1
mov edi, 100000
call usleep wrt ..plt
inc r15d
jmp .poll_loop
.poll_fail:
mov edi, STDERR_FD
lea rsi, [rel s_err_proxy_start]
mov rdx, [rsp+4256]
mov rax, [rsp+4264]
mov rcx, [rax+RENV_HOST]
mov r8, r12
mov r9, [rsp+RT_LOG_FILE]
xor eax, eax
call dprintf wrt ..plt
xor eax, eax
jmp .done
.in_child:
call setsid wrt ..plt
lea rdi, [rel s_dev_null]
xor esi, esi
call open wrt ..plt
test eax, eax
js .dup_logs
mov r14d, eax
mov edi, r14d
xor esi, esi
call dup2 wrt ..plt
cmp r14d, 2
jle .dup_logs
mov edi, r14d
call close wrt ..plt
.dup_logs:
mov edi, r13d
mov esi, STDOUT_FD
call dup2 wrt ..plt
mov edi, r13d
mov esi, STDERR_FD
call dup2 wrt ..plt
cmp r13d, 2
jle .exec_proxy
mov edi, r13d
call close wrt ..plt
.exec_proxy:
lea rdi, [rsp+80]
lea rsi, [rsp+4176]
mov rdx, [rel g_envp]
call execve wrt ..plt
mov edi, 127
call _exit wrt ..plt
.close_fail:
mov edi, r13d
call close wrt ..plt
.fail_0:
xor eax, eax
%endif
.done:
add rsp, 4280
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
section .rodata
fmt_ld_cli: db "%ld", 0
section .text
; void stop_proxy(arena_t *a, const provider_manifest_t *m, const resolved_env_t *renv)
stop_proxy:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 136
; [0..39]=rt, [40]=len, [48]=pid_val, [56..119]=fn_buf, [120]=legacy_pid
mov rbx, rdi
mov rbp, rsi
mov r12, rdx
mov rdi, [r12+RENV_PORT]
lea rsi, [rsp+48]
call parse_i64_strict
test eax, eax
jz .done
mov r13, [rsp+48]
cmp r13, 0
jle .done
mov rdi, rbx
mov rsi, rbp
mov rdx, r13
lea rcx, [rsp]
call get_proxy_runtime_files
mov rdi, [rsp+RT_PID_FILE]
call is_regular_file
test eax, eax
jz .chk_legacy
mov rdi, [rsp+RT_PID_FILE]
lea rsi, [rsp+40]
call read_file_all
test rax, rax
jz .chk_legacy
mov r14, rax
mov rdi, r14
call cstr_trim_inplace
mov rdi, r14
lea rsi, [rsp+48]
call parse_i64_strict
mov r15d, eax
mov rdi, r14
call free wrt ..plt
test r15d, r15d
jz .chk_legacy
mov rdi, [rsp+48]
cmp rdi, 1
jle .chk_legacy
call terminate_pid
.chk_legacy:
lea rdi, [rsp+56]
mov esi, 64
lea rdx, [rel s_fmt_proxy_pid]
mov rcx, r13
xor eax, eax
call snprintf wrt ..plt
mov rdi, rbx
mov rsi, [rsp+RT_STATE_DIR]
lea rdx, [rsp+56]
call arena_path_join
mov [rsp+120], rax
mov rdi, rax
mov rsi, [rsp+RT_PID_FILE]
call strcmp wrt ..plt
test eax, eax
jz .chk_health
mov rdi, [rsp+120]
call is_regular_file
test eax, eax
jz .rm_legacy
mov rdi, [rsp+120]
lea rsi, [rsp+40]
call read_file_all
test rax, rax
jz .rm_legacy
mov r14, rax
mov rdi, r14
call cstr_trim_inplace
mov rdi, r14
lea rsi, [rsp+48]
call parse_i64_strict
mov r15d, eax
mov rdi, r14
call free wrt ..plt
test r15d, r15d
jz .rm_legacy
mov rdi, [rsp+48]
cmp rdi, 1
jle .rm_legacy
call terminate_pid
.rm_legacy:
mov rdi, [rsp+120]
call unlink wrt ..plt
lea rdi, [rsp+56]
mov esi, 64
lea rdx, [rel s_fmt_proxy_auto]
mov rcx, r13
xor eax, eax
call snprintf wrt ..plt
mov rdi, rbx
mov rsi, [rsp+RT_STATE_DIR]
lea rdx, [rsp+56]
call arena_path_join
mov rdi, rax
call unlink wrt ..plt
.chk_health:
mov rdi, rbx
mov rsi, [r12+RENV_HOST]
mov rdx, r13
xor ecx, ecx
call fetch_proxy_health
test rax, rax
jz .rm_files
mov r14, rax
mov rdi, r14
lea rsi, [rel k_provider]
lea rdx, [rel s_empty]
call json_obj_get_str
cmp byte [rax], 0
je .health_pid
mov rdi, rax
mov rsi, rbp
call strcmp wrt ..plt
test eax, eax
jnz .rm_files
.health_pid:
mov rdi, r14
lea rsi, [rel k_pid_c]
xor edx, edx
call json_obj_get_int
cmp rax, 1
jle .rm_files
mov rdi, rax
call terminate_pid
.rm_files:
mov rdi, [rsp+RT_PID_FILE]
call unlink wrt ..plt
mov rdi, [rsp+RT_AUTOSTART]
call unlink wrt ..plt
.done:
add rsp, 136
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; const char *resolve_launch_model(arena_t *a, const char *settings_path, const char *raw_model)
resolve_launch_model:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 40
; [0]=len, [8]=custom_obj, [16]=def_model, [24]=arena, [32]=raw_ptr
mov [rsp+24], rdi
mov r12, rsi
mov r13, rdx
mov qword [rsp+8], 0
lea rax, [rel s_empty]
mov [rsp+16], rax
test r12, r12
jz .pick_target
mov rdi, r12
call is_regular_file
test eax, eax
jz .pick_target
mov rdi, r12
mov rsi, rsp
call read_file_all
test rax, rax
jz .pick_target
mov [rsp+32], rax
mov rdi, [rsp+24]
mov rsi, rax
mov rdx, [rsp]
call json_parse
mov r14, rax
mov rdi, [rsp+32]
call free wrt ..plt
test r14, r14
jz .pick_target
cmp qword [r14+JVAL_TYPE], J_OBJ
jne .pick_target
mov rdi, r14
lea rsi, [rel k_model]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, [rsp+24]
mov rsi, rax
call arena_strdup
mov rdi, rax
call cstr_trim_inplace
mov [rsp+16], rax
mov rdi, r14
lea rsi, [rel k_customModelsConfig]
call json_obj_get
test rax, rax
jz .pick_target
mov rdi, rax
lea rsi, [rel k_customModels]
call json_obj_get
test rax, rax
jz .pick_target
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .pick_target
mov [rsp+8], rax
.pick_target:
test r13, r13
jz .use_def
mov rdi, [rsp+24]
mov rsi, r13
call arena_strdup
mov rdi, rax
call cstr_trim_inplace
cmp byte [rax], 0
jne .got_target
.use_def:
mov rax, [rsp+16]
.got_target:
mov rbx, rax
cmp byte [rbx], 0
jne .chk_pfx
lea rax, [rel s_empty]
jmp .done
.chk_pfx:
mov rdi, rbx
lea rsi, [rel s_pfx_gem_api]
call cstr_starts_with
test eax, eax
jnz .ret_target
mov rdi, rbx
lea rsi, [rel s_pfx_blade]
call cstr_starts_with
test eax, eax
jnz .ret_target
mov rdi, rbx
lea rsi, [rel s_pfx_evergreen]
call cstr_starts_with
test eax, eax
jnz .ret_target
mov rdi, rbx
lea rsi, [rel s_pfx_beyond]
call cstr_starts_with
test eax, eax
jnz .ret_target
; check ^gemini-[0-9].*-(low|medium|high|xhigh)$
mov rdi, rbx
lea rsi, [rel s_pfx_gemini_d]
call cstr_starts_with
test eax, eax
jz .chk_custom
mov al, [rbx+7]
cmp al, '0'
jb .chk_custom
cmp al, '9'
ja .chk_custom
mov rdi, rbx
lea rsi, [rel s_suf_low]
call cli_ends_with
test eax, eax
jnz .ret_target
mov rdi, rbx
lea rsi, [rel s_suf_med]
call cli_ends_with
test eax, eax
jnz .ret_target
mov rdi, rbx
lea rsi, [rel s_suf_high]
call cli_ends_with
test eax, eax
jnz .ret_target
mov rdi, rbx
lea rsi, [rel s_suf_xhigh]
call cli_ends_with
test eax, eax
jnz .ret_target
.chk_custom:
mov r14, [rsp+8]
test r14, r14
jz .wrap_gem
mov rdi, r14
mov rsi, rbx
call json_obj_get
test rax, rax
jnz .ret_target
mov r15, [r14+JVAL_VAL]
.lbl_loop:
test r15, r15
jz .wrap_gem
mov rdi, [r15+JKV_VAL]
lea rsi, [rel k_label]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
mov rsi, rbx
call strcmp wrt ..plt
test eax, eax
jz .ret_target
mov r15, [r15+JKV_NEXT]
jmp .lbl_loop
.wrap_gem:
mov rdi, rbx
call strlen wrt ..plt
lea rsi, [rax+32]
mov rdi, [rsp+24]
call arena_alloc
mov r14, rax
mov rdi, rbx
call strlen wrt ..plt
lea rsi, [rax+32]
mov rdi, r14
lea rdx, [rel s_fmt_gem_model]
mov rcx, rbx
xor eax, eax
call snprintf wrt ..plt
mov rax, r14
jmp .done
.ret_target:
mov rax, rbx
.done:
add rsp, 40
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; char **rewrite_proxy_launch_args(arena_t *a, const char *settings_path, int fwd_argc, char **fwd_argv, int *out_argc)
rewrite_proxy_launch_args:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 56
; P=6(48)+F=56+8=112 -> aligned!
; [0]=arena, [8]=settings, [16]=fwd_argc, [24]=fwd_argv, [32]=out_argc, [40]=out_arr, [48]=has_model, [52]=skip_auto
mov [rsp], rdi
mov [rsp+8], rsi
mov [rsp+16], edx
mov [rsp+24], rcx
mov [rsp+32], r8
mov dword [rsp+48], 0
mov dword [rsp+52], 0
movsxd rax, edx
add rax, 4
shl rax, 3
mov rdi, [rsp]
mov rsi, rax
call arena_alloc
mov [rsp+40], rax
mov rbx, rax
mov r12d, 2
xor r13d, r13d
xor r14d, r14d
.arg_loop:
cmp r13d, [rsp+16]
jge .finish
mov rax, [rsp+24]
mov r15, [rax+r13*8]
test r14d, r14d
jz .not_exp
xor r14d, r14d
mov rdi, [rsp]
mov rsi, [rsp+8]
mov rdx, r15
call resolve_launch_model
cmp byte [rax], 0
je .next_arg
mov [rbx+r12*8], rax
inc r12d
jmp .next_arg
.not_exp:
mov rdi, r15
lea rsi, [rel s_flag_model]
call strcmp wrt ..plt
test eax, eax
jz .is_m_flag
mov rdi, r15
lea rsi, [rel s_flag_m_short]
call strcmp wrt ..plt
test eax, eax
jnz .chk_meq
.is_m_flag:
mov dword [rsp+48], 1
mov r14d, 1
mov [rbx+r12*8], r15
inc r12d
jmp .next_arg
.chk_meq:
mov rdi, r15
lea rsi, [rel s_flag_model_eq]
call cstr_starts_with
test eax, eax
jnz .do_meq
mov rdi, r15
lea rsi, [rel s_flag_m_eq]
call cstr_starts_with
test eax, eax
jz .chk_info
lea rdx, [r15+3]
jmp .do_meq_val
.do_meq:
lea rdx, [r15+8]
.do_meq_val:
mov dword [rsp+48], 1
mov rdi, [rsp]
mov rsi, [rsp+8]
call resolve_launch_model
mov rbp, rax
mov rdi, rbp
call strlen wrt ..plt
lea rsi, [rax+16]
mov rdi, [rsp]
call arena_alloc
mov r14, rax
mov rdi, rbp
call strlen wrt ..plt
lea rsi, [rax+16]
mov rdi, r14
lea rdx, [rel s_fmt_meq]
mov rcx, rbp
xor eax, eax
call snprintf wrt ..plt
mov [rbx+r12*8], r14
inc r12d
xor r14d, r14d
jmp .next_arg
.chk_info:
mov rdi, r15
lea rsi, [rel s_flag_help]
call strcmp wrt ..plt
test eax, eax
jz .set_skip
mov rdi, r15
lea rsi, [rel s_flag_h]
call strcmp wrt ..plt
test eax, eax
jz .set_skip
mov rdi, r15
lea rsi, [rel s_flag_ver]
call strcmp wrt ..plt
test eax, eax
jz .set_skip
mov rdi, r15
lea rsi, [rel s_flag_v]
call strcmp wrt ..plt
test eax, eax
jnz .chk_danger
.set_skip:
mov dword [rsp+52], 1
mov [rbx+r12*8], r15
inc r12d
jmp .next_arg
.chk_danger:
mov rdi, r15
lea rsi, [rel s_flag_skip]
call strcmp wrt ..plt
test eax, eax
jz .next_arg
mov [rbx+r12*8], r15
inc r12d
.next_arg:
inc r13d
jmp .arg_loop
.finish:
mov qword [rbx+r12*8], 0
cmp dword [rsp+48], 0
jne .ret_skip2
cmp dword [rsp+52], 0
jne .ret_skip2
mov rdi, [rsp]
mov rsi, [rsp+8]
lea rdx, [rel s_empty]
call resolve_launch_model
cmp byte [rax], 0
je .ret_skip2
lea rcx, [rel s_flag_model]
mov [rbx], rcx
mov [rbx+8], rax
mov rcx, [rsp+32]
mov [rcx], r12d
mov rax, rbx
jmp .done
.ret_skip2:
sub r12d, 2
mov rcx, [rsp+32]
mov [rcx], r12d
lea rax, [rbx+16]
.done:
add rsp, 56
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
section .rodata
s_fmt_meq: db "--model=%s", 0
section .text
; char **build_child_env(arena_t *a, const char *gem_key, const char *base_url, const char *active_settings)
build_child_env:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 40
; [0]=arena, [8]=gem_key, [16]=base_url, [24]=active_settings
mov [rsp], rdi
mov [rsp+8], rsi
mov [rsp+16], rdx
mov [rsp+24], rcx
mov rbx, [rel g_envp]
xor r12d, r12d
test rbx, rbx
jz .alloc_arr
.cnt_l:
cmp qword [rbx+r12*8], 0
je .alloc_arr
inc r12
jmp .cnt_l
.alloc_arr:
lea rsi, [r12+5]
shl rsi, 3
mov rdi, [rsp]
call arena_alloc
mov r13, rax
xor r14d, r14d
xor r15d, r15d
test rbx, rbx
jz .add_extras
.cp_l:
mov rbp, [rbx+r14*8]
test rbp, rbp
jz .add_extras
mov rdi, rbp
lea rsi, [rel s_env_gem_key_eq]
call cstr_starts_with
test eax, eax
jnz .skip_e
mov rdi, rbp
lea rsi, [rel s_env_gem_base_eq]
call cstr_starts_with
test eax, eax
jnz .skip_e
mov rdi, rbp
lea rsi, [rel s_env_act_set_eq]
call cstr_starts_with
test eax, eax
jnz .skip_e
mov [r13+r15*8], rbp
inc r15
.skip_e:
inc r14
jmp .cp_l
.add_extras:
mov r14, [rsp+8]
test r14, r14
jz .chk_burl
mov rdi, r14
call strlen wrt ..plt
lea rsi, [rax+32]
mov rdi, [rsp]
call arena_alloc
mov rbp, rax
mov rdi, r14
call strlen wrt ..plt
lea rsi, [rax+32]
mov rdi, rbp
lea rdx, [rel s_fmt_cat2]
lea rcx, [rel s_env_gem_key_eq]
mov r8, r14
xor eax, eax
call snprintf wrt ..plt
mov [r13+r15*8], rbp
inc r15
.chk_burl:
mov r14, [rsp+16]
test r14, r14
jz .chk_act_set
mov rdi, r14
call strlen wrt ..plt
lea rsi, [rax+40]
mov rdi, [rsp]
call arena_alloc
mov rbp, rax
mov rdi, r14
call strlen wrt ..plt
lea rsi, [rax+40]
mov rdi, rbp
lea rdx, [rel s_fmt_cat2]
lea rcx, [rel s_env_gem_base_eq]
mov r8, r14
xor eax, eax
call snprintf wrt ..plt
mov [r13+r15*8], rbp
inc r15
.chk_act_set:
mov r14, [rsp+24]
test r14, r14
jz .term
cmp byte [r14], 0
je .term
mov rdi, r14
call strlen wrt ..plt
lea rsi, [rax+32]
mov rdi, [rsp]
call arena_alloc
mov rbp, rax
mov rdi, r14
call strlen wrt ..plt
lea rsi, [rax+32]
mov rdi, rbp
lea rdx, [rel s_fmt_cat2]
lea rcx, [rel s_env_act_set_eq]
mov r8, r14
xor eax, eax
call snprintf wrt ..plt
mov [r13+r15*8], rbp
inc r15
.term:
mov qword [r13+r15*8], 0
mov rax, r13
add rsp, 40
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
section .rodata
s_fmt_cat2: db "%s%s", 0
section .text
; char *read_stdin_all_trimmed(arena_t *a)
read_stdin_all_trimmed:
push rbx
push r12
sub rsp, 312
; P=2(16)+F=312+8=336 -> aligned!
; [0..23]=sb, [24..279]=buf(256)
mov rbx, rdi
mov rdi, rsp
mov esi, 256
call sb_init
.rd:
mov edi, STDIN_FD
lea rsi, [rsp+24]
mov edx, 256
call read wrt ..plt
test rax, rax
js .chk_e
jz .eof
mov rdx, rax
mov rdi, rsp
lea rsi, [rsp+24]
call sb_append
jmp .rd
.chk_e:
call __errno_location wrt ..plt
cmp dword [rax], 4
je .rd
.eof:
mov rax, [rsp+SB_DATA]
mov r12, [rsp+SB_LEN]
test rax, rax
jz .empty
mov rdi, rax
call cstr_trim_inplace
mov rdi, rbx
mov rsi, [rsp+SB_DATA]
call arena_strdup
jmp .cleanup
.empty:
lea rax, [rel s_empty]
.cleanup:
mov rbx, rax
mov rdi, rsp
call sb_free
mov rax, rbx
add rsp, 312
pop r12
pop rbx
ret
; char *read_line_prompt_tty(arena_t *a, int silent)
read_line_prompt_tty:
push rbx
push rbp
push r12
push r13
sub rsp, 312
; P=4(32)+F=312+8=352 -> aligned!
; [0..23]=sb, [24..151]=old_tio, [152..279]=new_tio, [280]=tio_ok, [284..291]=ch_buf
mov rbx, rdi
mov r12d, esi
mov dword [rsp+280], 0
test r12d, r12d
jz .init_sb
%ifdef WIN64
xor edi, edi
call win64_set_echo
test eax, eax
jz .init_sb
mov dword [rsp+280], 1
%else
mov edi, STDIN_FD
lea rsi, [rsp+24]
call tcgetattr wrt ..plt
test eax, eax
jnz .init_sb
mov dword [rsp+280], 1
lea rdi, [rsp+152]
lea rsi, [rsp+24]
mov edx, TERMIOS_SIZE
call memcpy wrt ..plt
and dword [rsp+152+TERMIOS_OFF_LFLAG], ~TERMIOS_ECHO
mov edi, STDIN_FD
mov esi, TCSANOW
lea rdx, [rsp+152]
call tcsetattr wrt ..plt
%endif
.init_sb:
mov rdi, rsp
mov esi, 256
call sb_init
.rd:
mov edi, STDIN_FD
lea rsi, [rsp+284]
mov edx, 1
call read wrt ..plt
test rax, rax
js .chk_e
jz .eof_null
mov al, [rsp+284]
cmp al, 10
je .done_line
cmp al, 13
je .done_line
movzx esi, al
mov rdi, rsp
call sb_append_char
jmp .rd
.chk_e:
call __errno_location wrt ..plt
cmp dword [rax], 4
je .rd
jmp .eof_null
.done_line:
cmp dword [rsp+280], 0
jz .no_nl
mov edi, STDERR_FD
lea rsi, [rel s_nl]
xor eax, eax
call dprintf wrt ..plt
.no_nl:
mov rdi, [rsp+SB_DATA]
call cstr_trim_inplace
mov rdi, rbx
mov rsi, [rsp+SB_DATA]
call arena_strdup
jmp .cleanup
.eof_null:
cmp qword [rsp+SB_LEN], 0
jg .no_nl
xor eax, eax
.cleanup:
mov r13, rax
cmp dword [rsp+280], 0
jz .no_rest
%ifdef WIN64
mov edi, 1
call win64_set_echo
%else
mov edi, STDIN_FD
mov esi, TCSANOW
lea rdx, [rsp+24]
call tcsetattr wrt ..plt
%endif
.no_rest:
mov rdi, rsp
call sb_free
mov rax, r13
add rsp, 312
pop r13
pop r12
pop rbp
pop rbx
ret
; const char *prompt_select_provider(arena_t *a, provider_manifest_t *arr, size_t count)
prompt_select_provider:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 600
; [0..15]=outgoing args, [16..87]=ppaths, [88..311]=renv, [312..439]=status_buf, [440]=ord_ids, [448]=ord_cnt,
; [456]=arena, [464]=arr, [472]=count, [480]=def_id, [488..551]=def_buf, [552]=parsed_idx
mov [rsp+456], rdi
mov [rsp+464], rsi
mov [rsp+472], rdx
lea rsi, [rdx*8+8]
call arena_alloc
mov [rsp+440], rax
mov rdi, [rsp+464]
mov rsi, [rsp+472]
mov rdx, rax
call ordered_provider_ids
mov [rsp+448], rax
lea rax, [rel s_google]
mov [rsp+480], rax
cmp qword [rsp+448], 0
je .hdr
mov rcx, [rsp+440]
mov rax, [rcx]
mov [rsp+480], rax
.hdr:
mov edi, STDERR_FD
lea rsi, [rel s_msg_menu_hdr]
xor eax, eax
call dprintf wrt ..plt
xor r12d, r12d
.row_loop:
cmp r12, [rsp+448]
jae .ask_loop
mov rax, [rsp+440]
mov r13, [rax+r12*8]
mov rdi, [rsp+464]
mov rsi, [rsp+472]
mov rdx, r13
call find_provider_manifest
mov r14, rax
test r14, r14
jz .row_n
lea rdi, [r14+PM_KIND]
lea rsi, [rel s_native]
call strcmp wrt ..plt
test eax, eax
jnz .non_nat
lea r15, [rel s_tag_oauth]
jmp .prt_row
.non_nat:
mov rdi, [rsp+456]
mov rsi, r14
xor edx, edx
lea rcx, [rsp+88]
call resolve_provider_env
mov rdi, [rsp+456]
mov rsi, r13
lea rdx, [rsp+16]
call get_provider_paths
mov rdi, [rsp+16+PPATH_SETTINGS]
call count_configured_models
mov rbp, rax
lea r8, [rel s_tag_miss]
mov rcx, [rsp+88+RENV_API_KEY]
cmp byte [rcx], 0
je .fmt_st
lea r8, [rel s_tag_cfg]
.fmt_st:
lea rdi, [rsp+312]
mov esi, 128
lea rdx, [rel s_fmt_menu_status]
mov rcx, r8
mov r8, rbp
xor eax, eax
call snprintf wrt ..plt
lea r15, [rsp+312]
.prt_row:
lea r8, [rel s_empty]
mov rdi, r13
mov rsi, [rsp+480]
call strcmp wrt ..plt
test eax, eax
jnz .tag_ok
lea r8, [rel s_tag_default]
.tag_ok:
mov edi, STDERR_FD
lea rsi, [rel s_fmt_menu_row]
lea rdx, [r12+1]
mov rcx, r13
lea r9, [r14+PM_DESC]
mov [rsp], r15
xor eax, eax
call dprintf wrt ..plt
.row_n:
inc r12
jmp .row_loop
.ask_loop:
xor r12d, r12d
.try_l:
cmp r12d, 3
jae .too_many
mov edi, STDERR_FD
lea rsi, [rel s_fmt_menu_prompt]
mov rdx, [rsp+480]
xor eax, eax
call dprintf wrt ..plt
mov rdi, [rsp+456]
xor esi, esi
call read_line_prompt_tty
test rax, rax
jnz .got_in
mov rax, [rsp+480]
jmp .done
.got_in:
mov r13, rax
cmp byte [r13], 0
jne .chk_digit
mov rax, [rsp+480]
jmp .done
.chk_digit:
mov rdi, r13
call cstr_lower_inplace
mov rdi, r13
lea rsi, [rsp+552]
call parse_i64_strict
test eax, eax
jz .chk_id
mov rax, [rsp+552]
cmp rax, 1
jl .bad_sel
cmp rax, [rsp+448]
jg .bad_sel
mov rcx, [rsp+440]
mov rax, [rcx+rax*8-8]
jmp .done
.chk_id:
mov rdi, [rsp+464]
mov rsi, [rsp+472]
mov rdx, r13
call find_provider_manifest
test rax, rax
jz .bad_sel
mov rax, r13
jmp .done
.bad_sel:
mov edi, STDERR_FD
lea rsi, [rel s_fmt_menu_inv]
mov rdx, r13
mov rcx, [rsp+448]
xor eax, eax
call dprintf wrt ..plt
inc r12d
jmp .try_l
.too_many:
mov edi, STDERR_FD
lea rsi, [rel s_err_many_inv]
xor eax, eax
call dprintf wrt ..plt
xor eax, eax
.done:
add rsp, 600
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; provider_manifest_t *resolve_target_api_provider(arena_t *a, provider_manifest_t *arr, size_t count, const char *cand_id, int allow_prompt)
resolve_target_api_provider:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 56
; [0]=arena, [8]=arr, [16]=count, [24]=cand, [32]=allow_prompt, [40]=api_arr, [48]=api_cnt
mov [rsp], rdi
mov [rsp+8], rsi
mov [rsp+16], rdx
mov [rsp+24], rcx
mov [rsp+32], r8d
test rcx, rcx
jz .pick_list
cmp byte [rcx], 0
je .pick_list
mov rdi, [rsp]
mov rsi, rcx
call arena_strdup
mov rbx, rax
mov rdi, rbx
call cstr_trim_inplace
mov rdi, rbx
call cstr_lower_inplace
mov rdi, [rsp+8]
mov rsi, [rsp+16]
mov rdx, rbx
call find_provider_manifest
test rax, rax
jnz .chk_not_nat
mov edi, STDERR_FD
lea rsi, [rel s_err_unknown_prov_list]
mov rdx, rbx
xor eax, eax
call dprintf wrt ..plt
xor eax, eax
jmp .done
.chk_not_nat:
mov r12, rax
lea rdi, [r12+PM_KIND]
lea rsi, [rel s_native]
call strcmp wrt ..plt
test eax, eax
jnz .ret_m
mov edi, STDERR_FD
lea rsi, [rel s_err_native_no_key]
mov rdx, rbx
xor eax, eax
call dprintf wrt ..plt
xor eax, eax
jmp .done
.ret_m:
mov rax, r12
jmp .done
.pick_list:
mov rdi, [rsp]
mov rsi, [rsp+16]
shl rsi, 3
add rsi, 8
call arena_alloc
mov r12, rax
mov rdi, [rsp+8]
mov rsi, [rsp+16]
mov rdx, r12
call ordered_provider_ids
mov r13, rax
mov rdi, [rsp]
mov rsi, r13
shl rsi, 3
add rsi, 8
call arena_alloc
mov r14, rax
xor r15d, r15d
xor ebx, ebx
.f_loop:
cmp r15, r13
jae .f_done
mov rdx, [r12+r15*8]
mov rdi, [rsp+8]
mov rsi, [rsp+16]
call find_provider_manifest
test rax, rax
jz .f_next
mov rbp, rax
lea rdi, [rbp+PM_KIND]
lea rsi, [rel s_native]
call strcmp wrt ..plt
test eax, eax
jz .f_next
mov [r14+rbx*8], rbp
inc rbx
.f_next:
inc r15
jmp .f_loop
.f_done:
test rbx, rbx
jnz .chk_cnt1
xor eax, eax
jmp .done
.chk_cnt1:
cmp rbx, 1
jne .chk_tty
mov rax, [r14]
jmp .done
.chk_tty:
cmp dword [rsp+32], 0
je .first_api
mov edi, STDIN_FD
call isatty wrt ..plt
test eax, eax
jz .first_api
mov edi, STDERR_FD
call isatty wrt ..plt
test eax, eax
jz .first_api
mov edi, STDERR_FD
lea rsi, [rel s_msg_api_sel_hdr]
xor eax, eax
call dprintf wrt ..plt
xor r15d, r15d
.p_api:
cmp r15, rbx
jae .ask_api
mov rbp, [r14+r15*8]
mov edi, STDERR_FD
lea rsi, [rel s_fmt_api_sel_row]
lea rdx, [r15+1]
mov rcx, rbp
lea r8, [rbp+PM_DESC]
xor eax, eax
call dprintf wrt ..plt
inc r15
jmp .p_api
.ask_api:
mov edi, STDERR_FD
lea rsi, [rel s_msg_api_prompt]
xor eax, eax
call dprintf wrt ..plt
mov rdi, [rsp]
xor esi, esi
call read_line_prompt_tty
test rax, rax
jz .first_api
mov r12, rax
cmp byte [r12], 0
je .first_api
mov rdi, r12
call cstr_lower_inplace
mov rdi, r12
lea rsi, [rsp+48]
call parse_i64_strict
test eax, eax
jz .api_by_name
mov rax, [rsp+48]
cmp rax, 1
jl .bad_c
cmp rax, rbx
jg .bad_c
mov rax, [r14+rax*8-8]
jmp .done
.api_by_name:
xor r15d, r15d
.an_l:
cmp r15, rbx
jae .bad_c
mov rbp, [r14+r15*8]
mov rdi, rbp
mov rsi, r12
call strcmp wrt ..plt
test eax, eax
jz .ret_bp
inc r15
jmp .an_l
.ret_bp:
mov rax, rbp
jmp .done
.bad_c:
mov edi, STDERR_FD
lea rsi, [rel s_err_bad_choice]
mov rdx, r12
xor eax, eax
call dprintf wrt ..plt
xor eax, eax
jmp .done
.first_api:
mov rax, [r14]
.done:
add rsp, 56
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; int ensure_api_key_ready(arena_t *a, const provider_manifest_t *m, resolved_env_t *out_renv, int *out_rc)
ensure_api_key_ready:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 648
; [0..23]=outgoing args, [24..535]=buf, [536..599]=docs_buf, [600]=arena, [608]=m, [616]=renv, [624]=out_rc, [632]=env_file, [640]=klen
mov [rsp+600], rdi
mov [rsp+608], rsi
mov [rsp+616], rdx
mov [rsp+624], rcx
mov dword [rcx], 1
xor edx, edx
mov rcx, [rsp+616]
call resolve_provider_env
mov rax, [rsp+616]
mov rax, [rax+RENV_API_KEY]
cmp byte [rax], 0
je .missing
mov eax, 1
jmp .done
.missing:
mov edi, STDIN_FD
call isatty wrt ..plt
test eax, eax
jz .no_tty
mov edi, STDERR_FD
call isatty wrt ..plt
test eax, eax
jnz .prompt_tty
.no_tty:
mov edi, STDERR_FD
lea rsi, [rel s_err_key_missing]
mov rdx, [rsp+608]
mov rcx, rdx
xor eax, eax
call dprintf wrt ..plt
xor eax, eax
jmp .done
.prompt_tty:
mov byte [rsp+536], 0
mov r12, [rsp+608]
cmp byte [r12+PM_DOCS_URL], 0
je .p_hdr
lea rdi, [rsp+536]
mov esi, 64
; docs_url can be >64B, allocate in arena or snprintf in buf [24..535]! Use [24..535] for docs_buf? Notice [24..535]=err/docs (512B)
lea rdi, [rsp+24]
mov esi, 512
lea rdx, [rel s_fmt_docs_hint]
lea rcx, [r12+PM_DOCS_URL]
xor eax, eax
call snprintf wrt ..plt
.p_hdr:
mov edi, STDERR_FD
lea rsi, [rel s_fmt_no_key_docs]
mov rdx, r12
lea rcx, [rsp+24]
cmp byte [r12+PM_DOCS_URL], 0
jne .has_d
lea rcx, [rel s_empty]
.has_d:
xor eax, eax
call dprintf wrt ..plt
mov edi, STDERR_FD
lea rsi, [rel s_fmt_key_prompt]
mov rdx, r12
xor eax, eax
call dprintf wrt ..plt
mov rdi, [rsp+600]
mov esi, 1
call read_line_prompt_tty
test rax, rax
jnz .chk_inp
mov rcx, [rsp+624]
mov dword [rcx], 130
xor eax, eax
jmp .done
.chk_inp:
mov r13, rax
cmp byte [r13], 0
jne .save_it
mov edi, STDERR_FD
lea rsi, [rel s_fmt_cancel_key]
mov rdx, [rsp+608]
xor eax, eax
call dprintf wrt ..plt
xor eax, eax
jmp .done
.save_it:
lea rax, [rsp+24]
mov [rsp+8], rax
mov qword [rsp+16], 512
mov qword [rsp], 0
mov rdi, [rsp+600]
mov rsi, [rsp+608]
mov rdx, r13
xor ecx, ecx
lea r8, [rsp+632]
lea r9, [rsp+640]
call save_provider_key
test eax, eax
jnz .saved_ok
mov edi, STDERR_FD
lea rsi, [rel s_err_read_err]
lea rdx, [rsp+24]
xor eax, eax
call dprintf wrt ..plt
xor eax, eax
jmp .done
.saved_ok:
mov edi, STDERR_FD
lea rsi, [rel s_fmt_saved_key]
mov rdx, [rsp+608]
mov rcx, [rsp+640]
mov r8, [rsp+632]
xor eax, eax
call dprintf wrt ..plt
mov rdi, [rsp+608]
xor esi, esi
mov edx, 1
xor ecx, ecx
xor r8d, r8d
call sync_provider_models
test eax, eax
jz .re_resolve
mov rcx, [rsp+624]
mov [rcx], eax
xor eax, eax
jmp .done
.re_resolve:
mov rdi, [rsp+600]
mov rsi, [rsp+608]
xor edx, edx
mov rcx, [rsp+616]
call resolve_provider_env
mov eax, 1
.done:
add rsp, 648
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; int launch_provider(arena_t *a, const provider_manifest_t *m, int fwd_argc, char **fwd_argv, const char *first_pos)
launch_provider:
push rbx
push rbp
push r12
push r13
push r14
push r15
ALLOC_STACK 4552
; P=6(48)+F=4552+8=4608 -> aligned!
; [0..71]=ppaths, [72..295]=renv, [296..335]=rt, [336..4431]=lease_path/scratch(4096B),
; [4432]=arena, [4440]=m, [4448]=fwd_argc, [4456]=fwd_argv, [4464]=first_pos,
; [4472]=native_bin, [4480]=child_env, [4488]=port_i64, [4496]=tmp_i32, [4504]=autostarted_host,
; [4512]=child_argv, [4520]=wstatus, [4528]=prev_term, [4536]=prev_int
mov [rsp+4432], rdi
mov [rsp+4440], rsi
mov [rsp+4448], edx
mov [rsp+4456], rcx
mov [rsp+4464], r8
call find_native_agy_bin
test rax, rax
jnz .have_nat
mov edi, STDERR_FD
lea rsi, [rel s_err_no_native]
xor eax, eax
call dprintf wrt ..plt
mov eax, 1
jmp .done
.have_nat:
mov [rsp+4472], rax
; is_info_invocation check
xor r12d, r12d
mov rdi, [rsp+4464]
test rdi, rdi
jz .chk_info_flags
cmp byte [rdi], 0
je .chk_info_flags
lea rsi, [rel passthrough_subcmds]
call is_str_in_list
test eax, eax
jnz .set_info
mov rdi, [rsp+4464]
lea rsi, [rel s_models_kw]
call strcmp wrt ..plt
test eax, eax
jz .set_info
.chk_info_flags:
xor ebx, ebx
.inf_l:
cmp ebx, [rsp+4448]
jge .chk_skip_perm
mov rax, [rsp+4456]
mov r13, [rax+rbx*8]
mov rdi, r13
lea rsi, [rel s_flag_help]
call strcmp wrt ..plt
test eax, eax
jz .set_info
mov rdi, r13
lea rsi, [rel s_flag_h]
call strcmp wrt ..plt
test eax, eax
jz .set_info
mov rdi, r13
lea rsi, [rel s_flag_ver]
call strcmp wrt ..plt
test eax, eax
jz .set_info
mov rdi, r13
lea rsi, [rel s_flag_v]
call strcmp wrt ..plt
test eax, eax
jz .set_info
inc ebx
jmp .inf_l
.set_info:
mov r12d, 1
.chk_skip_perm:
test r12d, r12d
jnz .chk_native_kind
mov rdi, [rsp+4432]
call ensure_runtime_skip_permissions
.chk_native_kind:
mov rbx, [rsp+4440]
lea rdi, [rbx+PM_KIND]
lea rsi, [rel s_native]
call strcmp wrt ..plt
test eax, eax
jnz .api_provider
; native Google OAuth -> clean --dangerously-skip-permissions and execve!
mov r13d, [rsp+4448]
lea rsi, [r13+2]
shl rsi, 3
mov rdi, [rsp+4432]
call arena_alloc
mov r14, rax
mov rcx, [rsp+4472]
mov [r14], rcx
mov r15d, 1
xor ebx, ebx
.nat_cp:
cmp ebx, r13d
jge .nat_exec
mov rax, [rsp+4456]
mov rbp, [rax+rbx*8]
mov rdi, rbp
lea rsi, [rel s_flag_skip]
call strcmp wrt ..plt
test eax, eax
jz .nat_next
mov [r14+r15*8], rbp
inc r15d
.nat_next:
inc ebx
jmp .nat_cp
.nat_exec:
mov qword [r14+r15*8], 0
mov rdi, [rsp+4432]
xor esi, esi
xor edx, edx
xor ecx, ecx
call build_child_env
mov [rsp+4480], rax
mov rdi, [rsp+4464]
test rdi, rdi
jz .nat_direct_exec
lea rsi, [rel ps_update]
call strcmp wrt ..plt
test eax, eax
jnz .nat_direct_exec
; agy update: snapshot own wrapper bytes, run child, restore wrapper if overwritten
mov r12, [rsp+4480]
mov qword [rsp+4528], 0
mov qword [rsp+4536], 0
%ifdef WIN64
lea rdi, [rsp+336]
mov esi, 4096
call win64_get_self_exe
%else
lea rdi, [rel s_proc_self_exe]
lea rsi, [rsp+336]
mov edx, 4095
call readlink wrt ..plt
test rax, rax
jle .upd_no_self
mov byte [rsp+336+rax], 0
%endif
lea rdi, [rsp+336]
lea rsi, [rsp+4536]
call read_file_all
mov [rsp+4528], rax
.upd_no_self:
%ifdef WIN64
mov rdi, [rsp+4472]
mov rsi, r14
mov rdx, r12
call win64_exec_child
mov ebx, eax
%else
call fork wrt ..plt
test eax, eax
js .upd_fork_fail
jnz .upd_parent
mov rdi, [rsp+4472]
mov rsi, r14
mov rdx, r12
call execve wrt ..plt
mov edi, 127
call _exit wrt ..plt
.upd_parent:
mov ebx, eax
mov edi, ebx
lea rsi, [rsp+4520]
xor edx, edx
call waitpid wrt ..plt
mov eax, [rsp+4520]
mov ebx, eax
shr ebx, 8
and ebx, 0xFF
jmp .upd_after
.upd_fork_fail:
mov ebx, 1
%endif
.upd_after:
cmp qword [rsp+4528], 0
je .upd_ret
lea rdi, [rsp+336]
call file_has_wrapper_marker
test eax, eax
jnz .upd_free
lea rdi, [rsp+336]
mov rsi, [rsp+4472]
call rename wrt ..plt
lea rdi, [rsp+336]
mov rsi, [rsp+4528]
mov rdx, [rsp+4536]
mov ecx, 0x1ED
call write_text_atomic
mov edi, STDOUT_FD
lea rsi, [rel s_note_healed]
mov rdx, [rsp+4472]
xor eax, eax
call dprintf wrt ..plt
.upd_free:
mov rdi, [rsp+4528]
call free wrt ..plt
.upd_ret:
mov eax, ebx
jmp .done
.nat_direct_exec:
%ifdef WIN64
mov rdi, [rsp+4472]
mov rsi, r14
mov rdx, [rsp+4480]
call win64_exec_child
jmp .done
%else
mov rdi, [rsp+4472]
mov rsi, r14
mov rdx, [rsp+4480]
call execve wrt ..plt
mov edi, STDERR_FD
lea rsi, [rel s_err_fork_fail]
xor eax, eax
call dprintf wrt ..plt
mov eax, 1
jmp .done
%endif
.api_provider:
mov rdi, [rsp+4432]
mov rsi, [rsp+4440]
lea rdx, [rsp+72]
lea rcx, [rsp+4496]
call ensure_api_key_ready
test eax, eax
jnz .key_ok
mov eax, [rsp+4496]
jmp .done
.key_ok:
mov rdi, [rsp+4432]
mov rsi, [rsp+4440]
lea rdx, [rsp]
call get_provider_paths
; TTL parse
mov qword [rsp+4488], 300
mov rdi, [rsp+72+RENV_SYNC_TTL]
lea rsi, [rsp+4488]
call parse_i64_strict
test eax, eax
jnz .ttl_ok
mov qword [rsp+4488], 300
.ttl_ok:
cmp qword [rsp+4488], 0
jg .chk_models_cmd
mov qword [rsp+4488], 300
.chk_models_cmd:
mov rdi, [rsp+4464]
lea rsi, [rel s_models_kw]
call strcmp wrt ..plt
test eax, eax
jnz .normal_launch
; models subcommand -> strict sync + spawn --no-server --settings <settings> <fwd>
mov rdi, [rsp+4440]
mov rsi, [rsp+4488]
xor edx, edx
xor ecx, ecx
mov r8d, 1
call sync_provider_models
test eax, eax
jnz .done
mov r12, [rsp+4440]
lea rdi, [r12+PM_KIND]
lea rsi, [rel s_direct_gemini]
call strcmp wrt ..plt
test eax, eax
jnz .mod_proxy_env
mov rdi, [rsp+4432]
mov rsi, [rsp+72+RENV_API_KEY]
mov rdx, [rsp+72+RENV_UPSTREAM]
mov rcx, [rsp+PPATH_SETTINGS]
call build_child_env
mov [rsp+4480], rax
jmp .mod_spawn
.mod_proxy_env:
mov rdi, [rsp+72+RENV_PORT]
lea rsi, [rsp+4488]
call parse_i64_strict
lea rdi, [rsp+336]
mov esi, 256
lea rdx, [rel s_fmt_http_url]
mov rcx, [rsp+72+RENV_HOST]
mov r8, [rsp+4488]
xor eax, eax
call snprintf wrt ..plt
mov rdi, [rsp+4432]
lea rsi, [rel s_proxy_managed]
lea rdx, [rsp+336]
mov rcx, [rsp+PPATH_SETTINGS]
call build_child_env
mov [rsp+4480], rax
.mod_spawn:
mov r13d, [rsp+4448]
lea rsi, [r13+5]
shl rsi, 3
mov rdi, [rsp+4432]
call arena_alloc
mov [rsp+4512], rax
mov rcx, [rsp+4472]
mov [rax], rcx
lea rcx, [rel s_flag_no_srv]
mov [rax+8], rcx
lea rcx, [rel s_flag_settings]
mov [rax+16], rcx
mov rcx, [rsp+PPATH_SETTINGS]
mov [rax+24], rcx
xor ebx, ebx
.mod_cp:
cmp ebx, r13d
jge .mod_term
mov rdx, [rsp+4456]
mov rcx, [rdx+rbx*8]
mov [rax+32+rbx*8], rcx
inc ebx
jmp .mod_cp
.mod_term:
mov qword [rax+32+rbx*8], 0
jmp .spawn_no_lease
.normal_launch:
mov rdi, [rsp+4440]
mov rsi, [rsp+4488]
xor edx, edx
xor ecx, ecx
mov r8d, 1
call sync_provider_models
test eax, eax
jz .rewr
mov ebx, eax
mov rdi, [rsp+PPATH_SETTINGS]
call is_regular_file
test eax, eax
jnz .rewr
mov eax, ebx
jmp .done
.rewr:
mov rdi, [rsp+4432]
mov rsi, [rsp+PPATH_SETTINGS]
mov edx, [rsp+4448]
mov rcx, [rsp+4456]
lea r8, [rsp+4496]
call rewrite_proxy_launch_args
mov r13, rax
mov r14d, [rsp+4496]
lea rsi, [r14+5]
shl rsi, 3
mov rdi, [rsp+4432]
call arena_alloc
mov [rsp+4512], rax
mov rcx, [rsp+4472]
mov [rax], rcx
lea rcx, [rel s_flag_no_srv]
mov [rax+8], rcx
lea rcx, [rel s_flag_settings]
mov [rax+16], rcx
mov rcx, [rsp+PPATH_SETTINGS]
mov [rax+24], rcx
xor ebx, ebx
.nl_cp:
cmp ebx, r14d
jge .nl_term
mov rcx, [r13+rbx*8]
mov [rax+32+rbx*8], rcx
inc ebx
jmp .nl_cp
.nl_term:
mov qword [rax+32+rbx*8], 0
mov r12, [rsp+4440]
lea rdi, [r12+PM_KIND]
lea rsi, [rel s_direct_gemini]
call strcmp wrt ..plt
test eax, eax
jnz .proxy_launch
mov rdi, [rsp+4432]
mov rsi, [rsp+72+RENV_API_KEY]
mov rdx, [rsp+72+RENV_UPSTREAM]
mov rcx, [rsp+PPATH_SETTINGS]
call build_child_env
mov [rsp+4480], rax
.spawn_no_lease:
%ifdef WIN64
mov rdi, [rsp+4472]
mov rsi, [rsp+4512]
mov rdx, [rsp+4480]
call win64_exec_child
jmp .done
%else
call fork wrt ..plt
test eax, eax
js .fork_err
jz .spawn_child
mov [rel g_child_pid], eax
mov r12d, eax
.wait_nl:
mov edi, r12d
lea rsi, [rsp+4520]
xor edx, edx
call waitpid wrt ..plt
test eax, eax
js .wnl_e
mov dword [rel g_child_pid], 0
jmp .decode_ws
.wnl_e:
call __errno_location wrt ..plt
cmp dword [rax], 4
je .wait_nl
mov dword [rel g_child_pid], 0
mov eax, 1
jmp .done
%endif
.proxy_launch:
mov rdi, [rsp+72+RENV_PORT]
lea rsi, [rsp+4488]
call parse_i64_strict
mov r12, [rsp+4488]
mov rdi, [rsp+4432]
mov rsi, [rsp+4440]
mov rdx, r12
lea rcx, [rsp+296]
call get_proxy_runtime_files
mov rdi, [rsp+296+RT_SESSIONS]
mov esi, 0x1C0
call mkdir_p
call getpid wrt ..plt
mov ebx, eax
lea rdi, [rsp+336]
mov esi, 4096
lea rdx, [rel s_fmt_cat_pid]
mov rcx, [rsp+296+RT_SESSIONS]
mov r8d, ebx
xor eax, eax
call snprintf wrt ..plt
lea rdi, [rsp+4520]
mov esi, 16
lea rdx, [rel s_fmt_pid_line]
mov ecx, ebx
xor eax, eax
call snprintf wrt ..plt
mov rdx, rax
lea rdi, [rsp+336]
lea rsi, [rsp+4520]
mov ecx, 0x180
call write_text_atomic
mov rdi, [rsp+4432]
mov rsi, [rsp+72+RENV_HOST]
mov rdx, r12
xor ecx, ecx
call fetch_proxy_health
test rax, rax
jnz .chk_proxy_ver
mov rdi, [rsp+4432]
mov rsi, [rsp+4440]
lea rdx, [rsp+72]
call start_proxy
test eax, eax
jnz .mark_auto
lea rdi, [rsp+336]
call unlink wrt ..plt
mov eax, 1
jmp .done
.chk_proxy_ver:
mov r14, rax
mov rdi, r14
lea rsi, [rel k_version_c]
lea rdx, [rel s_empty]
call json_obj_get_str
mov r15, rax
mov rdi, r15
lea rsi, [rel s_ver_str_c]
call strcmp wrt ..plt
test eax, eax
jz .proxy_ready
mov rdi, [rsp+296+RT_SESSIONS]
call count_remaining_sessions
cmp rax, 1
jg .notice_stale
mov rdi, [rsp+296+RT_AUTOSTART]
call is_regular_file
mov ebp, eax
mov rdi, [rsp+4432]
mov rsi, [rsp+4440]
lea rdx, [rsp+72]
call stop_proxy
mov rdi, [rsp+4432]
mov rsi, [rsp+4440]
lea rdx, [rsp+72]
call start_proxy
test eax, eax
jnz .reload_ok
lea rdi, [rsp+336]
call unlink wrt ..plt
mov eax, 1
jmp .done
.reload_ok:
test ebp, ebp
jnz .mark_auto
jmp .proxy_ready
.notice_stale:
cmp byte [r15], 0
jne .has_old_ver
lea r15, [rel s_dash_c]
.has_old_ver:
mov edi, STDERR_FD
lea rsi, [rel s_fmt_stale_notice]
mov rdx, [rsp+72+RENV_HOST]
mov rcx, r12
mov r8, r15
lea r9, [rel s_ver_str_c]
push qword [rsp+4440]
sub rsp, 8
xor eax, eax
call dprintf wrt ..plt
add rsp, 16
jmp .proxy_ready
.mark_auto:
mov rdi, [rsp+296+RT_AUTOSTART]
lea rsi, [rel s_1_nl]
mov rdx, 2
mov ecx, 0x180
call write_text_atomic
.proxy_ready:
; build proxy child_env -> use [rsp+4520] temp for url (only until waitpid)
lea rdi, [rsp+336+2048]
mov esi, 512
lea rdx, [rel s_fmt_http_url]
mov rcx, [rsp+72+RENV_HOST]
mov r8, r12
xor eax, eax
call snprintf wrt ..plt
mov rdi, [rsp+4432]
lea rsi, [rel s_proxy_managed]
lea rdx, [rsp+336+2048]
mov rcx, [rsp+PPATH_SETTINGS]
call build_child_env
mov [rsp+4480], rax
%ifdef WIN64
mov rdi, [rsp+4472]
mov rsi, [rsp+4512]
mov rdx, [rsp+4480]
call win64_exec_child
mov [rsp+4520], eax
; cleanup session lease (rsp+336) and stop auto-started proxy if idle
lea rdi, [rsp+336]
call unlink
mov rdi, [rsp+296+RT_SESSIONS]
call count_remaining_sessions
test rax, rax
jnz .win_ret_child
mov rdi, [rsp+296+RT_AUTOSTART]
call is_regular_file
test eax, eax
jz .win_ret_child
mov rdi, [rsp+4432]
mov rsi, [rsp+4440]
lea rdx, [rsp+72]
call stop_proxy
.win_ret_child:
mov eax, [rsp+4520]
jmp .done
%else
mov edi, SIGTERM
lea rsi, [rel forward_child_signal]
call signal wrt ..plt
mov [rsp+4528], rax
mov edi, SIGINT
lea rsi, [rel forward_child_signal]
call signal wrt ..plt
mov [rsp+4536], rax
call fork wrt ..plt
test eax, eax
js .cleanup_err
jz .spawn_child
mov [rel g_child_pid], eax
mov r13d, eax
.wait_px:
mov edi, r13d
lea rsi, [rsp+4520]
xor edx, edx
call waitpid wrt ..plt
test eax, eax
js .wpx_e
mov dword [rel g_child_pid], 0
jmp .rest_sig
.wpx_e:
call __errno_location wrt ..plt
cmp dword [rax], 4
je .wait_px
mov dword [rel g_child_pid], 0
mov dword [rsp+4520], 256
.rest_sig:
mov edi, SIGTERM
mov rsi, [rsp+4528]
call signal wrt ..plt
mov edi, SIGINT
mov rsi, [rsp+4536]
call signal wrt ..plt
; cleanup session lease (still in rsp+336..!)
lea rdi, [rsp+336]
call unlink wrt ..plt
mov rdi, [rsp+296+RT_SESSIONS]
call count_remaining_sessions
test rax, rax
jnz .decode_ws
mov rdi, [rsp+296+RT_AUTOSTART]
call is_regular_file
test eax, eax
jz .decode_ws
mov rdi, [rsp+4432]
mov rsi, [rsp+4440]
lea rdx, [rsp+72]
call stop_proxy
.decode_ws:
mov eax, [rsp+4520]
mov ecx, eax
and ecx, 0x7F
test ecx, ecx
jnz .signaled
shr eax, 8
and eax, 0xFF
jmp .done
.signaled:
add ecx, 128
mov eax, ecx
jmp .done
.cleanup_err:
mov edi, SIGTERM
mov rsi, [rsp+4528]
call signal wrt ..plt
mov edi, SIGINT
mov rsi, [rsp+4536]
call signal wrt ..plt
lea rdi, [rsp+336]
call unlink wrt ..plt
.fork_err:
mov edi, STDERR_FD
lea rsi, [rel s_err_fork_fail]
xor eax, eax
call dprintf wrt ..plt
mov eax, 1
jmp .done
.spawn_child:
mov edi, SIGINT
mov esi, SIG_DFL
call signal wrt ..plt
mov edi, SIGTERM
mov esi, SIG_DFL
call signal wrt ..plt
mov rdi, [rsp+4472]
mov rsi, [rsp+4512]
mov rdx, [rsp+4480]
call execve wrt ..plt
mov edi, 127
call _exit wrt ..plt
%endif
.done:
add rsp, 4552
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
section .rodata
s_fmt_cat_pid: db "%s/%d.pid", 0
section .text
; void print_provider_status(arena_t *a, const provider_manifest_t *m)
print_provider_status:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 408
; P=6(48)+F=408+8=464 -> aligned!
; [0..71]=ppaths, [72..295]=renv, [296..335]=rt, [336..359]=raw_sb, [360]=arena, [368]=m, [376]=port_i64, [384]=len, [392]=tmp
mov [rsp+360], rdi
mov [rsp+368], rsi
lea rdx, [rsp]
call get_provider_paths
mov rbx, [rsp+368]
lea rdi, [rbx+PM_KIND]
lea rsi, [rel s_native]
call strcmp wrt ..plt
test eax, eax
jnz .non_nat
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_prov_nat]
mov rdx, rbx
xor eax, eax
call dprintf wrt ..plt
jmp .done
.non_nat:
mov rdi, [rsp+360]
mov rsi, rbx
xor edx, edx
lea rcx, [rsp+72]
call resolve_provider_env
mov r12, [rsp+72+RENV_API_KEY]
cmp byte [r12], 0
je .k_miss
mov rdi, r12
call strlen wrt ..plt
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_ks_cfg]
mov rdx, rax
mov rcx, [rsp+PPATH_ENV_FILE]
xor eax, eax
call dprintf wrt ..plt
jmp .chk_kind
.k_miss:
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_ks_miss]
mov rdx, [rsp+PPATH_ENV_FILE]
xor eax, eax
call dprintf wrt ..plt
.chk_kind:
mov rdi, [rsp+72+RENV_PORT]
lea rsi, [rsp+376]
call parse_i64_strict
mov r13, [rsp+376]
mov rdi, [rsp+360]
mov rsi, rbx
mov rdx, r13
lea rcx, [rsp+296]
call get_proxy_runtime_files
lea rdi, [rbx+PM_KIND]
lea rsi, [rel s_proxy]
call strcmp wrt ..plt
test eax, eax
jnz .dir_mode
lea rdi, [rsp+336]
mov esi, 256
call sb_init
mov rdi, [rsp+360]
mov rsi, [rsp+72+RENV_HOST]
mov rdx, r13
lea rcx, [rsp+336]
call fetch_proxy_health
test rax, rax
jz .px_stop
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_proxy_run]
mov rdx, [rsp+72+RENV_HOST]
mov rcx, r13
xor eax, eax
call dprintf wrt ..plt
mov edi, STDOUT_FD
mov rsi, [rsp+336+SB_DATA]
mov rdx, [rsp+336+SB_LEN]
call write wrt ..plt
mov edi, STDOUT_FD
lea rsi, [rel s_nl]
mov edx, 1
call write wrt ..plt
jmp .px_sess
.px_stop:
mov edi, STDOUT_FD
lea rsi, [rel s_msg_proxy_stop]
xor eax, eax
call dprintf wrt ..plt
.px_sess:
lea rdi, [rsp+336]
call sb_free
mov rdi, [rsp+296+RT_SESSIONS]
call count_remaining_sessions
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_act_sess]
mov rdx, rax
xor eax, eax
call dprintf wrt ..plt
jmp .chk_settings
.dir_mode:
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_mode_dir]
mov rdx, [rsp+72+RENV_UPSTREAM]
xor eax, eax
call dprintf wrt ..plt
.chk_settings:
mov r14, [rsp+PPATH_SETTINGS]
mov rdi, r14
call is_regular_file
test eax, eax
jz .set_miss
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_set_ok]
mov rdx, r14
xor eax, eax
call dprintf wrt ..plt
lea r15, [rel s_empty]
mov rdi, r14
lea rsi, [rsp+384]
call read_file_all
test rax, rax
jz .prt_def_m
mov rbp, rax
mov rdi, [rsp+360]
mov rsi, rbp
mov rdx, [rsp+384]
call json_parse
mov [rsp+392], rax
mov rdi, rbp
call free wrt ..plt
mov rax, [rsp+392]
test rax, rax
jz .prt_def_m
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .prt_def_m
mov rdi, rax
lea rsi, [rel k_model]
lea rdx, [rel s_empty]
call json_obj_get_str
mov r15, rax
.prt_def_m:
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_def_mod]
mov rdx, r15
xor eax, eax
call dprintf wrt ..plt
mov rdi, r14
call count_configured_models
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_mod_cnt]
mov rdx, rax
xor eax, eax
call dprintf wrt ..plt
jmp .done
.set_miss:
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_set_miss]
mov rdx, r14
xor eax, eax
call dprintf wrt ..plt
.done:
add rsp, 408
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; void print_provider_list(arena_t *a, provider_manifest_t *arr, size_t count)
print_provider_list:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 488
; P=6(48)+F=488+8=544 -> aligned!
; [0..31]=outgoing, [32..103]=ppaths, [104..327]=renv, [328..391]=def_id, [392..455]=px_buf, [456]=arena, [464]=arr, [472]=count, [480]=ord_ids
mov [rsp+456], rdi
mov [rsp+464], rsi
mov [rsp+472], rdx
lea rsi, [rdx*8+8]
call arena_alloc
mov [rsp+480], rax
mov rdi, [rsp+464]
mov rsi, [rsp+472]
mov rdx, rax
call ordered_provider_ids
mov r12, rax
mov rdi, [rsp+464]
mov rsi, [rsp+472]
lea rdx, [rsp+328]
mov ecx, 64
call get_default_provider_id
mov edi, STDOUT_FD
lea rsi, [rel s_list_hdr]
xor eax, eax
call dprintf wrt ..plt
xor r13d, r13d
.loop:
cmp r13, r12
jae .done
mov rax, [rsp+480]
mov r14, [rax+r13*8]
mov rdi, [rsp+464]
mov rsi, [rsp+472]
mov rdx, r14
call find_provider_manifest
test rax, rax
jz .next
mov r15, rax
lea rbp, [rel s_no]
mov rdi, r14
lea rsi, [rsp+328]
call strcmp wrt ..plt
test eax, eax
jnz .def_ok
lea rbp, [rel s_yes]
.def_ok:
lea rdi, [r15+PM_KIND]
lea rsi, [rel s_native]
call strcmp wrt ..plt
test eax, eax
jnz .non_nat
mov edi, STDOUT_FD
lea rsi, [rel s_list_nat_row]
mov rdx, r14
mov rcx, rbp
xor eax, eax
call dprintf wrt ..plt
jmp .next
.non_nat:
mov rdi, [rsp+456]
mov rsi, r15
xor edx, edx
lea rcx, [rsp+104]
call resolve_provider_env
mov rdi, [rsp+456]
mov rsi, r14
lea rdx, [rsp+32]
call get_provider_paths
mov rdi, [rsp+32+PPATH_SETTINGS]
call count_configured_models
mov rbx, rax
lea rdi, [r15+PM_KIND]
lea rsi, [rel s_proxy]
call strcmp wrt ..plt
test eax, eax
jnz .dir_p
mov rdi, [rsp+104+RENV_PORT]
lea rsi, [rsp+392]
call parse_i64_strict
mov rdi, [rsp+456]
mov rsi, [rsp+104+RENV_HOST]
mov rdx, [rsp+392]
xor ecx, ecx
call fetch_proxy_health
lea rdx, [rel s_fmt_stp_p]
test rax, rax
jz .fmt_p
lea rdx, [rel s_fmt_run_p]
.fmt_p:
mov rcx, [rsp+392]
lea rdi, [rsp+392]
mov esi, 64
xor eax, eax
call snprintf wrt ..plt
jmp .prt
.dir_p:
lea rdi, [rsp+392]
lea rsi, [rel s_direct]
mov edx, 64
call cli_copy_str
.prt:
lea r8, [rel s_missing]
mov rax, [rsp+104+RENV_API_KEY]
cmp byte [rax], 0
je .k_ok
lea r8, [rel s_tag_cfg]
.k_ok:
lea rax, [rsp+392]
mov [rsp+16], rax
mov [rsp+8], rbx
mov [rsp], r8
mov edi, STDOUT_FD
lea rsi, [rel s_list_row]
mov rdx, r14
mov rcx, rbp
lea r8, [r15+PM_KIND]
mov r9, [rsp+104+RENV_UPSTREAM]
xor eax, eax
call dprintf wrt ..plt
.next:
inc r13
jmp .loop
.done:
add rsp, 488
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; int handle_provider_command(arena_t *a, int argc, char **argv)
handle_provider_command:
push rbx
push rbp
push r12
push r13
push r14
push r15
ALLOC_STACK 4808
; P=6(48)+F=4808+8=4864 -> aligned!
; [0..63]=outgoing args, [64..71]=manifests, [72..79]=mcount, [80]=arena, [88]=argc, [96]=argv,
; [104]=subcmd, [112..4207]=err_or_path_buf(4096B), [4208..4799]=subcmd scratch
mov [rsp+80], rdi
mov [rsp+88], esi
mov [rsp+96], rdx
mov qword [rsp+64], 0
mov qword [rsp+72], 0
lea rsi, [rsp+64]
lea rdx, [rsp+72]
call load_all_providers
lea r12, [rel sc_list]
xor r13d, r13d
cmp dword [rsp+88], 0
jle .sub_ready
mov rax, [rsp+96]
mov r12, [rax]
mov r13d, [rsp+88]
dec r13d
.sub_ready:
mov [rsp+104], r12
; help
mov rdi, r12
lea rsi, [rel sc_help]
call strcmp wrt ..plt
test eax, eax
jz .cmd_help
mov rdi, r12
lea rsi, [rel s_flag_help]
call strcmp wrt ..plt
test eax, eax
jz .cmd_help
mov rdi, r12
lea rsi, [rel s_flag_h]
call strcmp wrt ..plt
test eax, eax
jz .cmd_help
; list
mov rdi, r12
lea rsi, [rel sc_list]
call strcmp wrt ..plt
test eax, eax
jz .cmd_list
; default
mov rdi, r12
lea rsi, [rel sc_default]
call strcmp wrt ..plt
test eax, eax
jz .cmd_default
; add
mov rdi, r12
lea rsi, [rel sc_add]
call strcmp wrt ..plt
test eax, eax
jz .cmd_add
; remove
mov rdi, r12
lea rsi, [rel sc_remove]
call strcmp wrt ..plt
test eax, eax
jz .cmd_remove
; set-key
mov rdi, r12
lea rsi, [rel sc_set_key]
call strcmp wrt ..plt
test eax, eax
jz .cmd_set_key
; key-status / status
mov rdi, r12
lea rsi, [rel sc_key_status]
call strcmp wrt ..plt
test eax, eax
jz .cmd_key_status
mov rdi, r12
lea rsi, [rel sc_status]
call strcmp wrt ..plt
test eax, eax
jz .cmd_key_status
; clear-key
mov rdi, r12
lea rsi, [rel sc_clear_key]
call strcmp wrt ..plt
test eax, eax
jz .cmd_clear_key
; config
mov rdi, r12
lea rsi, [rel sc_config]
call strcmp wrt ..plt
test eax, eax
jz .cmd_config
; sync
mov rdi, r12
lea rsi, [rel sc_sync]
call strcmp wrt ..plt
test eax, eax
jz .cmd_sync
; models
mov rdi, r12
lea rsi, [rel sc_models]
call strcmp wrt ..plt
test eax, eax
jz .cmd_models
; start / stop / restart / stats / logs
mov rdi, r12
lea rsi, [rel sc_start]
call strcmp wrt ..plt
test eax, eax
jz .cmd_daemon
mov rdi, r12
lea rsi, [rel sc_stop]
call strcmp wrt ..plt
test eax, eax
jz .cmd_daemon
mov rdi, r12
lea rsi, [rel sc_restart]
call strcmp wrt ..plt
test eax, eax
jz .cmd_daemon
mov rdi, r12
lea rsi, [rel sc_stats]
call strcmp wrt ..plt
test eax, eax
jz .cmd_daemon
mov rdi, r12
lea rsi, [rel sc_logs]
call strcmp wrt ..plt
test eax, eax
jz .cmd_daemon
; version
mov rdi, r12
lea rsi, [rel sc_version]
call strcmp wrt ..plt
test eax, eax
jz .cmd_version
; proxy <subcmd>
mov rdi, r12
lea rsi, [rel sc_proxy_ns]
call strcmp wrt ..plt
test eax, eax
jz .cmd_proxy_ns
; doctor
mov rdi, r12
lea rsi, [rel sc_doctor]
call strcmp wrt ..plt
test eax, eax
jz .cmd_doctor
; refresh
mov rdi, r12
lea rsi, [rel sc_refresh]
call strcmp wrt ..plt
test eax, eax
jz .cmd_refresh
; test
mov rdi, r12
lea rsi, [rel sc_test]
call strcmp wrt ..plt
test eax, eax
jz .cmd_test
mov edi, STDERR_FD
lea rsi, [rel s_err_unk_subcmd]
mov rdx, r12
xor eax, eax
call dprintf wrt ..plt
mov eax, 1
jmp .done
.cmd_version:
mov rdi, [rsp+80]
call find_native_agy_bin
test rax, rax
jnz .ver_nat_ok
lea rax, [rel s_none_str]
.ver_nat_ok:
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_version]
mov edx, SCHEMA_VERSION
mov rcx, rax
xor eax, eax
call dprintf wrt ..plt
xor eax, eax
jmp .done
.cmd_proxy_ns:
cmp r13d, 0
jle .cmd_list
mov rdi, [rsp+80]
mov esi, r13d
mov rdx, [rsp+96]
add rdx, 8
call handle_provider_command
jmp .done
.cmd_refresh:
mov rsi, [rsp+72]
shl rsi, 3
add rsi, 8
mov rdi, [rsp+80]
call arena_alloc
mov r12, rax
mov rdi, [rsp+64]
mov rsi, [rsp+72]
mov rdx, r12
call ordered_provider_ids
mov r13, rax
xor r14d, r14d
.rf_l:
cmp r14, r13
jae .ok0
mov rdx, [r12+r14*8]
mov rdi, [rsp+64]
mov rsi, [rsp+72]
call find_provider_manifest
test rax, rax
jz .rf_next
mov r15, rax
lea rdi, [r15+PM_KIND]
lea rsi, [rel s_native]
call strcmp wrt ..plt
test eax, eax
je .rf_next
mov rdi, [rsp+80]
mov rsi, r15
xor edx, edx
lea rcx, [rsp+4208]
call resolve_provider_env
mov rax, [rsp+4208+RENV_API_KEY]
cmp byte [rax], 0
jne .rf_has_key
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_ref_skip]
mov rdx, r15
xor eax, eax
call dprintf wrt ..plt
jmp .rf_next
.rf_has_key:
mov rdi, [rsp+80]
mov rsi, r15
lea rdx, [rsp+4432]
call get_provider_paths
mov rdi, r15
xor esi, esi
mov edx, 1
mov rcx, [rsp+4432+PPATH_REPORT]
xor r8d, r8d
call sync_provider_models
mov rdi, [rsp+4432+PPATH_SETTINGS]
call count_configured_models
mov [rsp+4528], rax
lea rdi, [r15+PM_KIND]
lea rsi, [rel s_proxy]
call strcmp wrt ..plt
test eax, eax
je .rf_proxy
lea rbx, [rel s_ref_direct]
jmp .rf_print
.rf_proxy:
mov rdi, [rsp+4208+RENV_PORT]
lea rsi, [rsp+4536]
call parse_i64_strict
mov rdi, [rsp+80]
mov rsi, [rsp+4208+RENV_HOST]
mov rdx, [rsp+4536]
xor ecx, ecx
call fetch_proxy_health
test rax, rax
jnz .rf_restart
lea rbx, [rel s_ref_stopped]
jmp .rf_print
.rf_restart:
mov rdi, [rsp+80]
mov rsi, r15
lea rdx, [rsp+4208]
call stop_proxy
mov rdi, [rsp+80]
mov rsi, r15
lea rdx, [rsp+4208]
call start_proxy
lea rbx, [rel s_ref_restarted]
.rf_print:
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_ref_ok]
mov rdx, r15
mov rcx, [rsp+4528]
mov r8, rbx
xor eax, eax
call dprintf wrt ..plt
.rf_next:
inc r14
jmp .rf_l
.cmd_doctor:
; [4208..4431]=renv(224B), [4432..4503]=ppaths(72B), [4504..4527]=body_sb(24B), [4528]=status, [4536]=ra, [4544]=t0, [4552]=hdr_ptr
mov rdi, [rsp+80]
call find_native_agy_bin
test rax, rax
jnz .doc_nat_ok
lea rax, [rel s_none_str]
.doc_nat_ok:
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_doc_nat]
mov rdx, rax
xor eax, eax
call dprintf wrt ..plt
cmp r13d, 1
jl .doc_ok
mov rax, [rsp+96]
mov rdx, [rax+8]
mov rdi, [rsp+64]
mov rsi, [rsp+72]
call find_provider_manifest
test rax, rax
jnz .doc_found
mov rax, [rsp+96]
mov rdx, [rax+8]
mov edi, STDERR_FD
lea rsi, [rel s_err_unknown_prov]
xor eax, eax
call dprintf wrt ..plt
mov eax, 1
jmp .done
.doc_found:
mov r14, rax
lea rdi, [r14+PM_KIND]
lea rsi, [rel s_native]
call strcmp wrt ..plt
test eax, eax
jz .doc_ok
mov rdi, [rsp+80]
mov rsi, r14
xor edx, edx
lea rcx, [rsp+4208]
call resolve_provider_env
mov rdi, [rsp+80]
mov rsi, r14
lea rdx, [rsp+4432]
call get_provider_paths
mov rax, [rsp+4208+RENV_API_KEY]
cmp byte [rax], 0
jne .doc_has_key
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_doc_ks_miss]
xor eax, eax
call dprintf wrt ..plt
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_doctor_fail]
xor eax, eax
call dprintf wrt ..plt
mov eax, 1
jmp .done
.doc_has_key:
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_doc_ks_ok]
xor eax, eax
call dprintf wrt ..plt
mov rdi, [rsp+4432+PPATH_SETTINGS]
call count_configured_models
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_doc_mc]
mov rdx, rax
xor eax, eax
call dprintf wrt ..plt
; build url = upstream + models_path
lea r8, [r14+PM_MODELS_PATH]
cmp byte [r8], 0
jne .doc_mp_ok
lea r8, [rel s_def_mod_path]
.doc_mp_ok:
lea rdi, [rsp+112]
mov esi, 2048
lea rdx, [rel s_fmt_up_url_c]
mov rcx, [rsp+4208+RENV_UPSTREAM]
xor eax, eax
call snprintf wrt ..plt
; build auth header
lea rcx, [r14+PM_AUTH_HDR]
cmp byte [rcx], 0
jne .doc_ah_ok
lea rcx, [rel s_def_auth_hdr]
.doc_ah_ok:
lea rdi, [rsp+2160]
mov esi, 2048
lea rdx, [rel s_fmt_auth_c]
lea r8, [r14+PM_AUTH_PFX]
mov r9, [rsp+4208+RENV_API_KEY]
xor eax, eax
call snprintf wrt ..plt
lea rax, [rsp+2160]
mov [rsp+4552], rax
lea rdi, [rsp+4504]
mov esi, 512
call sb_init
mov qword [rsp+4528], 0
mov qword [rsp+4536], 0
call get_monotonic_ms
mov [rsp+4544], rax
lea rax, [rsp+4504]
push rax
lea rax, [rsp+4536+8]
push rax
lea rax, [rsp+4528+16]
push rax
push 15
lea rdi, [rel s_get_m]
lea rsi, [rsp+112+32]
lea rdx, [rsp+4552+32]
mov ecx, 1
xor r8d, r8d
xor r9d, r9d
call http_request_sync
add rsp, 32
mov r15d, eax
call get_monotonic_ms
sub rax, [rsp+4544]
mov r12, rax
lea rdi, [rsp+4504]
call sb_free
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_doc_probe]
mov rdx, [rsp+4528]
mov rcx, r12
xor eax, eax
call dprintf wrt ..plt
test r15d, r15d
jnz .doc_fail
cmp qword [rsp+4528], 400
jge .doc_fail
.doc_ok:
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_doctor_ok]
xor eax, eax
call dprintf wrt ..plt
xor eax, eax
jmp .done
.doc_fail:
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_doctor_fail]
xor eax, eax
call dprintf wrt ..plt
mov eax, 1
jmp .done
.cmd_test:
; [4208..4431]=renv(224B), [4432..4503]=ppaths(72B), [4504..4527]=body_sb(24B), [4528]=status, [4536]=ra, [4544]=t0, [4552]=hdr_ptr, [4560]=port, [4568]=autostarted
xor rcx, rcx
cmp r13d, 1
jl .test_res_prov
mov rax, [rsp+96]
mov rcx, [rax+8]
.test_res_prov:
mov rdi, [rsp+80]
mov rsi, [rsp+64]
mov rdx, [rsp+72]
xor r8d, r8d
call resolve_target_api_provider
test rax, rax
jnz .test_have_prov
mov eax, 1
jmp .done
.test_have_prov:
mov r14, rax
mov rdi, [rsp+80]
mov rsi, r14
xor edx, edx
lea rcx, [rsp+4208]
call resolve_provider_env
mov rax, [rsp+4208+RENV_API_KEY]
cmp byte [rax], 0
jne .test_has_key
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_test_fail]
xor eax, eax
call dprintf wrt ..plt
mov eax, 1
jmp .done
.test_has_key:
mov rdi, [rsp+4208+RENV_PORT]
lea rsi, [rsp+4560]
call parse_i64_strict
mov r12, [rsp+4560]
mov qword [rsp+4568], 0
mov rdi, [rsp+80]
mov rsi, [rsp+4208+RENV_HOST]
mov rdx, r12
xor ecx, ecx
call fetch_proxy_health
test rax, rax
jnz .test_px_up
mov rdi, [rsp+80]
mov rsi, r14
lea rdx, [rsp+4208]
call start_proxy
test eax, eax
jnz .test_started
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_test_fail]
xor eax, eax
call dprintf wrt ..plt
mov eax, 1
jmp .done
.test_started:
mov qword [rsp+4568], 1
.test_px_up:
mov r8, [rsp+4208+RENV_DEF_MOD]
cmp byte [r8], 0
jne .test_mod_ok
lea r8, [rel s_def_test_mod]
.test_mod_ok:
lea rdi, [rsp+112]
mov esi, 2048
lea rdx, [rel s_fmt_gen_url]
mov rcx, [rsp+4208+RENV_HOST]
mov r9, r8
mov r8, r12
xor eax, eax
call snprintf wrt ..plt
lea rax, [rel s_hdr_ct_json_c]
mov [rsp+4552], rax
lea rdi, [rsp+4504]
mov esi, 512
call sb_init
mov qword [rsp+4528], 0
mov qword [rsp+4536], 0
lea rdi, [rel s_test_body]
call strlen wrt ..plt
mov r15, rax
call get_monotonic_ms
mov [rsp+4544], rax
lea rax, [rsp+4504]
push rax
lea rax, [rsp+4536+8]
push rax
lea rax, [rsp+4528+16]
push rax
push 30
lea rdi, [rel s_post_m]
lea rsi, [rsp+112+32]
lea rdx, [rsp+4552+32]
mov ecx, 1
lea r8, [rel s_test_body]
mov r9, r15
call http_request_sync
add rsp, 32
mov r15d, eax
call get_monotonic_ms
sub rax, [rsp+4544]
mov r12, rax
lea rdi, [rsp+4504]
call sb_free
cmp qword [rsp+4568], 0
je .test_rep
mov rdi, [rsp+80]
mov rsi, r14
lea rdx, [rsp+4208]
call stop_proxy
.test_rep:
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_test_http]
mov rdx, [rsp+4528]
mov rcx, r12
xor eax, eax
call dprintf wrt ..plt
test r15d, r15d
jnz .test_fail
cmp qword [rsp+4528], 200
jne .test_fail
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_test_pass]
xor eax, eax
call dprintf wrt ..plt
xor eax, eax
jmp .done
.test_fail:
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_test_fail]
xor eax, eax
call dprintf wrt ..plt
mov eax, 1
jmp .done
.cmd_help:
mov edi, STDOUT_FD
lea rsi, [rel s_help_text]
xor eax, eax
call dprintf wrt ..plt
xor eax, eax
jmp .done
.cmd_list:
mov rdi, [rsp+80]
mov rsi, [rsp+64]
mov rdx, [rsp+72]
call print_provider_list
xor eax, eax
jmp .done
.cmd_default:
test r13d, r13d
jnz .set_def
mov rdi, [rsp+64]
mov rsi, [rsp+72]
lea rdx, [rsp+112]
mov ecx, 64
call get_default_provider_id
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_cat_nl]
lea rdx, [rsp+112]
xor eax, eax
call dprintf wrt ..plt
xor eax, eax
jmp .done
.set_def:
mov rdi, [rsp+80]
mov rax, [rsp+96]
mov rsi, [rax+8]
lea rdx, [rsp+4208]
mov ecx, 64
lea r8, [rsp+112]
mov r9d, 512
call set_default_provider_id
test eax, eax
jz .def_err
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_def_prov]
lea rdx, [rsp+4208]
xor eax, eax
call dprintf wrt ..plt
xor eax, eax
jmp .done
.def_err:
mov edi, STDERR_FD
lea rsi, [rel s_err_read_err]
lea rdx, [rsp+112]
xor eax, eax
call dprintf wrt ..plt
mov eax, 1
jmp .done
.cmd_remove:
test r13d, r13d
jnz .rm_go
mov edi, STDERR_FD
lea rsi, [rel s_err_usage_rm]
xor eax, eax
call dprintf wrt ..plt
mov eax, 1
jmp .done
.rm_go:
mov rax, [rsp+96]
mov r14, [rax+8]
mov rdi, [rsp+80]
lea rsi, [rsp+4208]
lea rdx, [rsp+4216]
call load_all_providers
mov rdi, [rsp+4208]
mov rsi, [rsp+4216]
mov rdx, r14
call find_provider_manifest
test rax, rax
jz .rm_do
mov r15, rax
mov rdi, [rsp+80]
mov rsi, r15
xor edx, edx
lea rcx, [rsp+4248]
call resolve_provider_env
mov rdi, [rsp+80]
mov rsi, r15
lea rdx, [rsp+4248]
call stop_proxy
.rm_do:
mov rdi, [rsp+80]
mov rsi, r14
lea rdx, [rsp+4208]
lea rcx, [rsp+112]
mov r8d, 512
call remove_custom_provider
test eax, eax
jz .def_err
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_rm_prov]
mov rdx, r14
mov rcx, [rsp+4208]
xor eax, eax
call dprintf wrt ..plt
xor eax, eax
jmp .done
.cmd_add:
; parse rest [rsp+96]+8, count r13d
; scratch in [4208..4399]: [4208]=pid, [4216]=upstream, [4224]=label, [4232]=desc,
; [4240]=kind, [4248]=proto, [4256]=mpath, [4264]=cpath, [4272]=ahdr, [4280]=apfx(ptr or 0),
; [4288]=kpfx, [4296]=envvar, [4304]=port_i64, [4312]=docs, [4320]=smods, [4328]=out_m, [4336]=out_p
mov qword [rsp+4208], 0
mov qword [rsp+4216], 0
lea rax, [rel s_empty]
mov [rsp+4224], rax
mov [rsp+4232], rax
lea rax, [rel s_proxy]
mov [rsp+4240], rax
lea rax, [rel s_auto]
mov [rsp+4248], rax
lea rax, [rel s_def_mod_path]
mov [rsp+4256], rax
lea rax, [rel s_def_chat_path]
mov [rsp+4264], rax
lea rax, [rel s_def_auth_hdr]
mov [rsp+4272], rax
mov qword [rsp+4280], 0
lea rax, [rel s_empty]
mov [rsp+4288], rax
mov [rsp+4296], rax
mov qword [rsp+4304], 0
mov [rsp+4312], rax
mov [rsp+4320], rax
mov r14d, 1
.add_loop:
cmp r14d, [rsp+88]
jge .add_parsed
mov rax, [rsp+96]
mov r15, [rax+r14*8]
cmp byte [r15], '-'
je .add_flag
cmp qword [rsp+4208], 0
jne .add_bad_arg
mov [rsp+4208], r15
inc r14d
jmp .add_loop
.add_bad_arg:
mov edi, STDERR_FD
lea rsi, [rel s_err_unk_flag]
mov rdx, r15
xor eax, eax
call dprintf wrt ..plt
mov eax, 1
jmp .done
.add_flag:
; check known flags
lea rbx, [rel add_flag_table]
.af_scan:
mov rsi, [rbx]
test rsi, rsi
jz .add_eq_flags
mov rdi, r15
call strcmp wrt ..plt
test eax, eax
jz .af_need_val
add rbx, 16
jmp .af_scan
.af_need_val:
inc r14d
cmp r14d, [rsp+88]
jl .af_got_v
mov edi, STDERR_FD
lea rsi, [rel s_err_miss_val]
mov rdx, r15
xor eax, eax
call dprintf wrt ..plt
mov eax, 1
jmp .done
.af_got_v:
mov rax, [rsp+96]
mov rbp, [rax+r14*8]
mov rax, [rbx+8]
cmp rax, -1
je .af_port
mov [rsp+rax], rbp
inc r14d
jmp .add_loop
.af_port:
mov rdi, rbp
lea rsi, [rsp+4304]
call parse_i64_strict
test eax, eax
jnz .af_p_next
mov edi, STDERR_FD
lea rsi, [rel s_err_bad_port]
xor eax, eax
call dprintf wrt ..plt
mov eax, 1
jmp .done
.af_p_next:
inc r14d
jmp .add_loop
.add_eq_flags:
lea rbx, [rel add_eq_table]
.aeq_scan:
mov rsi, [rbx]
test rsi, rsi
jz .add_bad_arg
mov rdi, r15
call cstr_starts_with
test eax, eax
jnz .aeq_hit
add rbx, 24
jmp .aeq_scan
.aeq_hit:
mov rcx, [rbx+8]
lea rbp, [r15+rcx]
mov rax, [rbx+16]
cmp rax, -1
je .af_port
mov [rsp+rax], rbp
inc r14d
jmp .add_loop
.add_parsed:
cmp qword [rsp+4208], 0
je .add_usage
cmp qword [rsp+4216], 0
je .add_usage
; validate kind & protocol
mov rdi, [rsp+4240]
lea rsi, [rel s_proxy]
call strcmp wrt ..plt
test eax, eax
jz .add_k_ok
mov rdi, [rsp+4240]
lea rsi, [rel s_direct_gemini]
call strcmp wrt ..plt
test eax, eax
jz .add_k_ok
mov edi, STDERR_FD
lea rsi, [rel s_err_bad_kind]
xor eax, eax
call dprintf wrt ..plt
mov eax, 1
jmp .done
.add_k_ok:
mov rdi, [rsp+4248]
lea rsi, [rel s_auto]
call strcmp wrt ..plt
test eax, eax
jz .add_pr_ok
mov rdi, [rsp+4248]
lea rsi, [rel s_openai]
call strcmp wrt ..plt
test eax, eax
jz .add_pr_ok
mov rdi, [rsp+4248]
lea rsi, [rel s_gemini]
call strcmp wrt ..plt
test eax, eax
jz .add_pr_ok
mov edi, STDERR_FD
lea rsi, [rel s_err_bad_proto]
xor eax, eax
call dprintf wrt ..plt
mov eax, 1
jmp .done
.add_pr_ok:
mov rdi, [rsp+80]
call json_new_obj
mov rbx, rax
mov r14, [rsp+4224]
cmp byte [r14], 0
jne .add_lbl
mov r14, [rsp+4208]
.add_lbl:
mov rdi, [rsp+80]
mov rsi, rbx
lea rdx, [rel k_label]
mov rcx, r14
call json_obj_set_str
mov r14, [rsp+4232]
cmp byte [r14], 0
jne .add_desc
lea rdi, [rsp+112]
mov esi, 512
lea rdx, [rel s_fmt_ai_gw]
mov rcx, [rsp+4208]
xor eax, eax
call snprintf wrt ..plt
lea r14, [rsp+112]
.add_desc:
mov rdi, [rsp+80]
mov rsi, rbx
lea rdx, [rel k_description]
mov rcx, r14
call json_obj_set_str
mov rdi, [rsp+80]
mov rsi, rbx
lea rdx, [rel k_kind]
mov rcx, [rsp+4240]
call json_obj_set_str
mov rdi, [rsp+80]
mov rsi, rbx
lea rdx, [rel k_upstream_base]
mov rcx, [rsp+4216]
call json_obj_set_str
mov rdi, [rsp+80]
mov rsi, rbx
lea rdx, [rel k_upstream_protocol]
mov rcx, [rsp+4248]
call json_obj_set_str
mov rdi, [rsp+80]
mov rsi, rbx
lea rdx, [rel k_models_path]
mov rcx, [rsp+4256]
call json_obj_set_str
mov rdi, [rsp+80]
mov rsi, rbx
lea rdx, [rel k_chat_path]
mov rcx, [rsp+4264]
call json_obj_set_str
mov rdi, [rsp+80]
mov rsi, rbx
lea rdx, [rel k_auth_header]
mov rcx, [rsp+4272]
call json_obj_set_str
mov rdi, [rsp+80]
mov rsi, rbx
lea rdx, [rel k_key_prefix]
mov rcx, [rsp+4288]
call json_obj_set_str
mov rdi, [rsp+80]
mov rsi, rbx
lea rdx, [rel k_docs_url]
mov rcx, [rsp+4312]
call json_obj_set_str
cmp qword [rsp+4280], 0
je .add_envv
mov rdi, [rsp+80]
mov rsi, rbx
lea rdx, [rel k_auth_prefix]
mov rcx, [rsp+4280]
call json_obj_set_str
.add_envv:
mov r14, [rsp+4296]
cmp byte [r14], 0
je .add_pt
mov rdi, [rsp+80]
mov rsi, rbx
lea rdx, [rel k_env_key_var]
mov rcx, r14
call json_obj_set_str
.add_pt:
cmp qword [rsp+4304], 0
jle .add_smods
mov rdi, [rsp+80]
mov rsi, rbx
lea rdx, [rel k_default_port]
mov rcx, [rsp+4304]
call json_obj_set_int
.add_smods:
mov r14, [rsp+4320]
cmp byte [r14], 0
je .call_add
extern parse_config_list
mov rdi, [rsp+80]
mov rsi, r14
call parse_config_list
mov rcx, rax
mov rdi, [rsp+80]
mov rsi, rbx
lea rdx, [rel k_static_models]
call json_obj_set
.call_add:
mov rdi, [rsp+80]
mov rsi, PM_SIZE
call arena_alloc
mov [rsp+4328], rax
mov rcx, rax
mov rdi, [rsp+80]
mov rsi, [rsp+4208]
mov rdx, rbx
lea r8, [rsp+4336]
lea r9, [rsp+112]
mov qword [rsp], 512
call add_custom_provider
test eax, eax
jz .def_err
mov rbx, [rsp+4328]
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_added_prov]
mov rdx, rbx
lea rcx, [rbx+PM_KIND]
mov r8, [rsp+4336]
xor eax, eax
call dprintf wrt ..plt
lea rdi, [rbx+PM_KIND]
lea rsi, [rel s_proxy]
call strcmp wrt ..plt
test eax, eax
jnz .add_next_ln
mov eax, [rbx+PM_PORT]
movsxd rdx, eax
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_added_port]
lea rcx, [rbx+PM_UPSTREAM]
xor eax, eax
call dprintf wrt ..plt
.add_next_ln:
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_added_next]
mov rdx, rbx
xor eax, eax
call dprintf wrt ..plt
xor eax, eax
jmp .done
.add_usage:
mov edi, STDERR_FD
lea rsi, [rel s_err_usage_add]
xor eax, eax
call dprintf wrt ..plt
mov eax, 1
jmp .done
.cmd_set_key:
; [4208]=run_sync(int), [4216]=upstream_ov, [4224]=pos0, [4232]=pos1, [4240]=manifest, [4248..4471]=renv, [4472..4543]=ppaths, [4544..4583]=rt
mov dword [rsp+4208], 1
lea rax, [rel s_empty]
mov [rsp+4216], rax
mov qword [rsp+4224], 0
mov qword [rsp+4232], 0
mov r14d, 1
.sk_loop:
cmp r14d, [rsp+88]
jge .sk_parsed
mov rax, [rsp+96]
mov r15, [rax+r14*8]
mov rdi, r15
lea rsi, [rel f_no_sync]
call strcmp wrt ..plt
test eax, eax
jnz .sk_up
mov dword [rsp+4208], 0
inc r14d
jmp .sk_loop
.sk_up:
mov rdi, r15
lea rsi, [rel f_upstream]
call strcmp wrt ..plt
test eax, eax
jnz .sk_up_eq
inc r14d
cmp r14d, [rsp+88]
jge .sk_parsed
mov rax, [rsp+96]
mov rax, [rax+r14*8]
mov [rsp+4216], rax
inc r14d
jmp .sk_loop
.sk_up_eq:
mov rdi, r15
lea rsi, [rel f_upstream_eq]
call cstr_starts_with
test eax, eax
jz .sk_pos
lea rax, [r15+11]
mov [rsp+4216], rax
inc r14d
jmp .sk_loop
.sk_pos:
cmp qword [rsp+4224], 0
jne .sk_pos2
mov [rsp+4224], r15
inc r14d
jmp .sk_loop
.sk_pos2:
cmp qword [rsp+4232], 0
jne .sk_nxt
mov [rsp+4232], r15
.sk_nxt:
inc r14d
jmp .sk_loop
.sk_parsed:
lea r12, [rel s_empty]
lea r13, [rel s_empty]
mov rax, [rsp+4224]
test rax, rax
jz .sk_res
mov rdi, [rsp+80]
mov rsi, rax
call arena_strdup
mov r14, rax
mov rdi, r14
call cstr_trim_inplace
mov rdi, r14
call cstr_lower_inplace
mov rdi, [rsp+64]
mov rsi, [rsp+72]
mov rdx, r14
call find_provider_manifest
test rax, rax
jz .sk_chk_sk
mov r12, r14
mov rax, [rsp+4232]
test rax, rax
jz .sk_res
mov r13, rax
jmp .sk_res
.sk_chk_sk:
cmp qword [rsp+4232], 0
jne .sk_unk
mov rdi, [rsp+4224]
lea rsi, [rel s_sk_pfx]
call cstr_starts_with
test eax, eax
jz .sk_unk
lea r12, [rel s_vilao]
mov r13, [rsp+4224]
jmp .sk_res
.sk_unk:
mov edi, STDERR_FD
lea rsi, [rel s_err_unknown_prov_simple]
mov rdx, [rsp+4224]
xor eax, eax
call dprintf wrt ..plt
mov eax, 1
jmp .done
.sk_res:
mov rdi, [rsp+80]
mov rsi, [rsp+64]
mov rdx, [rsp+72]
mov rcx, r12
mov r8d, 1
call resolve_target_api_provider
test rax, rax
jz .err1
mov [rsp+4240], rax
cmp byte [r13], 0
jne .sk_save
mov edi, STDIN_FD
call isatty wrt ..plt
test eax, eax
jnz .sk_tty
mov rdi, [rsp+80]
call read_stdin_all_trimmed
mov r13, rax
jmp .sk_save
.sk_tty:
mov edi, STDERR_FD
lea rsi, [rel s_fmt_setkey_prompt]
mov rdx, [rsp+4240]
xor eax, eax
call dprintf wrt ..plt
mov rdi, [rsp+80]
mov esi, 1
call read_line_prompt_tty
test rax, rax
jnz .sk_got_t
mov eax, 130
jmp .done
.sk_got_t:
mov r13, rax
.sk_save:
; call save_provider_key(arena, manifest, raw_key, up_ov, &out_env, &out_klen, &out_base, err_buf, 512)
lea rax, [rsp+4584]
mov [rsp], rax
lea rax, [rsp+112]
mov [rsp+8], rax
mov qword [rsp+16], 512
mov rdi, [rsp+80]
mov rsi, [rsp+4240]
mov rdx, r13
mov rcx, [rsp+4216]
lea r8, [rsp+4592]
lea r9, [rsp+4600]
call save_provider_key
test eax, eax
jz .def_err
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_saved_key_up]
mov rdx, [rsp+4240]
mov rcx, [rsp+4600]
mov r8, [rsp+4584]
mov r9, [rsp+4592]
xor eax, eax
call dprintf wrt ..plt
mov rdi, [rsp+80]
mov rsi, [rsp+4240]
xor edx, edx
lea rcx, [rsp+4248]
call resolve_provider_env
mov rbx, [rsp+4240]
lea rdi, [rbx+PM_KIND]
lea rsi, [rel s_proxy]
call strcmp wrt ..plt
test eax, eax
jnz .sk_sync
mov rdi, [rsp+4248+RENV_PORT]
lea rsi, [rsp+4584]
call parse_i64_strict
mov r14, [rsp+4584]
mov rdi, [rsp+80]
mov rsi, [rsp+4248+RENV_HOST]
mov rdx, r14
xor ecx, ecx
call fetch_proxy_health
test rax, rax
jz .sk_sync
mov rdi, [rsp+80]
mov rsi, rbx
mov rdx, r14
lea rcx, [rsp+4544]
call get_proxy_runtime_files
mov rdi, [rsp+4544+RT_SESSIONS]
call count_remaining_sessions
test rax, rax
jnz .sk_busy
mov rdi, [rsp+80]
mov rsi, rbx
lea rdx, [rsp+4248]
call stop_proxy
mov rdi, [rsp+80]
mov rsi, rbx
lea rdx, [rsp+4248]
call start_proxy
test eax, eax
jz .err1
jmp .sk_sync
.sk_busy:
mov edi, STDOUT_FD
lea rsi, [rel s_msg_active_sess]
mov rdx, rbx
xor eax, eax
call dprintf wrt ..plt
.sk_sync:
cmp dword [rsp+4208], 0
je .ok0
mov rdi, [rsp+80]
mov rsi, [rsp+4240]
lea rdx, [rsp+4472]
call get_provider_paths
mov rdi, [rsp+4240]
xor esi, esi
mov edx, 1
mov rcx, [rsp+4472+PPATH_REPORT]
xor r8d, r8d
call sync_provider_models
jmp .done
.cmd_key_status:
test r13d, r13d
jz .ks_all
mov rax, [rsp+96]
mov rdi, [rsp+80]
mov rsi, [rax+8]
call arena_strdup
mov rbx, rax
mov rdi, rbx
call cstr_trim_inplace
mov rdi, rbx
call cstr_lower_inplace
mov rdi, [rsp+64]
mov rsi, [rsp+72]
mov rdx, rbx
call find_provider_manifest
test rax, rax
jnz .ks_one
mov edi, STDERR_FD
lea rsi, [rel s_err_unknown_prov_simple]
mov rax, [rsp+96]
mov rdx, [rax+8]
xor eax, eax
call dprintf wrt ..plt
jmp .err1
.ks_one:
mov rdi, [rsp+80]
mov rsi, rax
call print_provider_status
xor eax, eax
jmp .done
.ks_all:
mov rdi, [rsp+80]
mov rsi, [rsp+72]
shl rsi, 3
add rsi, 8
call arena_alloc
mov r12, rax
mov rdi, [rsp+64]
mov rsi, [rsp+72]
mov rdx, r12
call ordered_provider_ids
mov r13, rax
; count non-native
xor r14d, r14d
xor ebx, ebx
.ks_cnt_l:
cmp r14, r13
jae .ks_prt_all
mov rdi, [rsp+64]
mov rsi, [rsp+72]
mov rdx, [r12+r14*8]
call find_provider_manifest
test rax, rax
jz .ks_cnt_n
lea rdi, [rax+PM_KIND]
lea rsi, [rel s_native]
call strcmp wrt ..plt
test eax, eax
jz .ks_cnt_n
inc rbx
.ks_cnt_n:
inc r14
jmp .ks_cnt_l
.ks_prt_all:
xor r14d, r14d
xor r15d, r15d
.ks_l:
cmp r14, r13
jae .ok0
mov rdi, [rsp+64]
mov rsi, [rsp+72]
mov rdx, [r12+r14*8]
call find_provider_manifest
test rax, rax
jz .ks_n
mov rbp, rax
lea rdi, [rbp+PM_KIND]
lea rsi, [rel s_native]
call strcmp wrt ..plt
test eax, eax
jz .ks_n
test r15d, r15d
jz .ks_no_blank
mov edi, STDOUT_FD
lea rsi, [rel s_nl]
mov edx, 1
call write wrt ..plt
.ks_no_blank:
cmp rbx, 1
jle .ks_no_hdr
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_hdr_sec]
mov rdx, rbp
xor eax, eax
call dprintf wrt ..plt
.ks_no_hdr:
mov rdi, [rsp+80]
mov rsi, rbp
call print_provider_status
inc r15d
.ks_n:
inc r14
jmp .ks_l
.cmd_clear_key:
lea rcx, [rel s_empty]
test r13d, r13d
jz .ck_res
mov rax, [rsp+96]
mov rcx, [rax+8]
.ck_res:
mov rdi, [rsp+80]
mov rsi, [rsp+64]
mov rdx, [rsp+72]
xor r8d, r8d
call resolve_target_api_provider
test rax, rax
jz .err1
mov r12, rax
lea rdi, [r12+PM_KIND]
lea rsi, [rel s_proxy]
call strcmp wrt ..plt
test eax, eax
jnz .ck_clr
mov rdi, [rsp+80]
mov rsi, r12
xor edx, edx
lea rcx, [rsp+4248]
call resolve_provider_env
mov rdi, [rsp+80]
mov rsi, r12
lea rdx, [rsp+4248]
call stop_proxy
.ck_clr:
mov rdi, r12
call clear_provider_key
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_cleared_key]
mov rdx, r12
xor eax, eax
call dprintf wrt ..plt
xor eax, eax
jmp .done
.cmd_sync:
lea r12, [rel s_empty]
xor r14d, r14d
mov r15d, 1
.sy_l:
cmp r15d, [rsp+88]
jge .sy_go
mov rax, [rsp+96]
mov rbp, [rax+r15*8]
mov rdi, rbp
lea rsi, [rel f_allow_empty]
call strcmp wrt ..plt
test eax, eax
jnz .sy_pos
mov r14d, 1
inc r15d
jmp .sy_l
.sy_pos:
cmp byte [rbp], '-'
je .sy_nxt
cmp byte [r12], 0
jne .sy_nxt
mov r12, rbp
.sy_nxt:
inc r15d
jmp .sy_l
.sy_go:
mov rdi, [rsp+80]
mov rsi, [rsp+64]
mov rdx, [rsp+72]
mov rcx, r12
xor r8d, r8d
call resolve_target_api_provider
test rax, rax
jz .err1
mov r12, rax
mov rdi, [rsp+80]
mov rsi, r12
lea rdx, [rsp+4472]
call get_provider_paths
mov rdi, r12
xor esi, esi
mov edx, 1
mov rcx, [rsp+4472+PPATH_REPORT]
mov r8d, r14d
call sync_provider_models
jmp .done
.cmd_models:
lea rcx, [rel s_empty]
test r13d, r13d
jz .cm_res
mov rax, [rsp+96]
mov rcx, [rax+8]
.cm_res:
mov rdi, [rsp+80]
mov rsi, rcx
call arena_strdup
mov rbx, rax
mov rdi, rbx
call cstr_trim_inplace
mov rdi, rbx
call cstr_lower_inplace
mov rdi, rbx
lea rsi, [rel s_google]
call strcmp wrt ..plt
test eax, eax
jnz .cm_api
mov rdi, [rsp+64]
mov rsi, [rsp+72]
lea rdx, [rel s_google]
call find_provider_manifest
test rax, rax
jz .err1
jmp .cm_launch
.cm_api:
mov rdi, [rsp+80]
mov rsi, [rsp+64]
mov rdx, [rsp+72]
mov rcx, rbx
mov r8d, 1
call resolve_target_api_provider
test rax, rax
jz .err1
.cm_launch:
lea rdx, [rel sc_models]
mov [rsp+4208], rdx
mov rdi, [rsp+80]
mov rsi, rax
mov edx, 1
lea rcx, [rsp+4208]
lea r8, [rel sc_models]
call launch_provider
jmp .done
.cmd_daemon:
lea rcx, [rel s_empty]
test r13d, r13d
jz .dm_res
mov rax, [rsp+96]
mov rcx, [rax+8]
.dm_res:
mov rdi, [rsp+80]
mov rsi, [rsp+64]
mov rdx, [rsp+72]
xor r8d, r8d
call resolve_target_api_provider
test rax, rax
jz .err1
mov r12, rax
lea rdi, [r12+PM_KIND]
lea rsi, [rel s_proxy]
call strcmp wrt ..plt
test eax, eax
jz .dm_px
mov edi, STDERR_FD
lea rsi, [rel s_err_no_proxy_prov]
mov rdx, r12
xor eax, eax
call dprintf wrt ..plt
jmp .err1
.dm_px:
mov rdi, [rsp+80]
mov rsi, r12
xor edx, edx
lea rcx, [rsp+4248]
call resolve_provider_env
mov rdi, [rsp+4248+RENV_PORT]
lea rsi, [rsp+4584]
call parse_i64_strict
mov r13, [rsp+4584]
mov rdi, [rsp+80]
mov rsi, r12
mov rdx, r13
lea rcx, [rsp+4544]
call get_proxy_runtime_files
mov r14, [rsp+104]
mov rdi, r14
lea rsi, [rel sc_start]
call strcmp wrt ..plt
test eax, eax
jnz .dm_chk_stop
mov rdi, [rsp+4544+RT_AUTOSTART]
call unlink wrt ..plt
mov rdi, [rsp+80]
mov rsi, r12
lea rdx, [rsp+4248]
call start_proxy
test eax, eax
jz .err1
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_proxy_started]
mov rdx, r12
mov rcx, [rsp+4248+RENV_HOST]
mov r8, r13
xor eax, eax
call dprintf wrt ..plt
jmp .ok0
.dm_chk_stop:
mov rdi, r14
lea rsi, [rel sc_stop]
call strcmp wrt ..plt
test eax, eax
jnz .dm_chk_rest
mov rdi, [rsp+80]
mov rsi, r12
lea rdx, [rsp+4248]
call stop_proxy
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_proxy_stopped]
mov rdx, r12
xor eax, eax
call dprintf wrt ..plt
jmp .ok0
.dm_chk_rest:
mov rdi, r14
lea rsi, [rel sc_restart]
call strcmp wrt ..plt
test eax, eax
jnz .dm_chk_stats
mov rdi, [rsp+4544+RT_AUTOSTART]
call unlink wrt ..plt
mov rdi, [rsp+80]
mov rsi, r12
lea rdx, [rsp+4248]
call stop_proxy
mov rdi, [rsp+80]
mov rsi, r12
lea rdx, [rsp+4248]
call start_proxy
test eax, eax
jz .err1
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_proxy_restarted]
mov rdx, r12
mov rcx, [rsp+4248+RENV_HOST]
mov r8, r13
xor eax, eax
call dprintf wrt ..plt
jmp .ok0
.dm_chk_stats:
mov rdi, r14
lea rsi, [rel sc_stats]
call strcmp wrt ..plt
test eax, eax
jnz .dm_logs
lea rdi, [rsp+112]
mov esi, 512
lea rdx, [rel s_fmt_http_stats]
mov rcx, [rsp+4248+RENV_HOST]
mov r8, r13
xor eax, eax
call snprintf wrt ..plt
lea rdi, [rsp+4608]
mov esi, 1024
call sb_init
mov qword [rsp+4584], 0
mov qword [rsp+4592], 0
mov qword [rsp], 3
lea rax, [rsp+4584]
mov [rsp+8], rax
lea rax, [rsp+4592]
mov [rsp+16], rax
lea rax, [rsp+4608]
mov [rsp+24], rax
lea rdi, [rel s_get_m]
lea rsi, [rsp+112]
xor edx, edx
xor ecx, ecx
xor r8d, r8d
xor r9d, r9d
call http_request_sync
test eax, eax
jnz .st_err
cmp qword [rsp+4584], 200
jne .st_err
mov edi, STDOUT_FD
mov rsi, [rsp+4608+SB_DATA]
mov rdx, [rsp+4608+SB_LEN]
call write wrt ..plt
mov edi, STDOUT_FD
lea rsi, [rel s_nl]
mov edx, 1
call write wrt ..plt
lea rdi, [rsp+4608]
call sb_free
jmp .ok0
.st_err:
lea rdi, [rsp+4608]
call sb_free
mov edi, STDERR_FD
lea rsi, [rel s_err_stat_fetch]
mov rdx, [rsp+4248+RENV_HOST]
mov rcx, r13
xor eax, eax
call dprintf wrt ..plt
jmp .err1
.dm_logs:
mov rbx, [rsp+4544+RT_LOG_FILE]
mov rdi, rbx
call is_regular_file
test eax, eax
jnz .rd_log
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_no_log]
mov rdx, rbx
xor eax, eax
call dprintf wrt ..plt
jmp .ok0
.rd_log:
mov rdi, rbx
mov esi, 65536
lea rdx, [rsp+4584]
call read_file_tail
test rax, rax
jz .ok0
mov r12, rax
mov r13, [rsp+4584]
test r13, r13
jz .free_log
; find start of last 50 lines
mov rcx, r13
cmp byte [r12+rcx-1], 10
jne .cnt_nl
dec rcx
.cnt_nl:
xor edx, edx
.nl_b:
test rcx, rcx
jle .write_log
cmp byte [r12+rcx-1], 10
jne .nl_n
inc edx
cmp edx, 50
jge .write_log
.nl_n:
dec rcx
jmp .nl_b
.write_log:
mov edi, STDOUT_FD
lea rsi, [r12+rcx]
mov rdx, r13
sub rdx, rcx
call write wrt ..plt
cmp byte [r12+r13-1], 10
je .free_log
mov edi, STDOUT_FD
lea rsi, [rel s_nl]
mov edx, 1
call write wrt ..plt
.free_log:
mov rdi, r12
call free wrt ..plt
jmp .ok0
.cmd_config:
; [4208]=cand_id, [4216]=model_arg, [4224]=no_sync, [4228]=as_json, [4232]=up_cnt, [4236]=un_cnt, [4240]=has_model
; arrays in arena up to argc: [4248]=up_keys, [4256]=up_vals, [4264]=un_keys, [4272]=manifest, [4280..4503]=prev_renv, [4504..4575]=ppaths
lea rax, [rel s_empty]
mov [rsp+4208], rax
mov qword [rsp+4216], 0
mov dword [rsp+4224], 0
mov dword [rsp+4228], 0
mov dword [rsp+4232], 0
mov dword [rsp+4236], 0
mov dword [rsp+4240], 0
movsxd rsi, dword [rsp+88]
inc rsi
shl rsi, 3
mov rdi, [rsp+80]
call arena_alloc
mov [rsp+4248], rax
movsxd rsi, dword [rsp+88]
inc rsi
shl rsi, 3
mov rdi, [rsp+80]
call arena_alloc
mov [rsp+4256], rax
movsxd rsi, dword [rsp+88]
inc rsi
shl rsi, 3
mov rdi, [rsp+80]
call arena_alloc
mov [rsp+4264], rax
mov r14d, 1
.cf_loop:
cmp r14d, [rsp+88]
jge .cf_parsed
mov rax, [rsp+96]
mov r15, [rax+r14*8]
mov rdi, r15
lea rsi, [rel f_set]
call strcmp wrt ..plt
test eax, eax
jnz .cf_seteq
inc r14d
cmp r14d, [rsp+88]
jge .cf_miss_v
mov rax, [rsp+96]
mov rbx, [rax+r14*8]
jmp .cf_add_set
.cf_seteq:
mov rdi, r15
lea rsi, [rel f_set_eq]
call cstr_starts_with
test eax, eax
jz .cf_unset
lea rbx, [r15+6]
.cf_add_set:
mov rdi, rbx
mov esi, '='
call strchr wrt ..plt
test rax, rax
jnz .cf_eq_ok
mov edi, STDERR_FD
lea rsi, [rel s_err_bad_set]
mov rdx, rbx
xor eax, eax
call dprintf wrt ..plt
jmp .err1
.cf_eq_ok:
mov rbp, rax
mov rdi, [rsp+80]
mov rsi, rbx
call arena_strdup
mov r12, rax
sub rbp, rbx
mov byte [r12+rbp], 0
lea r13, [r12+rbp+1]
mov ecx, [rsp+4232]
mov rax, [rsp+4248]
mov [rax+rcx*8], r12
mov rax, [rsp+4256]
mov [rax+rcx*8], r13
inc dword [rsp+4232]
inc r14d
jmp .cf_loop
.cf_unset:
mov rdi, r15
lea rsi, [rel f_unset]
call strcmp wrt ..plt
test eax, eax
jnz .cf_uneq
inc r14d
cmp r14d, [rsp+88]
jge .cf_miss_v
mov rax, [rsp+96]
mov rbx, [rax+r14*8]
jmp .cf_add_un
.cf_uneq:
mov rdi, r15
lea rsi, [rel f_unset_eq]
call cstr_starts_with
test eax, eax
jz .cf_mod
lea rbx, [r15+8]
.cf_add_un:
mov ecx, [rsp+4236]
mov rax, [rsp+4264]
mov [rax+rcx*8], rbx
inc dword [rsp+4236]
inc r14d
jmp .cf_loop
.cf_mod:
mov rdi, r15
lea rsi, [rel s_flag_model]
call strcmp wrt ..plt
test eax, eax
jnz .cf_meq
inc r14d
cmp r14d, [rsp+88]
jge .cf_miss_v
mov rax, [rsp+96]
mov rbx, [rax+r14*8]
jmp .cf_add_m
.cf_meq:
mov rdi, r15
lea rsi, [rel s_flag_model_eq]
call cstr_starts_with
test eax, eax
jz .cf_ns
lea rbx, [r15+8]
.cf_add_m:
mov [rsp+4216], rbx
mov dword [rsp+4240], 1
inc r14d
jmp .cf_loop
.cf_ns:
mov rdi, r15
lea rsi, [rel f_no_sync]
call strcmp wrt ..plt
test eax, eax
jnz .cf_js
mov dword [rsp+4224], 1
inc r14d
jmp .cf_loop
.cf_js:
mov rdi, r15
lea rsi, [rel f_json]
call strcmp wrt ..plt
test eax, eax
jnz .cf_pos
mov dword [rsp+4228], 1
inc r14d
jmp .cf_loop
.cf_pos:
cmp byte [r15], '-'
je .add_bad_arg
mov [rsp+4208], r15
inc r14d
jmp .cf_loop
.cf_miss_v:
mov edi, STDERR_FD
lea rsi, [rel s_err_miss_val]
mov rdx, r15
xor eax, eax
call dprintf wrt ..plt
jmp .err1
.cf_parsed:
xor r12d, r12d
cmp dword [rsp+4232], 0
jnz .cf_mut
cmp dword [rsp+4236], 0
jnz .cf_mut
cmp dword [rsp+4240], 0
jz .cf_res
.cf_mut:
mov r12d, 1
.cf_res:
mov r8d, r12d
xor r8d, 1
mov rdi, [rsp+80]
mov rsi, [rsp+64]
mov rdx, [rsp+72]
mov rcx, [rsp+4208]
call resolve_target_api_provider
test rax, rax
jz .err1
mov [rsp+4272], rax
test r12d, r12d
jz .cf_view
cmp dword [rsp+4240], 0
je .cf_do_up
mov rdi, [rsp+80]
mov rsi, [rsp+4216]
call arena_strdup
mov rbx, rax
mov rdi, rbx
call cstr_trim_inplace
cmp byte [rbx], 0
je .cf_un_m
mov ecx, [rsp+4232]
mov rax, [rsp+4248]
lea rdx, [rel k_AGY_DEFAULT_MODEL]
mov [rax+rcx*8], rdx
mov rax, [rsp+4256]
mov [rax+rcx*8], rbx
inc dword [rsp+4232]
jmp .cf_do_up
.cf_un_m:
mov ecx, [rsp+4236]
mov rax, [rsp+4264]
lea rdx, [rel k_AGY_DEFAULT_MODEL]
mov [rax+rcx*8], rdx
inc dword [rsp+4236]
.cf_do_up:
mov rdi, [rsp+80]
mov rsi, [rsp+4272]
xor edx, edx
lea rcx, [rsp+4280]
call resolve_provider_env
; call update_provider_config(arena, manifest, up_keys, up_vals, up_cnt, un_keys, un_cnt, &env_file, &needs_sync, &needs_restart, err_buf, 512)
mov eax, [rsp+4236]
movsxd rax, eax
mov [rsp], rax
lea rax, [rsp+4584]
mov [rsp+8], rax
lea rax, [rsp+4592]
mov [rsp+16], rax
lea rax, [rsp+4600]
mov [rsp+24], rax
lea rax, [rsp+112]
mov [rsp+32], rax
mov qword [rsp+40], 512
mov rdi, [rsp+80]
mov rsi, [rsp+4272]
mov rdx, [rsp+4248]
mov rcx, [rsp+4256]
mov r8d, [rsp+4232]
mov r9, [rsp+4264]
call update_provider_config
test eax, eax
jz .def_err
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_cfg_updated]
mov rdx, [rsp+4272]
mov rcx, [rsp+4584]
xor eax, eax
call dprintf wrt ..plt
mov edi, STDOUT_FD
lea rsi, [rel s_pfx_changed_keys]
xor eax, eax
call dprintf wrt ..plt
; print changed keys cleanly (up_keys + unset_keys resolved)
xor r13d, r13d
xor r14d, r14d
.ck_p1:
cmp r13d, [rsp+4232]
jge .ck_p2_init
mov rax, [rsp+4248]
mov rsi, [rax+r13*8]
mov rdi, [rsp+4272]
lea rdx, [rsp+4608]
mov ecx, 128
lea r8, [rsp+112]
mov r9d, 512
call resolve_config_key_name
test eax, eax
jz .ck_p1_n
test r14d, r14d
jz .ck_p1_d
mov edi, STDOUT_FD
lea rsi, [rel s_comma_sp]
xor eax, eax
call dprintf wrt ..plt
.ck_p1_d:
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_s_only]
lea rdx, [rsp+4608]
xor eax, eax
call dprintf wrt ..plt
inc r14d
.ck_p1_n:
inc r13d
jmp .ck_p1
.ck_p2_init:
xor r13d, r13d
.ck_p2:
cmp r13d, [rsp+4236]
jge .ck_p_end
mov rax, [rsp+4264]
mov rsi, [rax+r13*8]
mov rdi, [rsp+4272]
lea rdx, [rsp+4608]
mov ecx, 128
lea r8, [rsp+112]
mov r9d, 512
call resolve_config_key_name
test eax, eax
jz .ck_p2_n
test r14d, r14d
jz .ck_p2_d
mov edi, STDOUT_FD
lea rsi, [rel s_comma_sp]
xor eax, eax
call dprintf wrt ..plt
.ck_p2_d:
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_s_only]
lea rdx, [rsp+4608]
xor eax, eax
call dprintf wrt ..plt
inc r14d
.ck_p2_n:
inc r13d
jmp .ck_p2
.ck_p_end:
mov edi, STDOUT_FD
lea rsi, [rel s_nl]
mov edx, 1
call write wrt ..plt
; check needs_sync / needs_restart -> reuse [rsp+4504] for ppaths, [4608..4831? wait F=4808 -> use [rsp+4280..4503]? No prev_renv is needed! Allocate new_renv(RENV_SIZE) in arena!]
mov rdi, [rsp+80]
mov rsi, RENV_SIZE
call arena_alloc
mov r15, rax
mov rdi, [rsp+80]
mov rsi, [rsp+4272]
xor edx, edx
mov rcx, r15
call resolve_provider_env
mov rdi, [rsp+80]
mov rsi, [rsp+4272]
lea rdx, [rsp+4504]
call get_provider_paths
cmp qword [rsp+4592], 0
je .cf_chk_restart
mov rax, [r15+RENV_API_KEY]
cmp byte [rax], 0
je .cf_note_nk
cmp dword [rsp+4224], 0
jne .cf_chk_restart
mov rdi, [rsp+4272]
xor esi, esi
mov edx, 1
mov rcx, [rsp+4504+PPATH_REPORT]
xor r8d, r8d
call sync_provider_models
test eax, eax
jnz .done
mov rbx, [r15+RENV_DEF_MOD]
cmp byte [rbx], 0
je .cf_chk_restart
mov rdi, [rsp+4504+PPATH_SETTINGS]
call is_regular_file
test eax, eax
jz .cf_chk_restart
mov rdi, [rsp+4504+PPATH_SETTINGS]
lea rsi, [rsp+4608]
call read_file_all
test rax, rax
jz .cf_chk_restart
mov r12, rax
mov rdi, [rsp+80]
mov rsi, r12
mov rdx, [rsp+4608]
call json_parse
mov r13, rax
mov rdi, r12
call free wrt ..plt
test r13, r13
jz .cf_chk_restart
cmp qword [r13+JVAL_TYPE], J_OBJ
jne .cf_chk_restart
mov rdi, r13
lea rsi, [rel k_model]
lea rdx, [rel s_empty]
call json_obj_get_str
mov r14, rax
mov rdi, r14
mov rsi, rbx
call strcmp wrt ..plt
test eax, eax
je .cf_chk_restart
mov edi, STDERR_FD
lea rsi, [rel s_warn_def_mod]
mov rdx, rbx
mov rcx, r14
xor eax, eax
call dprintf wrt ..plt
jmp .cf_chk_restart
.cf_note_nk:
mov edi, STDOUT_FD
lea rsi, [rel s_msg_note_nokey]
mov rdx, [rsp+4272]
xor eax, eax
call dprintf wrt ..plt
.cf_chk_restart:
cmp qword [rsp+4600], 0
je .ok0
mov r12, [rsp+4272]
lea rdi, [r12+PM_KIND]
lea rsi, [rel s_proxy]
call strcmp wrt ..plt
test eax, eax
jnz .ok0
mov rdi, [rsp+4280+RENV_PORT]
lea rsi, [rsp+4608]
call parse_i64_strict
mov r13, [rsp+4608]
mov rdi, [rsp+80]
mov rsi, [rsp+4280+RENV_HOST]
mov rdx, r13
xor ecx, ecx
call fetch_proxy_health
test rax, rax
jz .ok0
mov rdi, [rsp+80]
mov rsi, r12
mov rdx, r13
lea rcx, [rsp+4616]
call get_proxy_runtime_files
mov rdi, [rsp+4616+RT_SESSIONS]
call count_remaining_sessions
test rax, rax
jnz .cf_busy
mov rdi, [rsp+80]
mov rsi, r12
lea rdx, [rsp+4280]
call stop_proxy
mov rdi, [rsp+80]
mov rsi, r12
mov rdx, r15
call start_proxy
test eax, eax
jz .err1
mov rdi, [r15+RENV_PORT]
lea rsi, [rsp+4608]
call parse_i64_strict
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_proxy_restarted]
mov rdx, r12
mov rcx, [r15+RENV_HOST]
mov r8, [rsp+4608]
xor eax, eax
call dprintf wrt ..plt
jmp .ok0
.cf_busy:
mov edi, STDOUT_FD
lea rsi, [rel s_msg_active_sess]
mov rdx, r12
xor eax, eax
call dprintf wrt ..plt
jmp .ok0
.cf_view:
; resolve_provider_config_view(arena, manifest, keys26, vals26, srcs26, renv)
mov rdi, [rsp+80]
mov rsi, 624
call arena_alloc
mov r12, rax
lea r13, [rax+208]
lea r14, [rax+416]
mov rdi, [rsp+80]
mov rsi, [rsp+4272]
mov rdx, r12
mov rcx, r13
mov r8, r14
lea r9, [rsp+4280]
call resolve_provider_config_view
mov r15d, eax
mov rdi, [rsp+80]
mov rsi, [rsp+4272]
lea rdx, [rsp+4504]
call get_provider_paths
lea rax, [rel s_missing]
mov rbx, [rsp+4280+RENV_API_KEY]
cmp byte [rbx], 0
je .ks_str_ok
mov rdi, rbx
call strlen wrt ..plt
lea rdi, [rsp+112]
mov esi, 128
lea rdx, [rel s_fmt_ks_len]
mov rcx, rax
xor eax, eax
call snprintf wrt ..plt
lea rax, [rsp+112]
.ks_str_ok:
mov rbp, rax
cmp dword [rsp+4228], 0
je .cf_table
; --json output
mov rdi, [rsp+80]
call json_new_obj
mov rbx, rax
mov rdi, [rsp+80]
mov rsi, rbx
lea rdx, [rel k_provider]
mov rcx, [rsp+4272]
call json_obj_set_str
mov rax, [rsp+4272]
lea rcx, [rax+PM_KIND]
mov rdi, [rsp+80]
mov rsi, rbx
lea rdx, [rel k_kind]
call json_obj_set_str
mov rdi, [rsp+80]
mov rsi, rbx
lea rdx, [rel k_env_file]
mov rcx, [rsp+4504+PPATH_ENV_FILE]
call json_obj_set_str
mov rdi, [rsp+80]
mov rsi, rbx
lea rdx, [rel k_key_status]
mov rcx, rbp
call json_obj_set_str
mov rdi, [rsp+80]
call json_new_obj
mov [rsp+4584], rax
xor ecx, ecx
mov [rsp+4592], ecx
.cf_js_l:
mov ecx, [rsp+4592]
cmp ecx, r15d
jge .cf_js_done
mov rdi, [rsp+80]
call json_new_obj
mov [rsp+4600], rax
mov ecx, [rsp+4592]
mov rdi, [rsp+80]
mov rsi, rax
lea rdx, [rel k_value]
mov rax, [r13+rcx*8]
mov rcx, rax
call json_obj_set_str
mov ecx, [rsp+4592]
mov rdi, [rsp+80]
mov rsi, [rsp+4600]
lea rdx, [rel k_source]
mov rcx, [r14+rcx*8]
call json_obj_set_str
mov ecx, [rsp+4592]
mov rdi, [rsp+80]
mov rsi, [rsp+4584]
mov rdx, [r12+rcx*8]
mov rcx, [rsp+4600]
call json_obj_set
inc dword [rsp+4592]
jmp .cf_js_l
.cf_js_done:
mov rdi, [rsp+80]
mov rsi, rbx
lea rdx, [rel k_settings]
mov rcx, [rsp+4584]
call json_obj_set
lea rdi, [rsp+4608]
mov esi, 2048
call sb_init
mov rdi, rbx
lea rsi, [rsp+4608]
mov edx, 2
call json_write
lea rdi, [rsp+4608]
mov esi, 10
call sb_append_char
mov edi, STDOUT_FD
mov rsi, [rsp+4608+SB_DATA]
mov rdx, [rsp+4608+SB_LEN]
call write wrt ..plt
lea rdi, [rsp+4608]
call sb_free
jmp .ok0
.cf_table:
mov rax, [rsp+4272]
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_cfg_hdr]
mov rdx, rax
lea rcx, [rax+PM_KIND]
mov r8, [rsp+4504+PPATH_ENV_FILE]
mov r9, rbp
xor eax, eax
call dprintf wrt ..plt
xor ebx, ebx
.cf_tb_l:
cmp ebx, r15d
jge .ok0
mov r8, [r13+rbx*8]
cmp byte [r8], 0
jne .cf_v_ok
lea r8, [rel s_unset_disp]
.cf_v_ok:
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_cfg_row]
mov rdx, [r12+rbx*8]
mov rcx, r8
mov r8, [r14+rbx*8]
xor eax, eax
call dprintf wrt ..plt
inc ebx
jmp .cf_tb_l
.ok0:
xor eax, eax
jmp .done
.err1:
mov eax, 1
.done:
add rsp, 4808
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
section .rodata
s_fmt_cat_nl: db "%s", 10, 0
s_comma_sp: db ", ", 0
align 8
add_flag_table:
dq f_upstream, 4216, f_label, 4224, f_desc, 4232, f_kind, 4240
dq f_proto, 4248, f_mpath, 4256, f_cpath, 4264, f_ahdr, 4272
dq f_apfx, 4280, f_kpfx, 4288, f_envvar, 4296, f_port, -1
dq f_docs, 4312, f_smods, 4320, 0, 0
align 8
add_eq_table:
dq f_upstream_eq, 11, 4216, f_label_eq, 8, 4224, f_desc_eq, 14, 4232
dq f_kind_eq, 7, 4240, f_proto_eq, 11, 4248, f_mpath_eq, 14, 4256
dq f_cpath_eq, 12, 4264, f_ahdr_eq, 14, 4272, f_apfx_eq, 14, 4280
dq f_kpfx_eq, 13, 4288, f_envvar_eq, 10, 4296, f_port_eq, 7, -1
dq f_docs_eq, 11, 4312, f_smods_eq, 16, 4320, 0, 0, 0
section .text
; int cli_main(int argc, char **argv, char **envp)
cli_main:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 168
; P=6(48)+F=168+8=224 -> aligned!
; [0..31]=arena, [32]=manifests, [40]=mcount, [48]=explicit_prov, [56]=fwd_argv,
; [64]=first_pos, [72]=fwd_argc, [76]=has_info, [80]=expect_val, [84]=expect_prov, [88]=stop_scan, [96]=ord_ids, [104..167]=def_buf
mov [rel g_envp], rdx
mov ebx, edi
mov r12, rsi
cmp ebx, 2
jl .norm_cli
mov rdi, [r12+8]
lea rsi, [rel s_flag_pver]
call strcmp wrt ..plt
test eax, eax
jnz .chk_phelp_top
mov rdi, rsp
call arena_init
mov rdi, rsp
call find_native_agy_bin
test rax, rax
jnz .top_ver_ok
lea rax, [rel s_none_str]
.top_ver_ok:
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_version]
mov edx, SCHEMA_VERSION
mov rcx, rax
xor eax, eax
call dprintf wrt ..plt
mov rdi, rsp
call arena_destroy
xor eax, eax
jmp .ret_direct
.chk_phelp_top:
mov rdi, [r12+8]
lea rsi, [rel s_flag_phelp]
call strcmp wrt ..plt
test eax, eax
jnz .chk_prov_cmd
mov edi, STDOUT_FD
lea rsi, [rel s_help_text]
xor eax, eax
call dprintf wrt ..plt
xor eax, eax
jmp .ret_direct
.chk_prov_cmd:
mov rdi, [r12+8]
lea rsi, [rel s_sub_provider]
call strcmp wrt ..plt
test eax, eax
je .do_prov_cmd
mov rdi, [r12+8]
lea rsi, [rel s_sub_providers]
call strcmp wrt ..plt
test eax, eax
jne .norm_cli
.do_prov_cmd:
mov rdi, rsp
call arena_init
mov rdi, rsp
lea esi, [ebx-2]
lea rdx, [r12+16]
call handle_provider_command
mov ebx, eax
mov rdi, rsp
call arena_destroy
mov eax, ebx
jmp .ret_direct
.norm_cli:
mov rdi, rsp
call arena_init
lea rdi, [rel s_agy_prov_env]
call getenv wrt ..plt
test rax, rax
jz .def_ep_empty
mov rdi, rsp
mov rsi, rax
call arena_strdup
mov rdi, rax
call cstr_trim_inplace
mov rdi, rax
call cstr_lower_inplace
mov [rsp+48], rax
jmp .alloc_fwd
.def_ep_empty:
lea rax, [rel s_empty]
mov [rsp+48], rax
.alloc_fwd:
movsxd rsi, ebx
inc rsi
shl rsi, 3
mov rdi, rsp
call arena_alloc
mov [rsp+56], rax
lea rax, [rel s_empty]
mov [rsp+64], rax
mov dword [rsp+72], 0
mov dword [rsp+76], 0
mov dword [rsp+80], 0
mov dword [rsp+84], 0
mov dword [rsp+88], 0
mov r13d, 1
.parse_w:
cmp r13d, ebx
jge .parse_done
mov r14, [r12+r13*8]
cmp dword [rsp+88], 0
jnz .fwd_push
cmp dword [rsp+84], 0
jz .pw_chk_expv
mov dword [rsp+84], 0
mov rdi, rsp
mov rsi, r14
call arena_strdup
mov rdi, rax
call cstr_trim_inplace
mov rdi, rax
call cstr_lower_inplace
mov [rsp+48], rax
jmp .pw_next
.pw_chk_expv:
cmp dword [rsp+80], 0
jz .pw_chk_dd
mov dword [rsp+80], 0
jmp .fwd_push
.pw_chk_dd:
mov rdi, r14
lea rsi, [rel s_dash_dash]
call strcmp wrt ..plt
test eax, eax
jnz .pw_chk_pflag
mov dword [rsp+88], 1
jmp .fwd_push
.pw_chk_pflag:
mov rdi, r14
lea rsi, [rel s_flag_provider]
call strcmp wrt ..plt
test eax, eax
jz .set_expp
mov rdi, r14
lea rsi, [rel s_flag_p_short]
call strcmp wrt ..plt
test eax, eax
jnz .pw_chk_peq
.set_expp:
mov dword [rsp+84], 1
jmp .pw_next
.pw_chk_peq:
mov rdi, r14
lea rsi, [rel s_flag_prov_pfx]
call cstr_starts_with
test eax, eax
jz .pw_chk_pshort_eq
lea rsi, [r14+11]
jmp .save_peq
.pw_chk_pshort_eq:
mov rdi, r14
lea rsi, [rel s_flag_p_short_eq]
call cstr_starts_with
test eax, eax
jz .pw_chk_nvf
lea rsi, [r14+3]
.save_peq:
mov rdi, rsp
call arena_strdup
mov rdi, rax
call cstr_trim_inplace
mov rdi, rax
call cstr_lower_inplace
mov [rsp+48], rax
jmp .pw_next
.pw_chk_nvf:
mov rdi, r14
lea rsi, [rel native_value_flags]
call is_str_in_list
test eax, eax
jz .pw_chk_nvf_eq
mov dword [rsp+80], 1
jmp .fwd_push
.pw_chk_nvf_eq:
; check arg starts with nvflag= without writing into argv
lea r15, [rel native_value_flags]
.nvf_eq_l:
mov rbp, [r15]
test rbp, rbp
jz .pw_chk_info
mov rdi, r14
mov rsi, rbp
call cstr_starts_with
test eax, eax
jz .nvf_eq_n
mov rdi, rbp
call strlen wrt ..plt
cmp byte [r14+rax], '='
je .fwd_push
.nvf_eq_n:
add r15, 8
jmp .nvf_eq_l
.pw_chk_info:
mov rdi, r14
lea rsi, [rel s_flag_help]
call strcmp wrt ..plt
test eax, eax
jz .mark_info
mov rdi, r14
lea rsi, [rel s_flag_h]
call strcmp wrt ..plt
test eax, eax
jz .mark_info
mov rdi, r14
lea rsi, [rel s_flag_ver]
call strcmp wrt ..plt
test eax, eax
jz .mark_info
mov rdi, r14
lea rsi, [rel s_flag_v]
call strcmp wrt ..plt
test eax, eax
jz .mark_info
cmp byte [r14], '-'
je .fwd_push
mov rax, [rsp+64]
cmp byte [rax], 0
jne .fwd_push
mov [rsp+64], r14
jmp .fwd_push
.mark_info:
mov dword [rsp+76], 1
.fwd_push:
mov ecx, [rsp+72]
mov rax, [rsp+56]
mov [rax+rcx*8], r14
inc dword [rsp+72]
.pw_next:
inc r13d
jmp .parse_w
.parse_done:
mov ecx, [rsp+72]
mov rax, [rsp+56]
mov qword [rax+rcx*8], 0
cmp dword [rsp+84], 0
jz .load_provs
mov edi, STDERR_FD
lea rsi, [rel s_err_missing_prov_val]
xor eax, eax
call dprintf wrt ..plt
mov ebx, 1
jmp .cleanup_ret
.load_provs:
mov rdi, rsp
lea rsi, [rsp+32]
lea rdx, [rsp+40]
call load_all_providers
mov r13, [rsp+48]
cmp byte [r13], 0
je .no_exp_prov
mov rdi, [rsp+32]
mov rsi, [rsp+40]
mov rdx, r13
call find_provider_manifest
test rax, rax
jnz .launch_m
; unknown provider -> print available
mov edi, STDERR_FD
lea rsi, [rel s_err_unknown_prov]
mov rdx, r13
xor eax, eax
call dprintf wrt ..plt
mov rsi, [rsp+40]
shl rsi, 3
add rsi, 8
mov rdi, rsp
call arena_alloc
mov [rsp+96], rax
mov rdi, [rsp+32]
mov rsi, [rsp+40]
mov rdx, rax
call ordered_provider_ids
mov r14, rax
xor r15d, r15d
.avail_l:
cmp r15, r14
jae .avail_nl
test r15, r15
jz .av_nosp
mov edi, STDERR_FD
lea rsi, [rel s_comma_sp]
xor eax, eax
call dprintf wrt ..plt
.av_nosp:
mov edi, STDERR_FD
mov rcx, [rsp+96]
lea rsi, [rel s_fmt_s_only]
mov rdx, [rcx+r15*8]
xor eax, eax
call dprintf wrt ..plt
inc r15
jmp .avail_l
.avail_nl:
mov edi, STDERR_FD
lea rsi, [rel s_nl]
mov edx, 1
call write wrt ..plt
mov ebx, 1
jmp .cleanup_ret
.no_exp_prov:
; passthrough subcommands or (!first_pos && has_info) or first_pos == "models" -> google
mov r13, [rsp+64]
cmp byte [r13], 0
je .chk_info_no_pos
mov rdi, r13
lea rsi, [rel passthrough_subcmds]
call is_str_in_list
test eax, eax
jnz .pick_google
mov rdi, r13
lea rsi, [rel s_models_kw]
call strcmp wrt ..plt
test eax, eax
jz .pick_google
jmp .chk_tty_menu
.chk_info_no_pos:
cmp dword [rsp+76], 0
jnz .pick_google
.chk_tty_menu:
mov edi, STDIN_FD
call isatty wrt ..plt
test eax, eax
jz .use_def_prov
mov edi, STDOUT_FD
call isatty wrt ..plt
test eax, eax
jz .use_def_prov
mov rdi, rsp
mov rsi, [rsp+32]
mov rdx, [rsp+40]
call prompt_select_provider
test rax, rax
jnz .find_chosen
mov ebx, 1
jmp .cleanup_ret
.use_def_prov:
mov rdi, [rsp+32]
mov rsi, [rsp+40]
lea rdx, [rsp+104]
mov ecx, 64
call get_default_provider_id
mov rdi, [rsp+32]
mov rsi, [rsp+40]
lea rdx, [rsp+104]
call find_provider_manifest
test rax, rax
jnz .launch_m
mov ebx, 1
jmp .cleanup_ret
.pick_google:
mov rdi, [rsp+32]
mov rsi, [rsp+40]
lea rdx, [rel s_google]
call find_provider_manifest
test rax, rax
jnz .launch_m
mov ebx, 1
jmp .cleanup_ret
.find_chosen:
mov rdx, rax
mov rdi, [rsp+32]
mov rsi, [rsp+40]
call find_provider_manifest
test rax, rax
jnz .launch_m
mov ebx, 1
jmp .cleanup_ret
.launch_m:
mov rdi, rsp
mov rsi, rax
mov edx, [rsp+72]
mov rcx, [rsp+56]
mov r8, [rsp+64]
call launch_provider
mov ebx, eax
.cleanup_ret:
mov rdi, rsp
call arena_destroy
mov eax, ebx
.ret_direct:
add rsp, 168
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret