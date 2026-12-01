#!/usr/bin/env bash
# Pubblica l'esito della build sul ramo `ci-results` (result.md), cosi' si legge senza aprire Actions.
# uso: publish_results.sh <esito> <log> [cartella risultati test]
set -uo pipefail
OUTCOME=$1; LOG=$2; RESULTS=${3:-}
OUT=$(mktemp -d)
{
  echo "# Esito: $OUTCOME"
  echo
  echo "- commit: $GITHUB_SHA"
  echo "- run: $GITHUB_RUN_NUMBER ($GITHUB_SERVER_URL/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID)"
  echo "- data: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo
  echo "## Test"
  echo '```'
  python3 - "$RESULTS" <<'PY'
import sys, glob, xml.etree.ElementTree as ET
tot = fail = 0
lines = []
d = sys.argv[1]
for f in sorted(glob.glob(d + "/**/*.xml", recursive=True)) if d else []:
    try:
        root = ET.parse(f).getroot()
    except Exception:
        continue
    for case in root.iter("testcase"):
        tot += 1
        name = case.get("classname", "").split(".")[-1] + "." + case.get("name", "")
        bad = case.find("failure") if case.find("failure") is not None else case.find("error")
        if bad is not None:
            fail += 1
            lines.append("FAIL " + name + "\n     " + (bad.get("message") or bad.text or "")[:1500])
        else:
            lines.append("PASS " + name)
print(f"{tot} test, {fail} falliti")
print("\n".join(lines))
PY
  echo '```'
  echo
  echo "## Errori nel log"
  echo '```'
  grep -nE "error:|BUILD FAILED|TEST FALLITI|FAILED|fatal|XCTAssert.*failed" "$LOG" | grep -v "^.*warning:" | head -80
  echo '```'
  echo
  echo "## Fine del log"
  echo '```'
  tail -n 80 "$LOG"
  echo '```'
} > "$OUT/result.md" 2>&1
cd "$OUT"
git init -q
git checkout -q -b ci-results
git add result.md
git -c user.name="ci" -c user.email="ci@users.noreply.github.com" commit -qm "Esito build $GITHUB_RUN_NUMBER: $OUTCOME"
git push -q -f "https://x-access-token:${GITHUB_TOKEN}@github.com/${GITHUB_REPOSITORY}.git" ci-results || echo "push dei risultati non riuscito"
