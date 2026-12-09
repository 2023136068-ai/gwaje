/// 대표 메뉴 한 건. 값은 모두 코드 안 상수이며 서버·저장소를 쓰지 않는다.
///
/// PRD 9.1 와이어프레임에 가격이 적힌 메뉴만 [price]를 채운다. 가격이 없는 메뉴는
/// [price]가 null이고 화면에는 '가격 미정'으로 보인다(임의의 숫자를 만들지 않는다).
class MenuItem {
  const MenuItem({required this.id, required this.name, this.price});

  /// 메뉴 고유값. 화면에 표시하지 않는다.
  final String id;

  /// 화면에 보이는 한글 메뉴명.
  final String name;

  /// 원 단위 가격. 미정이면 null.
  final int? price;

  /// 카드에 표시할 가격 문구. 미정이면 '가격 미정'.
  String get priceLabel => price == null ? '가격 미정' : '${formatWon(price!)}원';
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

/// PRD 9.1의 대표 메뉴 4개. 화면에 보이는 순서도 이 순서를 따른다.
/// 김치찌개·돈까스는 PRD에 가격이 없어 미정으로 둔다.
const List<MenuItem> sampleMenus = <MenuItem>[
  MenuItem(id: 'bulgogi', name: '불고기 덮밥', price: 9000),
  MenuItem(id: 'bibimbap', name: '비빔밥', price: 8500),
  MenuItem(id: 'kimchi', name: '김치찌개'),
  MenuItem(id: 'donkatsu', name: '돈까스'),
];
