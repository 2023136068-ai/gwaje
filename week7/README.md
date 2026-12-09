# 7주차 제출 — 개인 앱 아이디어 확정과 중간평가 준비

명세의 `week07/` = 이 폴더(`week7/`)입니다. 경로만 다르고 내용은 같은 위치입니다.

- **제출자:** 2023136068 강명진
- **저장소:** https://github.com/2023136068-ai/gwaje (`week7/`)
- **앱:** SilverMode Kiosk (실버모드 키오스크) — 60대 이상 시니어가 키오스크 앞에서 주문을 포기하지 않도록, 수동 전환 버튼·24pt 이상 고대비·한 화면 4메뉴·120초 연장·직원 호출·대면 창구 안내를 제공하는 Flutter 화면
- **작성일:** 2026-12-09
- **상태:** 기획 문서 완료 / 앱 구현 전

## 제출물

| 파일 | 내용 |
| --- | --- |
| [`proposal.md`](proposal.md) | 문제·사용자·핵심 가치, MVP와 범위(필수 6·보류 3·제외 5), 제약과 결정(실행 환경·저장·개인정보·개발 규칙 3), 화면·데이터·상태, 앱 AC1~AC8 |
| [`context-pack.md`](context-pack.md) | 다음 작업 하나(10주차 첫 구현: 실버 모드 메인 화면)의 다섯 항목 자료 묶음, 자료표 7행, 자료 충돌 2건과 미정 항목, AI 검토 요청 |
| [`review-handoff.md`](review-handoff.md) | 검토 방식(AI 사용·짝 검토 없음), 지적·제안 12건의 채택·보류·거절과 이유, 실제 검증 상태, 인계 다섯 줄, LAB-AC 자체 점검 |
| [`midterm-plan.md`](midterm-plan.md) | 1~7주차 점검표(저장소에서 확인한 파일 기준), 주차별 빈칸의 의미, 우선 보완 2건, 12/10~12/16 학습 계획 |
| `README.md`(이 파일) | 제출자·제출물·명세 대응·구현 전 항목 |

## 명세 대응

| 명세 제출물 | 제출 파일 | 확인 |
| --- | --- | --- |
| `week07/proposal.md` — 문제·사용자·가치·MVP·제약·화면·데이터·앱 AC | [`proposal.md`](proposal.md) 1~5장 | 완료(AC 8개: 정상·빈 상태·잘못된 입력·시간 초과·상태 변경 포함) |
| `week07/context-pack.md` — 다음 작업 하나의 자료 묶음과 자료표 | [`context-pack.md`](context-pack.md) | 완료(목표를 10주차 첫 화면 하나로 좁힘) |
| `week07/review-handoff.md` — 검토 방식·판단·수정·인계·검증 상태 | [`review-handoff.md`](review-handoff.md) | 완료 |
| `week07/midterm-plan.md` — 1~7주차 학습 점검과 보완 계획 | [`midterm-plan.md`](midterm-plan.md) | 완료(주차별 저장소 근거를 그대로 표시) |
| 본인 개인 GitHub 저장소 링크와 해당 커밋 링크 | 이 저장소 `week7/` — 커밋 `docs: add week7 proposal and planning documents`<br>https://github.com/2023136068-ai/gwaje/commits/main/week7 | 완료 |

실습 LAB-AC(LAB-AC1~LAB-AC6) 자체 점검 결과는 [`review-handoff.md`](review-handoff.md) '제출 확인' 절에 표로 적었습니다(6개 모두 충족).

## 이번에 저장소에 넣지 않은 것

- 수업 강의자료(슬라이드 html·pdf, 기초내용, 교재대조, 장표별 설명, assets) — 명세상 저장소에 넣지 않는 자료입니다.
- 사용자 PRD 원문 파일 — 기획 근거로만 쓰고, 인용 위치는 파일 경로 대신 'PRD 5.1절 F-101'처럼 절 번호로 적었습니다.

## 구현 전·미정 항목

| 항목 | 상태 | 다음 단계 |
| --- | --- | --- |
| 앱 구현·실행 | 구현 전 | 10주차 `week10/` 첫 화면 |
| 정적 분석 | 해당 없음(문서만 작성) | 코드가 생기면 `flutter analyze` |
| 시니어 사용자 검증 | 0명 | 인터뷰 또는 지인 1명 이상에게 화면을 보여 주고 멈추는 지점 확인 |
| 음성(TTS) 패키지 | 구현 전 확인 예정 | 11주차에 설치·동작 확인, 실패 시 텍스트 안내 유지 |
| 김치찌개·돈까스 가격, 상단 버튼 높이 | 미정 | PRD·와이어프레임 충돌은 `context-pack.md`에 기록 |
| 6주차 제출물 | 저장소에 없음 | `midterm-plan.md` 우선 보완 1번 |
