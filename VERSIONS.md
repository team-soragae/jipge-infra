# jipge 버전 기준표

팀 전체가 이 버전으로 맞춰요. 바꾸고 싶으면 배포 담당(혜빈)에게 먼저 말해 주세요.

## 앱

| 구분 | 항목 | 버전 | 버전을 적는 곳 |
| --- | --- | --- | --- |
| 프론트 | Node.js | 24 LTS | `.nvmrc`, Dockerfile (`node:24-alpine`) |
| 프론트 | React | 19.2 (Vite 8) | `package.json` |
| 백엔드 | Java | 21 LTS | `build.gradle` toolchain, Dockerfile (`eclipse-temurin:21`) |
| 백엔드 | Spring Boot | 4.1.x | `build.gradle` |
| 백엔드 | Gradle | 9.x | gradle wrapper |
| AI | Python | 3.12 | `.python-version`, Dockerfile (`python:3.12-slim`) |
| AI | FastAPI | 0.165.x | `requirements.txt` (버전 고정) |

## 인프라 (이 레포에서 Docker로 실행)

| 항목 | 버전 | Docker 이미지 |
| --- | --- | --- |
| PostgreSQL | 17 | `postgis/postgis:17-3.6` |
| PostGIS | 3.6 | (위 이미지에 포함) |
| pgvector | PostgreSQL 17용 최신 | `docker/postgres/Dockerfile`에서 설치 |
| Valkey | 9.1 | `valkey/valkey:9.1-alpine` |
| Nginx | 1.30 | `nginx:1.30-alpine` (입구 Nginx, 프론트 이미지) |

## 서버 (EC2, infra #7)

| 항목 | 값 |
| --- | --- |
| 지역 | 서울 (`ap-northeast-2`) |
| 인스턴스 | t3.medium (2 vCPU, 메모리 4GB, x86) + 스왑 2GB |
| 디스크 | 30GB gp3 |
| OS | Ubuntu 24.04 LTS |
| Docker | 29.10.2 (Docker 공식 apt 저장소) |
| Docker Compose | v5.8.1 |

## 이 버전을 고른 이유

- **Node 24, Java 21**: 장기 지원(LTS) 버전이라 프로젝트 기간 동안 보안 업데이트가 나와요.
- **Spring Boot 4.1**: 무료 지원이 2027년 7월까지예요. 4.2는 너무 최근에 나와서 자료가 적어요.
- **Python 3.12**: AI와 지리 라이브러리 호환이 가장 안정적이에요.
- **PostgreSQL 17**: PostGIS와 pgvector를 같이 쓰기에 가장 안정적인 조합이에요.
- **Valkey 9.1**: Redis와 같은 방식으로 접속하는 오픈소스(BSD) 버전이에요. 최신 9.2보다 한 단계 전이라 패치가 충분히 나왔어요. 접속 코드(Spring Data Redis, redis-py)는 그대로 써요.

## DB 계정

| 누가 | 계정 / 스키마 | 비밀번호 (개발용) |
| --- | --- | --- |
| 백엔드 | `jipge_back` | `.env`의 `JIPGE_BACK_DB_PASSWORD` |
| AI | `jipge_ai` | `.env`의 `JIPGE_AI_DB_PASSWORD` |
