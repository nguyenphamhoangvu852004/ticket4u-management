# Ticket4U

Hệ thống đặt vé được thiết kế để tránh trừ âm kho khi có nhiều yêu cầu đồng thời.

## Chạy nhanh trên Linux

Cài đặt và khởi chạy bằng một lệnh:

```bash
curl -fsSL https://raw.githubusercontent.com/nguyenphamhoangvu852004/ticket4u-management/main/install.sh | bash
```

Máy cần có Git, Java 21+, Maven và Docker Compose v2. Lần chạy đầu sẽ tải mã nguồn, khởi động các dịch vụ và có thể mất vài phút. Mặc định dự án được đặt tại `~/ticket4u-management`.

Mở ứng dụng tại <http://localhost:8081>; Swagger UI tại <http://localhost:8081/swagger-ui/index.html#/>.

### Quản lý ứng dụng

```bash
cd ~/ticket4u-management
./t4u --stop        # Dừng ứng dụng, giữ dữ liệu
./t4u --restart     # Khởi động lại
./t4u --uninstall   # Xóa containers và dữ liệu Docker
./t4u --help        # Xem trợ giúp
```

Muốn cài vào thư mục khác, đặt `TICKET4U_HOME` trước khi chạy lệnh cài đặt.

## Kiến trúc

<img width="395" height="539" alt="Sơ đồ kiến trúc Ticket4U" src="https://github.com/user-attachments/assets/ba74bbf2-da20-44b2-8eaa-0f6462922f4b" />

| Module | Trách nhiệm |
|---|---|
| `ticket4u-controller` | Nhận HTTP request và trả response. |
| `ticket4u-application` | Điều phối use case và transaction. |
| `ticket4u-domain` | Chứa mô hình và quy tắc nghiệp vụ. |
| `ticket4u-infrastructure` | Tích hợp lưu trữ, cache và hệ thống ngoài. |
| `ticket4u-start` | Cấu hình và khởi chạy Spring Boot. |

Đây là bản thiết kế lại từ dự án [ticket4u-deprecated](https://github.com/nguyenphamhoangvu852004/ticket4u), tập trung vào tính nhất quán dữ liệu khi xử lý nhiều yêu cầu đồng thời.
