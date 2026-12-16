import http from 'benchmark/k6/http';
import { check } from 'k6';
import { Counter } from 'benchmark/k6/metrics';

// API hiện tại dùng GET /orders/{ticketId}/{quantity} để đặt vé.
// Dùng ticket test riêng và nạp lại tồn kho trước mỗi lần chạy vì request này
// làm thay đổi tồn kho thật.
const baseUrl = (__ENV.BASE_URL || 'http://localhost:8081').replace(/\/$/, '');
const ticketId = __ENV.TICKET_ID || '1';
const quantity = __ENV.QUANTITY || '1';

const acceptedOrders = new Counter('orders_accepted');
const rejectedOrders = new Counter('orders_rejected');
const unexpectedResponses = new Counter('orders_unexpected_responses');

export const options = {
  scenarios: {
    concert_booking_spike: {
      executor: 'ramping-arrival-rate',
      startRate: 20,
      timeUnit: '1s',
      stages: [
        { duration: '1m', target: 20 },   // tải nền
        { duration: '10s', target: 500 }, // mở bán, lượng truy cập tăng đột ngột
        { duration: '2m', target: 500 },  // giữ tải cao
        { duration: '10s', target: 20 },  // hạ tải
        { duration: '1m', target: 20 },   // quan sát hồi phục
      ],
      preAllocatedVUs: 300,
      maxVUs: 1500,
    },
  },
  thresholds: {
    http_req_failed: ['rate<0.01'],
    http_req_duration: ['p(95)<2000', 'p(99)<5000'],
    checks: ['rate>0.99'],
  },
};

export default function () {
  const response = http.get(`${baseUrl}/orders/${ticketId}/${quantity}`, {
    tags: { endpoint: 'place_order' },
    timeout: '10s',
  });

  const body = response.body.trim().toLowerCase();
  const validResponse = response.status === 200 && (body === 'true' || body === 'false');

  check(response, {
    'order API returns HTTP 200': (r) => r.status === 200,
    'order API returns boolean body': () => validResponse,
  });

  if (!validResponse) {
    unexpectedResponses.add(1);
  } else if (body === 'true') {
    acceptedOrders.add(1);
  } else {
    // false là kết quả nghiệp vụ hợp lệ (ví dụ hết vé hoặc tranh chấp tồn kho).
    rejectedOrders.add(1);
  }
}
