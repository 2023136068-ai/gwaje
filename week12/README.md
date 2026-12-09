# 🛠️ Week 12: 개발 현황 정리와 무입력 제한시간 구현 — SilverMode Kiosk

- **제출자:** 2023136068 강명진
- **저장소:** https://github.com/2023136068-ai/gwaje (`week12/`)
- **12주차 과제:** ① 중간발표 의견과 PRD 반영 ② 사용자 행동 하나 구현 ③ 정책·스킬 사용 경로와 결과 ④ 구현 현황 문서 ⑤ 의미 있는 커밋
- **이번 결과:** **무입력 120초 제한시간**(남은 시간 표시 · 10초 전 안내 · 0초 처음 화면 복귀)을 실제로 구현하고 테스트·캡처로 확인, 문서 4편 정리 (화면 서술은 2026-12-09 카페 키오스크 재설계 뒤 현재 앱 기준으로 갱신)

## 1. 산출물

| 파일 | 명세 | 내용 |
| --- | --- | --- |
| [`feedback-reflection.md`](feedback-reflection.md) | 명세 1 | 발표 의견(**기록 없음** — 지어내지 않음) + 자체 검토 반영 후보 10건과 처리 결과 |
| [`status.md`](status.md) | 명세 4 | 요구사항 ID(M1~M6, R1~R9) · 상태 · 확인 근거(캡처·테스트명·analyze 로그) · 남은 일 · 다음 작업 |
| [`policy-and-skills.md`](policy-and-skills.md) | 명세 3 | 실제로 쓴 절차 7개와 경로, 프로젝트 안에서 정책 역할을 한 파일, 적용 결과, **하지 않은 절차(미실행)** |
| `../week10/lib/screens/kiosk_screen.dart` 등 | 명세 2 | 120초 제한시간 구현(코드·테스트·캡처) — 아래 2장 |
| `../week10/docs/PRD.md`, `../week10/docs/first-screen.md`, `../week10/README.md` | 명세 5 | 구현 범위·미구현 목록을 실제 상태로 갱신(M3 구현, R8·AC7 추가) |

## 2. 명세 2 — 실제로 구현한 사용자 행동

**고른 행동:** "아무 입력 없이 120초가 지나면, 남은 10초에 안내를 띄우고 0초에 장바구니를 비우고 처음 화면(1단계)으로 돌아간다" (PRD AC7 · M3). 실버 모드에서 시작해도 같은 곳(일반 모드 1단계)으로 돌아온다.

| 단계 | 한 일 | 파일 |
| --- | --- | --- |
| 상태 | `_remainingSeconds`, `_didTimeout`, `Timer? _idleTimer` 추가. 시간은 `KioskScreen(idleSeconds: 120, warningSeconds: 10)`로 주입 가능 | `lib/screens/kiosk_screen.dart` |
| 동작 | `initState`에서 `Timer.periodic(1초)`, `dispose`에서 취소. 입력(담기·수량·단계 이동·모드 전환·직원 호출)마다 120초로 재시작. 0초에 장바구니·주문 상태·호출을 지우고 **일반 모드 1단계**로 복귀 | 같은 파일 |
| 화면 | 30초 이하에서 머리말에 `N초 남음`. 10초 이하이면 주황 띠 `곧 처음 화면으로 돌아갑니다 / N초 남았습니다`. 복귀 직후 `처음 화면으로 돌아왔습니다` | 같은 파일, `_noticeBand()` |
| 테스트 | `AC7` 그룹 5건 — 10초 안내 경계(9초·10초) / 입력 시 재시작 / 0초 복귀 / 실버 모드에서도 복귀 / 실버 안내 글자 24pt 이상 | `test/widget_test.dart` |
| 캡처 | `ac6_warning.png`(10초 전 안내) — 가짜 시간 110초 진행 | `test/golden_test.dart` |

**설계 판단 (문서에 기록):** 직원을 부른 뒤에는 카운트다운을 **멈춘다**(기다리는 동안 화면이 초기화되면 호출 상태가 사라지므로). 이 결정은 교수자·사용자 확인 전 판단이라 `PRD.md` 7장에 "확인 전 결정"으로 남겼다.

## 3. 명세 대응표

| 명세 | 어디에 | 비고 |
| --- | --- | --- |
| 1. 중간발표 의견과 PRD 반영 | `feedback-reflection.md` 1~3장 | 의견은 **기록 없음**, 대신 자체 검토 10건 |
| 2. 사용자 행동 하나 구현(또는 막힌 문제의 원인·시도) | 2장, `week10/lib/**`, `week10/test/widget_test.dart` | AC7 구현·테스트·캡처 |
| 3. 정책·스킬 사용 경로와 적용 결과 | `policy-and-skills.md` | 실제 수행 7개 + 미실행 6개 구분 |
| 4. 구현 현황 문서(요구사항 ID·상태·근거·남은 일·다음 작업) | `status.md` | M1~M6, R1~R9, AC1~AC7 |
| 5. 코드·문서 검토 후 의미 있는 커밋 | 커밋 `8217e8f`, 그리고 이 문서 묶음 커밋 | 앱 변경·테스트, 문서 묶음을 나눠 올림 |

## 4. 실행 증거

| 항목 | 값 | 근거 |
| --- | --- | --- |
| 테스트 | **31개 통과**(위젯 22 + 단위 6 + 캡처 3), 실패 0 — 12주차 당시 21개였고(`week10/evidence/test-before-redesign.txt`), 카페 재설계와 13주차 단위 테스트를 거쳐 현재 31개(`week13/evidence/test_all.txt`) | `week10/evidence/test.txt` |
| 정적 분석 | **오류 0 · 경고 0 · 정보 8**(모두 `deprecated_member_use`) → 종료 코드 1, `--no-fatal-infos` 0 | `week10/evidence/analyze.txt` |
| 형식 | `dart format lib test` 11개 파일 검사, 변경 0 | `week10/evidence/format.txt` |
| 빌드 | `flutter build web --release` 성공(35.3초) | `week10/evidence/build_web.txt` |
| 캡처 | 6장(AC1~AC7) — 모두 **위젯 테스트 렌더링** | `week10/evidence/`, `evidence/README.md` |
| 앱 커밋 | **`8217e8f`** feat: implement week10 idle timeout with 10s warning and reset | https://github.com/2023136068-ai/gwaje/commit/8217e8f |
| 환경 | Flutter 3.50.2 / Dart 3.14.2, 2026-12-09 | 로그 파일 |

- **미실행:** 에뮬레이터·실기기·27인치 화면 실행, 실제 120초 대기, 시니어 사용자 관찰(0명).

## 5. 남은 일

- TTS 음성 안내(패키지 확인), 대면 창구 안내 화면, 결제 카드 투입구 안내 → 13주차 이후 (`status.md` 5~6장)
- 시니어 1명 관찰, 27인치 비율 캡처, 실버 모드 1열 스크롤 부담 확인
- 발표 의견을 받은 뒤 `feedback-reflection.md` 1장 채우기
