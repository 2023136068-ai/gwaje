import 'package:flutter/material.dart';

/// 메뉴 분류. 화면의 카테고리 칩과 메뉴 카드 필터가 이 값을 쓴다.
///
/// 분류 이름([label])을 화면과 테스트가 같이 읽으므로 문구를 한 곳에서 바꿀 수 있다.
enum MenuCategory {
  coffee('커피/음료'),
  bakery('베이커리'),
  meal('식사류');

  const MenuCategory(this.label);

  /// 화면에 보이는 분류 이름.
  final String label;
}

/// 메뉴 한 건. 값은 모두 코드 안 상수이며 서버·저장소를 쓰지 않는다.
///
/// 메뉴 이름·가격·분류·아이콘은 `lib/models/menu_catalog.dart`의 목록에서 정한다.
@immutable
class MenuItem {
  const MenuItem({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.icon,
  });

  /// 메뉴 고유값. 화면에 표시하지 않는다(테스트의 Key에만 쓴다).
  final String id;

  /// 화면에 보이는 한글 메뉴명.
  final String name;

  /// 원 단위 가격. 카페 메뉴 6개 모두 가격이 정해져 있다.
  final int price;

  /// 분류(커피/음료·베이커리·식사류).
  final MenuCategory category;

  /// 카드 위쪽에 그리는 아이콘.
  final IconData icon;

  /// 카드에 표시할 가격 문구(예: '3,000원').
  String get priceLabel => '${formatWon(price)}원';
}

/// 1,000 단위 쉼표를 넣은 숫자 문자열(예: 9000 → '9,000').
String formatWon(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer(value < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }
  return buffer.toString();
}
