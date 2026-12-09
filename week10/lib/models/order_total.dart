import 'menu_item.dart';

/// 메뉴 한 건과 수량으로 표시할 결제 금액을 계산하는 순수 함수(13주차 추가).
///
/// 화면과 테스트가 같은 계산 규칙을 쓰도록 금액 계산을 이 한 곳에 둔다.
/// - **순수 함수:** 입력은 [item]·[quantity], 출력은 `int?` 하나다. 화면·타이머·저장소를 읽지 않는다.
/// - **가격 미정:** [MenuItem.price]가 null인 메뉴는 금액을 만들 수 없으므로 null을 돌려준다.
///   화면은 이 null을 '가격 미정'으로 표시한다(PRD 7장 결정 — 확인하지 않은 숫자를 만들지 않음).
/// - **수량 규칙:** 화면은 수량 1 이상만 넘긴다. 수량 1에서 '빼기'를 누르면 0을 저장하지 않고
///   선택이 해제되므로 `KioskScreen`은 0이나 음수를 넘기지 않는다. 그 규칙을 [assert]로 밝혀 둔다.
///
/// 화면 사용처: `lib/screens/kiosk_screen.dart`의 `_summaryText`(선택 요약의 금액 줄).
int? totalPrice(MenuItem item, int quantity) {
  assert(quantity >= 1, '수량은 1 이상이어야 한다(화면에서 1에서 빼면 선택 해제).');
  final int? price = item.price;
  if (price == null) {
    return null;
  }
  return price * quantity;
}
