# Observability Stack: Prometheus + Grafana + Loki + Jaeger

Hệ thống quan sát cho một service mẫu (Flask), bao phủ đủ 3 trụ cột
observability: metrics (Prometheus), log (Loki), và distributed tracing
(Jaeger), hợp nhất qua Grafana. Toàn bộ chạy local bằng Docker Compose.

## Kiến trúc

| Thành phần | Vai trò |
|---|---|
| tiny-service | Flask service mẫu, expose `/metrics`, ghi log ra stdout, gửi trace qua OTLP |
| Prometheus | Scrape metrics từ tiny-service theo chu kỳ |
| Loki + Promtail | Promtail đọc log container qua Docker socket, đẩy vào Loki lưu trữ |
| Jaeger | Nhận và lưu trữ distributed trace qua OTLP |
| Grafana | Dashboard hợp nhất, datasource Prometheus/Loki/Jaeger được provisioning sẵn |

## Yêu cầu hệ thống

- Docker + Docker Compose (`docker --version`, `docker compose version`)
- RAM trống ít nhất ~4GB
- Cổng trống: 3000, 3100, 4317, 4318, 8000, 9090, 16686

## Khởi động

Mặc định Grafana dùng `admin`/`admin`. Muốn đổi mật khẩu, copy `.env.example`
thành `.env` rồi sửa `GF_SECURITY_ADMIN_PASSWORD` (`.env` không bị commit lên git).

```bash
cd observability-lab
docker compose up -d --build
```

Kiểm tra trạng thái container:

```bash
docker compose ps
```

## Tạo traffic mẫu

```bash
for i in $(seq 1 50); do
  curl -s http://localhost:8000/ > /dev/null
  curl -s http://localhost:8000/work > /dev/null
  curl -s http://localhost:8000/error > /dev/null
  sleep 0.2
done
```

## Truy cập các thành phần

| Thành phần | URL | Ghi chú |
|---|---|---|
| tiny-service | http://localhost:8000 | Service đang chạy |
| Prometheus | http://localhost:9090 | Query `flask_http_request_total` trong tab Graph |
| Grafana | http://localhost:3000 (`admin`/`admin`) | Datasource Prometheus/Loki/Jaeger đã nối sẵn |
| Jaeger UI | http://localhost:16686 | Chọn service `tiny-service`, Find Traces |

## Cấu trúc thư mục

```
observability-lab/
├── docker-compose.yml
├── prometheus/prometheus.yml       # target cần scrape
├── promtail/promtail-config.yml    # đọc log container, đẩy vào Loki
├── grafana/provisioning/...        # tự nối datasource khi Grafana khởi động
└── app/                            # tiny Flask service (có /metrics, log, OTel trace)
```

## Dừng hệ thống

```bash
docker compose down -v
```
