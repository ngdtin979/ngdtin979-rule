bits 64
default rel
%include "src/abi.inc"
%ifdef WIN64
extern win64_rt_init
extern win64_exit_process
%else
extern __libc_start_main
%endif
extern malloc
extern free
extern memcpy
extern memset
extern strlen
extern strcmp
extern strstr
extern snprintf
extern dprintf
extern open
extern write
extern close
extern closesocket_fd
extern socket
extern setsockopt
extern bind
extern getsockname
extern listen
extern accept
extern recv
extern send
extern ntohs
extern htons
extern inet_pton
extern __errno_location
extern sb_init
extern sb_free
extern sb_reset
extern sb_append
extern cstr_starts_with
extern cstr_contains_ci
extern cstr_trim_inplace
extern parse_i64_strict
extern arena_init
extern arena_destroy
extern json_obj_get
extern json_obj_get_str
extern json_obj_get_bool
extern json_parse
global _start
global main
section .rodata
s_loopback: db "127.0.0.1", 0
s_f_log: db "--log", 0
s_f_port: db "--port", 0
s_fmt_port: db "PORT:%d", 10, 0
s_get_health: db "GET /health", 0
s_get_models: db "GET /v1/models", 0
s_post_chat: db "POST /v1/chat/completions", 0
s_hdr_cl: db "Content-Length:", 0
s_nl: db 10, 0
k_model: db "model", 0
k_stream: db "stream", 0
k_stream_opts: db "stream_options", 0
k_reas_eff: db "reasoning_effort", 0
m_primary_503: db "opc/primary-503", 0
s_empty: db 0
s_resp_health:
db "HTTP/1.1 200 OK", 13, 10
db "Content-Type: application/json", 13, 10
db "Content-Length: 11", 13, 10
db "Connection: close", 13, 10, 13, 10
db "{", 34, "ok", 34, ":true}", 0
s_resp_404:
db "HTTP/1.1 404 Not Found", 13, 10
db "Content-Type: application/json", 13, 10
db "Content-Length: 21", 13, 10
db "Connection: close", 13, 10, 13, 10
db "{", 34, "error", 34, ":", 34, "not found", 34, "}", 0
s_body_models:
db "{", 34, "data", 34, ":[",
db "{", 34, "id", 34, ":", 34, "opc/deepseek-v4.1-flash", 34, ",", 34, "context_length", 34, ":1000000,", 34, "max_output_tokens", 34, ":131072},",
db "{", 34, "id", 34, ":", 34, "opc/claude-sonnet-4.6", 34, ",", 34, "context_length", 34, ":200000},",
db "{", 34, "id", 34, ":", 34, "opc/primary-503", 34, ",", 34, "context_length", 34, ":128000},",
db "{", 34, "id", 34, ":", 34, "text-embedding-3-small", 34, ",", 34, "context_length", 34, ":8192}",
db "]}", 0
s_body_400_sopts:
db "{", 34, "error", 34, ":{", 34, "message", 34, ":", 34, "Unknown parameter: stream_options", 34, "}}", 0
s_body_400_reas:
db "{", 34, "error", 34, ":{", 34, "message", 34, ":", 34, "Unsupported parameter: reasoning_effort", 34, "}}", 0
s_body_503:
db "{", 34, "error", 34, ":{", 34, "message", 34, ":", 34, "upstream overloaded", 34, "}}", 0
s_body_chat_ok:
db "{", 34, "id", 34, ":", 34, "cmpl-stub-1", 34, ",", 34, "object", 34, ":", 34, "chat.completion", 34, ",", 34, "choices", 34, ":[{", 34, "index", 34, ":0,", 34, "message", 34, ":{", 34, "role", 34, ":", 34, "assistant", 34, ",", 34, "content", 34, ":", 34, "ok", 34, "},", 34, "finish_reason", 34, ":", 34, "stop", 34, "}],", 34, "usage", 34, ":{", 34, "prompt_tokens", 34, ":5,", 34, "completion_tokens", 34, ":2,", 34, "total_tokens", 34, ":7}}", 0
s_resp_sse_ok:
db "HTTP/1.1 200 OK", 13, 10
db "Content-Type: text/event-stream; charset=utf-8", 13, 10
db "Connection: close", 13, 10, 13, 10
db "data: {", 34, "id", 34, ":", 34, "cmpl-stub-1", 34, ",", 34, "object", 34, ":", 34, "chat.completion.chunk", 34, ",", 34, "choices", 34, ":[{", 34, "index", 34, ":0,", 34, "delta", 34, ":{", 34, "role", 34, ":", 34, "assistant", 34, ",", 34, "content", 34, ":", 34, "ok", 34, "},", 34, "finish_reason", 34, ":null}]}", 10, 10
db "data: {", 34, "id", 34, ":", 34, "cmpl-stub-1", 34, ",", 34, "object", 34, ":", 34, "chat.completion.chunk", 34, ",", 34, "choices", 34, ":[{", 34, "index", 34, ":0,", 34, "delta", 34, ":{},", 34, "finish_reason", 34, ":", 34, "stop", 34, "}]}", 10, 10
db "data: [DONE]", 10, 10, 0
s_fmt_http_json:
db "HTTP/1.1 %d %s", 13, 10
db "Content-Type: application/json", 13, 10
db "Content-Length: %zu", 13, 10
db "Connection: close", 13, 10, 13, 10, 0
s_ok: db "OK", 0
s_bad_req: db "Bad Request", 0
s_srv_unavail: db "Service Unavailable", 0
s_hdr_end: db 13, 10, 13, 10, 0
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
; void send_exact(int fd, const void *buf, size_t len)
send_exact:
push rbx
push r12
push r13
mov ebx, edi
mov r12, rsi
mov r13, rdx
.loop:
test r13, r13
jz .done
mov edi, ebx
mov rsi, r12
mov rdx, r13
xor ecx, ecx
call send wrt ..plt
test rax, rax
js .chk_e
jz .done
add r12, rax
sub r13, rax
jmp .loop
.chk_e:
call __errno_location wrt ..plt
cmp dword [rax], 4
je .loop
.done:
pop r13
pop r12
pop rbx
ret
; void send_json_str(int fd, int status, const char *reason, const char *body)
send_json_str:
push rbx
push rbp
push r12
push r13
push r14
sub rsp, 528
; P=5(40)+F=520+8=568 -> aligned!
mov ebx, edi
mov ebp, esi
mov r12, rdx
mov r13, rcx
mov rdi, rcx
call strlen wrt ..plt
mov r14, rax
lea rdi, [rsp]
mov esi, 512
lea rdx, [rel s_fmt_http_json]
mov ecx, ebp
mov r8, r12
mov r9, r14
xor eax, eax
call snprintf wrt ..plt
mov edi, ebx
lea rsi, [rsp]
mov rdx, rax
call send_exact
mov edi, ebx
mov rsi, r13
mov rdx, r14
call send_exact
add rsp, 528
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; void handle_conn(int fd, const char *log_path)
handle_conn:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 616
; P=6(48)+F=616+8=672 -> aligned!
; [0..23]=req_sb, [24..55]=arena, [56..567]=rx_buf, [568]=clen, [576]=hdr_end_off, [584]=parsed_body, [592]=fd, [600]=log_path
mov [rsp+592], edi
mov [rsp+600], rsi
mov rdi, rsp
mov esi, 4096
call sb_init
lea rdi, [rsp+24]
call arena_init
mov qword [rsp+568], 0
mov qword [rsp+576], 0
.rd_hdr:
mov edi, [rsp+592]
lea rsi, [rsp+56]
mov edx, 512
xor ecx, ecx
call recv wrt ..plt
test rax, rax
js .rd_e
jz .cleanup
mov rdx, rax
mov rdi, rsp
lea rsi, [rsp+56]
call sb_append
mov rdi, [rsp+SB_DATA]
lea rsi, [rel s_hdr_end]
call strstr wrt ..plt
test rax, rax
jz .rd_hdr
sub rax, [rsp+SB_DATA]
add rax, 4
mov [rsp+576], rax
jmp .parse_cl
.rd_e:
call __errno_location wrt ..plt
cmp dword [rax], 4
je .rd_hdr
jmp .cleanup
.parse_cl:
; null terminate headers copy temporarily? find "Content-Length:" in [rsp+SB_DATA] before body!
mov r12, [rsp+SB_DATA]
xor r13d, r13d
.cl_scan:
cmp r13, [rsp+576]
jae .rd_body
lea rdi, [r12+r13]
lea rsi, [rel s_hdr_cl]
call cstr_starts_with
test eax, eax
jz .cl_ci_chk
.cl_found:
lea r14, [r12+r13+15]
.cl_ws:
cmp byte [r14], ' '
je .cl_winc
cmp byte [r14], 9
jne .cl_num
.cl_winc:
inc r14
jmp .cl_ws
.cl_num:
xor eax, eax
.cl_d:
movzx ecx, byte [r14]
cmp cl, '0'
jb .cl_done
cmp cl, '9'
ja .cl_done
imul rax, 10
sub cl, '0'
movzx ecx, cl
add rax, rcx
inc r14
jmp .cl_d
.cl_done:
mov [rsp+568], rax
jmp .rd_body
.cl_ci_chk:
lea rdi, [r12+r13]
lea rsi, [rel s_hdr_cl]
; simple line advance via cstr_contains? just check first char 'C'/'c' then cstr_contains_ci line!
mov al, [rdi]
or al, 32
cmp al, 'c'
jne .cl_next
mov rdi, r12
add rdi, r13
; compare up to 15 chars case-insensitive using stack scratch [rsp+608]
mov [rsp+608], rbx
xor ebx, ebx
.ci15:
cmp rbx, 15
je .ci15_hit
mov al, [rdi+rbx]
mov cl, [rsi+rbx]
or al, 32
or cl, 32
cmp al, cl
jne .ci15_no
inc rbx
jmp .ci15
.ci15_hit:
mov rbx, [rsp+608]
jmp .cl_found
.ci15_no:
mov rbx, [rsp+608]
.cl_next:
inc r13
jmp .cl_scan
.rd_body:
mov r14, [rsp+576]
add r14, [rsp+568]
.rb_l:
cmp [rsp+SB_LEN], r14
jae .dispatch
mov edi, [rsp+592]
lea rsi, [rsp+56]
mov edx, 512
xor ecx, ecx
call recv wrt ..plt
test rax, rax
js .rb_e
jz .dispatch
mov rdx, rax
mov rdi, rsp
lea rsi, [rsp+56]
call sb_append
jmp .rb_l
.rb_e:
call __errno_location wrt ..plt
cmp dword [rax], 4
je .rb_l
jmp .cleanup
.dispatch:
mov r12, [rsp+SB_DATA]
mov rdi, r12
lea rsi, [rel s_get_health]
call cstr_starts_with
test eax, eax
jz .chk_m
mov edi, [rsp+592]
lea rsi, [rel s_resp_health]
mov rdx, 99
call send_exact
jmp .cleanup
.chk_m:
mov rdi, r12
lea rsi, [rel s_get_models]
call cstr_starts_with
test eax, eax
jz .chk_chat
mov edi, [rsp+592]
mov esi, 200
lea rdx, [rel s_ok]
lea rcx, [rel s_body_models]
call send_json_str
jmp .cleanup
.chk_chat:
mov rdi, r12
lea rsi, [rel s_post_chat]
call cstr_starts_with
test eax, eax
jz .send_404
; body = r12 + [rsp+576], len = [rsp+568]
mov r14, [rsp+576]
add r14, r12
mov r15, [rsp+568]
; append single-line body to --log if provided
mov rdi, [rsp+600]
test rdi, rdi
jz .parse_chat
mov esi, O_WRONLY | O_CREAT | O_APPEND
mov edx, 0x1A4
call open wrt ..plt
test eax, eax
js .parse_chat
mov ebx, eax
mov rdi, rbx
mov rsi, r14
mov rdx, r15
call send_log_line
mov edi, ebx
call close wrt ..plt
.parse_chat:
lea rdi, [rsp+24]
mov rsi, r14
mov rdx, r15
call json_parse
test rax, rax
jz .chat_ok
cmp qword [rax+JVAL_TYPE], J_OBJ
jne .chat_ok
mov [rsp+584], rax
mov rdi, rax
lea rsi, [rel k_model]
lea rdx, [rel s_empty]
call json_obj_get_str
mov rdi, rax
lea rsi, [rel m_primary_503]
call strcmp wrt ..plt
test eax, eax
jnz .chk_sopts
mov edi, [rsp+592]
mov esi, 503
lea rdx, [rel s_srv_unavail]
lea rcx, [rel s_body_503]
call send_json_str
jmp .cleanup
.chk_sopts:
mov rdi, [rsp+584]
lea rsi, [rel k_stream_opts]
call json_obj_get
test rax, rax
jz .chk_reas
mov edi, [rsp+592]
mov esi, 400
lea rdx, [rel s_bad_req]
lea rcx, [rel s_body_400_sopts]
call send_json_str
jmp .cleanup
.chk_reas:
mov rdi, [rsp+584]
lea rsi, [rel k_reas_eff]
call json_obj_get
test rax, rax
jz .chk_stream
mov edi, [rsp+592]
mov esi, 400
lea rdx, [rel s_bad_req]
lea rcx, [rel s_body_400_reas]
call send_json_str
jmp .cleanup
.chk_stream:
mov rdi, [rsp+584]
lea rsi, [rel k_stream]
xor edx, edx
call json_obj_get_bool
test eax, eax
jz .chat_ok
lea rdi, [rel s_resp_sse_ok]
call strlen wrt ..plt
mov edi, [rsp+592]
lea rsi, [rel s_resp_sse_ok]
mov rdx, rax
call send_exact
jmp .cleanup
.chat_ok:
mov edi, [rsp+592]
mov esi, 200
lea rdx, [rel s_ok]
lea rcx, [rel s_body_chat_ok]
call send_json_str
jmp .cleanup
.send_404:
mov edi, [rsp+592]
lea rsi, [rel s_resp_404]
mov rdx, 118
call send_exact
.cleanup:
lea rdi, [rsp+24]
call arena_destroy
mov rdi, rsp
call sb_free
mov edi, [rsp+592]
call closesocket_fd
add rsp, 616
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; void send_log_line(int fd, const char *buf, size_t len) -> replaces newlines with spaces
send_log_line:
push rbx
push rbp
push r12
push r13
sub rsp, 8
mov ebx, edi
mov r12, rsi
mov r13, rdx
mov rdi, rdx
add rdi, 2
call malloc wrt ..plt
test rax, rax
jz .done
mov rbp, rax
xor ecx, ecx
.cp:
cmp rcx, r13
jae .fin
mov al, [r12+rcx]
cmp al, 10
je .sp
cmp al, 13
jne .st
.sp:
mov al, ' '
.st:
mov [rbp+rcx], al
inc rcx
jmp .cp
.fin:
mov byte [rbp+r13], 10
inc r13
xor r12d, r12d
.wr:
cmp r12, r13
jae .fr
mov edi, ebx
lea rsi, [rbp+r12]
mov rdx, r13
sub rdx, r12
call write wrt ..plt
test rax, rax
jle .fr
add r12, rax
jmp .wr
.fr:
mov rdi, rbp
call free wrt ..plt
.done:
add rsp, 8
pop r13
pop r12
pop rbp
pop rbx
ret
main:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 56
; [0..15]=sockaddr_in, [16..19]=addrlen, [20..23]=opt, [24]=port_req, [32]=log_path, [40]=lfd
mov ebx, edi
mov r12, rsi
mov qword [rsp+24], 0
mov qword [rsp+32], 0
mov r13d, 1
.arg_l:
cmp r13d, ebx
jge .args_done
mov r14, [r12+r13*8]
lea ecx, [r13d+1]
cmp ecx, ebx
jge .arg_done_n
mov r15, [r12+rcx*8]
mov rdi, r14
lea rsi, [rel s_f_log]
call strcmp wrt ..plt
test eax, eax
jnz .chk_p
mov [rsp+32], r15
add r13d, 2
jmp .arg_l
.chk_p:
mov rdi, r14
lea rsi, [rel s_f_port]
call strcmp wrt ..plt
test eax, eax
jnz .arg_done_n
mov rdi, r15
lea rsi, [rsp+24]
call parse_i64_strict
add r13d, 2
jmp .arg_l
.arg_done_n:
inc r13d
jmp .arg_l
.args_done:
mov edi, AF_INET
mov esi, SOCK_STREAM
xor edx, edx
call socket wrt ..plt
test eax, eax
js .err
mov [rsp+40], eax
mov dword [rsp+20], 1
mov edi, eax
mov esi, SOL_SOCKET
mov edx, SO_REUSEADDR
lea rcx, [rsp+20]
mov r8d, 4
call setsockopt wrt ..plt
lea rdi, [rsp]
xor esi, esi
mov edx, 16
call memset wrt ..plt
mov word [rsp], AF_INET
mov edi, [rsp+24]
call htons wrt ..plt
mov [rsp+2], ax
mov edi, AF_INET
lea rsi, [rel s_loopback]
lea rdx, [rsp+4]
call inet_pton wrt ..plt
mov edi, [rsp+40]
lea rsi, [rsp]
mov edx, 16
call bind wrt ..plt
test eax, eax
js .err_c
mov dword [rsp+16], 16
mov edi, [rsp+40]
lea rsi, [rsp]
lea rdx, [rsp+16]
call getsockname wrt ..plt
mov edi, [rsp+40]
mov esi, 64
call listen wrt ..plt
test eax, eax
js .err_c
movzx edi, word [rsp+2]
call ntohs wrt ..plt
mov edi, STDOUT_FD
lea rsi, [rel s_fmt_port]
mov edx, eax
xor eax, eax
call dprintf wrt ..plt
.acc:
mov edi, [rsp+40]
xor esi, esi
xor edx, edx
call accept wrt ..plt
test eax, eax
js .acc_e
mov edi, eax
mov rsi, [rsp+32]
call handle_conn
jmp .acc
.acc_e:
call __errno_location wrt ..plt
cmp dword [rax], 4
je .acc
xor eax, eax
jmp .done
.err_c:
mov edi, [rsp+40]
call closesocket_fd
.err:
mov eax, 1
.done:
add rsp, 56
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret