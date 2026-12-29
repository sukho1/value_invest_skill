#!/usr/bin/env bash
# Batch analysis (value-investing skill parts 1-2) for valuesider holdings with >3 gurus.
# Resume-safe: skips tickers already in done.txt. Validates each output file.
set -uo pipefail

ROOT=$(cd "$(dirname "$0")/../.." && pwd)
CSV=${CSV:-$ROOT/knowledge/valuesider_holdings_gt3_2026-12-28.csv}
OUT=${OUT:-$ROOT/knowledge/valuesider-2026-12-28}
CONC=${CONC:-8}
mkdir -p "$OUT/stocks" "$OUT/logs"
DONE="$OUT/done.txt"; FAIL="$OUT/failed.txt"
touch "$DONE" "$FAIL"

export IS_SANDBOX=1
export CLAUDE_CODE_MAX_CONTEXT_TOKENS=131072
export PATH="/root/bin:$PATH"
# 可选：MODEL=codex/gpt-6.2-sol 等显式指定单模型；不设时沿用 magpie 默认路由。
MODEL_ARGS=()
[ -n "${MODEL:-}" ] && MODEL_ARGS=(--model "$MODEL")

python3 - "$CSV" > "$OUT/queue.tsv" <<'PY'
import csv, sys
with open(sys.argv[1], encoding='utf-8-sig', newline='') as fh:
    for row in csv.DictReader(fh):
        print('\t'.join([row['rank'], row['ticker'], row['name'], row['gurus']]))
PY

run_one() {
  local rank=$1 ticker=$2 name=$3 gurus=$4
  local slug; slug=$(printf '%s' "$ticker" | tr -c 'A-Za-z0-9._-' '_')
  local out="$OUT/stocks/$slug.md" log="$OUT/logs/$slug.log" prompt="$OUT/logs/$slug.prompt"
  grep -qxF "$ticker" "$DONE" 2>/dev/null && return 0
  local attempt rc chars
  for attempt in 1 2; do
    sed -e "s|__TICKER__|$ticker|g" -e "s|__NAME__|$name|g" -e "s|__GURUS__|$gurus|g" \
      "$ROOT/tools/valuesider_analyze/prompt.md.tmpl" > "$prompt"
    ( cd "$ROOT" && timeout 1500 claude -p ${MODEL_ARGS[@]+"${MODEL_ARGS[@]}"} --dangerously-skip-permissions < "$prompt" > "$out" 2> "$log" )
    rc=$?
    chars=$(wc -m < "$out")
    if [ "$rc" -eq 0 ] && grep -q '^VERDICT:' "$out" && grep -q '第一部分' "$out" && grep -q '第二部分' "$out" && [ "$chars" -ge 600 ]; then
      echo "$ticker" >> "$DONE"
      echo "[ok] $ticker chars=$chars attempt=$attempt"
      return 0
    fi
    echo "[retry] $ticker attempt=$attempt rc=$rc chars=$chars"
  done
  echo "$ticker" >> "$FAIL"
  echo "[fail] $ticker"
}

total=$(wc -l < "$OUT/queue.tsv")
echo "queue=$total conc=$CONC"
start=$(date +%s)
while IFS=$'\t' read -r rank ticker name gurus; do
  while [ "$(jobs -rp | wc -l)" -ge "$CONC" ]; do wait -n; done
  run_one "$rank" "$ticker" "$name" "$gurus" &
done < "$OUT/queue.tsv"
wait

python3 - "$CSV" "$OUT" <<'PY'
import csv, os, sys, datetime
csv_path, out = sys.argv[1], sys.argv[2]
rows = []
with open(csv_path, encoding='utf-8-sig', newline='') as fh:
    for r in csv.DictReader(fh):
        slug = ''.join(c if (c.isalnum() or c in '._-') else '_' for c in r['ticker'])
        p = os.path.join(out, 'stocks', slug + '.md')
        verdict, head = '缺失', ''
        if os.path.exists(p):
            txt = open(p, encoding='utf-8', errors='replace').read()
            for line in txt.splitlines():
                if line.startswith('VERDICT:'):
                    verdict = line.split(':', 1)[1].strip()
                    break
            lines = [l.strip() for l in txt.splitlines() if l.strip()]
            for i, l in enumerate(lines):
                if l.startswith('### 第一部分') and i + 1 < len(lines):
                    head = lines[i + 1][:80]
                    break
        rows.append((r, verdict, head))
order = {'符合': 0, '存疑': 1, '不符合': 2, '缺失': 3}
rows.sort(key=lambda x: (order.get(x[1], 9), -int(x[0]['gurus'])))
summary = os.path.join(out, 'summary.md')
with open(summary, 'w', encoding='utf-8') as fh:
    fh.write('# Valuesider 持有人数 > 3 股票：价值投资前两部分判断\n\n')
    fh.write('数据：valuesider.com/screener/holdings，2026-12-28；框架：value-investing skill 第一、二部分（含自我问诘）。\n\n')
    from collections import Counter
    cnt = Counter(v for _, v, _ in rows)
    fh.write('总计 %d 只：符合 %d，存疑 %d，不符合 %d，缺失 %d。\n\n' % (
        len(rows), cnt.get('符合', 0), cnt.get('存疑', 0), cnt.get('不符合', 0), cnt.get('缺失', 0)))
    fh.write('| 排名 | 代码 | 公司 | 持有人数 | 判定 | 垄断性核心判断 |\n|---|---|---|---:|---|---|\n')
    for r, v, h in rows:
        fh.write('| %s | %s | %s | %s | %s | %s |\n' % (r['rank'], r['ticker'], r['name'].replace('|', '/'), r['gurus'], v, h.replace('|', '/')))
report = os.path.join(out, 'report.md')
with open(report, 'w', encoding='utf-8') as fh:
    fh.write('# Valuesider 持有人数 > 3：逐股判断（价值投资第一、二部分）\n\n')
    fh.write('生成时间：%s\n\n' % datetime.datetime.now().strftime('%Y-%m-%d %H:%M'))
    with open(summary, encoding='utf-8') as s:
        fh.write(s.read())
    fh.write('\n---\n\n')
    for r, v, h in rows:
        slug = ''.join(c if (c.isalnum() or c in '._-') else '_' for c in r['ticker'])
        p = os.path.join(out, 'stocks', slug + '.md')
        if os.path.exists(p):
            fh.write('## %s（%s）— 持有人数 %s — %s\n\n' % (r['ticker'], r['name'], r['gurus'], v))
            fh.write(open(p, encoding='utf-8', errors='replace').read().strip() + '\n\n')
print('summary:', summary)
PY

ok=$(wc -l < "$DONE"); bad=$(wc -l < "$FAIL")
echo "done=$ok failed=$bad elapsed=$(( $(date +%s) - start ))s"
echo "COMPLETE done=$ok failed=$bad" > "$OUT/COMPLETE"
