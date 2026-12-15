#!/usr/bin/env bash
# 一键验证：clean -> build -> test -> demo -> verify -> sql
# 用法：bash scripts/verify.sh   （在项目根目录执行）
set -e

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
EXE="target/release/bin/main.exe"

fail() { echo "[FAIL] $1"; exit 1; }

command -v cjpm >/dev/null 2>&1 || fail "cjpm not found in PATH"
command -v cjc  >/dev/null 2>&1 || fail "cjc not found in PATH"

echo "[1/6] clean (best-effort; Windows may briefly lock test-runner temp files)"
if cjpm clean >/dev/null 2>&1; then
  echo "       clean ok"
else
  echo "       WARN: cjpm clean skipped (locked target/). A rebuild will still validate the project."
fi

echo "[2/6] build"
cjpm build || fail "cjpm build"

echo "[3/6] test"
cjpm test || fail "cjpm test"

echo "[4/6] demo"
[ -x "$EXE" ] || fail "executable not found: $EXE"
"$EXE" || fail "demo"

echo "[5/6] verify (determinism + legality)"
"$EXE" verify || fail "verify"

echo "[6/6] sql integration"
"$EXE" sql || fail "sql"

echo "ALL CHECKS PASSED"
