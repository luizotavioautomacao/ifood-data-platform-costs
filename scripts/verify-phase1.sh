#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "${ROOT}"

PORT="${AIRFLOW_WEBSERVER_PORT:-8080}"
BUCKET="${S3_BUCKET:-cost-data}"

echo "==> Checking docker compose services"
RUNNING=$(docker compose ps --status running --format '{{.Name}}' | wc -l)
if [[ "${RUNNING}" -lt 4 ]]; then
  echo "ERROR: expected at least 4 running services, got ${RUNNING}" >&2
  docker compose ps
  exit 1
fi
echo "OK: ${RUNNING} services running"

echo "==> Checking Airflow health on :${PORT}"
curl -sf "http://localhost:${PORT}/health" >/dev/null
echo "OK: Airflow healthy"

echo "==> Checking S3 bucket s3://${BUCKET}"
if command -v aws >/dev/null 2>&1; then
  AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test AWS_DEFAULT_REGION=us-east-1 \
    aws --endpoint-url=http://localhost:4566 s3 ls "s3://${BUCKET}" >/dev/null
else
  docker run --rm \
    -e AWS_ACCESS_KEY_ID=test \
    -e AWS_SECRET_ACCESS_KEY=test \
    -e AWS_DEFAULT_REGION=us-east-1 \
    --add-host=host.docker.internal:host-gateway \
    amazon/aws-cli:latest \
    s3 ls "s3://${BUCKET}" --endpoint-url "http://host.docker.internal:4566" >/dev/null
fi
echo "OK: bucket exists"

echo "Phase 1 verification passed."
