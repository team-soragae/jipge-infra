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

## 접속 정보

| 누가 | 호스트 | 포트 | DB | 계정 | 비밀번호 |
| --- | --- | --- | --- | --- | --- |
| 백엔드 (Spring) | localhost | 15432 | jipge | `jipge_back` | `.env`의 `JIPGE_BACK_DB_PASSWORD` |
| AI (FastAPI) | localhost | 15432 | jipge | `jipge_ai` | `.env`의 `JIPGE_AI_DB_PASSWORD` |
| Valkey | localhost | 16379 | - | - | 없음 |

> 💡 모든 레포의 환경 변수 목록과 키 관리 규칙은 [ENV.md](ENV.md)를 봐 주세요.

## 자주 나는 문제

| 증상 | 해결 |
| --- | --- |
| `docker: command not found` 또는 연결 오류 | Docker Desktop이 켜져 있는지 확인 |
| `port is already allocated` (15432) | 내 컴퓨터에 PostgreSQL이 따로 설치돼 켜져 있어요. 그 서비스를 끄고 다시 실행 |
| 계정이나 스키마가 없어요 | `docker compose down -v` 후 다시 `up` |