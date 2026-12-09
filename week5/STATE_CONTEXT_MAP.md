# 상태 계약과 컨텍스트 지도

이 문서의 모든 이름은 `week5/lib/main.dart`의 실제 코드 이름이다.

## 상태 계약

| 값 | 원본/계산 | 초기값 | 변경 이벤트 | 읽는 화면 | 소유자 |
|---|---|---|---|---|---|
| 완료 여부 (`_done`, `List<bool>`) | 원본 | `_done = [false, false]` (두 항목 모두 미완료) | `_toggleDone(index)`가 `setState` 안에서 `_done[index] = !_done[index]` | `TaskPage`의 각 `Card` → `ListTile`: `leading` 아이콘(`Icons.check_circle`/`Icons.radio_button_unchecked`), `title` 취소선, `trailing` `TextButton` 문구(`완료`/`취소`) | `_TaskPageState` |
| 남은 할 일 수 (`_remaining`, `int` getter) | 계산 | 2 (`_done`에서 계산된 값이며 따로 저장하지 않음) | 원본 `_done`이 바뀌면 `build` 중 `_remaining`이 다시 계산됨 | `TaskPage` 상단 `Text('남은 할 일: $_remaining')` | 별도 저장 없음 (`_TaskPageState`의 getter) |

`_remaining`은 `_done.where((done) => !done).length`로 계산하므로 완료 여부와 어긋날 수 있는 중복 원본이 없다(AC4).

## 상태 흐름도

```text
사용자 입력        → 이벤트 함수          → 원본 상태 변경                      → 계산값            → 화면 표시
카드의 완료/취소 탭 → _toggleDone(index)   → setState 안에서 _done[index] 반전    → _remaining 계산   → 상단 남은 할 일: $_remaining,
                                                                                                  카드 아이콘·취소선·버튼 문구
```

두 번째 탭은 같은 경로를 반대로 지난다: `_done[index]`가 `true`에서 `false`로 돌아가고, `_remaining`이 1에서 2로, 버튼은 `취소`에서 `완료`로 함께 원복된다(AC3).

상태 소유자는 `_TaskPageState`다. 화면 위젯(`TaskPage`)이 상태를 만들고 `build`에서 읽기만 하므로, 값의 수명은 이 `State` 객체와 같다. 앱을 완전히 다시 시작하면 메모리 상태가 사라져 `_done`이 다시 `[false, false]`, `_remaining`이 2인 첫 화면으로 돌아온다(영구 저장 없음).

## 파일·화면·상태·데이터 지도

| 범주 | 이번 기능의 최소 관련 대상 | 변경 시 다시 확인할 것 |
|---|---|---|
| 파일 | `week5/lib/main.dart` | 이 파일 하나가 앱 진입점·테마·화면·상태를 모두 담는다. 다른 `lib/` 파일은 없다. |
| 화면 | `TaskPage` / `_TaskPageState` (`MaterialApp.home`) | `build`의 상단 `Text`, `for` 루프로 만드는 `Card`+`ListTile` |
| 상태 | 원본 `_done`, 계산값 `_remaining` | 둘을 함께 바꾸지 말 것. `_remaining`은 항상 `_done`에서 계산한다 |
| 데이터 | `_titles`(할 일 제목 2개)와 같은 순서의 `_done` | `_titles`와 `_done`의 길이·순서가 같아야 한다(`for` 루프가 같은 `i`로 둘을 읽는다) |
| 증거 | `week5/evidence/` 화면 캡처 | `README.md`에 적은 파일 이름과 실제 캡처가 같은 화면을 가리키는지 |

## 변경 영향

- 요구 “완료 버튼을 다시 누르면 미완료로 돌아온다”를 구현할 때 바꿀 코드: `_toggleDone(index)`가 이미 반전(`!`)으로 처리하므로 새 코드는 필요 없고, 버튼 문구·아이콘·취소선은 `build`에서 `_done[i]`를 읽는 조건식 그대로 다시 확인한다.
- 재검증할 화면: 첫 항목을 완료·취소하며 상단 `남은 할 일`이 2→1→2로 돌아오는지, 같은 카드의 아이콘·문구·취소선이 함께 왕복하는지(`ac1-initial.png`, `ac2-done.png`, `ac2-undone.png`).
