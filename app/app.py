import logging
import random
import time

from flask import Flask, jsonify
from prometheus_flask_exporter import PrometheusMetrics

app = Flask(__name__)
# Tự động expose /metrics + đếm request count/latency cho mọi route
metrics = PrometheusMetrics(app)

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger("tiny-service")


@app.route("/")
def home():
    logger.info("Health check hit")
    return jsonify(status="ok", service="tiny-service")


@app.route("/work")
@metrics.summary("work_latency_seconds", "Latency of /work endpoint")
def work():
    delay = random.uniform(0.05, 0.5)
    time.sleep(delay)
    logger.info("Processed /work in %.3fs", delay)
    return jsonify(result="done", delay_seconds=round(delay, 3))


@app.route("/error")
def error():
    logger.error("Simulated error triggered on /error")
    return jsonify(error="something went wrong"), 500


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000)
