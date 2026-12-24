bits 64
default rel
global sha256_hex
section .rodata
align 4
sha256_k:
dd 0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5
dd 0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174
dd 0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da
dd 0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967
dd 0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85
dd 0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070
dd 0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3
dd 0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2
sha256_init_h:
dd 0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19
hex_digits:
db "0123456789abcdef"
section .text
; void sha256_transform(uint32_t state[8], const uint8_t block[64])
sha256_transform:
push rbx
push rbp
push r12
push r13
push r14
push r15
sub rsp, 296
mov [rsp+288], rdi
xor ecx, ecx
.load_w:
mov eax, [rsi+rcx*4]
bswap eax
mov [rsp+rcx*4], eax
inc ecx
cmp ecx, 16
jl .load_w
.expand_w:
mov eax, [rsp+rcx*4-8]
mov edx, eax
ror edx, 17
mov r8d, eax
ror r8d, 19
xor edx, r8d
shr eax, 10
xor eax, edx
add eax, [rsp+rcx*4-28]
mov edx, [rsp+rcx*4-60]
mov r8d, edx
ror r8d, 7
mov r9d, edx
ror r9d, 18
xor r8d, r9d
shr edx, 3
xor edx, r8d
add eax, edx
add eax, [rsp+rcx*4-64]
mov [rsp+rcx*4], eax
inc ecx
cmp ecx, 64
jl .expand_w
mov rdi, [rsp+288]
mov r8d, [rdi]
mov r9d, [rdi+4]
mov r10d, [rdi+8]
mov r11d, [rdi+12]
mov r12d, [rdi+16]
mov r13d, [rdi+20]
mov r14d, [rdi+24]
mov r15d, [rdi+28]
lea rbp, [rel sha256_k]
xor ecx, ecx
.round_loop:
mov eax, r12d
ror eax, 6
mov edx, r12d
ror edx, 11
xor eax, edx
mov edx, r12d
ror edx, 25
xor eax, edx
mov edx, r13d
xor edx, r14d
and edx, r12d
xor edx, r14d
add eax, edx
add eax, r15d
add eax, [rbp+rcx*4]
add eax, [rsp+rcx*4]
mov ebx, r8d
ror ebx, 2
mov edx, r8d
ror edx, 13
xor ebx, edx
mov edx, r8d
ror edx, 22
xor ebx, edx
mov edx, r8d
and edx, r9d
mov esi, r8d
xor esi, r9d
and esi, r10d
xor edx, esi
add ebx, edx
mov r15d, r14d
mov r14d, r13d
mov r13d, r12d
lea r12d, [r11d+eax]
mov r11d, r10d
mov r10d, r9d
mov r9d, r8d
lea r8d, [eax+ebx]
inc ecx
cmp ecx, 64
jl .round_loop
mov rdi, [rsp+288]
add [rdi], r8d
add [rdi+4], r9d
add [rdi+8], r10d
add [rdi+12], r11d
add [rdi+16], r12d
add [rdi+20], r13d
add [rdi+24], r14d
add [rdi+28], r15d
add rsp, 296
pop r15
pop r14
pop r13
pop r12
pop rbp
pop rbx
ret
; void sha256_hex(const uint8_t *data, size_t len, char *out_hex_65)
sha256_hex:
push rbx
push r12
push r13
push r14
push r15
sub rsp, 112
mov r12, rdi
mov r13, rsi
mov r14, rdx
lea rsi, [rel sha256_init_h]
lea rdi, [rsp]
mov ecx, 8
.copy_h:
mov eax, [rsi+rcx*4-4]
mov [rdi+rcx*4-4], eax
dec ecx
jnz .copy_h
mov r15, r13
.full_blocks:
cmp r15, 64
jb .last_blocks
lea rdi, [rsp]
mov rsi, r12
call sha256_transform
add r12, 64
sub r15, 64
jmp .full_blocks
.last_blocks:
lea rdi, [rsp+32]
xor eax, eax
mov ecx, 8
.zero_blk:
mov qword [rdi+rcx*8-8], 0
dec ecx
jnz .zero_blk
xor ecx, ecx
.copy_rem:
cmp rcx, r15
jae .add_pad
mov al, [r12+rcx]
mov [rsp+32+rcx], al
inc rcx
jmp .copy_rem
.add_pad:
mov byte [rsp+32+r15], 0x80
cmp r15, 56
jb .write_len
lea rdi, [rsp]
lea rsi, [rsp+32]
call sha256_transform
lea rdi, [rsp+32]
mov ecx, 8
.zero_blk2:
mov qword [rdi+rcx*8-8], 0
dec ecx
jnz .zero_blk2
.write_len:
mov rax, r13
shl rax, 3
bswap rax
mov [rsp+32+56], rax
lea rdi, [rsp]
lea rsi, [rsp+32]
call sha256_transform
lea rsi, [rel hex_digits]
xor ecx, ecx
.fmt_loop:
mov eax, [rsp+rcx*4]
mov r8d, 7
.nibble:
mov edx, eax
and edx, 0x0f
mov bl, [rsi+rdx]
lea r9, [rcx*8+r8]
mov [r14+r9], bl
shr eax, 4
dec r8d
jns .nibble
inc ecx
cmp ecx, 8
jl .fmt_loop
mov byte [r14+64], 0
add rsp, 112
pop r15
pop r14
pop r13
pop r12
pop rbx
ret