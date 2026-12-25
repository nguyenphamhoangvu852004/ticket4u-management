[English](../../README.md) | [Tiếng Việt](README_vi.md)

# Ticket4U

Hệ thống đặt vé được thiết kế để tránh trừ âm kho khi có nhiều yêu cầu đồng thời.

## Mục lục

- [Tính năng chính](#tính-năng-chính)
- [Công nghệ sử dụng](#công-nghệ-sử-dụng)
- [Bắt đầu](#bắt-đầu)
  - [Clone và kiểm tra môi trường](#clone-và-kiểm-tra-môi-trường)
  - [Demo một instance](#demo-một-instance)
  - [Hệ thống đầy đủ](#hệ-thống-đầy-đủ--hiện-tại)
  - [Quản lý ứng dụng](#quản-lý-ứng-dụng)
  - [Kế hoạch triển khai](#kế-hoạch-triển-khai)
- [Xử lý lỗi](#xử-lý-lỗi)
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

## Bắt đầu

Chọn cách cài đặt theo nhu cầu sử dụng. Cả hai chế độ đều hướng tới Linux.

### Clone và kiểm tra môi trường

```bash
git clone https://github.com/nguyenphamhoangvu852004/ticket4u-management.git
cd ticket4u-management
java -version
mvn -version
docker info
docker compose version
curl --version
make --version
```

Dùng JDK 21+ và export `JAVA_HOME` trỏ tới thư mục JDK. Nếu `javac` trỏ tới JDK đã cài trên Linux, có thể lấy đường dẫn bằng

```bash
JAVAC_PATH=$(readlink -f "$(command -v javac)")
export JAVA_HOME="$(dirname "$(dirname "$JAVAC_PATH")")"
export PATH="$JAVA_HOME/bin:$PATH"
```

Docker phải đang chạy và tài khoản hiện tại phải truy cập được daemon. Lần build và khởi động đầu cần kết nối tới kho Maven và registry chứa image.

### Demo một instance

Yêu cầu trên Linux

- JDK 21+, export `JAVA_HOME` và có `java` trong `PATH`
- Docker Engine và Docker Compose v2
- Maven, curl, Git và GNU Make
- JMeter khi chạy bài benchmark

Tại thư mục gốc của repo, chạy

```bash
make demo
```

Lệnh build từ mã nguồn và chạy một instance ứng dụng cùng MySQL, Redis và Kafka trong Compose project riêng. Mỗi lần chạy sẽ xóa volume demo cũ và nạp lại dữ liệu mẫu. Dữ liệu hệ thống đầy đủ được lưu riêng. Lệnh dừng hệ thống đầy đủ do Ticket4U quản lý trước khi bật demo. Nếu ứng dụng khác chiếm cổng cần dùng, lệnh báo lỗi.

Mở [Swagger UI](http://localhost:8081/swagger-ui/index.html). Vé mẫu có ID 4 và tồn kho 1.000. Thử `GET /tickets/4`, sau đó `GET /orders/4/1` trong Swagger UI. Mỗi lần gọi API đặt vé sẽ thay đổi tồn kho nếu thành công. Kết quả `true` là thành công, `false` là yêu cầu không thành công. Log ứng dụng nằm ở `logs/demo.log`.

```bash
make turn-off
```

Lệnh này dừng chế độ đang chạy. Demo khởi động Kafka broker. Mã nguồn ứng dụng hiện chưa có Kafka producer hoặc consumer.

### Hệ thống đầy đủ — hiện tại

Dùng khi cần chạy ba instance ứng dụng phía sau Nginx, cùng toàn bộ dịch vụ giám sát và thu thập log.

Yêu cầu trên Linux

- Git, JDK 21+, Maven và GNU Make
- Docker Engine và Docker Compose v2

```bash
make deploy
```

Lệnh này khởi động hạ tầng Compose, build ứng dụng và chạy ba instance Java trên cổng 8081, 8082 và 8083. Nginx chạy trong Compose trên cổng 80. Chế độ đầy đủ dự kiến luôn bật toàn bộ hệ thống gồm MySQL, Redis với Sentinel, Kafka và các dịch vụ giám sát, thu thập log.

- Xem và thử API tại <http://localhost:8081/swagger-ui/index.html#/>
- API qua bộ cân bằng tải tại <http://localhost>
- Log ứng dụng nằm trong `logs/app-8081.log`, `logs/app-8082.log`, `logs/app-8083.log`

Các công cụ gồm [Grafana](http://localhost:3000), [Prometheus](http://localhost:9090), [Kibana](http://localhost:5601) và [Kafka UI](http://localhost:8080). Grafana được cấu hình tài khoản ban đầu `admin` / `admin`; dữ liệu cũ có thể lưu thông tin đăng nhập khác.

Đường dẫn gốc có thể không hiển thị giao diện web. Dùng Swagger UI để khám phá API. Hệ thống dùng nhiều cổng trên máy host và tải image cùng thư viện Maven khi cài lần đầu.

### Quản lý ứng dụng

`make turn-on` bật hệ thống đầy đủ sau khi triển khai thành công. `make turn-off` dừng cả hai chế độ. Dữ liệu demo được reset ở lần chạy `make demo` tiếp theo. Hiện `make deploy` chưa xóa toàn bộ dữ liệu hệ thống đầy đủ; MySQL dùng thư mục bind mount trên host. Hãy sao lưu trước khi dọn dữ liệu thủ công.

```bash
make deploy    # Build và chạy toàn bộ hệ thống
make turn-on   # Bật lại sau khi triển khai thành công
make turn-off  # Dừng các instance và dịch vụ Compose
```

Repo còn có `install.sh` và `t4u`. Cần rà soát luồng này trước khi dùng cho demo. Cụ thể, `t4u` tìm `environment/ticket_init.sql`, trong khi file SQL trong repo nằm tại `environment/mysql/init/`.

### Kế hoạch triển khai

1. Xác định và kiểm chứng quy trình reset hệ thống đầy đủ.
2. Kiểm chứng trình khởi chạy demo trên Linux với Docker sạch.
3. Thêm và kiểm chứng kịch bản JMeter cho 5.000 người cùng đặt 1.000 vé.
4. Giữ chế độ đầy đủ với ba instance, Nginx và toàn bộ dịch vụ giám sát, thu thập log luôn được bật. Hướng dẫn build từ mã nguồn và xử lý lỗi.
5. Kiểm tra cả hai luồng trên môi trường sạch. Kiểm thử đặt đồng thời để xác nhận không bán vượt tồn kho, tồn kho không âm. Ghi rõ cách kiểm tra trạng thái và đặt lại dữ liệu.

Kịch bản JMeter đồng bộ và việc reset hệ thống đầy đủ vẫn nằm trong kế hoạch. Việc reset demo phải giữ nguyên dữ liệu hệ thống đầy đủ. Khi chạy lại `make deploy`, kế hoạch là xóa toàn bộ dữ liệu của hệ thống đầy đủ và nạp lại dữ liệu mẫu. Chỉ dừng tiến trình và dịch vụ do Ticket4U quản lý. Nếu ứng dụng khác chiếm cổng, báo lỗi và giữ nguyên ứng dụng đó.

### Xử lý lỗi

- Nếu trùng cổng, giải phóng cổng được báo rồi chạy lại. Demo dùng 8081, 3307, 6380 và 9092. Hệ thống đầy đủ còn dùng 80, 8082, 8083 và các cổng giám sát trong `environment/docker-compose-dev.yaml`.
- Nếu Docker báo `permission denied`, kiểm tra daemon và chạy `docker info` bằng tài khoản hiện tại.
- Nếu Java hoặc Maven lỗi, đối chiếu `java -version`, `mvn -version` và `JAVA_HOME`.
- Nếu Swagger UI không mở, xem `logs/demo.log` hoặc `logs/app-8081.log` và thử `curl -f http://localhost:8081/v3/api-docs`.

Kiểm tra trạng thái và log của demo tại thư mục gốc repo

```bash
docker compose -p ticket4u-demo -f environment/docker-compose-demo.yaml ps
docker compose -p ticket4u-demo -f environment/docker-compose-demo.yaml logs --tail=100 mysql redis kafka
```

Kiểm tra tồn kho trực tiếp trong MySQL demo

```bash
docker compose -p ticket4u-demo -f environment/docker-compose-demo.yaml exec -T \
  -e MYSQL_PWD=defaultpassword mysql mysql -uroot ticket4u \
  -e "SELECT id, stock_initial, stock_available FROM ticket_item WHERE id = 4;"
```

### Hướng dẫn JMeter

Cài JMeter trước khi chạy bài test. Mở JMeter, chọn **File → Open** và chọn `benchmark/test_plan_api_performance.jmx`. Kịch bản hiện có cấu hình 10.000 thread với thời gian tăng tải 20 giây. Kịch bản demo dự kiến đồng bộ 5.000 người cùng đặt khi tồn kho là 1.000 vé. File hiện gọi `GET /tickets/2` để đọc vé. Với demo, chỉnh cổng HTTP thành 8081 và đường dẫn thành `/tickets/4` nếu muốn thử đọc vé. Kiểm tra số thread trước khi chạy. Bắt đầu với số thread nhỏ để kiểm tra cấu hình rồi kiểm tra tồn kho còn lại bằng câu lệnh MySQL ở trên. Kịch bản đồng bộ cần được triển khai và kiểm chứng.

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
