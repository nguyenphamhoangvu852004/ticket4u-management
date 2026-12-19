[English](../../README.md) | [Tiếng Việt](README_vi.md)

# Ticket4U

Hệ thống đặt vé được thiết kế để tránh trừ âm kho khi có nhiều yêu cầu đồng thời.

## Mục lục

- [Tính năng chính](#tính-năng-chính)
- [Công nghệ sử dụng](#công-nghệ-sử-dụng)
- [Yêu cầu trên Linux](#yêu-cầu-trên-linux)
- [Chạy dự án](#chạy-dự-án)
  - [Quản lý ứng dụng](#quản-lý-ứng-dụng)
- [Tài liệu API](#tài-liệu-api)
- [Kiến trúc](#kiến-trúc)

## Tính năng chính

- Đặt vé với khả năng xử lý yêu cầu đồng thời.
- Quản lý tồn kho bằng các thao tác nguyên tử trên Redis.
- Chạy 3 instance ứng dụng phía sau Nginx.
- Kiểm thử hiệu năng bằng JMeter và k6.

## Công nghệ sử dụng

| Công nghệ | Mục đích |
|---|---|
| Java 21, Spring Boot | Phát triển ứng dụng backend |
| Maven | Build và quản lý thư viện |
| MySQL | Lưu trữ dữ liệu quan hệ |
| Redis | Cache và thao tác tồn kho nguyên tử |
| Kafka | Hạ tầng trao đổi thông điệp |
| Nginx | Reverse proxy và cân bằng tải |
| Docker Compose | Điều phối hạ tầng |

## Yêu cầu trên Linux

- Git
- JDK 21+
- Maven
- Docker Engine và Docker Compose v2
- GNU Make

> **NixOS:** Có thể cần thiết lập môi trường riêng để các công cụ trên có sẵn khi chạy dự án.

## Chạy dự án

```bash
git clone https://github.com/nguyenphamhoangvu852004/ticket4u-management.git
cd ticket4u-management
make deploy
```

Nginx chạy trong Docker Compose với 1 container ở cổng 80. Ứng dụng chạy 3 instance trên máy host ở các cổng 8081, 8082 và 8083.

- Truy cập ứng dụng qua Nginx tại <http://localhost>.

### Quản lý ứng dụng

```bash
make deploy    # Build và chạy hệ thống
make turn-on   # Bật hệ thống
make turn-off  # Tắt hệ thống
```

## Tài liệu API

Sau khi khởi chạy ứng dụng, mở [Swagger UI](http://localhost:8081/swagger-ui/index.html#/) để xem và thử các API.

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
