<!--
PR 제목은 커밋 형식을 따릅니다: <type>(<scope>): <subject>
예) feat(infra): Nginx 경로 분기 추가
base 브랜치는 main입니다. 리뷰 승인 1명 후 Squash merge하며, PR 제목이 그대로 main의 커밋 메시지가 됩니다.
Reviewers와 Labels는 사이드바에서 설정합니다. 본문에 적지 마세요.
-->

## 관련 Issue

<!--
같은 Repository: Closes #번호 (main으로 Merge되면 Issue가 자동으로 닫힘)
여러 PR이 필요한 Issue: 마지막 PR에서만 Closes, 나머지는 Refs #번호
다른 Repository: Refs team-soragae/<저장소>#번호
-->

- Closes #

## 관련 요구사항

<!-- 해당 없으면 "없음"으로 적어주세요. -->

- NFR-

## 작업 내용

-

## 설계 결정 / 변경 이유

<!-- 고려한 대안과 선택 이유를 적어주세요. Squash merge 후에도 PR에 근거가 남습니다. -->

-

## 테스트 및 검증 결과

<!-- 실행한 명령과 결과를 적어주세요. 실행하지 않은 항목은 "미실행"과 사유를 적어주세요. 비밀번호·키가 보이면 가려주세요. -->

- [ ] `docker compose config`:
- [ ] `docker compose up -d --build`:
- [ ] `docker compose ps` (모든 서비스 running / healthy):
- [ ] (해당 시) DB 확인 `docker compose exec db psql -U postgres -d jipge -c "\dx" -c "\dn"`:
- [ ] (해당 시) 서비스 접속 확인 (Nginx 경로, curl 결과 등):
- [ ] (해당 시) GitHub Actions 실행 결과 (링크):

## 영향 범위

- [ ] 포트 변경 (jipge-ai·jipge-backend 설정, jipge-docs 개발환경 문서, README 같이 수정)
- [ ] 버전·이미지 태그 변경 (`VERSIONS.md` 반영, `latest` 금지)
- [ ] 환경 변수 추가·변경 (`.env.example` 반영)
- [ ] DB 초기화 스크립트 변경 (`docker/postgres/init/` / 기존 DB에는 자동 반영 안 됨)
- [ ] Dockerfile 변경 (`docker compose up -d --build` 다시 실행 필요)
- [ ] 배포 구성·CI/CD 변경 (GitHub Secrets, 서버 설정 포함)
- [ ] 다른 Repository 수정 필요

## 팀원이 해야 할 일

<!--
머지 후 팀원이 로컬에서 해야 할 일을 순서대로 적어주세요. 없으면 "없음"으로 적어주세요.
예) 1. git pull  2. .env.example을 보고 .env에 NEW_VAR 추가  3. docker compose up -d --build
`docker compose down -v`가 필요하면 "로컬 DB 데이터가 모두 지워짐" 경고를 꼭 함께 적어주세요.
-->

- 없음

## 체크리스트

- [ ] 관련 Issue를 연결했습니다.
- [ ] 최신 `main`을 반영했습니다.
- [ ] Issue의 완료 조건을 충족했습니다.
- [ ] `.env`를 커밋하지 않았습니다. 변수 변경은 `.env.example`에만 가상 값으로 반영했습니다.
- [ ] 비밀번호, API Key, 토큰 등 민감정보가 코드·로그·커밋에 없습니다. (배포용 값은 GitHub Secrets·서버 환경 변수에만)
- [ ] 줄바꿈 LF, YAML 공백 2칸, Shell 스크립트 규칙(shebang, `set -e`, 변수 인용)을 지켰습니다.
- [ ] 필요한 문서(README, VERSIONS.md, jipge-docs 개발환경 문서)를 업데이트했습니다.

## 리뷰 요청 사항

-