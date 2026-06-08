#!/usr/bin/env bash
# Append one row to .plans/changelog.csv
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../../../.." && pwd)"
CSV="${ROOT}/.plans/changelog.csv"

PHASE=""
CATEGORY=""
AREA=""
SUMMARY=""
DETAIL=""
RATIONALE=""
AUTHOR="Luiz Otávio"
STATUS="implemented"
TIMESTAMP=""

usage() {
  echo "Usage: log-changelog.sh --phase P --category C --area A --summary S --detail D --rationale R [--status S] [--author A] [--timestamp T]"
  exit 1
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --phase) PHASE="$2"; shift 2 ;;
    --category) CATEGORY="$2"; shift 2 ;;
    --area) AREA="$2"; shift 2 ;;
    --summary) SUMMARY="$2"; shift 2 ;;
    --detail) DETAIL="$2"; shift 2 ;;
    --rationale) RATIONALE="$2"; shift 2 ;;
    --author) AUTHOR="$2"; shift 2 ;;
    --status) STATUS="$2"; shift 2 ;;
    --timestamp) TIMESTAMP="$2"; shift 2 ;;
    -h|--help) usage ;;
    *) echo "Unknown option: $1"; usage ;;
  esac
done

[[ -n "$PHASE" && -n "$CATEGORY" && -n "$AREA" && -n "$SUMMARY" && -n "$DETAIL" && -n "$RATIONALE" ]] || usage

if [[ -z "$TIMESTAMP" ]]; then
  TIMESTAMP="$(TZ='America/Sao_Paulo' date '+%Y-%m-%dT%H:%M:%S%:z')"
fi

mkdir -p "$(dirname "$CSV")"

if [[ ! -f "$CSV" ]]; then
  echo "id,timestamp,phase,category,area,summary,detail,rationale,author,status" > "$CSV"
fi

NEXT_ID=1
if [[ $(wc -l < "$CSV") -gt 1 ]]; then
  NEXT_ID=$(tail -n +2 "$CSV" | cut -d',' -f1 | sort -n | tail -1)
  NEXT_ID=$((NEXT_ID + 1))
fi

csv_escape() {
  local val="$1"
  if [[ "$val" == *','* || "$val" == *'"'* || "$val" == *$'\n'* ]]; then
    val="${val//\"/\"\"}"
    printf '"%s"' "$val"
  else
    printf '%s' "$val"
  fi
}

ROW="$(printf '%s,' "$NEXT_ID")"
ROW+="$(csv_escape "$TIMESTAMP"),"
ROW+="$(csv_escape "$PHASE"),"
ROW+="$(csv_escape "$CATEGORY"),"
ROW+="$(csv_escape "$AREA"),"
ROW+="$(csv_escape "$SUMMARY"),"
ROW+="$(csv_escape "$DETAIL"),"
ROW+="$(csv_escape "$RATIONALE"),"
ROW+="$(csv_escape "$AUTHOR"),"
ROW+="$(csv_escape "$STATUS")"

echo "$ROW" >> "$CSV"
echo "Logged changelog #${NEXT_ID}: ${SUMMARY}"
