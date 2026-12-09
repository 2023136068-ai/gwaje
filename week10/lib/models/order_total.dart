import 'menu_item.dart';

/// 장바구니 한 줄: 메뉴 하나와 그 수량.
///
/// 화면(`KioskScreen`)의 장바구니는 이 값의 목록이다. 값이 바뀔 때는 [withQuantity]로
/// 새 값을 만들어 목록에서 교체한다(한 줄을 밖에서 고치지 않는다).
class OrderLine {
  const OrderLine({required this.menu, required this.quantity});

  final MenuItem menu;

  /// 담은 수량(1 이상).
  final int quantity;

  /// 이 줄의 금액(단가 × 수량).
  int get subtotal => totalPrice(menu, quantity);

  /// 수량만 바꾼 새 줄.
  OrderLine withQuantity(int next) => OrderLine(menu: menu, quantity: next);
}

/// 메뉴 한 건과 수량으로 결제 금액을 계산하는 순수 함수(13주차).
///
/// - **순수 함수:** 입력은 [item]·[quantity], 출력은 `int` 하나다. 화면·타이머·저장소를 읽지 않는다.
/// - **수량 규칙:** 화면은 수량 1 이상만 넘긴다. 수량 1에서 '빼기'를 누르면 0을 저장하지 않고
///   줄이 사라지므로 `KioskScreen`은 0이나 음수를 넘기지 않는다. 그 규칙을 [assert]로 밝혀 둔다.
int totalPrice(MenuItem item, int quantity) {
  assert(quantity >= 1, '수량은 1 이상이어야 한다(화면에서 1에서 빼면 줄이 사라진다).');
  return item.price * quantity;
}

/// 장바구니 전체 수량(줄 수량의 합).
int cartQuantity(List<OrderLine> lines) {
  var sum = 0;
  for (final OrderLine line in lines) {
    sum += line.quantity;
  }
  return sum;
}

/// 장바구니 전체 금액(줄 금액의 합).
int cartTotal(List<OrderLine> lines) {
  var sum = 0;
  for (final OrderLine line in lines) {
    sum += line.subtotal;
  }
  return sum;
}
