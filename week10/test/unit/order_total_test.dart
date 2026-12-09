// 13주차에 추가한 순수 계산 함수(totalPrice)의 단위 테스트.
//
// 이 파일은 **화면을 띄우지 않는다.** 메뉴 데이터를 직접 만들어(widget_test.dart의
// pumpApp/Finder를 쓰지 않음) 함수의 입력과 반환값만 비교한다. 그래서 실패하면
// '화면에서 무엇이 바뀌었나'가 아니라 '계산 규칙이 틀렸나'를 알려 준다.
//
// 각 테스트는 준비(Arrange) → 실행(Act) → 확인(Assert) 순서로 주석을 달았다.
// 화면에 그 값이 실제로 보이는지는 test/widget_test.dart의 AC2가 따로 확인한다.

import 'package:flutter_test/flutter_test.dart';
import 'package:silvermode_kiosk/models/menu_item.dart';
import 'package:silvermode_kiosk/models/order_total.dart';

void main() {
  group('totalPrice — 메뉴 금액 계산', () {
    test('가격이 있는 메뉴 2개를 고르면 단가×수량이 금액이 된다', () {
      // Arrange: PRD 9.1의 가격 9,000원 메뉴와 수량 2를 준비한다(화면·타이머 없음).
      const MenuItem bulgogi = MenuItem(
        id: 'bulgogi',
        name: '불고기 덮밥',
        price: 9000,
      );
      const int quantity = 2;

      // Act: 계산 함수만 부른다.
      final int? total = totalPrice(bulgogi, quantity);

      // Assert: 9,000 × 2 = 18,000. 화면 요약의 '2개 / 18,000원'(PRD AC2)과 같은 값이다.
      expect(total, 18000);
    });

    test('수량 1은 단가 그대로다(화면이 넘기는 가장 작은 수량)', () {
      // Arrange: 8,500원 메뉴와 수량 1(수량 1에서 '빼기'를 누르면 선택이 해제되므로 이보다 작은 값은 오지 않는다).
      const MenuItem bibimbap = MenuItem(
        id: 'bibimbap',
        name: '비빔밥',
        price: 8500,
      );
      const int quantity = 1;

      // Act
      final int? total = totalPrice(bibimbap, quantity);

      // Assert: 8,500 × 1 = 8,500 — 수량 1에서 단가가 바뀌지 않는다.
      expect(total, 8500);
    });

    test('가격이 정해지지 않은 메뉴는 금액을 만들지 않고 null을 돌려준다', () {
      // Arrange: PRD에 가격이 없어 price를 비워 둔 김치찌개(화면에는 '가격 미정').
      const MenuItem kimchi = MenuItem(id: 'kimchi', name: '김치찌개');
      const int quantity = 3;

      // Act
      final int? total = totalPrice(kimchi, quantity);

      // Assert: 수량이 있어도 임의의 금액(0원 등)을 만들지 않고 null이다.
      //        0원이 아니라 null이어야 화면이 '가격 미정'으로 구분해 보여 줄 수 있다.
      expect(total, isNull);
    });

    test('수량 0은 화면 규칙 위반이라 assert로 막는다', () {
      // Arrange: 화면은 0을 넘기지 않지만, 다른 곳에서 잘못 부르면 0원 금액이 조용히 생길 수 있다.
      const MenuItem bulgogi = MenuItem(
        id: 'bulgogi',
        name: '불고기 덮밥',
        price: 9000,
      );
      const int quantity = 0;

      // Act & Assert: 계산 전에 규칙 위반으로 멈춘다(디버그 실행 기준).
      expect(() => totalPrice(bulgogi, quantity), throwsAssertionError);
    });
  });
}
