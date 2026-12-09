# 12주차 3. 프로젝트 정책과 스킬 사용 경로 · 적용 결과

- 제출자: 2023136068 강명진 · 기록일: 2026-12-09
- 원칙: **이 작업 환경에서 실제로 수행한 것만** 적는다. 하지 않은 절차(예: Antigravity 설치, `.agents/skills` 작성)는 4장에 "미실행"으로 분리했다.

## 1. 실제로 쓴 절차와 경로

| # | 절차 | 경로(파일·도구) | 이번에 적용한 곳 | 결과 |
| --- | --- | --- | --- | --- |
| 1 | 저장소 읽기·쓰기 절차(클론 → 수정 → 커밋 → push) | `skills/github/SKILL.md` (도우미 도구의 GitHub 스킬) + `git`/`gh` CLI | `git clone --depth 1 https://github.com/2023136068-ai/gwaje.git`, `git config user.name 2023136068-ai`, 커밋 3개, `git pull --rebase origin main` 후 push | 커밋 `8217e8f` 등이 원격 `main`에 올라감(원격 tree로 확인) |
| 2 | 요구사항 → 코드 대조 | `week10/docs/PRD.md` 5~6장(R1~R7, AC1~AC5), `week10/docs/first-screen.md` | AC5(제한시간)를 구현하기 전에 PRD에 **R7·AC5가 없다**는 것을 먼저 확인 → 문서에 행을 추가한 뒤 코드 작성 | 문서와 코드가 같은 ID를 쓰게 됨(아래 3장) |
| 3 | 테스트 먼저 정하고 구현 | `week10/test/widget_test.dart` (그룹 `AC5`) | 기대 결과 6가지를 테스트로 먼저 적고, 시간은 `KioskScreen(idleSeconds: 5)`처럼 **주입**해 확인 | `flutter test` 21개 통과(13주차 단위 4건 추가 후 현재 25개) |
| 4 | 화면 증거 만들기 | `week10/test/golden_test.dart`, `week10/evidence/` | 가짜 시간 110초·10초를 진행시켜 `ac5_warning.png`, `ac5_reset.png` 생성 | 캡처 6장, `evidence/README.md`에 "위젯 테스트 렌더링" 명시 |
| 5 | 형식·정적 검사 순서 | `dart format` → `flutter analyze` → `flutter test` → `flutter build web` | 매 단계 종료 코드와 출력을 `evidence/*.txt`에 저장 | `format` 0 / `analyze` 1(정보 6) / `test` 0 / `build` 0 — `analyze` 값의 의미를 문서에 구분해 기록 |
| 6 | 발표자료 생성 | `week11/presentation/make_deck.py` (reportlab 5.1.0) + `week10/assets/fonts/NotoSansKR.ttf` | A4 가로 3쪽 PDF를 코드로 생성, 렌더링해 글자 깨짐·그림 삽입 확인 | `deck.pdf` 3쪽, 폰트 포함, 2쪽에 PNG 2장 포함 |
| 7 | 기록 남기기 | `week11/dev-record.md`, `week12/status.md` | 실행하지 않은 것(실기기·27인치·실제 120초)을 **미실행**, 기대와 다른 결과를 **실패**로 구분 | 문서에 상태 표기 규칙 명시 |

## 2. 프로젝트 안에서 "정책" 역할을 한 것

Antigravity의 `GEMINI.md`/`AGENTS.md` 같은 정책 파일은 이 환경에 없어서 만들지 않았다. 대신 저장소 안의 문서와 테스트가 같은 역할을 했다.

| 정책 성격 | 실제 파일 | 지킨 내용 | 어겼는지 확인한 방법 |
| --- | --- | --- | --- |
| 요구사항 기준 | `week10/docs/PRD.md` | 새 동작은 R 번호와 AC 번호를 붙인 뒤 구현 | PRD 5장에 R7, 6장에 AC5를 추가했는지 대조 |
| 변경 범위 | `week10/` 폴더만 수정(다른 주차 폴더 금지) | `week2~9`, `week11`·`week12` 문서 폴더는 코드 변경 없음 | `git status` / `git diff --stat`로 확인 |
| 개발 규칙 1 (색·크기는 한 파일) | `week10/lib/theme/kiosk_style.dart` | 화면 코드에 색·글자 크기를 직접 쓰지 않음 | 새 코드에서 `Color(`·`fontSize:` 직접 지정이 테마 파일 밖에 없는지 확인 |
| 개발 규칙 2 (24pt·48dp) | 테스트 `AC1 … 24pt 이상` | 실버 모드 글자 24pt 이상 | 테스트 통과 |
| 검사·기록 | `week10/evidence/*.txt`, `week12/status.md` | 명령·종료 코드·결과를 남기고, 미실행은 미실행으로 | 문서와 로그의 숫자(테스트 개수·정보 6건)가 일치하는지 대조 |
| 데이터 규칙 | `week10/lib/models/menu_item.dart` | 가격이 없으면 `null`, 화면에는 `가격 미정`(숫자를 만들지 않음) | 테스트 `가격 표기와 대표 메뉴 4개` |

## 3. 적용 결과 — 절차가 실제로 잡아낸 것

1. **요구사항 누락을 먼저 발견**: 구현 전에 PRD를 읽고 "120초 제한시간"이 M3에만 있고 화면 요구(R)와 완료 기준(AC)에는 없다는 것을 확인했다. 그래서 코드보다 문서를 먼저 고쳤고, 그 덕분에 테스트 이름과 문서 ID가 `AC5`로 맞았다.
2. **테스트가 설계 실수를 드러냄**: 처음에는 직원 호출 뒤에도 120초가 지나면 화면이 초기화됐다. 테스트를 쓰면서 "호출 상태가 지워진다"는 것을 확인해 `_onIdleTick()`에 정지 조건을 넣었다. 이 판단은 PRD 7장에 **확인 전 결정**으로 남겼다.
3. **"실행하지 않은 것"을 분리**: `flutter analyze` 종료 코드가 1이지만 오류는 0건(정보 6건)이라는 사실을 로그로 남겨, 실패로 오해하지 않게 했다. 반대로 에뮬레이터·실기기·실제 120초 대기는 **미실행**으로 표시했다.
4. **발표자료를 코드로 생성**: 브라우저 인쇄를 쓸 수 없어 reportlab으로 만들고, 렌더링 이미지를 직접 열어 글자 깨짐·겹침을 확인하며 고쳤다(띠 안내 문구가 칩과 겹치던 문제 등).

## 4. 이 환경에서 하지 않은 것 (미실행)

| 수업 절차 | 상태 | 이유 |
| --- | --- | --- |
| Antigravity 설치·로그인, Projects에서 폴더 연결 | **미실행** | 이 작업 환경에는 Antigravity 앱이 없다 |
| `GEMINI.md`/`AGENTS.md` 정책 파일 작성 | **미실행** | 위와 같은 이유. 대신 2장의 문서·테스트가 같은 역할을 했다 |
| `.agents/skills/prd-check/SKILL.md` 작성, `R-01을 prd-check 스킬로 확인` | **미실행** | Antigravity 스킬 실행 환경이 없다. 요구사항 확인 절차는 1장 2번(PRD 대조)으로 대신했다 |
| `flutter run -d <장치>` 실제 실행 | **미실행** | 연결된 기기·에뮬레이터가 없다(`flutter build web`까지 확인) |
| `flutter devices`로 장치 확인 | **미실행** | 같은 이유 |
| 교수자 개별 피드백 | **기록 없음** | 발표 일정·피드백은 수업 공지에 따르며, 받은 기록이 없다 |

> 4장의 항목은 "했다"로 적지 않는다. 13주차 실습에서 Antigravity 환경이 준비되면 이 표를 실제 결과로 바꾼다.
