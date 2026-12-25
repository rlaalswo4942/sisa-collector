#!/usr/bin/env bash
# 마지막 커밋이 50일을 넘겼으면 fetch_rss.py 첫 줄 숫자를 하나 올려(9 다음은 1) push한다.
set -euo pipefail
age=$(( ($(date +%s) - $(git log -1 --format=%ct)) / 86400 ))
n=$(sed -nE '1s/^# keepalive: ([1-9])[^0-9]*$/\1/p' fetch_rss.py)
[ -n "$n" ] || { echo "fetch_rss.py 첫 줄에 '# keepalive: 숫자'가 없음"; exit 1; }
echo "마지막 변경 ${age}일 전, 지금 숫자 $n"
if [ "$age" -lt 50 ] && [ "${BUMP_NOW:-}" != "true" ]; then exit 0; fi
next=$(( n % 9 + 1 ))
sed -i "1s/[1-9]/$next/" fetch_rss.py
git -c user.name="github-actions[bot]" -c user.email="41898282+github-actions[bot]@users.noreply.github.com" \
  commit -qm "keepalive: $n -> $next" fetch_rss.py
git push -q
echo "숫자 $n -> $next 로 바꿈"
