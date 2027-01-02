# 환경 변수 목록과 키 관리 규칙

집게의 모든 레포에서 쓰는 환경 변수 목록이에요. **값은 적지 않아요.** 이름, 용도, 비밀 여부만 적어요.
변수를 추가하거나 바꾸면 그 레포의 `.env.example`과 이 문서를 같이 고쳐 주세요.

## 1. 어디에 두나요

| 환경 | 두는 곳 | 공유 방법 |
| --- | --- | --- |
| 개발 (내 컴퓨터) | 각 레포의 `.env` (프론트는 `.env.local`) | 개발 키는 디스코드 댓글로만 공유해요 (관리: 혜빈) |
| 운영 (EC2) | 서버의 `jipge-infra/.env` **한 곳** | 공유하지 않아요. 서버에 직접 적어요 (담당: 혜빈) |
| GitHub Secrets | **배포 접속 정보만** (3장) | GitHub 설정 화면에서만 등록해요 |

- `.env`, `.env.local`은 모든 레포에서 git에 올리지 않아요. `.env.example`에는 이름과 가상 값만 적어요.
- 운영 비밀값(DB 비밀번호, OAuth·LLM 키 등)은 GitHub Secrets에 넣지 않아요. 사본을 한 곳(서버)에만 두기 위해서예요.
- 운영 키 원본은 배포 담당이 개인 비밀번호 관리자에 따로 보관해요. 서버 `.env`가 지워졌을 때 다시 만들기 위해서예요.
- 개발 키와 운영 키는 다른 값을 써요. 개발 키가 새어도 운영 서비스는 안전하게 하기 위해서예요.

## 2. 레포별 변수

상태: **사용 중** = 지금 `.env.example`에 있어요 / **예정** = 기능이 만들어지면 담당자가 이름을 정해 추가해요.

### jipge-infra (`.env`)

| 변수 | 용도 | 비밀 | 상태 |
| --- | --- | --- | --- |
| `POSTGRES_PASSWORD` | DB 관리자(`postgres`) 비밀번호 | ✅ | 사용 중 |
| `JIPGE_BACK_DB_PASSWORD` | 백엔드 DB 계정(`jipge_back`) 비밀번호 | ✅ | 사용 중 |
| `JIPGE_AI_DB_PASSWORD` | AI DB 계정(`jipge_ai`) 비밀번호 | ✅ | 사용 중 |
| `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET` | compose로 켠 백엔드에 넘기는 구글 OAuth 값 (백엔드 `.env`와 같은 이름) | ✅ | 사용 중 |
| `VALKEY_PASSWORD` | 서버 Valkey 비밀번호. backend·ai에 같은 값을 넘긴다 (서버만, 로컬은 없음) | ✅ | 서버 |
| `JWT_PRIVATE_KEY` | backend로 넘기는 JWT 서명 키 (서버만) | ✅ | 서버 |
| `DATA_ENCRYPTION_KEY` | backend로 넘기는 소득·자산 암호화 키 (서버만, 없으면 켜지지 않음). `openssl rand -base64 32`로 만들고, 저장된 값을 읽는 데 필요해서 바꾸거나 잃어버리면 안 된다 | ✅ | 서버 |
| `INTERNAL_AI_API_TOKEN`, `INTERNAL_AI_WORKER_TOKEN` | backend·ai에 같은 값으로 넘기는 내부 API 서비스 토큰 (서버만, 없으면 켜지지 않음). `openssl rand -hex 32`로 하나씩 만들어 서로 다른 값으로 둔다 | ✅ | 서버 |
| `DATA_GO_KR_API_KEY` | 공공데이터포털 키 (서버만). 계정당 하나라서 ai의 `HOUSING_DATA_GO_KR_API_KEY`·`CONTRACT_DATA_GO_KR_API_KEY`에 같은 값을 넘긴다. 쓰는 API는 모두 이 계정에서 활용신청한다 | ✅ | 서버 |
| `HOUSING_ECOS_API_KEY` | ai로 넘기는 한국은행 ECOS 키 (서버만) | ✅ | 서버 |
| `CONTRACT_ADDR_API_KEY` | ai로 넘기는 주소 검색 API 키 (서버만) | ✅ | 서버 |
| `CONTRACT_DOCUMENT_KEY` | ai로 넘기는 계약 서류 암호화 키 (서버만, 없으면 켜지 않음). 배포 담당이 `openssl rand -base64 32 | tr '+/' '-_'`로 만들고(Fernet 형식이라 `+`, `/`가 있으면 ai가 켜지지 않는다) 원본은 비밀번호 관리자에 둔다 | ✅ | 서버 |
| `VITE_KAKAO_MAP_KEY` | frontend 이미지를 빌드할 때 넘기는 카카오맵 키 (서버만, 브라우저에 공개됨) | ⚠️ | 서버 |
| `DB_NAME` | backend·ai가 쓸 DB 이름. 없으면 `jipge`. 외부 테스트 기간 서버는 `jipge_test` | | 서버 |
| `AGENT_GOOGLE_API_KEY` | ai로 넘기는 Agent 의도·조건 추출용 Gemini 키 (서버만, 없으면 켜지지 않음) | ✅ | 서버 |
| `POLICY_GOOGLE_API_KEY`, `CONTRACT_GOOGLE_API_KEY` | ai로 넘기는 공고문 임베딩(정책)·법령 검색 임베딩(계약)용 Gemini 키 (서버만). 기능별 사용량을 나눠 보려고 키를 따로 둔다 | ✅ | 서버 |
| `AGENT_LLM_DAILY_CALL_LIMIT` | 서비스 전체가 하루에 부를 수 있는 LLM 호출 수 (서버만, 비우면 500). 외부 테스트 서버는 `1500` | | 서버 |
| `TEST_ROUND`, `APP_VERSION` | 턴 기록(trace)에 남길 외부 테스트 회차(숫자)와 배포한 ai 커밋 7자리 (서버만, 비어 있어도 켜짐) | | 서버 |
| `LLM_ENABLED` | ai 채팅에서 LLM·임베딩을 부를지 정하는 스위치 (서버만). 비우면 켜지고, `false`를 넣으면 LLM·임베딩을 부르지 않아요. 비용이나 Gemini 오류로 급히 끌 때 써요 | | 서버 |
| `JIPGE_QUOTA_MEMBERDAILY` | backend로 넘기는 회원 한 명의 하루 AI 질문 수 (서버만). 비우면 30(외부 테스트 값). 팀 내부 테스트 때만 크게 올리고, 외부 테스트 전에는 지워서 30으로 되돌려요. 1 이상이어야 backend가 켜져요 | | 서버 |
| `ANTHROPIC_API_KEY`, `OPENAI_API_KEY`, `GOOGLE_API_KEY` | 예전 LLM·임베딩 키 이름 (서버만). 세 기능이 새 이름으로 바뀌면 `GOOGLE_API_KEY`는 지운다 | ✅ | 서버 |
| `BACKEND_IMAGE_TAG`, `AI_IMAGE_TAG`, `FRONTEND_IMAGE_TAG` | 운영에서 실행할 앱 이미지 태그 (서버만). CI가 각 레포 `main`에서 만든 `sha-<커밋 7자리>`를 적는다. 비워 두면 서버에서 빌드한 `:server` 이미지를 쓴다. `latest`는 쓰지 않는다 | | 서버 |

### jipge-backend (`.env`)

| 변수 | 용도 | 비밀 | 상태 |
| --- | --- | --- | --- |
| `DB_HOST`, `DB_PORT`, `DB_NAME` | DB 주소 | | 사용 중 |
| `DB_USERNAME` | DB 계정 (`jipge_back`) | | 사용 중 |
| `DB_PASSWORD` | infra `.env`의 `JIPGE_BACK_DB_PASSWORD`와 같은 값 | ✅ | 사용 중 |
| `CORS_ALLOWED_ORIGINS` | 요청을 허용할 프론트 주소 | | 사용 중 |
| `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET` | 구글 OAuth 클라이언트 (로그인) | ✅ | 사용 중 |
| `FRONTEND_BASE_URL` | 로그인 후 돌아갈 프론트 주소 (운영은 빈 값) | | 사용 중 |
| `SPRING_PROFILES_ACTIVE` | 서버는 `prod` (`docker-compose.prod.yml`). 로컬 infra compose는 `local` | | 운영·compose |
| `VALKEY_HOST`, `VALKEY_PORT` | Valkey 주소 (기본 `localhost:16379`, compose 안에서는 `valkey:6379`) | | 사용 중 |
| `VALKEY_PASSWORD` | Valkey 비밀번호 (로컬은 빈 값) | ✅ | 사용 중 |
| `JWT_PRIVATE_KEY` | 로그인 토큰 서명 키 (운영 필수, 로컬은 비우면 임시 키) | ✅ | 사용 중 |
| `DATA_ENCRYPTION_KEY` | 소득·자산 암호화 키 (운영 필수, 로컬은 비우면 공개된 개발용 키) | ✅ | 사용 중 |
| `INTERNAL_AI_API_TOKEN`, `INTERNAL_AI_WORKER_TOKEN` | AI 서버가 내부 API를 부를 때 쓰는 서비스 토큰 (운영 필수, 서로 다른 값. local 프로필은 검사 안 함) | ✅ | 사용 중 |

### jipge-ai (`.env`)

| 변수 | 용도 | 비밀 | 상태 |
| --- | --- | --- | --- |
| `APP_NAME`, `APP_ENV`, `DEBUG`, `LOG_LEVEL` | 앱 설정 (`APP_ENV`는 운영에서 `prod`) | | 사용 중 |
| `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_ECHO` | DB 주소·계정 (`jipge_ai`) | | 사용 중 |
| `DB_PASSWORD` | infra `.env`의 `JIPGE_AI_DB_PASSWORD`와 같은 값 | ✅ | 사용 중 |
| `HOUSING_DATA_GO_KR_API_KEY` | 공공데이터포털 키 (국토부 실거래가, 서울시 버스 노선) | ✅ | 사용 중 |
| `HOUSING_ECOS_API_KEY` | 한국은행 ECOS 키 (기준 금리) | ✅ | 사용 중 |
| `POLICY_GOOGLE_API_KEY` | 공고문 임베딩 Gemini 키 (용현) | ✅ | 사용 중 |
| `CONTRACT_ADDR_API_KEY`, `CONTRACT_DATA_GO_KR_API_KEY` | 계약 분석 외부 API | ✅ | 사용 중 |
| `CONTRACT_DOCUMENT_KEY` | 계약 서류 암호화 키 (운영 키는 배포 담당이 만들고 서버 `.env`에만 둔다) | ✅ | 예정 (화영) |
| `AGENT_GOOGLE_API_KEY`, `CONTRACT_GOOGLE_API_KEY` | Agent 의도·조건 추출(소민), 법령 검색 임베딩(화영) Gemini 키. 서버는 infra `.env` 값을 compose가 넘김 | ✅ | 사용 중 |
| `AGENT_LLM_DAILY_CALL_LIMIT`, `TEST_ROUND`, `APP_VERSION` | 하루 LLM 호출 상한, 턴 기록의 배포 구분 (로컬은 비워 둠) | | 사용 중 |
| `ANTHROPIC_API_KEY`, `OPENAI_API_KEY`, `GOOGLE_API_KEY` | 예전 키 이름. 모두 새 이름으로 바뀌면 지운다 | ✅ | 사용 중 |
| `VALKEY_HOST`, `VALKEY_PORT` | Valkey 주소 (compose 안에서는 `valkey:6379`) | | 예정 (소민, compose에는 먼저 넣어 둠) |
| `VALKEY_PASSWORD` | Valkey 비밀번호 (로컬은 빈 값, 서버는 infra `.env` 값을 compose가 넘김) | ✅ | 예정 (소민, compose에는 먼저 넣어 둠) |
| `SPRING_BASE_URL` | 백엔드 내부 API 주소 (compose 안에서는 `http://backend:8080`) | | 사용 중 |
| `SPRING_SESSION_COOKIE_NAME` | 읽을 세션 쿠키 이름. 로컬 기본 `session`, 서버는 `__Host-session` (`docker-compose.prod.yml`) | | 사용 중 |
| `INTERNAL_AI_API_TOKEN`, `INTERNAL_AI_WORKER_TOKEN` | 백엔드 내부 API 호출 서비스 토큰. 백엔드와 같은 값 (로컬은 비워 둠, 서버는 infra `.env` 값을 compose가 넘김) | ✅ | 예정 (소민, compose에는 먼저 넣어 둠) |

### jipge-frontend (`.env.local`)

| 변수 | 용도 | 비밀 | 상태 |
| --- | --- | --- | --- |
| `VITE_KAKAO_MAP_KEY` | 카카오맵 JavaScript 키 | ⚠️ | 사용 중 |

> ⚠️ `VITE_`로 시작하는 값은 빌드할 때 화면 코드에 그대로 들어가서 **누구나 브라우저에서 볼 수 있어요.**
> 비밀값은 절대 `VITE_` 변수에 넣지 않아요. 카카오맵 키는 카카오 개발자 콘솔에 우리 도메인만 등록해서 다른 사이트에서 못 쓰게 막아요.

## 3. GitHub Secrets

운영 비밀값은 넣지 않고, **배포에 필요한 접속 정보만** 넣어요. EC2가 준비되면 등록해요 (12/24 첫 배포 전).

| 이름 | 레포 | 용도 | 상태 |
| --- | --- | --- | --- |
| `EC2_HOST` | jipge-infra | 배포할 서버 주소 | 예정 |
| `EC2_USER` | jipge-infra | 서버 접속 계정 | 예정 |
| `EC2_SSH_KEY` | jipge-infra | 서버 접속용 SSH 개인 키 | 예정 |
| `VITE_KAKAO_MAP_KEY` | jipge-frontend | frontend 이미지를 CI에서 빌드할 때 공통 workflow의 `build-args`로 넘기는 카카오맵 JavaScript 키 (브라우저에 공개되는 키) | 예정 |

- 이미지를 GHCR에 올릴 때는 GitHub가 자동으로 주는 `GITHUB_TOKEN`을 써서 따로 등록하지 않아요.
- 이미지 빌드에 값이 필요하면(Dockerfile `ARG`) 공통 workflow의 `build-args`로 넘겨요. 이미지·빌드 기록에 남으므로 브라우저에 공개되는 값만 넣고, 진짜 비밀값은 서버 `.env`로 실행할 때 넣어요.

## 4. 키 관리 규칙

- 키, 비밀번호, 토큰은 코드, 설정 파일, 문서, Issue, PR, 커밋, 로그, 채팅방 본문에 적지 않아요.
- 설정 파일에는 값 대신 `${변수}`처럼 환경 변수 이름만 적어요.
- 커밋 전에 `git status`로 `.env`가 목록에 없는지 확인해요.
- 팀원이 빠지거나 키가 새었다고 의심되면 운영 키를 새로 발급해요.

## 5. 키가 새었을 때

1. **바로 그 키를 폐기하고 새로 발급해요.** 커밋을 지우는 것만으로는 해결되지 않아요 (GitHub 기록과 복사본에 남아요).
2. 새 키를 서버 `.env`(또는 각자 `.env`)에 넣고 다시 실행해요.
3. 카톡방에 어떤 키가 언제부터 노출됐는지 공유하고, 그 키로 이상한 사용이 있었는지 확인해요.
