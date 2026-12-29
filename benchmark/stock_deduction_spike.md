# Spike test trừ tồn kho

Mở [stock_deduction_spike.jmx](stock_deduction_spike.jmx) bằng JMeter 5.6.3 (File → Open).

## Kịch bản

- 3.000 virtual users, mỗi user gửi đúng một GET `/orders/4/1`.
- Ramp-up 10 giây để tạo thread. Synchronizing Timer chờ đủ 3.000 thread rồi nhả request. Nếu chờ quá 120 giây, timer nhả các thread đang chờ, nên spike có thể bị chia nhỏ.
- Mặc định gọi `http://localhost:8081`. Dùng `-Jport=80` để qua Nginx của full stack.
- Đây là 5.000 request trong một đợt, thời điểm gửi thực tế phụ thuộc CPU, RAM, kết nối và bộ lập lịch của máy phát tải. Số request đang xử lý đồng thời ở server còn phụ thuộc giới hạn của server.

## Chuẩn bị dữ liệu

Chỉ chạy trên môi trường test. API GET này thay đổi tồn kho và ghi đơn hàng. Kiểm tra `ticket_item.id=4` có đủ tồn kho và bảng `ticket_order_yyyyMM` của tháng hiện tại tồn tại. `make demo` tạo môi trường demo và bảng tháng hiện tại, đồng thời khởi động lại dữ liệu demo. Lệnh này dừng full stack do dự án quản lý và reset volume demo.

Dữ liệu mẫu của ticket 4 có 1.000 vé. Với 3.000 click và quantity 1, dự kiến tối đa 1.000 thành công khi tồn kho ban đầu đúng 1.000. Để kiểm tra cả 3.000 lượt có đủ hàng, hãy tăng tồn kho trong **DB test** trước khi khởi động ứng dụng, ví dụ:

```sql
SELECT id, stock_available FROM ticket4u.ticket_item WHERE id = 4;
UPDATE ticket4u.ticket_item SET stock_available = 5000 WHERE id = 4;
```

Dừng các instance ứng dụng trước khi sửa dữ liệu, sau đó khởi động lại để warmup nạp tồn kho từ MySQL vào Redis. Warmup trong dự án chỉ nạp ticket 4. Không sửa riêng MySQL trong khi ứng dụng đang chạy vì Redis có thể giữ số cũ. Nếu chạy lại, chuẩn bị lại tồn kho và ghi nhận số đơn ban đầu. Với ticket khác, cần tự bảo đảm Redis được nạp đúng bằng cấu hình của ứng dụng.

## Chạy non-GUI

Từ thư mục gốc dự án, đặt đường dẫn JMeter phù hợp. Ví dụ nếu JMeter nằm ở `/opt/apache-jmeter-5.6.3`:

```bash
mkdir -p benchmark/results
/opt/apache-jmeter-5.6.3/bin/jmeter -n \
  -t benchmark/stock_deduction_spike.jmx \
  -Jsample_variables=order_outcome \
  -l benchmark/results/stock-spike-01.jtl \
  -j benchmark/results/stock-spike-01.log
```

Tạo HTML report sau khi chạy, dùng thư mục đầu ra mới hoặc rỗng.

```bash
/opt/apache-jmeter-5.6.3/bin/jmeter -g benchmark/results/stock-spike-01.jtl \
  -o benchmark/results/stock-spike-01-report
```

Có thể truyền thêm `-Jthreads=3000 -Jramp=10 -JsyncTimeoutMs=120000 -Jhost=localhost -Jport=8081 -Jprotocol=http -JticketId=4 -Jquantity=1`. `threads` điều khiển cả số thread và ngưỡng timer. Timeout kết nối và phản hồi có thể đổi bằng `-JconnectTimeoutMs=10000 -JresponseTimeoutMs=60000`.

Để thử nhỏ trước, dùng `-Jthreads=20 -Jramp=2` với dữ liệu test đã chuẩn bị. Có thể mở GUI để xem cấu hình, dùng non-GUI cho tải lớn. 3.000 platform threads có thể cần tăng RAM và giới hạn hệ điều hành. Theo dõi tài nguyên máy phát tải, server và kết nối. Chạy nhiều JMeter engine sẽ có timer riêng trên mỗi engine.

## Đọc kết quả

JTL có cột `order_outcome` khi truyền `-Jsample_variables=order_outcome` lúc chạy.

- `accepted` là HTTP 200 và body `true`.
- `rejected` là HTTP 200 và body `false`. JMeter coi đây là phản hồi hợp lệ. Backend cũng trả `false` khi bắt exception, nên cần đối chiếu log để phân biệt hết hàng và lỗi.
- `unexpected` gồm lỗi kết nối, HTTP khác 200 hoặc body khác boolean. Assertion đánh dấu sample thất bại.

Theo dõi tổng sample, p95/p99, throughput và lỗi trong report. Đếm kết quả nghiệp vụ bằng lệnh sau.

```bash
python3 - <<'PY'
import csv
from collections import Counter
with open('benchmark/results/stock-spike-01.jtl', newline='') as f:
    print(Counter(row['order_outcome'] for row in csv.DictReader(f)))
PY
```

Sau khi chạy, đối chiếu tồn kho MySQL, Redis và số đơn mới trong bảng tháng với số `accepted` và quantity. Luồng hiện tại trừ Redis, cập nhật MySQL và ghi đơn qua các bước riêng. Nếu cập nhật MySQL trả false, code vẫn có thể trả true; nếu bước sau lỗi, tồn kho có thể đã bị trừ. Vì vậy kết quả HTTP chưa đủ để xác nhận tính nhất quán.
