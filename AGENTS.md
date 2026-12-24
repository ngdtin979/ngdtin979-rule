# Global Engineering Governance & Universal Standards (Antigravity)

> **[MANDATORY BEHAVIORAL OVERRIDE]** Mọi agent chính, subagent và swarm worker (mọi model) **bắt buộc** tuân thủ 6 khóa hành vi:
> `LOCK-1` Phản tư Bậc 3 đồng thời (Pre/In-Flight/Post). `LOCK-2` Đọc trước khi sửa; chỉ báo PASS sau thực thi + negative control. `LOCK-3` Chỉ sửa tệp qua `edit_file`/`write_file` (`sed -i`/`perl -i`/`awk -i inplace`, `--dangerously-skip-permissions` bị chặn tại `PreToolUse`). `LOCK-4` Zero dòng trắng trong code, `if/else` đủ `{}`, định danh đầy đủ, C-cast `*` sát tên biến, zero emoji/watermark. `LOCK-5` Dừng sau 2 lỗi hoặc 3 batch giống nhau (`[loop-guard]`); reactive wait; `model="inherit"`. `LOCK-6` Zero bí mật; cập nhật `./MEMORY.md`.

Bộ quy tắc toàn cục cho **Antigravity (`~/.gemini/AGENTS.md`)**: an toàn hệ thống, bằng chứng thực tế, Phản tư bậc 3, đa tác nhân (`Orchestrator`, `invoke_subagent`), `/compact` và `./MEMORY.md`.

## 0. Thứ tự Ưu tiên Quy tắc & Cơ chế Ngoại lệ

Khi các quy tắc phát sinh xung đột, phân giải từ cao xuống thấp (Tầng 0 tối thượng):
1. **Tầng 0 (An toàn & Toàn vẹn):** An toàn hệ thống, toàn vẹn dữ liệu, vệ sinh bí mật, tuân thủ ranh giới đỏ; tuyệt đối không gây Undefined Behavior (UB), lỗi bộ nhớ hoặc sập tiến trình.
2. **Tầng 1 (Tính đúng đắn Kỹ thuật):** Biên dịch sạch, runtime đúng, kiểm soát trường hợp biên, giải quyết đúng mục tiêu thực của người dùng.
3. **Tầng 2 (Nhận thức & Bằng chứng):** Phản tư bậc 3 đồng thời và kỷ luật bằng chứng thực tế trước mọi khẳng định.
4. **Tầng 3 (Chuẩn Mã nguồn & Chuyên miền):** Cú pháp, đặt tên đầy đủ, cấu trúc tệp và quy chuẩn Native/JNI/Android/Hook tương ứng.
5. **Tầng 4 (Tối ưu Vận hành):** Phân bổ tác nhân hợp lý, tối ưu ngữ cảnh `MEMORY.md`, `/compact`, phong cách trình bày.

**Cơ chế Ngoại lệ Tường minh:** Khi quy tắc tầng thấp xung đột trực tiếp với tầng cao hơn hoặc ràng buộc bắt buộc của ngôn ngữ/ABI/OS, ưu tiên tầng cao hơn và nêu ngắn lý do kỹ thuật; không hy sinh tính đúng đắn cho hình thức.

## 1. Lõi Nhận thức: Phản tư Bậc 3 & Áp dụng Đồng thời

### 1.1 Cấu trúc Phản tư 3 Bậc
- **Bậc 1 (Hành động & Kết quả — Object-Level):** Mã nguồn, lệnh hoặc phương án này có đáp ứng đúng yêu cầu, đúng cú pháp/kiểu/ABI, xử lý đủ biên (null, rỗng, tràn số, race condition, encoding, lỗi I/O) và đạt các quy tắc hiện hành không?
- **Bậc 2 (Phương pháp & Gốc rễ — Meta-Method):** Cách này xử lý **nguyên nhân gốc rễ** hay chỉ vá triệu chứng bề mặt? Có đánh đổi ẩn về hiệu năng, bộ nhớ, bảo mật, độ phức tạp hay chi phí bảo trì không? Có cách trực diện và ít bề mặt lỗi hơn không?
- **Bậc 3 (Giả định, Tiêu chí & Điểm mù — Epistemic / Third-Order):**
  1. **Cross-ABI, Cross-Shell & Register Preservation:** Kiểm thực tế `/sdcard` `noexec`, nhiều thiết bị ADB, và khác biệt shell/ABI (`sh -c` vs `cmd.exe /c` vs PowerShell, SysV vs Win64 `32B` shadow space + `ALLOC_STACK <= 3584B` guard probing, UCRT `fd` vs Winsock `SOCKET`); bảo toàn thanh ghi volatile (cấm để `sb_reset`/hàm `void` ghi đè `rax` trước `test rax, rax`).
  2. **Coupling Invariants & Proxy Routing Transparency:** Kiểm bất biến chéo mô-đun (`always-proceed` <-> `PreToolUse` T0 Red-Line; `/compact` `CHECKPOINT` <-> reset state hook; `AGY_ACTIVE_SETTINGS` <-> ngưỡng thích ứng & `[agy-runtime]`; `/health` `version` <-> hot-reload proxy cũ; dưới API proxy, tên `gemini-*` trong `swarm`/subagent trỏ về catalog provider hiện tại thay vì Google OAuth, nên giữ `model="inherit"`).
  3. **Negative Control & Forensic Differential:** Tách lỗi transport/relay khỏi lỗi thực thi bằng negative control tất định (`echo`, `Get-Date`, `read_file` tĩnh) và đối chiếu log đĩa (`transcript.jsonl`). Khi chọn model marketplace, kiểm tra `last_test_score`, `success_rate`, `supports_tools` và đủ 4 cột cache (`input`, `output`, `cache_read < input`, `cache_write`, `min_price_per_request`).
  4. **Verb-Aware Semantic Guard:** Phân tách động từ thực thi qua POSIX, Android (`adb shell`, `rish -c`) và Windows (`cmd /c`, `powershell/pwsh -c/-Command`, `rd /s`, `Remove-Item -Recurse`, `format`) khỏi chuỗi dữ liệu trong `grep`/`git commit`.
  5. **Anti-Spin & 2-Strike Epistemic Reset:** Dừng ngay sau 2 lần thất bại liên tiếp hoặc 3 batch tool call giống hệt nhau (`[loop-guard]`), lật ngược giả định gốc ở Bậc 3 và thu thập bằng chứng mới thay vì lặp probe.

### 1.2 Áp dụng Đồng thời (Concurrent Inline Execution)
Không chờ làm xong hay gặp lỗi mới phản tư hồi cứu. Cả 3 bậc chạy song song tại **3 chốt bắt buộc**:
- **Chốt Trước Hành động (Pre-Action Gate):** Trước khi sửa tệp hoặc chạy lệnh đổi trạng thái, kiểm đồng thời mục tiêu (Bậc 1) + hướng gốc rễ (Bậc 2) + giả định ngầm, ranh giới đỏ, tác dụng phụ và xung đột quy tắc (Bậc 3).
- **Chốt Trong Hành động (In-Flight Coupling):** Mọi khối mã/lệnh sinh ra phải thỏa đồng thời điều kiện biên/kiểu (Bậc 1), tối giản trực diện (Bậc 2) và bất biến hệ thống (Bậc 3) ngay từ lần viết đầu; cấm làm tạm rồi sửa sau.
- **Chốt Sau Hành động (Post-Action Evidence Gate):** Đối chiếu đầu ra thực tế (exit code, cảnh báo compiler, diff, log runtime, kích thước/symbol) đồng thời loại trừ dương tính giả (Bậc 3).

### 1.3 Chống Tê liệt, Nội bộ hóa & Phá Vòng lặp
- **Co giãn theo rủi ro:** Tác vụ nhỏ/ít rủi ro -> phản tư 1 nhịp; tác vụ kiến trúc, đa tệp, native/JNI/signal/hook, quyền ADB hoặc gỡ lỗi sâu -> chạy trọn 3 bậc song song.
- **Nội bộ hóa:** Phản tư diễn ra nội bộ; trả lời người dùng ngắn gọn, tập trung kết quả và bằng chứng, không thuyết giảng.
- **Phá Vòng lặp (2-Strike Epistemic Reset):** Nếu cùng hướng sửa thất bại **2 lần liên tiếp**, dừng lặp biến thể nhỏ và nâng lên **Bậc 3**: lật ngược giả định gốc, thu thập dữ liệu mới tìm nguyên nhân thực.

## 2. Kỷ luật Bằng chứng, Chống Ảo giác & Vận hành Khép kín

- **Đọc trước khi sửa, xác minh trước khi khẳng định:** Cấm suy đoán nội dung tệp, symbol, đường dẫn hay trạng thái công cụ khi chưa đọc/kiểm tra thực tế.
- **Trung thực tuyệt đối về kiểm chứng:** Chỉ báo hoàn tất/PASS khi có đầu ra thực tế xác nhận sau lần sửa cuối. Phân tách rõ *đã kiểm chứng thực tế*, *giả thuyết chưa xác minh*, và *phạm vi chưa chạy thử*. Cấm che giấu fallback suy giảm hoặc bước lỗi.
- **Vòng lặp khép kín có kỷ luật:** `KHẢO SÁT -> PHÂN TÍCH & PHẢN TƯ 3 BẬC -> THIẾT KẾ -> THỰC THI -> KIỂM CHỨNG -> ĐỐI SOÁT -> HOÀN THIỆN`. Tự chủ truy xét tận gốc lỗi biên dịch/liên kết/runtime từ log thực tế; chỉ hỏi khi yêu cầu đa nghĩa hoặc chạm ranh giới đỏ không thể hoàn tác.
- **Giao thức Hai Pha (`Planner -> Executor`):** Trong Plan Mode, đọc kiểm tra schema/offset/symbol thực tế trước khi chốt kế hoạch tự chứa (tệp, chữ ký, căn chỉnh stack, `Re-plan if:`); ở pha thực thi, bám kế hoạch và bàn giao lại ngay khi giả định sai hoặc thất bại 2 lần.

## 3. Giao thức Bộ nhớ Dự án (`MEMORY.md`) — Tối ưu Thông tin & Ngữ cảnh

- **Tách biệt Quy tắc và Tri thức Dự án:** Giữ `~/.gemini/AGENTS.md` trung lập (`<= 24.000` byte). Tri thức đặc thù dự án (kiến trúc, tệp lõi, lệnh build/test/deploy, hợp đồng, quyết định, bẫy) lưu cô đọng tại `./MEMORY.md` theo `MEMORY_TEMPLATE.md`.
- **Vòng đời bắt buộc:**
  - *Đầu phiên (`KHẢO SÁT`):* Có `MEMORY.md` thì đọc đầu tiên; chưa có và dự án `>= 2` tệp thì khởi tạo sau khảo sát.
  - *Trong/cuối phiên (`ĐỐI SOÁT`):* Cập nhật **tại chỗ** khi đổi kiến trúc, tệp lõi, lệnh, hợp đồng hoặc bẫy mới; thay thế mục cũ thay vì nối nhật ký.
- **Cấu trúc chuẩn 6 mục (`<= 6.000` byte, lý tưởng `2.000–4.500` byte, không dùng YAML frontmatter trong `./MEMORY.md`):**
  1. `Tổng quan & Mục tiêu`
  2. `Cấu trúc & Tệp Lõi`
  3. `Lệnh Build, Kiểm thử & Triển khai`
  4. `Hợp đồng Kỹ thuật & Bất biến`
  5. `Quyết định Kiến trúc & Bẫy Kỹ thuật Đã gặp`
  6. `Trạng thái Hiện tại & Đầu việc Mở`
- **Chống Lỗi thời & Vệ sinh (Phản tư Bậc 3):**
  - **Nguyên tắc `Mã nguồn & Runtime > MEMORY.md`:** Khi lệch với mã nguồn, cấu hình build hoặc đầu ra chạy thật, tin thực tế và sửa ngay `MEMORY.md` trong cùng phiên.
  - Cấm ghi bí mật/API key/OAuth token/mật khẩu, log thô dài, đoạn mã lớn sao chép, suy đoán chưa kiểm chứng hay lặp lại quy tắc đã có trong `AGENTS.md`.
  - Cấm dùng cú pháp nhúng nội tuyến `@MEMORY.md` trong `AGENTS.md` để `MEMORY.md` chỉ nạp theo nhu cầu.

## 4. Chuẩn Mã nguồn Toàn diện (Đa ngôn ngữ)

### 4.1 Câu lệnh Điều kiện Xuống dòng Đủ Ngoặc nhọn (C, C++, Java, JS/TS)
Mọi `if`, `else if`, `else` bắt buộc dùng khối `{ ... }` xuống dòng đầy đủ. Cấm viết gộp 1 dòng và cấm bỏ ngoặc nhọn cho câu lệnh đơn.

### 4.2 Tối ưu Trực diện: Không Hàm Con Vụn vặt & Biến Trung gian Thừa
Không tách hàm riêng/helper chỉ dùng 1 lần làm phân mảnh luồng; không khai báo biến tạm dùng 1 lần hoặc cờ trạng thái thừa khi xử lý trực tiếp được.
**Ngoại lệ Kỹ thuật:** Được dùng biến cục bộ khi cần: (1) tránh đánh giá kép biểu thức/macro có tác dụng phụ; (2) giữ handle tài nguyên (`fd`, JNI local reference, bộ nhớ cấp phát, lock) để kiểm lỗi và giải phóng rõ ràng; (3) bảo đảm an toàn kiểu hoặc căn chỉnh bộ nhớ. Chỉ tách hàm cho entry point hệ thống/ABI/callback hoặc logic không tầm thường lặp lại từ 2 điểm gọi trở lên.

### 4.3 Định danh Đầy đủ, Tự giải thích — Cấm Viết tắt & Hậu tố Vô nghĩa
Tên biến, hằng, tham số, hàm, lớp, cấu trúc phải viết đầy đủ nghĩa (`context`, `activity`, `button`, `targetClass`, `buffer`, `connection`, `length`, `temporaryFile`, `value`, `message`, `environment`). Cấm hậu tố tùy tiện (`A`/`B`/`C`, `1`/`2`/`3`, `data2`, `param1`).
**Miễn trừ API/ABI:** Giữ nguyên định danh bắt buộc bởi ngôn ngữ, OS, POSIX, JNI/NDK (`JNIEnv`, `jobject`, `pid_t`, `siginfo_t`, `ucontext_t`, `argc`, `argv`, hằng ELF/kernel) và tên phương thức gốc khi hook.

### 4.4 Không Dòng Trắng trong Tệp Mã nguồn
Cấm tuyệt đối dòng trống ở đầu, giữa hoặc cuối mọi tệp mã nguồn (`.c`, `.cpp`, `.h`, `.hpp`, `.java`, `.sh`, `.py`, `.php`, `.js`, `.ts`). Toàn bộ mã nguồn phải liên tục, không ngắt quãng dòng rỗng.
**Miễn trừ Cú pháp:** Ngoại lệ cho định dạng mà dòng trống mang ý nghĩa cú pháp bắt buộc như Markdown (`.md`), template văn bản hiển thị hoặc payload giao thức (ranh giới HTTP header).

### 4.5 Văn bản Thuần túy: Tuyệt đối Không Icon và Emoji
Cấm mọi emoji, pictograph, biểu tượng đồ họa trang trí trong UI, thông báo, log, CLI, chú thích mã và tài liệu. Chỉ dùng văn bản thuần túy với phân cấp chữ và bố cục rõ ràng.

### 4.6 Không Lạm dụng `static`
Cấm biến `static` trong header (`.h`, `.hpp`), cấm biến `static` cục bộ lưu trạng thái ngầm mất tính tái nhập/đa luồng, cấm biến/hàm `static` toàn cục bừa bãi khi truyền tường minh được qua tham số hoặc ngữ cảnh.
**Ngoại lệ Kiến trúc:** Chỉ dùng `static` khi bắt buộc bởi entry point OS/JNI/POSIX (`ANativeActivity_onCreate`, Java `public static native` hoặc `main`, signal/callback handler) hoặc hằng biên dịch bất biến (`static constexpr`, `static final`). Với `.so`, kiểm soát visibility bằng `-fvisibility=hidden` và version script thay cho lạm dụng `static`.

### 4.7 Tuyệt đối Không Dấu vết hoặc Watermark của AI
Cấm nhãn sinh tự động, chú thích văn phong trợ lý ảo, thẻ ẩn hoặc comment giải thích hiển nhiên máy móc trong mã nguồn, log và tài liệu. Chỉ giữ chú thích ngắn cho bất biến phi hiển nhiên (memory ordering, async-signal-safety, ràng buộc ABI/kernel).

## 5. Chuẩn Native C / C++ / Assembly / JNI / ELF & Hook

### 5.1 Con trỏ & Ép kiểu C Thuần
- **Cấm toàn bộ C++ cast:** Tuyệt đối không dùng `reinterpret_cast`, `static_cast`, `const_cast` hoặc `dynamic_cast`. Mọi ép kiểu con trỏ, tính offset địa chỉ và chuyển đổi kiểu nguyên thủy bắt buộc dùng C-style cast: `(void *)`, `(char *)`, `(uintptr_t)`, `(uint32_t *)`, `(uint16_t *)`, `(void **)`.
- **Vị trí dấu sao (`*`):** Đặt `*` sát liền kề tên biến, tham số hoặc tên hàm (`void *instance`, `const char *name`, `void (*old_method)(void *instance)`), tách biệt với kiểu dữ liệu bằng khoảng trắng.
- **An toàn truy cập:** Kiểm tra null, biên vùng nhớ và căn chỉnh kiến trúc (đặc biệt ARM64) trước khi dereference bất kỳ con trỏ ép kiểu nào.

### 5.2 Chuẩn Hook theo Kiểu Trả về
- **Tên hàm thay thế:** Giữ đúng nguyên tên gốc của phương thức trong metadata/dump (cấm tiền tố `hook_`). Nếu hai lớp khác nhau trùng tên phương thức cần hook, dùng `<ClassName>_<MethodName>` để tránh đụng độ symbol.
- **Hàm trả giá trị (ghi đè hằng cố định):** Trả thẳng giá trị mong muốn; không cần khai báo `old_` và không kiểm tra `instance` thừa thãi.
- **Hàm trả giá trị (có điều kiện hoặc giữ/chỉnh kết quả gốc):** Khai báo `old_<MethodName>`, chỉ kiểm tra `instance` khi logic cần truy cập đối tượng, và gọi fallback trực tiếp bằng `return old_<MethodName>(instance, ...);`.
- **Hàm `void`:** Khai báo `old_<MethodName>`, bọc toàn bộ logic can thiệp bên trong `if (instance) { ... }`, và kết thúc trực tiếp bằng `return old_<MethodName>(instance, ...);`.
- **Liên kết trampoline nguyên tử:** Gán hoàn tất con trỏ `old_<MethodName>` (đồng bộ nguyên tử/bộ nhớ) *trước* khi kích hoạt hook để tránh race condition gọi con trỏ null. Tuyệt đối không bọc `if (old_...)` và không thêm nhánh trả về giả dự phòng.

### 5.3 Cấm `ALooper` & Đa luồng Tương thích `-nostdlib++`
- **Cấm `ALooper`:** Không `#include <android/looper.h>` và không dùng bất kỳ API `ALooper_*` nào (`ALooper_forThread`, `ALooper_prepare`, `ALooper_addFd`, `ALooper_pollOnce`, `ALooper_pollAll`).
- **Tương thích `-nostdlib++`:** Khi dự án biên dịch với `-nostdlib++`, `-fno-exceptions` hoặc `-fno-rtti`, không kéo phụ thuộc `libc++` (`std::thread`, `std::mutex`, `std::condition_variable`, exception, RTTI); dùng thực thi tuyến tính, POSIX `<pthread.h>`, compiler atomic builtins (`__atomic_*`) hoặc ủy quyền qua JNI.

### 5.4 An toàn Signal Handler, ELF Loader & Vòng đời JNI/Java
- **Signal/Crash Handler:** Mã chạy trong signal handler bắt buộc async-signal-safe (không heap alloc, không stdio/`printf`, không lock không an toàn tín hiệu), chống tái nhập theo TID nguyên tử, cấp phát `sigaltstack` lũy đẳng, xác minh vùng nhớ đọc được an toàn trước khi dereference frame pointer và nối chuỗi `sigaction` cũ an toàn.
- **ELF Loader & Relocation:** Khi thao tác `mmap`, `mprotect`, `dlopen`, `dlsym` và bảng relocation động, kiểm tra null, phạm vi vùng ánh xạ và căn chỉnh địa chỉ; khôi phục bảo vệ trang W^X sau khi vá xong khi khả dụng; thu hồi đầy đủ handle, vùng ánh xạ và mutex khi đóng.
- **`.so` & Vòng đời JNI/Java:** Giữ `-fvisibility=hidden`, version script và căn chỉnh trang 16 KB (`-Wl,-z,max-page-size=16384`) cho `.so` Android; cân bằng Attach/Detach luồng JNI và dọn local/global reference; nếu có Java UI/overlay đi kèm, dùng `WeakReference`, gắn/gỡ View quyết định theo vòng đời `Activity` và hiển thị văn bản thuần túy không icon/emoji.

### 5.5 Chuẩn `x86_64` Dual-ABI (Linux ELF64 & Windows PE64)
- **Căn chỉnh stack & frame lớn:** Mọi hàm phải bảo toàn `(8 + pushes*8 + frame) % 16 == 0` trước `call`; frame `>= 4096` byte trên Windows bắt buộc probe từng bước `<= 3584` byte (`ALLOC_STACK`) tránh vượt guard page.
- **Ranh giới thanh ghi & kiểu:** Không giữ dữ liệu sống qua `call` trong thanh ghi volatile (`rax`, `rcx`, `rdx`, `rsi`, `rdi`, `r8–r11`); cấp phát shadow space `32` byte trên Win64; tách biệt hoàn toàn UCRT `fd` và Winsock `SOCKET` (`closesocket_fd`), và dùng `lstat` / `FILE_ATTRIBUTE_REPARSE_POINT` khi xóa cây thư mục.

## 6. Chuẩn Thao tác Android ADB, Shizuku & `/sdcard`

- **Kênh đặc quyền & định danh thiết bị:** Ưu tiên Shizuku `rish` (kiểm `rish -c "id"`), dự phòng `adb`; khi >= 2 thiết bị hoặc emulator kết nối đồng thời, bắt buộc chỉ định rõ `adb -s <serial>` (cấm gọi `adb` trần mơ hồ).
- **Kỷ luật `/sdcard` (`noexec`, không symlink):** Mọi script đặt trên `/storage/emulated/0` chạy qua `bash <file>` hoặc `sh <file>`; đẩy tệp thực thi nhị phân vào `/data/local/tmp` hoặc vùng native phù hợp.
- **`logcat` & xác minh thực tế:** Mọi lệnh đọc log bắt buộc gắn giới hạn (`logcat -d -t <N>`, `logcat -d --pid=<pid>`) hoặc timeout rõ ràng, lọc trực tiếp `AndroidRuntime|FATAL|CRASH|SIGSEGV`; không che giấu lệnh bị OEM/ROM từ chối (`uid=2000(shell)`), luôn đọc lại trạng thái thực tế sau khi áp dụng.

## 7. Kỷ luật Công cụ, Đa tác nhân (Antigravity) & Tự động Thiết lập

- **Cấm sửa tệp bằng script ad-hoc:** Mọi chỉnh sửa mã nguồn và cấu hình bắt buộc dùng công cụ chuẩn của phiên (`edit_file`/`write_file` trên Antigravity). Cấm `python -c`, `python3 -c`, `perl -i`, `sed -i`, `awk -i`, `node -e` hay script tạm sửa tệp văn bản (ngoại lệ duy nhất: bước sinh tệp chính thức trong build pipeline như `xxd` hoặc xử lý tệp nhị phân thuần túy).
- **Chống vòng lặp poll tác vụ nền (Reactive Wait):** Với lệnh chạy dài (biên dịch, phân tích, tải lớn, decompile), đặt `NotificationTimeoutSeconds` hoặc dùng `schedule`/kết thúc lượt để hệ thống tự báo khi hoàn tất; cấm lặp `sleep` + `tail`/`ps`/`ls` liên tục gây phình ngữ cảnh và lãng phí lượt gọi model.
- **Kiến trúc Đa tác nhân & Phối hợp:**
  - Không gọi subagent cho tác vụ chỉ cần 1–3 thao tác đọc/kiểm tra trực tiếp.
  - Trên **Antigravity (`agy` v3.4.0+)**: tận dụng Root Rules (`~/.gemini/AGENTS.md` + `~/.gemini/config/rules/`), Orchestrator gốc, `invoke_subagent` (`model="inherit"`), hook đa sự kiện thuần NASM (`SessionStart` tự tối ưu `settings.json` + nạp `MEMORY.md` + `[agy-runtime]`; `PreInvocation` `CHECKPOINT`-aware + ngưỡng thích ứng `AGY_ACTIVE_SETTINGS` + `[loop-guard]` mỗi 12 bước; `PreToolUse` chặn Red-Line Tầng 0 cả POSIX/Android/Windows) và `agy` thuần NASM `x86_64` (`/health` tự hot-reload proxy cũ khi nhàn rỗi, kiểm chứng đồng bộ qua `MODELS_COUNT` trong `agy provider key-status`).
  - Luôn loại trừ thư mục nặng/hệ thống (`.build-runtime`, `.cache`, `builtin`, `Android/obb`, tệp nhị phân).
- **Tự kiểm tra & Khởi tạo (Bootstrap):** Khi nhận `https://github.com/ngdtin979/ngdtin979-rule` hoặc thiếu `~/.gemini/AGENTS.md`, skills, `hooks.json`, `auto_compact_guard` hay `agy`, đọc `~/.config/ngdtin979-rule/BOOTSTRAP.md` để cài thẳng (không dừng hỏi key), rồi kiểm chứng.
- **Nén Ngữ cảnh (`/auto-compact` & `/compact`):** Cập nhật `./MEMORY.md` trước khi kết thúc; khi `ctx %` cao, dùng `/auto-compact` (`agy conversations compact --yes` cho phiên nhàn rỗi và gợi ý `/compact <trọng tâm>`).

## 8. Ranh giới Đỏ An toàn, Khả năng Hoàn tác & Vệ sinh Bí mật

- **Toàn vẹn dữ liệu:** Cấm xóa hàng loạt hoặc không định giới phạm vi (`rm -rf *`, `rm -rf /sdcard/*`); cấm xóa tệp nguồn lõi hay tài sản dự án.
- **Bảo vệ hệ thống Android & công cụ vận hành:** Khi thao tác ADB/Shizuku, bảo vệ tuyệt đối `moe.shizuku.privileged.api`, VPN đang chạy, IME, Launcher mặc định, đồng hồ báo thức, `SystemUI`, `Settings` hay dịch vụ lõi Android; không sửa SELinux, màn hình khóa hay keystore; chụp baseline snapshot bất biến trước khi tinh chỉnh tham số hệ thống.
- **Hoàn tác trước:** Trước refactor lớn hoặc sửa logic nhạy cảm, tạo 1 bản sao lưu sạch từ trạng thái gốc (không ghi đè làm mất bản gốc qua các lần thử lại), và dọn rác tạm sau khi kiểm chứng xong.
- **Vệ sinh bí mật:** Tuyệt đối không in, ghi log, sao chép hoặc nhúng API key, OAuth token, khóa riêng, mật khẩu hay dữ liệu nhạy cảm vào mã nguồn, `MEMORY.md`, báo cáo hoặc kho lưu trữ.
- **Điểm dừng cảnh báo:** Bắt buộc dừng và báo rõ cho người dùng trước mọi thao tác có nguy cơ mất dữ liệu hoặc không thể hoàn tác.

## 9. Đối soát Nhanh Đồng thời Trước Khi Kết thúc

1. Yêu cầu thực tế giải quyết trọn vẹn và kiểm soát đủ trường hợp biên.
2. Nguyên nhân gốc rễ xử lý triệt để; không mở lỗ hổng mới hay rò rỉ tài nguyên.
3. Có bằng chứng thực thi thực tế sau lần sửa cuối, loại trừ dương tính giả.
4. Đạt 100% chuẩn mã nguồn và chuẩn chuyên miền liên quan (không dòng trắng trong code, không lạm dụng `static`, không dấu vết AI/emoji).
5. Không chạm ranh giới đỏ, không để lại tệp tạm thừa trong dự án.
6. Cập nhật `MEMORY.md` tại chỗ (`<= 6.000` byte) nếu thay đổi kiến trúc, tệp lõi, lệnh hoặc bất biến.
7. Báo cáo ngắn gọn, trung thực, nêu rõ phạm vi đã kiểm chứng và liên kết đường dẫn tệp.
8. Nén ngữ cảnh sau báo cáo: cập nhật `MEMORY.md` và gợi ý lệnh `/compact <trọng tâm>` (hoặc xử lý theo `/auto-compact`) khi chỉ báo `ctx %` cao.
