// 금액 계산 순수 함수의 단위 테스트(13주차 추가, 10주차 카페 재설계에서 장바구니 합계로 확장).
//
// 이 파일은 **화면을 띄우지 않는다.** 메뉴 데이터(menu_catalog)에서 값을 직접 가져와
// 함수의 입력과 반환값만 비교한다. 그래서 실패하면 '화면에서 무엇이 바뀌었나'가 아니라
// '계산 규칙이 틀렸나'를 알려 준다.
//
// 각 테스트는 준비(Arrange) → 실행(Act) → 확인(Assert) 순서로 주석을 달았다.
// 화면에 그 값이 실제로 보이는지는 test/widget_test.dart의 AC2~AC5가 따로 확인한다.

import 'package:flutter_test/flutter_test.dart';
import 'package:silvermode_kiosk/models/menu_catalog.dart';
import 'package:silvermode_kiosk/models/menu_item.dart';
import 'package:silvermode_kiosk/models/order_total.dart';

void main() {
  group('totalPrice — 메뉴 한 건 금액', () {
    test('아메리카노 2개는 3,000 × 2 = 6,000원이다', () {
      // Arrange: 사진에 적힌 3,000원 메뉴와 수량 2를 준비한다(화면·타이머 없음).
      final MenuItem americano = cafeMenu[0];
      const int quantity = 2;

      // Act: 계산 함수만 부른다.
      final int total = totalPrice(americano, quantity);

      // Assert: 화면 장바구니 요약의 '2개 · 6,000원'(AC2)과 같은 값이다.
      expect(total, 6000);
    });

    test('수량 1은 단가 그대로다', () {
      // Arrange
      final MenuItem gomtang = cafeMenu[5];
      const int quantity = 1;

      // Act
      final int total = totalPrice(gomtang, quantity);

      // Assert: 8,000 × 1 = 8,000.
      expect(total, 8000);
    });

    test('수량 0은 화면 규칙 위반이라 assert로 막는다', () {
      // Arrange: 화면은 0을 넘기지 않지만(1에서 빼면 줄이 사라진다) 잘못 부르면 0원이 조용히 생길 수 있다.
      final MenuItem latte = cafeMenu[1];

      // Act & Assert
      expect(() => totalPrice(latte, 0), throwsAssertionError);
    });
  });

  group('장바구니 합계 — cartQuantity / cartTotal', () {
    test('빈 장바구니는 0개 · 0원이다', () {
      // Arrange
      const List<OrderLine> lines = <OrderLine>[];

      // Act & Assert
      expect(cartQuantity(lines), 0);
      expect(cartTotal(lines), 0);
    });

    test('서로 다른 메뉴의 수량과 금액을 더한다', () {
      // Arrange: 아메리카노 2개(6,000) + 단팥빵 1개(2,500).
      final List<OrderLine> lines = <OrderLine>[
        OrderLine(menu: cafeMenu[0], quantity: 2),
        OrderLine(menu: cafeMenu[3], quantity: 1),
      ];

      // Act
      final int count = cartQuantity(lines);
      final int total = cartTotal(lines);

      // Assert: 화면 2단계의 '합계 8,500원'(AC4)과 같은 값이다.
      expect(count, 3);
      expect(total, 8500);
    });

    test('한 줄의 금액은 단가 × 수량이고, 수량을 바꾸면 새 줄이 만들어진다', () {
      // Arrange
      final OrderLine line = OrderLine(menu: cafeMenu[2], quantity: 1);

      // Act
      final OrderLine doubled = line.withQuantity(2);

      // Assert: 원래 줄은 그대로이고(불변), 새 줄의 금액만 2배다.
      expect(line.quantity, 1);
      expect(line.subtotal, 4000);
      expect(doubled.quantity, 2);
      expect(doubled.subtotal, 8000);
      expect(identical(line, doubled), isFalse);
    });
  });
}
