#!/usr/bin/env bash
# 서버 상태를 한 번에 본다(infra #10). 읽기만 하고 아무것도 바꾸지 않는다.
#   cd ~/jipge/jipge-infra && ./scripts/health.sh
# 모두 정상이면 끝에 "모두 정상", 하나라도 문제가 있으면 ❌ 줄과 함께 종료 코드 1.
# 로그 내용은 출력하지 않고 오류 줄 수만 센다(사용자 입력이 섞일 수 있어서).
set -euo pipefail

cd "$(dirname "$0")/.."
DC=(docker compose -f docker-compose.yml -f docker-compose.prod.yml --profile app)
SITE="https://jipge.kro.kr"
DOMAIN="jipge.kro.kr"
FAIL=0

ok() { printf '  ✅ %s\n' "$1"; }
warn() { printf '  ⚠️  %s\n' "$1"; }
bad() {
  printf '  ❌ %s\n' "$1"
  FAIL=1
}
# HTTP 상태 코드만 받는다. 연결 실패는 000
code() { curl -s -o /dev/null -w '%{http_code}' --max-time 5 "$1" || true; }

echo "[1] 컨테이너 6개"
for s in db valkey backend ai frontend nginx; do
  state="$("${DC[@]}" ps --format '{{.State}}' "$s" 2>/dev/null || true)"
  if [ "$state" = "running" ]; then
    ok "$s 켜짐"
  else
    bad "$s ${state:-없음} → \$DC logs --tail 50 $s"
  fi
done

echo "[2] 서버 안에서 앱 확인"
c="$(code http://127.0.0.1:8080/actuator/health)"
if [ "$c" = "200" ]; then ok "backend 정상 (DB·Valkey 연결 포함)"; else bad "backend $c → \$DC logs --tail 50 backend"; fi
c="$(code http://127.0.0.1:8000/health/ready)"
if [ "$c" = "200" ]; then ok "ai 정상 (DB 연결 포함)"; else bad "ai $c → \$DC logs --tail 50 ai"; fi

echo "[3] 밖에서 보는 주소 (Nginx 거쳐서)"
c="$(code "$SITE/")"
if [ "$c" = "200" ]; then ok "화면 $SITE"; else bad "화면 $c"; fi
c="$(code "$SITE/api/v1/terms")"
if [ "$c" = "200" ]; then ok "Nginx → backend"; else bad "Nginx → backend $c (502면 \$DC restart nginx)"; fi
# 로그인 없이 부르면 ai가 401로 답한다. 401이면 ai까지 닿은 것
c="$(code "$SITE/ai/v1/addresses?keyword=test")"
if [ "$c" = "401" ]; then ok "Nginx → ai"; else bad "Nginx → ai $c (502면 \$DC restart nginx)"; fi

echo "[4] HTTPS 인증서"
end="$(echo | openssl s_client -connect "$DOMAIN:443" -servername "$DOMAIN" 2>/dev/null |
  openssl x509 -noout -enddate 2>/dev/null | cut -d= -f2 || true)"
if [ -n "$end" ]; then
  days=$(( ($(date -d "$end" +%s) - $(date +%s)) / 86400 ))
  if [ "$days" -ge 14 ]; then ok "만료까지 ${days}일"; else warn "만료까지 ${days}일 → README HTTPS 갱신"; fi
else
  bad "인증서를 읽지 못함"
fi

echo "[5] 디스크·메모리"
disk="$(df --output=pcent / | tail -1 | tr -dc '0-9')"
if [ "$disk" -lt 80 ]; then ok "디스크 ${disk}% 사용"; else warn "디스크 ${disk}% 사용 → docker image prune"; fi
mem="$(free -m | awk '/^Mem:/ {print $7}')"
if [ "$mem" -ge 300 ]; then ok "남은 메모리 ${mem}MB"; else warn "남은 메모리 ${mem}MB"; fi

echo "[6] 최근 1시간 오류 줄 수 (내용은 \$DC logs로 보기)"
for s in backend ai nginx; do
  n="$("${DC[@]}" logs --since 1h --no-color "$s" 2>/dev/null | grep -cE 'ERROR|Traceback|\[error\]|\[emerg\]' || true)"
  if [ "${n:-0}" -eq 0 ]; then ok "$s 0줄"; else warn "$s ${n}줄 → \$DC logs --since 1h $s | grep -E 'ERROR|Traceback|error'"; fi
done

echo
if [ "$FAIL" -eq 0 ]; then echo "모두 정상"; else echo "❌ 줄을 확인하세요"; exit 1; fi
