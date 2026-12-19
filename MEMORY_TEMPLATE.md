---
trigger: model_decision
description: "Mau chuan 6 muc (toi da 6.000 byte, khong YAML frontmatter trong file dich) cho tep ./MEMORY.md o thu muc goc moi du an."
---
# Project Memory Template (`MEMORY.md`)

Lưu tệp `MEMORY.md` tại thư mục gốc dự án (tối đa `6.000` byte, lý tưởng `2.000–4.500` byte, không dùng YAML frontmatter bên trong `./MEMORY.md`, không ghi bí mật/API key/token). Cập nhật tại chỗ khi thay đổi kiến trúc, tệp lõi, lệnh hoặc bất biến.

```markdown
# Project Memory

## 1. Tổng quan & Mục tiêu
- Ngôn ngữ / Nền tảng / ABI: ...
- Mục tiêu cốt lõi: ...

## 2. Cấu trúc & Tệp Lõi
- `path/to/file`: Vai trò 1 dòng (chỉ ghi tệp đã xác minh tồn tại).

## 3. Lệnh Build, Kiểm thử & Triển khai
- Build: `...`
- Test: `...`
- Tiêu chí PASS/FAIL: ...

## 4. Hợp đồng Kỹ thuật & Bất biến
- Cờ biên dịch / Chuẩn ABI / Symbol export / Tài nguyên cần bảo vệ: ...

## 5. Quyết định Kiến trúc & Bẫy Kỹ thuật Đã gặp
- Nguyên nhân gốc & ràng buộc thực nghiệm để tránh lặp lại sai lầm cũ: ...

## 6. Trạng thái Hiện tại & Đầu việc Mở
- Đầu việc đang mở: ...
```
