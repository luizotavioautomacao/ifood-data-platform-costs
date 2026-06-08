#!/usr/bin/env bash
set -euo pipefail

ENDPOINT="${AWS_ENDPOINT_URL:-http://localstack:4566}"
BUCKET="${S3_BUCKET:-cost-data}"
REGION="${AWS_DEFAULT_REGION:-us-east-1}"

echo "Waiting for LocalStack at ${ENDPOINT}..."
for i in $(seq 1 30); do
  if aws --endpoint-url="${ENDPOINT}" s3 ls >/dev/null 2>&1; then
    break
  fi
  sleep 2
done

if ! aws --endpoint-url="${ENDPOINT}" s3 ls >/dev/null 2>&1; then
  echo "ERROR: LocalStack S3 not reachable at ${ENDPOINT}" >&2
  exit 1
fi

if aws --endpoint-url="${ENDPOINT}" s3 ls "s3://${BUCKET}" >/dev/null 2>&1; then
  echo "Bucket s3://${BUCKET} already exists"
else
  aws --endpoint-url="${ENDPOINT}" s3 mb "s3://${BUCKET}" --region "${REGION}"
  echo "Created bucket s3://${BUCKET}"
fi
