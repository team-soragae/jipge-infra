# AGENTS.md — jipge-infra

> 먼저 공통 규칙 `../jipge-docs/agents/common.md`를 읽는다(없으면 https://github.com/team-soragae/jipge-docs 를 옆에 클론). 이 파일은 jipge-infra에만 해당하는 규칙이다. 사용법은 [README.md](README.md), 버전 기준은 [VERSIONS.md](VERSIONS.md)를 따른다.

jipge-infra는 개발용 DB·Valkey(Docker Compose)와, 앞으로 배포 구성(Nginx, 배포용 compose, 환경 변수 목록, 공통 CI/CD workflow)을 관리한다. 담당·머지는 혜빈.

## 1. 명령어

```bash
docker compose up -d --build                 # DB·Valkey 실행 (처음 또는 Dockerfile 변경 후)
docker compose ps                            # 상태 확인
docker compose exec db psql -U postgres -d jipge -c "\dx" -c "\dn"   # 확장·스키마 확인
docker compose config                        # compose 파일 문법 검증
docker compose --profile app up -d --build   # 백엔드·AI 서버까지 같이 실행 (../jipge-backend, ../jipge-ai 코드로 빌드)
docker compose down                          # 끄기 (데이터 유지)
```

`docker compose down -v`는 **팀원 로컬 DB 데이터를 전부 지운다.** 사람이 요청할 때만 실행하고, 절차 문서에 쓸 때는 경고를 함께 적는다.

## 2. 파일과 영향 범위

| 파일 | 내용 | 바꾸면 |
| --- | --- | --- |
| `docker-compose.yml` | db(PostgreSQL 17 + PostGIS + pgvector, 헬스체크), valkey(9.1, AOF 켬), backend·ai·frontend·nginx(`app` 프로필일 때만 실행) 서비스, 포트 | 포트를 바꾸면 jipge-ai·jipge-backend의 `.env.example`·설정, jipge-docs 개발환경 문서, README를 같이 고쳐야 한다 |
| `docker/postgres/Dockerfile` | PostGIS 이미지 + pgvector 설치 | 모든 팀원이 `up -d --build` 다시 실행 |
| `docker/postgres/init/01-init.sh` | 확장 설치, 계정·스키마(`jipge_back`, `jipge_ai`) 생성 | **DB를 처음 만들 때만 실행된다.** 기존 팀원은 `down -v` 후 다시 올려야 반영되므로 PR에 반드시 적는다 |
| `docker/nginx/snippets/jipge-routes.conf` | 입구 Nginx 경로 분기(`/api`→backend, `/ai`→ai, `/internal` 차단, `/`→frontend), SSE 버퍼링 해제. 로컬·서버 공통 | 경로를 바꾸면 jipge-docs API 명세·개발환경 문서와 프론트 호출 경로를 같이 확인 |
| `docker/nginx/default.conf`, `docker/nginx/prod.conf` | 로컬(80)과 서버(80→https 넘기기, 443 인증서, www→대표 주소) server 블록. 둘 다 위 경로 파일을 include | `prod.conf`의 도메인·인증서 경로를 바꾸면 서버 certbot 인증서 이름과 구글 콘솔 등록 주소를 같이 확인 |
| `scripts/health.sh` | 서버 상태 한 번에 보기(컨테이너, 앱 헬스, 밖 주소, 인증서, 디스크·메모리, 오류 줄 수). 읽기만 한다 | 확인 항목을 바꾸면 README "상태·로그 보기" 표를 같이 고친다. 로그 내용은 출력하지 않는다 |
| `.env.example` | DB 비밀번호, compose 백엔드용 구글 OAuth 변수(가상 값) | 팀원 `.env` 갱신 필요, ENV.md도 같이 고친다 |
| `VERSIONS.md` | 팀 전체 버전 기준표 | 각 레포 버전 설정과 jipge-docs 문서를 같이 확인 |
| `.github/workflows/docker-image.yml` | 공통 이미지 빌드 workflow(PR은 빌드만, `main` push는 GHCR에 `sha-*`·`latest` 태그로 올림). 다른 레포가 `@main`으로 불러 씀 | 모든 레포 CI에 바로 적용된다. 입력값을 바꾸면 README의 "내 레포에 붙이는 법"과 각 레포 `ci.yml`을 같이 확인 |

## 3. 규칙

- 현재 로컬 포트: DB `127.0.0.1:15432`, Valkey `127.0.0.1:16379`, (`app` 프로필) Nginx `127.0.0.1:80`, backend `8080`, ai `8000`. 외부에서 접속하지 못하게 `127.0.0.1`에만 연다.
- 계정 분리를 유지한다. 앱 계정(`jipge_back`, `jipge_ai`)에 슈퍼유저 권한이나 다른 스키마 권한을 주지 않는다.
- `.env`는 커밋하지 않는다. `.env.example`에는 개발용 가상 값만 둔다. 배포용 비밀값은 GitHub Secrets와 서버 환경 변수로만 관리한다(NFR-021).
- 이미지 태그는 `VERSIONS.md`에 맞춰 고정한다(`latest` 금지).
- Shell 스크립트는 shebang, `set -e` 이상, 변수 인용을 지킨다. YAML은 공백 2칸.
- Windows·Mac 팀원이 모두 쓰므로 줄바꿈은 LF(`.gitattributes`)를 유지하고, 명령 예시는 PowerShell과 bash 둘 다 고려한다.
- 이 레포에는 아직 브랜치 보호 규칙이 없다. 그래도 `main`에 직접 push하지 않고 PR로 올린다.

## 4. 앞으로 들어올 것 (WBS 기준)

CD 자동 배포. (EC2 배포용 compose는 #7, HTTPS는 #8에서 들어왔다) 추가할 때는 jipge-docs의 개발환경 문서(`architecture/`)와 내용을 맞춘다.
