# {{ ansible_managed }}

# fluent-bit's built-in HTTP server (bootstrap role, :2020).
# Prometheus relabels prometheus_metrics_path onto __metrics_path__.
services {
  name = "fluent-bit"
  id   = "fluent-bit"
  port = 2020

  meta {
    prometheus_scrape       = "true"
    prometheus_metrics_path = "/api/v2/metrics/prometheus"
  }

  check {
    id = "fluent-bit-http"
    http = "http://127.0.0.1:2020"
    interval = "10s"
  }
}
