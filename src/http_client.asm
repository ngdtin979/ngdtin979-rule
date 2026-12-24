bits 64
default rel
%include "src/abi.inc"
extern curl_global_init
extern curl_share_init
extern curl_share_setopt
extern curl_easy_init
extern curl_easy_setopt
extern curl_easy_perform
extern curl_easy_getinfo
extern curl_easy_cleanup
extern curl_slist_append
extern curl_slist_free_all
extern pthread_mutex_init
extern pthread_mutex_lock
extern pthread_mutex_unlock
extern sb_append
extern cstr_eq
global http_global_init
global http_request_sync
global http_stream_post
section .rodata
s_method_get: db "GET", 0
s_method_post: db "POST", 0
s_identity: db "identity", 0
s_hdr_no_expect: db "Expect:", 0
section .bss
align 8
g_http_inited: resd 1
g_curl_share: resq 1
g_share_mutexes: resb (8 * PTHREAD_MUTEX_SIZE)
section .text
; void curl_share_lock_cb(CURL *handle, int data, int access, void *userptr)
curl_share_lock_cb:
sub rsp, 8
cmp esi, 7
ja .done
lea rdi, [rel g_share_mutexes]
imul eax, esi, PTHREAD_MUTEX_SIZE
add rdi, rax
call pthread_mutex_lock wrt ..plt
.done:
add rsp, 8
ret
; void curl_share_unlock_cb(CURL *handle, int data, void *userptr)
curl_share_unlock_cb:
sub rsp, 8
cmp esi, 7
ja .done
lea rdi, [rel g_share_mutexes]
imul eax, esi, PTHREAD_MUTEX_SIZE
add rdi, rax
call pthread_mutex_unlock wrt ..plt
.done:
add rsp, 8
ret
; int http_global_init(void)
http_global_init:
push rbx
cmp dword [rel g_http_inited], 0
jne .done
xor ebx, ebx
.init_mut:
cmp ebx, 8
jae .do_curl
lea rdi, [rel g_share_mutexes]
imul eax, ebx, PTHREAD_MUTEX_SIZE
add rdi, rax
xor esi, esi
call pthread_mutex_init wrt ..plt
inc ebx
jmp .init_mut
.do_curl:
mov edi, CURL_GLOBAL_DEFAULT
call curl_global_init wrt ..plt
test eax, eax
jnz .fail_init
mov dword [rel g_http_inited], 1
call curl_share_init wrt ..plt
mov [rel g_curl_share], rax
test rax, rax
jz .done
mov rbx, rax
mov rdi, rbx
mov esi, CURLSHOPT_LOCKFUNC
lea rdx, [rel curl_share_lock_cb]
xor eax, eax
call curl_share_setopt wrt ..plt
mov rdi, rbx
mov esi, CURLSHOPT_UNLOCKFUNC
lea rdx, [rel curl_share_unlock_cb]
xor eax, eax
call curl_share_setopt wrt ..plt
mov rdi, rbx
mov esi, CURLSHOPT_SHARE
mov edx, CURL_LOCK_DATA_DNS
xor eax, eax
call curl_share_setopt wrt ..plt
mov rdi, rbx
mov esi, CURLSHOPT_SHARE
mov edx, CURL_LOCK_DATA_SSL_SESSION
xor eax, eax
call curl_share_setopt wrt ..plt
mov rdi, rbx
mov esi, CURLSHOPT_SHARE
mov edx, CURL_LOCK_DATA_CONNECT
xor eax, eax
call curl_share_setopt wrt ..plt
.done:
mov eax, 1
pop rbx
ret
.fail_init:
xor eax, eax
pop rbx
ret
; size_t sb_curl_write_cb(char *ptr, size_t size, size_t nmemb, void *userdata)
sb_curl_write_cb:
push rbx
push r12
sub rsp, 8
mov rbx, rsi
imul rbx, rdx
test rcx, rcx
jz .fail
mov r12, rdi
mov rdi, rcx
mov rsi, r12
mov rdx, rbx
call sb_append
test eax, eax
jz .fail
mov rax, rbx
jmp .done
.fail:
xor eax, eax
.done:
add rsp, 8
pop r12
pop rbx
ret
; internal helper: configure common curl options + slist
; curl_setup_common(CURL *eh, url, headers_arr, header_cnt, timeout_sec, is_stream) -> slist*
curl_setup_common:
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
mov rbp, r8
mov r15d, r9d
mov rdi, rbx
mov esi, CURLOPT_SHARE
mov rdx, [rel g_curl_share]
xor eax, eax
call curl_easy_setopt wrt ..plt
mov rdi, rbx
mov esi, CURLOPT_URL
mov rdx, r12
xor eax, eax
call curl_easy_setopt wrt ..plt
mov rdi, rbx
mov esi, CURLOPT_NOSIGNAL
mov edx, 1
xor eax, eax
call curl_easy_setopt wrt ..plt
mov rdi, rbx
mov esi, CURLOPT_FOLLOWLOCATION
xor edx, edx
test r15d, r15d
jnz .fl_set
mov edx, 1
.fl_set:
xor eax, eax
call curl_easy_setopt wrt ..plt
mov rdi, rbx
mov esi, CURLOPT_TCP_KEEPALIVE
mov edx, 1
xor eax, eax
call curl_easy_setopt wrt ..plt
mov rdi, rbx
mov esi, CURLOPT_HTTP_VERSION
mov edx, CURL_HTTP_VERSION_1_1
xor eax, eax
call curl_easy_setopt wrt ..plt
mov rdi, rbx
mov esi, CURLOPT_MAXCONNECTS
mov edx, PROXY_POOL_LIMIT
xor eax, eax
call curl_easy_setopt wrt ..plt
mov rdi, rbx
mov esi, CURLOPT_ACCEPT_ENCODING
lea rdx, [rel s_identity]
xor eax, eax
call curl_easy_setopt wrt ..plt
mov rdi, rbx
mov esi, CURLOPT_CONNECTTIMEOUT
mov edx, 15
cmp rbp, 15
jae .ct_ok
test rbp, rbp
jle .ct_ok
mov edx, ebp
.ct_ok:
xor eax, eax
call curl_easy_setopt wrt ..plt
test r15d, r15d
jnz .stream_to
mov rdi, rbx
mov esi, CURLOPT_TIMEOUT
mov rdx, rbp
xor eax, eax
call curl_easy_setopt wrt ..plt
jmp .to_done
.stream_to:
mov rdi, rbx
mov esi, CURLOPT_TIMEOUT
xor edx, edx
xor eax, eax
call curl_easy_setopt wrt ..plt
test rbp, rbp
jle .to_done
mov rdi, rbx
mov esi, CURLOPT_LOW_SPEED_LIMIT
mov edx, 1
xor eax, eax
call curl_easy_setopt wrt ..plt
mov rdi, rbx
mov esi, CURLOPT_LOW_SPEED_TIME
mov rdx, rbp
xor eax, eax
call curl_easy_setopt wrt ..plt
.to_done:
xor r15d, r15d
xor r12d, r12d
test r13, r13
jz .slist_exp
.hdr_loop:
cmp r12, r14
jae .slist_exp
mov rsi, [r13+r12*8]
test rsi, rsi
jz .hdr_next
mov rdi, r15
call curl_slist_append wrt ..plt
test rax, rax
jz .slist_oom
mov r15, rax
.hdr_next:
inc r12
jmp .hdr_loop
.slist_exp:
mov rdi, r15
lea rsi, [rel s_hdr_no_expect]
call curl_slist_append wrt ..plt
test rax, rax
jz .slist_oom
mov r15, rax
mov r12, r15
test r12, r12
jz .ret
mov rdi, rbx
mov esi, CURLOPT_HTTPHEADER
mov rdx, r12
xor eax, eax
call curl_easy_setopt wrt ..plt
.ret:
mov rax, r12
add rsp, 8
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
.slist_oom:
test r15, r15
jz .ret_null_slist
mov rdi, r15
call curl_slist_free_all wrt ..plt
.ret_null_slist:
xor eax, eax
add rsp, 8
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; int http_request_sync(method, url, headers_arr, header_cnt, body, body_len, timeout_sec, out_status, out_retry_after, out_body_sb)
; args: rdi=method, rsi=url, rdx=headers_arr, rcx=header_cnt, r8=body, r9=body_len, [rsp+8]=timeout_sec, [rsp+16]=out_status, [rsp+24]=out_retry_after, [rsp+32]=out_body_sb
http_request_sync:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 40
; stack args before 6 pushes + 40 = +88 bytes -> [rsp+96]=timeout, [rsp+104]=out_status, [rsp+112]=out_retry_after, [rsp+120]=out_body_sb
mov [rsp], rdi
mov r12, rsi
mov r13, rdx
mov r14, rcx
mov [rsp+8], r8
mov [rsp+16], r9
call curl_easy_init wrt ..plt
test rax, rax
jz .fail_no_curl
mov rbx, rax
mov rdi, rbx
mov rsi, r12
mov rdx, r13
mov rcx, r14
mov r8, [rsp+96]
xor r9d, r9d
call curl_setup_common
mov r15, rax
test r15, r15
jz .free_eh_oom
mov rdi, [rsp]
test rdi, rdi
jz .set_cb
lea rsi, [rel s_method_post]
call cstr_eq
test eax, eax
jnz .do_post
mov rdi, [rsp]
lea rsi, [rel s_method_get]
call cstr_eq
test eax, eax
jnz .set_cb
mov rdi, rbx
mov esi, CURLOPT_CUSTOMREQUEST
mov rdx, [rsp]
xor eax, eax
call curl_easy_setopt wrt ..plt
jmp .set_cb
.do_post:
mov rdi, rbx
mov esi, CURLOPT_POST
mov edx, 1
xor eax, eax
call curl_easy_setopt wrt ..plt
mov rdi, rbx
mov esi, CURLOPT_POSTFIELDS
mov rdx, [rsp+8]
test rdx, rdx
jnz .pf_ok
lea rdx, [rel s_identity+8]
.pf_ok:
xor eax, eax
call curl_easy_setopt wrt ..plt
mov rdi, rbx
mov esi, CURLOPT_POSTFIELDSIZE_LARGE
mov rdx, [rsp+16]
xor eax, eax
call curl_easy_setopt wrt ..plt
.set_cb:
mov rdi, rbx
mov esi, CURLOPT_WRITEFUNCTION
lea rdx, [rel sb_curl_write_cb]
xor eax, eax
call curl_easy_setopt wrt ..plt
mov rdi, rbx
mov esi, CURLOPT_WRITEDATA
mov rdx, [rsp+120]
xor eax, eax
call curl_easy_setopt wrt ..plt
mov rdi, rbx
call curl_easy_perform wrt ..plt
mov ebp, eax
mov qword [rsp+24], 0
mov qword [rsp+32], 0
mov rdi, rbx
mov esi, CURLINFO_RESPONSE_CODE
lea rdx, [rsp+24]
xor eax, eax
call curl_easy_getinfo wrt ..plt
mov rdi, rbx
mov esi, CURLINFO_RETRY_AFTER
lea rdx, [rsp+32]
xor eax, eax
call curl_easy_getinfo wrt ..plt
mov rcx, [rsp+104]
test rcx, rcx
jz .skip_st
mov rax, [rsp+24]
mov [rcx], rax
.skip_st:
mov rcx, [rsp+112]
test rcx, rcx
jz .cleanup
mov rax, [rsp+32]
mov [rcx], rax
.cleanup:
test r15, r15
jz .free_eh
mov rdi, r15
call curl_slist_free_all wrt ..plt
.free_eh:
mov rdi, rbx
call curl_easy_cleanup wrt ..plt
mov eax, ebp
jmp .done
.free_eh_oom:
mov rdi, rbx
call curl_easy_cleanup wrt ..plt
.fail_no_curl:
mov eax, -1
.done:
add rsp, 40
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; int http_stream_post(url, headers_arr, header_cnt, body, body_len, timeout_sec, stream_ctx, write_cb, header_cb, out_status, out_retry_after)
; args: rdi=url, rsi=headers_arr, rdx=header_cnt, rcx=body, r8=body_len, r9=timeout_sec
; stack: [0]=stream_ctx, [8]=write_cb, [16]=header_cb, [24]=out_status, [32]=out_retry_after (+96 after 6 pushes + 40)
http_stream_post:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 40
mov [rsp], rdi
mov r12, rsi
mov r13, rdx
mov [rsp+8], rcx
mov [rsp+16], r8
mov r14, r9
call curl_easy_init wrt ..plt
test rax, rax
jz .fail
mov rbx, rax
mov rdi, rbx
mov rsi, [rsp]
mov rdx, r12
mov rcx, r13
mov r8, r14
mov r9d, 1
call curl_setup_common
mov r15, rax
test r15, r15
jz .free_eh_oom_s
mov rdi, rbx
mov esi, CURLOPT_POST
mov edx, 1
xor eax, eax
call curl_easy_setopt wrt ..plt
mov rdi, rbx
mov esi, CURLOPT_POSTFIELDS
mov rdx, [rsp+8]
test rdx, rdx
jnz .pf_ok
lea rdx, [rel s_identity+8]
.pf_ok:
xor eax, eax
call curl_easy_setopt wrt ..plt
mov rdi, rbx
mov esi, CURLOPT_POSTFIELDSIZE_LARGE
mov rdx, [rsp+16]
xor eax, eax
call curl_easy_setopt wrt ..plt
mov rdi, rbx
mov esi, CURLOPT_WRITEFUNCTION
mov rdx, [rsp+104]
xor eax, eax
call curl_easy_setopt wrt ..plt
mov rdi, rbx
mov esi, CURLOPT_WRITEDATA
mov rdx, [rsp+96]
xor eax, eax
call curl_easy_setopt wrt ..plt
mov rdx, [rsp+112]
test rdx, rdx
jz .no_hdr_cb
mov rdi, rbx
mov esi, CURLOPT_HEADERFUNCTION
xor eax, eax
call curl_easy_setopt wrt ..plt
mov rdi, rbx
mov esi, CURLOPT_HEADERDATA
mov rdx, [rsp+96]
xor eax, eax
call curl_easy_setopt wrt ..plt
.no_hdr_cb:
mov rdi, rbx
call curl_easy_perform wrt ..plt
mov ebp, eax
mov qword [rsp+24], 0
mov qword [rsp+32], 0
mov rdi, rbx
mov esi, CURLINFO_RESPONSE_CODE
lea rdx, [rsp+24]
xor eax, eax
call curl_easy_getinfo wrt ..plt
mov rdi, rbx
mov esi, CURLINFO_RETRY_AFTER
lea rdx, [rsp+32]
xor eax, eax
call curl_easy_getinfo wrt ..plt
mov rcx, [rsp+120]
test rcx, rcx
jz .skip_st
mov rax, [rsp+24]
mov [rcx], rax
.skip_st:
mov rcx, [rsp+128]
test rcx, rcx
jz .cleanup
mov rax, [rsp+32]
mov [rcx], rax
.cleanup:
test r15, r15
jz .free_eh
mov rdi, r15
call curl_slist_free_all wrt ..plt
.free_eh:
mov rdi, rbx
call curl_easy_cleanup wrt ..plt
mov eax, ebp
jmp .done
.free_eh_oom_s:
mov rdi, rbx
call curl_easy_cleanup wrt ..plt
.fail:
mov eax, -1
.done:
add rsp, 40
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret