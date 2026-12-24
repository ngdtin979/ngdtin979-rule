bits 64
default rel
%include "src/abi.inc"
extern __imp_WinHttpOpen
extern __imp_WinHttpCrackUrl
extern __imp_WinHttpConnect
extern __imp_WinHttpOpenRequest
extern __imp_WinHttpSetTimeouts
extern __imp_WinHttpAddRequestHeaders
extern __imp_WinHttpSendRequest
extern __imp_WinHttpReceiveResponse
extern __imp_WinHttpQueryHeaders
extern __imp_WinHttpQueryDataAvailable
extern __imp_WinHttpReadData
extern __imp_WinHttpCloseHandle
extern __imp_MultiByteToWideChar
extern __imp_WideCharToMultiByte
extern __imp_GetLastError
extern __imp_malloc
extern __imp_free
extern __imp_memset
extern snprintf
extern sb_append
extern parse_i64_strict
global http_global_init
global http_request_sync
global http_stream_post
%define WINHTTP_ACCESS_TYPE_AUTOMATIC_PROXY 4
%define WINHTTP_FLAG_SECURE 0x00800000
%define WINHTTP_ADDREQ_FLAG_ADD 0x20000000
%define WINHTTP_ADDREQ_FLAG_REPLACE 0x80000000
%define WINHTTP_QUERY_CONTENT_TYPE 1
%define WINHTTP_QUERY_STATUS_CODE 19
%define WINHTTP_QUERY_RETRY_AFTER 46
%define WINHTTP_QUERY_FLAG_NUMBER 0x20000000
%define INTERNET_SCHEME_HTTPS 2
section .bss
g_wh_session: resq 1
section .rodata
align 2
w_user_agent: dw 'a','g','y','-','p','r','o','x','y','/','2','.','0',0
w_crlf: dw 13, 10, 0
section .rodata
s_fmt_http_hdr: db "HTTP/1.1 %ld OK", 13, 10, 0
s_fmt_ct_hdr: db "Content-Type: %s", 13, 10, 0
s_empty: db 0
section .text
; int http_global_init(void)
http_global_init:
sub rsp, 56
cmp qword [rel g_wh_session], 0
jne .ok
lea rcx, [rel w_user_agent]
mov edx, WINHTTP_ACCESS_TYPE_AUTOMATIC_PROXY
xor r8d, r8d
xor r9d, r9d
mov qword [rsp+32], 0
call [rel __imp_WinHttpOpen]
test rax, rax
jz .fail
mov [rel g_wh_session], rax
.ok:
xor eax, eax
add rsp, 56
ret
.fail:
mov eax, 1
add rsp, 56
ret
; internal helper: open & send request via WinHTTP
; int wh_open_and_send(method, url, headers_arr, header_cnt, body, body_len, timeout_sec, out_hConn, out_hReq, out_status, out_ra)
; args: rdi=method, rsi=url, rdx=headers_arr, rcx=header_cnt, r8=body, r9=body_len
; caller stack: [0]=timeout_sec, [8]=out_hConn, [16]=out_hReq, [24]=out_status, [32]=out_ra
wh_open_and_send:
push rbx
push rbp
push r12
push r13
push r14
push r15
ALLOC_STACK 12744
; P=6(48)+F=12744+8=12800 -> aligned!
; [0..63]=outgoing args, [64..167]=URL_COMPONENTSW(104B), [168..175]=dwStatus, [176..183]=dwLen,
; [184..215]=hdr_num_buf(32B), [216]=hConn, [224]=hReq, [232]=method, [240]=url, [248]=hdrs_arr, [256]=hdr_cnt, [264]=body, [272]=body_len,
; [280..539]=schemeW(128W=256B -> 280..535), [536..1047]=hostW(256W=512B), [1048..5143]=pathW(2048W=4096B), [5144..7191]=extraW(1024W=2048B),
; [7192..9239]=urlW(1024W=2048B), [9240..9495]=methW(128W=256B), [9496..11543]=hdrW(1024W=2048B)
; caller stack args at [rsp+12800 + 0..32]: [12800]=timeout_sec, [12808]=out_hConn, [12816]=out_hReq, [12824]=out_status, [12832]=out_ra
mov [rsp+232], rdi
mov [rsp+240], rsi
mov [rsp+248], rdx
mov [rsp+256], rcx
mov [rsp+264], r8
mov [rsp+272], r9
mov qword [rsp+216], 0
mov qword [rsp+224], 0
cmp qword [rel g_wh_session], 0
jne .sess_ok
call http_global_init
test eax, eax
jnz .ret_err
.sess_ok:
; convert url -> urlW
lea rax, [rsp+7192]
mov [rsp+32], rax
mov dword [rsp+40], 1024
mov ecx, 65001
xor edx, edx
mov r8, [rsp+240]
mov r9d, -1
call [rel __imp_MultiByteToWideChar]
test eax, eax
jz .ret_err
; WinHttpCrackUrl(urlW, 0, 0, &uc)
lea rcx, [rsp+64]
xor edx, edx
mov r8d, 104
call [rel __imp_memset]
mov dword [rsp+64], 104
lea rax, [rsp+280]
mov [rsp+64+8], rax
mov dword [rsp+64+16], 128
lea rax, [rsp+536]
mov [rsp+64+24], rax
mov dword [rsp+64+32], 256
lea rax, [rsp+1048]
mov [rsp+64+72], rax
mov dword [rsp+64+80], 2048
lea rax, [rsp+5144]
mov [rsp+64+88], rax
mov dword [rsp+64+96], 1024
lea rcx, [rsp+7192]
xor edx, edx
xor r8d, r8d
lea r9, [rsp+64]
call [rel __imp_WinHttpCrackUrl]
test eax, eax
jz .ret_err
; concat extraW onto pathW if extraW non-empty
cmp word [rsp+5144], 0
je .path_ready
lea rax, [rsp+1048]
.pf_e:
cmp word [rax], 0
je .pf_c
add rax, 2
jmp .pf_e
.pf_c:
lea rcx, [rsp+5144]
.pe_c:
mov dx, [rcx]
mov [rax], dx
test dx, dx
jz .path_ready
add rax, 2
add rcx, 2
jmp .pe_c
.path_ready:
; convert method -> methW
lea rax, [rsp+9240]
mov [rsp+32], rax
mov dword [rsp+40], 128
mov ecx, 65001
xor edx, edx
mov r8, [rsp+232]
mov r9d, -1
call [rel __imp_MultiByteToWideChar]
; WinHttpConnect(g_wh_session, hostW, port, 0)
mov rcx, [rel g_wh_session]
lea rdx, [rsp+536]
movzx r8d, word [rsp+64+36]
xor r9d, r9d
call [rel __imp_WinHttpConnect]
test rax, rax
jz .ret_err
mov [rsp+216], rax
; flags = WINHTTP_FLAG_SECURE if nScheme == INTERNET_SCHEME_HTTPS
xor ebx, ebx
cmp dword [rsp+64+20], INTERNET_SCHEME_HTTPS
jne .open_req
mov ebx, WINHTTP_FLAG_SECURE
.open_req:
mov rcx, [rsp+216]
lea rdx, [rsp+9240]
lea r8, [rsp+1048]
xor r9d, r9d
mov qword [rsp+32], 0
mov qword [rsp+40], 0
mov [rsp+48], ebx
call [rel __imp_WinHttpOpenRequest]
test rax, rax
jz .close_conn_err
mov [rsp+224], rax
; timeouts
mov rax, [rsp+12800]
cmp rax, 0
jg .to_ok
mov eax, 30
.to_ok:
imul r9d, eax, 1000
mov rcx, [rsp+224]
mov edx, 15000
mov r8d, 15000
mov [rsp+32], r9d
call [rel __imp_WinHttpSetTimeouts]
; add headers
xor r12d, r12d
.hdr_l:
cmp r12, [rsp+256]
jae .send_req
mov rcx, [rsp+248]
mov r13, [rcx+r12*8]
test r13, r13
jz .hdr_n
mov qword [rsp+32], 0
mov dword [rsp+40], 0
mov ecx, 65001
xor edx, edx
mov r8, r13
mov r9d, -1
call [rel __imp_MultiByteToWideChar]
test eax, eax
jle .hdr_n
cmp eax, 1020
ja .hdr_dyn
lea rax, [rsp+9496]
mov [rsp+32], rax
mov dword [rsp+40], 1020
mov ecx, 65001
xor edx, edx
mov r8, r13
mov r9d, -1
call [rel __imp_MultiByteToWideChar]
test eax, eax
jle .hdr_n
mov rcx, [rsp+224]
lea rdx, [rsp+9496]
mov r8d, -1
mov r9d, WINHTTP_ADDREQ_FLAG_ADD | WINHTTP_ADDREQ_FLAG_REPLACE
call [rel __imp_WinHttpAddRequestHeaders]
jmp .hdr_n
.hdr_dyn:
mov r14d, eax
lea rcx, [rax*2+8]
call [rel __imp_malloc]
test rax, rax
jz .hdr_n
mov r15, rax
mov [rsp+32], r15
mov [rsp+40], r14d
mov ecx, 65001
xor edx, edx
mov r8, r13
mov r9d, -1
call [rel __imp_MultiByteToWideChar]
test eax, eax
jle .hdr_dyn_free
mov rcx, [rsp+224]
mov rdx, r15
mov r8d, -1
mov r9d, WINHTTP_ADDREQ_FLAG_ADD | WINHTTP_ADDREQ_FLAG_REPLACE
call [rel __imp_WinHttpAddRequestHeaders]
.hdr_dyn_free:
mov rcx, r15
call [rel __imp_free]
.hdr_n:
inc r12
jmp .hdr_l
.send_req:
mov rcx, [rsp+224]
xor edx, edx
xor r8d, r8d
mov r9, [rsp+264]
mov rax, [rsp+272]
mov [rsp+32], eax
mov [rsp+40], eax
mov qword [rsp+48], 0
call [rel __imp_WinHttpSendRequest]
test eax, eax
jz .wh_err
mov rcx, [rsp+224]
xor edx, edx
call [rel __imp_WinHttpReceiveResponse]
test eax, eax
jz .wh_err
; query status
mov dword [rsp+168], 0
mov dword [rsp+176], 4
mov rcx, [rsp+224]
mov edx, WINHTTP_QUERY_STATUS_CODE | WINHTTP_QUERY_FLAG_NUMBER
xor r8d, r8d
lea r9, [rsp+168]
lea rax, [rsp+176]
mov [rsp+32], rax
mov qword [rsp+40], 0
call [rel __imp_WinHttpQueryHeaders]
mov eax, [rsp+168]
mov rcx, [rsp+12824]
test rcx, rcx
jz .q_ra
mov [rcx], rax
.q_ra:
mov rcx, [rsp+12832]
test rcx, rcx
jz .ok_done
mov qword [rcx], 0
mov dword [rsp+184], 0
mov dword [rsp+176], 32
mov rcx, [rsp+224]
mov edx, WINHTTP_QUERY_RETRY_AFTER | WINHTTP_QUERY_FLAG_NUMBER
xor r8d, r8d
lea r9, [rsp+184]
lea rax, [rsp+176]
mov [rsp+32], rax
mov qword [rsp+40], 0
call [rel __imp_WinHttpQueryHeaders]
test eax, eax
jz .ok_done
mov eax, [rsp+184]
mov rcx, [rsp+12832]
mov [rcx], rax
.ok_done:
mov rax, [rsp+12808]
mov rcx, [rsp+216]
mov [rax], rcx
mov rax, [rsp+12816]
mov rcx, [rsp+224]
mov [rax], rcx
xor eax, eax
jmp .done
.wh_err:
call [rel __imp_GetLastError]
mov r12d, eax
mov rcx, [rsp+224]
call [rel __imp_WinHttpCloseHandle]
mov rcx, [rsp+216]
call [rel __imp_WinHttpCloseHandle]
cmp r12d, 12002
jne .ret_7
mov eax, 28
jmp .done
.close_conn_err:
mov rcx, [rsp+216]
call [rel __imp_WinHttpCloseHandle]
.ret_7:
mov eax, 7
jmp .done
.ret_err:
mov eax, 1
.done:
add rsp, 12744
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; int http_request_sync(method, url, headers_arr, header_cnt, body, body_len, timeout_sec, out_status, out_retry_after, out_body_sb)
http_request_sync:
push rbx
push rbp
push r12
push r13
push r14
push r15
ALLOC_STACK 16488
; P=6(48)+F=16488+8=16544 (% 16 == 0)
; [0..63]=outgoing, [64]=hConn, [72]=hReq, [80]=dwAvail, [84]=dwRead, [88..16471]=rx_buf(16384B)
; caller args at [rsp+16544]: [0]=timeout_sec, [8]=out_status, [16]=out_ra, [24]=out_body_sb
mov qword [rsp+64], 0
mov qword [rsp+72], 0
mov rax, [rsp+16544]
mov [rsp+0], rax
lea rax, [rsp+64]
mov [rsp+8], rax
lea rax, [rsp+72]
mov [rsp+16], rax
mov rax, [rsp+16544+8]
mov [rsp+24], rax
mov rax, [rsp+16544+16]
mov [rsp+32], rax
call wh_open_and_send
test eax, eax
jnz .done
mov rbx, [rsp+16544+24]
.read_l:
mov rcx, [rsp+72]
lea rdx, [rsp+80]
call [rel __imp_WinHttpQueryDataAvailable]
test eax, eax
jz .read_fail
mov eax, [rsp+80]
test eax, eax
jz .close_ok
cmp eax, 16384
jbe .rd_sz
mov eax, 16384
.rd_sz:
mov rcx, [rsp+72]
lea rdx, [rsp+88]
mov r8d, eax
lea r9, [rsp+84]
call [rel __imp_WinHttpReadData]
test eax, eax
jz .read_fail
mov edx, [rsp+84]
test edx, edx
jz .close_ok
mov rdi, rbx
lea rsi, [rsp+88]
call sb_append
test eax, eax
jz .oom_fail
jmp .read_l
.read_fail:
call [rel __imp_GetLastError]
mov r12d, eax
mov rcx, [rsp+72]
call [rel __imp_WinHttpCloseHandle]
mov rcx, [rsp+64]
call [rel __imp_WinHttpCloseHandle]
mov eax, 28
cmp r12d, 12002
je .done
mov eax, 56
jmp .done
.oom_fail:
mov rcx, [rsp+72]
call [rel __imp_WinHttpCloseHandle]
mov rcx, [rsp+64]
call [rel __imp_WinHttpCloseHandle]
mov eax, 23
jmp .done
.close_ok:
mov rcx, [rsp+72]
call [rel __imp_WinHttpCloseHandle]
mov rcx, [rsp+64]
call [rel __imp_WinHttpCloseHandle]
xor eax, eax
.done:
add rsp, 16488
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; int http_stream_post(url, headers_arr, header_cnt, body, body_len, timeout_sec, stream_ctx, write_cb, header_cb, out_status, out_retry_after)
http_stream_post:
push rbx
push rbp
push r12
push r13
push r14
push r15
ALLOC_STACK 17560
; P=6(48)+F=17560+8=17616 (% 16 == 0)
; [0..63]=outgoing, [64]=hConn, [72]=hReq, [80]=dwAvail, [84]=dwRead, [88..599]=hdrW(512B), [600..1111]=hdrA(512B), [1112..1143]=dwLen
; [1144..17527]=rx_buf(16384B)
; caller args at [rsp+17616]: [0]=stream_ctx, [8]=write_cb, [16]=header_cb, [24]=out_status, [32]=out_ra
; SysV incoming: rdi=url, rsi=hdrs, rdx=hcnt, rcx=body, r8=blen, r9=timeout
mov qword [rsp+64], 0
mov qword [rsp+72], 0
mov [rsp+0], r9
lea rax, [rsp+64]
mov [rsp+8], rax
lea rax, [rsp+72]
mov [rsp+16], rax
mov rax, [rsp+17616+24]
mov [rsp+24], rax
mov rax, [rsp+17616+32]
mov [rsp+32], rax
mov r9, r8
mov r8, rcx
mov rcx, rdx
mov rdx, rsi
mov rsi, rdi
lea rdi, [rel s_post_meth]
call wh_open_and_send
test eax, eax
jnz .done
; synthesize HTTP/1.1 <status> OK\r\n + Content-Type: ...\r\n to header_cb
mov r12, [rsp+17616+16]
test r12, r12
jz .stream_body
mov rax, [rsp+17616+24]
mov r8d, 200
test rax, rax
jz .fmt_st
mov r8d, [rax]
.fmt_st:
lea rdi, [rsp+600]
mov esi, 512
lea rdx, [rel s_fmt_http_hdr]
mov ecx, r8d
call snprintf
cmp eax, 0
jle .q_ct_hdr
cmp eax, 512
jl .hdr_len1_ok
mov eax, 511
.hdr_len1_ok:
lea rdi, [rsp+600]
mov rsi, 1
mov rdx, rax
mov rcx, [rsp+17616]
call r12
.q_ct_hdr:
; query WINHTTP_QUERY_CONTENT_TYPE
mov dword [rsp+1112], 510
mov rcx, [rsp+72]
mov edx, WINHTTP_QUERY_CONTENT_TYPE
xor r8d, r8d
lea r9, [rsp+88]
lea rax, [rsp+1112]
mov [rsp+32], rax
mov qword [rsp+40], 0
call [rel __imp_WinHttpQueryHeaders]
test eax, eax
jz .stream_body
lea rax, [rsp+600]
mov [rsp+32], rax
mov dword [rsp+40], 512
mov qword [rsp+48], 0
mov qword [rsp+56], 0
mov ecx, 65001
xor edx, edx
lea r8, [rsp+88]
mov r9d, -1
call [rel __imp_WideCharToMultiByte]
test eax, eax
jle .stream_body
lea rdi, [rsp+1144]
mov esi, 512
lea rdx, [rel s_fmt_ct_hdr]
lea rcx, [rsp+600]
call snprintf
cmp eax, 0
jle .stream_body
cmp eax, 512
jl .hdr_len2_ok
mov eax, 511
.hdr_len2_ok:
lea rdi, [rsp+1144]
mov rsi, 1
mov rdx, rax
mov rcx, [rsp+17616]
call r12
.stream_body:
mov r13, [rsp+17616+8]
.rd_loop:
mov rcx, [rsp+72]
lea rdx, [rsp+80]
call [rel __imp_WinHttpQueryDataAvailable]
test eax, eax
jz .stream_read_fail
mov eax, [rsp+80]
test eax, eax
jz .ok_close
cmp eax, 16384
jbe .sz_ok
mov eax, 16384
.sz_ok:
mov rcx, [rsp+72]
lea rdx, [rsp+1144]
mov r8d, eax
lea r9, [rsp+84]
call [rel __imp_WinHttpReadData]
test eax, eax
jz .stream_read_fail
mov r14d, [rsp+84]
test r14d, r14d
jz .ok_close
lea rdi, [rsp+1144]
mov esi, 1
mov edx, r14d
mov rcx, [rsp+17616]
call r13
cmp rax, r14
jne .cb_abort
jmp .rd_loop
.stream_read_fail:
call [rel __imp_GetLastError]
mov r12d, eax
mov rcx, [rsp+72]
call [rel __imp_WinHttpCloseHandle]
mov rcx, [rsp+64]
call [rel __imp_WinHttpCloseHandle]
mov eax, 28
cmp r12d, 12002
je .done
mov eax, 56
jmp .done
.cb_abort:
mov rcx, [rsp+72]
call [rel __imp_WinHttpCloseHandle]
mov rcx, [rsp+64]
call [rel __imp_WinHttpCloseHandle]
mov eax, 23
jmp .done
.ok_close:
mov rcx, [rsp+72]
call [rel __imp_WinHttpCloseHandle]
mov rcx, [rsp+64]
call [rel __imp_WinHttpCloseHandle]
xor eax, eax
.done:
add rsp, 17560
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
section .rodata
s_post_meth: db "POST", 0