# jipge-infra

개발용 DB(PostgreSQL 17 + PostGIS + pgvector)와 Valkey를 Docker로 실행해요.
버전은 [VERSIONS.md](VERSIONS.md)를 봐 주세요.

## 1. 처음 한 번만

1. **Docker Desktop 설치**
   - https://www.docker.com/products/docker-desktop/ 에서 Windows용 설치
   - 실행했을 때 왼쪽 아래에 **Engine running**(초록색)이 보이면 완료
2. **이 레포 받기**
   ```
   git clone https://github.com/team-soragae/jipge-infra.git
   cd jipge-infra
   ```
3. **비밀번호 파일 만들기** (`.env.example`을 복사해서 `.env` 만들기)
   ```
   Copy-Item .env.example .env
   ```

## 2. 켜기

```
docker compose up -d --build
```

처음에는 이미지를 받느라 몇 분 걸려요. 다음부터는 금방 켜져요.

## 3. 잘 켜졌는지 확인

```
docker compose ps
```
`db`, `valkey` 두 개가 `Up`(또는 `running`)이면 OK예요.

```
docker compose exec db psql -U postgres -d jipge -c "\dx" -c "\dn"
```
- 확장 목록에 `postgis`, `vector`가 있어야 해요.
- 스키마 목록에 `jipge_back`, `jipge_ai`가 있어야 해요.

## 4. 끄기

```
docker compose down
```
데이터는 남아 있어요. 다시 `docker compose up -d` 하면 그대로 켜져요.

## 5. 완전 초기화 (필요할 때만)

```
docker compose down -v
```
⚠️ DB 데이터가 **전부 지워져요.** `01-init.sh`나 `.env` 비밀번호를 바꿨을 때만 써요.

## 매일 사용법

백엔드, AI처럼 **DB를 쓰는 작업을 할 때는 Docker를 켜 둬야 해요.** DB와 Valkey가 Docker 안에서 돌아가기 때문이에요.

**작업 시작할 때**
1. Docker Desktop 실행 (왼쪽 아래 **Engine running** 확인)
2. 이 폴더에서 실행
   ```
   docker compose up -d
   ```
   처음이 아니면 몇 초면 켜져요.

**작업하는 동안**
- 코드는 평소처럼 IntelliJ나 VS Code에서 실행해요. Docker 안에는 DB와 Valkey만 있어요.
- 코드는 `localhost:15432`(DB), `localhost:16379`(Valkey)로 접속해요.
- 터미널을 닫아도 DB는 계속 켜져 있어요.

**작업 끝날 때 (선택)**
```
docker compose down
```
데이터는 남아 있어요. 안 끄고 컴퓨터를 꺼도 괜찮아요.

| 누구 | Docker 켜야 해? |
| --- | --- |
| 백엔드, AI | ✅ 코드를 실행할 때 |
| 프론트 | 화면만 만들 때는 ❌, 내 컴퓨터에서 백엔드를 같이 켤 때만 ✅ |

> 💡 DB는 **각자 컴퓨터에 따로** 있어요. 내가 넣은 데이터는 다른 사람 DB에 안 보여요. 대신 버전, 계정, 스키마 같은 **구조는 모두 같아요.**

## 앱까지 같이 켜기 (선택)

평소에는 DB와 Valkey만 켜고, 백엔드와 AI 서버는 IntelliJ나 `uv run`으로 실행해요.
전체 흐름 확인처럼 **백엔드·AI 서버·화면·Nginx까지 Docker로 한 번에 켜고 싶을 때만** 아래처럼 해요.

1. 레포 5개가 같은 폴더에 나란히 있어야 해요. (`jipge-backend`, `jipge-ai`, `jipge-frontend` 폴더의 코드로 이미지를 만들어요)
   세 폴더에서 각각 `git pull`로 최신 코드를 받아요. 지금 체크아웃된 브랜치의 코드 그대로 이미지가 만들어지기 때문이에요.
2. IntelliJ로 켠 Spring, `uv run`으로 켠 AI 서버는 **먼저 꺼요.** 같은 포트(8080, 8000)를 쓰기 때문이에요.
3. `.env`에 `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET`이 있는지 확인해요. 없으면 `.env.example`에서 복사해요. (가상 값이어도 서버는 켜져요)
4. 켜기
   ```
   docker compose --profile app up -d --build
   ```
5. 서버마다 켜졌는지 확인
   ```
   curl http://localhost:8080/actuator/health
   curl http://localhost:8000/health
   ```
   `"status":"UP"`, `"status":"ok"`가 나오면 OK예요.
   두 주소는 서버에 바로 붙는 주소라서 Nginx를 거치지 않아요.
6. Nginx를 거쳐 한 바퀴 도는지 확인 (Git Bash)
   ```
   curl -s -o /dev/null -w "frontend %{http_code}\n" http://localhost/
   curl -s -o /dev/null -w "backend %{http_code}\n" http://localhost/api/v1/me
   EVENTS=$(curl -s -X POST http://localhost/ai/v1/conversations/test-1/turns \
     -H "Content-Type: application/json" \
     -d '{"clientMessageId":"m1","input":{"type":"message","text":"강남 근처 원룸 추천해줘"}}' \
     | sed -E 's/.*"eventsUrl":"([^"]+)".*/\1/')
   curl -N "http://localhost$EVENTS"
   ```
   - `frontend 200`: `/`가 화면으로 가요.
   - `backend 401`: `/api/`가 백엔드로 가요. 로그인을 안 해서 401이 맞아요. 502나 404가 나오면 경로 문제예요.
   - 마지막 명령은 턴을 접수하고 SSE 이벤트를 받아요. `status` → `card` → `token` 여러 개 → `done` 순서로 하나씩 찍히고 `done`에서 끝나면 OK예요. 이벤트가 한꺼번에 몰려서 나오면 Nginx 버퍼링 설정을 확인해요.
7. 확인이 끝나면 앱만 끄기 (DB와 Valkey는 그대로)
   ```
   docker compose --profile app stop nginx frontend backend ai
   ```

> 💡 다른 레포 코드를 받아 온(`git pull`) 뒤에는 `--build`를 붙여야 새 코드로 이미지가 다시 만들어져요.

## 서버(EC2)에서 켜기 (배포 담당)

서버는 이 레포의 `docker-compose.yml` 위에 **`docker-compose.prod.yml`을 겹쳐서** 켜요. 로컬과 다른 점은 이 파일 맨 위에 적어 두었어요(백엔드 prod 프로필, Valkey 비밀번호, 80 포트 공개 등).
서버 정보는 `VERSIONS.md`, 비밀값 이름은 `ENV.md`를 봐요. **비밀값은 서버의 `jipge-infra/.env`에만 있어요.**

아래 명령은 모두 서버(`ubuntu@...`)에서 실행해요. 길어서 `-f docker-compose.yml -f docker-compose.prod.yml --profile app`을 줄여 `$DC`로 적어요.

```bash
DC="docker compose -f docker-compose.yml -f docker-compose.prod.yml --profile app"
```

### 처음 한 번

1. 레포 4개를 나란히 받아요. (`jipge-docs`는 필요 없어요)
   ```bash
   mkdir -p ~/jipge && cd ~/jipge
   git clone -b main https://github.com/team-soragae/jipge-infra.git
   git clone -b dev https://github.com/team-soragae/jipge-backend.git
   git clone -b dev https://github.com/team-soragae/jipge-ai.git
   git clone -b dev https://github.com/team-soragae/jipge-frontend.git
   ```
2. `jipge-infra/.env`를 만들어요. `.env.example`을 복사하고 `chmod 600`으로 나만 읽게 해요.
   - DB 비밀번호 3개, `VALKEY_PASSWORD`: `openssl rand -hex 24`로 새로 만들어요(개발용 값을 쓰지 않아요).
   - `JWT_PRIVATE_KEY`: jipge-backend `.env.example`에 적힌 명령으로 만들어요.
   - `CONTRACT_DOCUMENT_KEY`: `openssl rand -base64 32 | tr '+/' '-_'`로 만들어요(계약 서류 암호화 키, 없으면 켜지지 않아요). Fernet 형식이라 `tr`로 `+`, `/`를 바꿔야 해요. 안 바꾸면 ai가 "형식이 틀립니다"로 켜지지 않아요.
   - `DATA_ENCRYPTION_KEY`: `openssl rand -base64 32`로 만들어요(소득·자산 암호화 키, 잃어버리면 저장된 값을 못 읽어요).
   - `INTERNAL_AI_API_TOKEN`, `INTERNAL_AI_WORKER_TOKEN`: `openssl rand -hex 32`로 하나씩 만들어 서로 다른 값으로 넣어요.
   - API 키: `nano .env`로 직접 붙여 넣어요(명령 기록에 남지 않게).
   - LLM·임베딩 키(`ANTHROPIC_API_KEY`, `OPENAI_API_KEY`, `GOOGLE_API_KEY`): 쓰는 제공사 키만 **운영용으로 따로 발급해서** 넣어요. 비어 있어도 서버는 켜지지만 그 기능(대화, 법령 검색)이 실패해요.
   - 만든 값은 배포 담당 비밀번호 관리자에도 저장해요. **DB 비밀번호는 DB를 처음 켤 때 정해져서 나중에 바꾸기 어려워요.**
3. 설정 확인. 아무것도 나오지 않으면 OK예요. 빠진 비밀값이 있으면 이름을 알려 주고 멈춰요.
   ```bash
   cd ~/jipge/jipge-infra
   $DC config -q
   ```

### 켜기 · 새 코드로 다시 켜기

1. 코드 받기: 네 폴더에서 각각 `git pull`
2. 이미지 만들기. 서버 메모리가 4GB라서 **하나씩** 빌드해요(백엔드가 가장 오래 걸려요, 5~10분).
   ```bash
   $DC build db
   $DC build backend
   $DC build ai
   $DC build frontend
   ```
3. 켜기. 바뀐 컨테이너만 다시 켜져요.
   ```bash
   $DC up -d
   ```
4. AI DB 마이그레이션. 백엔드 테이블은 Spring이 켜질 때 자동으로 만들어요.
   ```bash
   $DC exec ai alembic upgrade head
   ```
5. backend·ai를 새로 켰으면 Nginx도 다시 켜요. Nginx는 켜질 때 찾은 컨테이너 주소를 계속 써서, 안 하면 `502 Bad Gateway`가 나요.
   ```bash
   $DC restart nginx
   ```

### 이미지로 배포하기 (CI가 만든 이미지 받기)

각 레포 `main`에 머지되면 CI가 이미지를 `ghcr.io/team-soragae/jipge-*`에 `sha-<커밋 7자리>` 태그로 올려요([공통 CI](#공통-ci-이미지-빌드--ghcr)). 서버는 빌드하지 않고 받아서 켜기만 해요. 서버 메모리(4GB)를 빌드에 쓰지 않아서 사용자가 있을 때도 배포할 수 있고, 되돌릴 때도 태그만 바꾸면 돼요.

1. 태그 확인: 각 레포 `main` 최신 커밋의 앞 7자리예요. 그 커밋의 CI `image` 작업이 초록색이어야 이미지가 있어요.
   ```bash
   for r in backend ai frontend; do git -C ../jipge-$r fetch -q origin && echo "$r sha-$(git -C ../jipge-$r rev-parse --short=7 origin/main)"; done
   ```
2. 서버 `.env`에 태그 적기 (`nano .env`)
   ```
   BACKEND_IMAGE_TAG=sha-xxxxxxx
   AI_IMAGE_TAG=sha-xxxxxxx
   FRONTEND_IMAGE_TAG=sha-xxxxxxx
   ```
3. 이미지 받기
   ```bash
   $DC pull backend ai frontend
   ```
   - `denied`·`unauthorized`가 나오면 패키지가 비공개예요. 배포 담당이 `read:packages` 권한 토큰으로 한 번 로그인해요(`docker login ghcr.io -u <GitHub 아이디>`, 비밀번호 칸에 토큰). 토큰은 채팅·문서에 적지 않아요.
4. 켜기 → AI DB 마이그레이션 → Nginx 다시 켜기 (위 "켜기 · 새 코드로 다시 켜기"의 3~5번과 같아요)
   ```bash
   $DC up -d
   $DC exec ai alembic upgrade head
   $DC restart nginx
   ```

- **되돌리기**: `.env`의 태그를 전에 쓰던 값으로 바꾸고 3~4번을 다시 해요. 전 태그는 배포할 때마다 기록해 둬요.
- **서버에서 빌드하는 방법으로 돌아가기**: `.env`의 세 태그를 지우거나 주석 처리하고 "켜기 · 새 코드로 다시 켜기"대로 해요. 태그가 남아 있는 채로 `$DC build`를 하면 서버에서 만든 이미지에 CI 태그 이름이 붙어 헷갈려요.

### 잘 켜졌는지 확인

| 확인 | 명령 / 주소 | 정상 |
| --- | --- | --- |
| 컨테이너 6개 | `$DC ps` | 모두 `Up` |
| 백엔드 프로필 | `$DC logs backend \| grep -i profile` | `"prod"` |
| 화면 | 브라우저 `https://jipge.kro.kr` | 첫 화면, 주소창 자물쇠 |
| http·www 넘기기 | 브라우저 `http://www.jipge.kro.kr` | `https://jipge.kro.kr`로 바뀜 |
| 백엔드 → DB | 브라우저 `https://jipge.kro.kr/api/v1/terms` | 약관 목록 JSON |
| 테스트 로그인 막힘 | 브라우저 `https://jipge.kro.kr/api/v1/auth/test-login` | 404 |
| AI → DB | `curl -s http://localhost:8000/health/ready` | `"db":"ok"` |
| Valkey 비밀번호 | `$DC exec valkey valkey-cli ping` | `NOAUTH` (비밀번호 없이는 거부) |

- `/actuator/health`, `/health`는 Nginx를 거치지 않아서 서버 안에서 `curl`로만 볼 수 있어요.
- 구글 로그인은 HTTPS 주소에서만 돼요(로그인 쿠키가 secure라서요).

### HTTPS (인증서)

주소는 `https://jipge.kro.kr` 하나예요. `http://`나 `www.`으로 오면 Nginx가 이 주소로 넘겨요(`docker/nginx/prod.conf`). 구글 로그인 콜백과 로그인 쿠키가 주소마다 따로라서 하나로 모아요.

- 인증서: ZeroSSL 무료 인증서 하나에 `jipge.kro.kr`, `www.jipge.kro.kr` 두 이름이 들어 있어요(만료 2027-03-28). 서버 `/etc/letsencrypt`(certbot 기본 폴더 이름)에 있고 Nginx가 읽기 전용으로 읽어요.
- Let's Encrypt를 쓰지 않는 이유: `kro.kr`은 여러 사람이 나눠 쓰는 도메인이라 Let's Encrypt 발급 한도(1주일 50개)를 모든 사용자가 같이 써요. 12/28에 두 번 `too many certificates`로 막혀서 한도가 없는 ZeroSSL로 받았어요.
- 처음 한 번 발급. 보안그룹에 80·443이 열려 있어야 하고, ZeroSSL 계정의 Developer 메뉴에서 받은 EAB 키 2개(KID, HMAC Key)가 필요해요. 발급하는 동안(1분 정도) Nginx를 잠깐 끄고 다시 켜요.
  ```bash
  sudo apt-get install -y certbot
  # 키는 화면과 명령 기록에 남지 않게 입력해요
  read -rsp 'EAB KID: ' KID; echo; read -rsp 'EAB HMAC Key: ' HMAC; echo
  sudo certbot certonly --standalone --server https://acme.zerossl.com/v2/DV90 \
    --eab-kid "$KID" --eab-hmac-key "$HMAC" -d jipge.kro.kr -d www.jipge.kro.kr \
    --pre-hook "docker stop jipge-nginx-1" --post-hook "docker start jipge-nginx-1"
  unset KID HMAC
  ```
- 갱신: 인증서는 90일짜리라 발표(1/15)까지는 갱신할 일이 없어요. certbot 설치 때 켜진 자동 갱신 예약(`certbot.timer`)이 만료 30일 전에 위 hook대로 갱신을 시도해요. 서버를 끄면 예약도 멈춰요.

### 상태·로그 보기 (infra #10)

**상태 한 번에 보기.** 읽기만 하는 스크립트라 아무 때나 돌려도 돼요. 문제가 있으면 ❌ 줄에 다음에 칠 명령이 같이 나와요.

```bash
cd ~/jipge/jipge-infra
./scripts/health.sh
```

| 순서 | 보는 것 | 정상 |
| --- | --- | --- |
| 1 | 컨테이너 6개 | 모두 켜짐 |
| 2 | 서버 안에서 backend `/actuator/health`, ai `/health/ready` | 200 (DB·Valkey 연결 포함) |
| 3 | 밖 주소: 화면, `/api/v1/terms`, `/ai/v1/addresses` | 200, 200, 401 (로그인 없이 부르면 ai가 401로 답해요. ai까지 닿았다는 뜻) |
| 4 | HTTPS 인증서 남은 날 | 14일 이상 |
| 5 | 디스크, 남은 메모리 | 80% 미만, 300MB 이상 |
| 6 | 최근 1시간 backend·ai·nginx 오류 줄 수 | 0줄 (내용은 출력하지 않아요) |

**로그 보기.** 컨테이너 이름은 `db`, `valkey`, `backend`, `ai`, `frontend`, `nginx`예요.

```bash
$DC logs --tail 100 ai                      # 마지막 100줄
$DC logs -f --tail 20 backend               # 실시간으로 계속 보기 (Ctrl+C로 멈춤)
$DC logs --since 10m ai                     # 최근 10분
$DC logs --since 1h backend | grep -E 'ERROR|Exception'    # 최근 1시간 오류만
$DC logs --since 1h nginx | grep -E '" (5[0-9][0-9]) '     # Nginx가 5xx로 답한 요청
```

- 로그는 컨테이너마다 **10MB × 3개**까지만 남아요(`docker-compose.prod.yml`의 `x-logging`). 기본값은 끝없이 쌓여 디스크를 채워요.
- 컨테이너를 다시 만들면(새 이미지로 `up`) **그 전 로그는 사라져요.** 오류를 조사하는 중이면 다시 빌드하기 전에 필요한 부분만 서버에 저장하고, 다 보면 지워요.
  ```bash
  $DC logs --since 1h ai > ~/ai-log.txt     # 저장
  rm ~/ai-log.txt                           # 다 본 뒤
  ```
- 로그를 채팅·이슈·PR에 붙일 때는 **오류 줄만** 옮기고 토큰, 쿠키, 주소, 이메일이 없는지 확인해요. 로그 파일을 통째로 내려받거나 올리지 않아요.

**증상별로 볼 곳**

| 증상 | 먼저 할 것 |
| --- | --- |
| 화면이 안 열림 | EC2가 켜져 있는지 → `./scripts/health.sh` |
| `502 Bad Gateway` | `$DC restart nginx` (backend·ai를 새로 켠 뒤 Nginx가 옛 주소를 쓰는 경우) |
| 컨테이너가 `restarting` | `$DC logs --tail 50 <이름>`의 마지막 오류. `.env` 값이 빠졌거나 형식이 틀린 경우가 많아요 |
| 채팅·추천이 오류 | `$DC logs --since 10m ai`, `$DC logs --since 10m backend` |
| 디스크 80% 이상 | `docker image prune -f` (지금 안 쓰는 이미지 정리. **`docker volume prune`은 DB를 지우니 쓰지 않아요**) |
| SSH 접속이 안 됨 | 보안그룹 22번이 지금 내 IP인지 확인 |

### 끄기

```bash
$DC stop
```

- 서버(EC2)를 껐다 켜면 컨테이너는 자동으로 다시 켜져요(`restart: unless-stopped`).
- `$DC down -v`는 DB와 Valkey 데이터를 **모두 지워요.** 서버에서는 쓰지 않아요.

## Nginx 경로 분기

배포 환경처럼 **주소 하나**(http://localhost)로 모든 요청을 받고, 경로를 보고 나눠 보내요(D-08). 경로 설정은 `docker/nginx/snippets/jipge-routes.conf` 한 곳에 있고, 로컬(`default.conf`)과 서버(`prod.conf`)가 같이 써요.

| 경로 | 가는 곳 | 비고 |
| --- | --- | --- |
| `/api/` | 백엔드 (Spring) | |
| `/ai/` | AI 서버 (FastAPI) | SSE 버퍼링 끔, 업로드 11MB까지 통과 |
| `/internal/` | 막음 (404) | 백엔드 내부 API는 서버끼리만 불러요 |
| `/` | 화면 (React) | |

- 경로는 바꾸지 않고 그대로 넘겨요. 예를 들어 `/ai/v1/turns/1/events`는 AI 서버에도 `/ai/v1/turns/1/events`로 가요.
- 서버는 `prod.conf`로 HTTPS를 받아요. 위 "HTTPS (인증서)"를 보세요.

## DB 구성

DB는 `jipge` **하나**를 백엔드와 AI 서버가 같이 써요. 대신 안을 **스키마 2개**로 나눠서 서로 섞이지 않게 해요.

| 스키마 | 쓰는 곳 | 계정 | 테이블 만드는 방법 |
| --- | --- | --- | --- |
| `jipge_back` | 백엔드 (Spring) | `jipge_back` | Flyway (jipge-backend `src/main/resources/db/migration/`) |
| `jipge_ai` | AI 서버 (FastAPI)·데이터 배치 | `jipge_ai` | Alembic (jipge-ai `migrations/`) |

- 각 계정은 **자기 스키마만** 쓸 수 있어요. 다른 스키마의 테이블은 읽거나 쓰지 않아요.
  AI 서버가 회원·대화 데이터가 필요하면 백엔드 내부 API(`/internal/v1`)로 받아요.
- **이 레포가 관리하는 것:** DB 버전, 확장(PostGIS·pgvector), 계정, 스키마 (`docker/postgres/init/01-init.sh`)
- **각 레포가 관리하는 것:** 자기 스키마 안의 테이블 (Flyway, Alembic)
- 앱 계정은 확장을 설치할 수 없어요. 새 확장이 필요하면 혜빈에게 말해 주세요.

## 접속 정보

| 누가 | 호스트 | 포트 | DB | 계정 | 비밀번호 |
| --- | --- | --- | --- | --- | --- |
| 백엔드 (Spring) | localhost | 15432 | jipge | `jipge_back` | `.env`의 `JIPGE_BACK_DB_PASSWORD` |
| AI (FastAPI) | localhost | 15432 | jipge | `jipge_ai` | `.env`의 `JIPGE_AI_DB_PASSWORD` |
| Valkey | localhost | 16379 | - | - | 없음 |

> 💡 모든 레포의 환경 변수 목록과 키 관리 규칙은 [ENV.md](ENV.md)를 봐 주세요.

## 공통 CI (이미지 빌드 → GHCR)

모든 레포가 **같은 방법으로** Docker 이미지를 만들도록, 이 레포에 공통 workflow(`.github/workflows/docker-image.yml`)를 두었어요(NFR-023, D-41).

- **PR이 올라오면** 이미지를 빌드만 해서 Dockerfile이 깨지지 않았는지 확인해요.
- **`main`에 병합되면** 이미지를 `ghcr.io/team-soragae/<이미지 이름>`에 올려요.
- 태그는 두 개를 붙여요.
  - `sha-<커밋 7자리>`: 바뀌지 않는 태그예요. 배포 서버는 이 태그로 받아서 어떤 버전이 도는지 정확히 알 수 있게 해요.
  - `latest`: 가장 최근 `main` 이미지예요. 로컬에서 최신 이미지를 받아 볼 때만 써요. compose에는 적지 않아요.
- GHCR 로그인은 GitHub가 자동으로 주는 `GITHUB_TOKEN`을 써요. 따로 만들 비밀값이 없어요.

### 내 레포에 붙이는 법

레포에 `.github/workflows/ci.yml`을 만들고 아래처럼 써요. `image-name`만 내 레포에 맞게 바꿔요.

```yaml
name: CI

on:
  pull_request:
  push:
    branches: [main]

jobs:
  image:
    permissions:
      contents: read
      packages: write
    uses: team-soragae/jipge-infra/.github/workflows/docker-image.yml@main
    with:
      image-name: jipge-ai # jipge-backend, jipge-frontend
      push: ${{ github.event_name == 'push' }}
```

| 입력 | 필수 | 기본값 | 뜻 |
| --- | --- | --- | --- |
| `image-name` | ✅ | - | GHCR 이미지 이름 |
| `context` | | `.` | Dockerfile이 있는 폴더 |
| `push` | | `false` | `true`면 GHCR에 올려요. 위처럼 `main`에 push될 때만 `true`가 되게 해요 |

- `permissions`의 `packages: write`를 빼면 GHCR에 올리지 못해요. 불러 쓰는 쪽이 권한을 줘야 해요.
- 린트·테스트는 각 레포 주인이 같은 파일에 job을 추가해요(D-41). 테스트가 통과해야 이미지를 만들게 하려면 `image` job에 `needs: <검사 job 이름>`을 붙여요.
- 공통 workflow는 이 레포 `main`에서 불러와요. 바꾸면 모든 레포 CI에 바로 적용되니까, 고칠 때는 혜빈에게 먼저 말해 주세요.
- 이 레포의 `docker/postgres` 이미지도 같은 방법으로 빌드해요(`.github/workflows/postgres-image.yml`, 이미지 이름 `jipge-postgres`).

## 자주 나는 문제

| 증상 | 해결 |
| --- | --- |
| `docker: command not found` 또는 연결 오류 | Docker Desktop이 켜져 있는지 확인 |
| `port is already allocated` (15432) | 내 컴퓨터에 PostgreSQL이 따로 설치돼 켜져 있어요. 그 서비스를 끄고 다시 실행 |
| `port is already allocated` (80) | 내 컴퓨터에서 다른 웹 서버(IIS 등)가 80번을 쓰고 있어요. 그 프로그램을 끄고 다시 실행 |
| 계정이나 스키마가 없어요 | `docker compose down -v` 후 다시 `up` |
