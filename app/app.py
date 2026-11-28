"""Sample app for the ECS Fargate platform.

A deliberately tiny Flask service: a root page and a /health endpoint
suitable as an ALB health check. No business logic, no secrets.
"""
import os

from flask import Flask, jsonify

app = Flask(__name__)


@app.route("/")
def index():
    return jsonify(
        service="ecs-fargate-sample-app",
        status="ok",
        message="Hello from ECS Fargate.",
    )


@app.route("/health")
def health():
    return jsonify(status="healthy"), 200


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.environ.get("PORT", "8000")))
