#!/usr/bin/env bash
# Reproducible verification for Northbank Rehearsal (4D 21.3 LTS)
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TOOL4D="${1:-/Applications/4D 21.3 LTS (100719)/tool4d.app/Contents/MacOS/tool4d}"

echo "=== Northbank Rehearsal verification ==="
echo "Root:    $ROOT_DIR"
echo "tool4d:  $TOOL4D"

mkdir -p "$ROOT_DIR/docs/evidence" "$ROOT_DIR/docs/documents"

if command -v xmllint >/dev/null 2>&1 && [ -f "$ROOT_DIR/.agents/schemas/4dcatalog/base.dtd" ]; then
  echo "[1/5] Validating catalog.4DCatalog against base.dtd..."
  xmllint --noout --nonet --dtdvalid "$ROOT_DIR/.agents/schemas/4dcatalog/base.dtd" "$ROOT_DIR/Project/Sources/catalog.4DCatalog"
  echo "      catalog.4DCatalog DTD valid."
else
  echo "[1/5] Skipping xmllint (tool or DTD not found)."
fi

if command -v boon >/dev/null 2>&1 && [ -f "$ROOT_DIR/.agents/schemas/4dform/formsSchema.json" ]; then
  echo "[2/5] Validating forms..."
  for f in "$ROOT_DIR"/Project/Sources/Forms/*/form.4DForm; do
    boon validate "$ROOT_DIR/.agents/schemas/4dform/formsSchema.json" "$f"
    echo "      OK: $(basename "$(dirname "$f")")/form.4DForm"
  done
else
  echo "[2/5] Skipping boon form schema validation."
fi

SCRATCH_DIR="$(mktemp -d "${TMPDIR:-/tmp}/rehearsal-verify-XXXXXX")"
trap 'rm -rf "$SCRATCH_DIR"' EXIT
cp -R "$ROOT_DIR/Project" "$SCRATCH_DIR/Project"
mkdir -p "$SCRATCH_DIR/Data" "$SCRATCH_DIR/docs/evidence" "$SCRATCH_DIR/docs/documents"

PROJECT_FILE="$SCRATCH_DIR/Project/Rehearsal.4DProject"
DATA_FILE="$SCRATCH_DIR/Data/Rehearsal.4DD"

echo "[3/5] Compiling with tool4d..."
"$TOOL4D" \
  --project="$PROJECT_FILE" \
  --dataless \
  --skip-onstartup \
  --startup-method=CLI_CompileCheck

cp "$SCRATCH_DIR/docs/evidence/compile-results.json" "$ROOT_DIR/docs/evidence/compile-results.json"

python3 - "$ROOT_DIR/docs/evidence/compile-results.json" <<'PY'
import json, sys
with open(sys.argv[1], "r", encoding="utf-8-sig") as fh:
    data = json.load(fh)
errors = [e for e in data.get("errors", []) if e.get("isError") is not False]
warnings = [e for e in data.get("errors", []) if e.get("isError") is False]
print(f"      Compile success={data.get('success')} | errors={len(errors)} | warnings={len(warnings)}")
for e in errors:
    print(f"      [ERROR] {e.get('code', {}).get('path', '')} L{e.get('line', 0)}: {e.get('message', '')}")
if not data.get("success") or errors:
    sys.exit(1)
PY

echo "[4/5] Running acceptance tests and native PDFs..."
"$TOOL4D" \
  --project="$PROJECT_FILE" \
  --data="$DATA_FILE" \
  --create-data \
  --skip-onstartup \
  --startup-method=CLI_RunAcceptanceTests

cp "$SCRATCH_DIR/docs/evidence/acceptance-results.json" "$ROOT_DIR/docs/evidence/acceptance-results.json"
cp "$SCRATCH_DIR"/docs/documents/*.pdf "$ROOT_DIR/docs/documents/" 2>/dev/null || true
cp "$SCRATCH_DIR/docs/evidence/external-evidence.json" "$ROOT_DIR/docs/evidence/external-evidence.json" 2>/dev/null || true

python3 - "$ROOT_DIR/docs/evidence/acceptance-results.json" <<'PY'
import json, sys
with open(sys.argv[1], "r", encoding="utf-8-sig") as fh:
    data = json.load(fh)
print(f"      Suite: {data['passed']}/{data['total']} passed in {data['durationMs']} ms")
for t in data["tests"]:
    mark = "PASS" if t["passed"] else "FAIL"
    print(f"      [{mark}] {t['name']}: {t['detail']}")
if not data.get("allPassed"):
    sys.exit(1)
PY

echo "[5/5] Persistence across restart..."
"$TOOL4D" \
  --project="$PROJECT_FILE" \
  --data="$DATA_FILE" \
  --skip-onstartup \
  --startup-method=CLI_VerifyPersistence \
  --user-param=write

"$TOOL4D" \
  --project="$PROJECT_FILE" \
  --data="$DATA_FILE" \
  --skip-onstartup \
  --startup-method=CLI_VerifyPersistence \
  --user-param=verify

cp "$SCRATCH_DIR/docs/evidence/persistence-write.json" "$ROOT_DIR/docs/evidence/persistence-write.json" 2>/dev/null || true
cp "$SCRATCH_DIR/docs/evidence/persistence-results.json" "$ROOT_DIR/docs/evidence/persistence-results.json"

python3 - "$ROOT_DIR/docs/evidence/persistence-results.json" <<'PY'
import json, sys
with open(sys.argv[1], "r", encoding="utf-8-sig") as fh:
    data = json.load(fh)
print(f"      Persistence: passed={data['passed']} — {data['detail']}")
if not data.get("passed"):
    sys.exit(1)
PY

echo "=== All Northbank Rehearsal verifications passed ==="
