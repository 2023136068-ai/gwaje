import 'package:flutter/material.dart';

import 'menu_item.dart';

/// 카페 키오스크 메뉴 6개. 화면·테스트·문서가 같은 값을 쓰도록 메뉴 데이터를 이 파일 하나에 모은다.
///
/// - 순서가 화면의 카드 순서(왼쪽 위 → 오른쪽 아래)다.
/// - 메뉴 이름·가격을 고칠 때는 이 목록의 값만 고치면 화면(일반·실버 모드)과 테스트가 함께 바뀐다.
/// - 값의 근거: 사용자가 직접 만든 카페 키오스크 화면(2026-12-09 사진). 가격은 사진에 적힌 값 그대로다.
const List<MenuItem> cafeMenu = <MenuItem>[
  MenuItem(
    id: 'americano',
    name: '따뜻한 아메리카노',
    price: 3000,
    category: MenuCategory.coffee,
    icon: Icons.coffee,
  ),
  MenuItem(
    id: 'latte',
    name: '고소한 카페라떼',
    price: 3500,
    category: MenuCategory.coffee,
    icon: Icons.local_cafe,
  ),
  MenuItem(
    id: 'misutgaru',
    name: '옛날 콩 미숫가루',
    price: 4000,
    category: MenuCategory.coffee,
    icon: Icons.emoji_food_beverage,
  ),
  MenuItem(
    id: 'danpat',
    name: '달콤한 단팥빵',
    price: 2500,
    category: MenuCategory.bakery,
    icon: Icons.bakery_dining,
  ),
  MenuItem(
    id: 'castella',
    name: '부드러운 카스테라',
    price: 3500,
    category: MenuCategory.bakery,
    icon: Icons.cake,
  ),
  MenuItem(
    id: 'gomtang',
    name: '따뜻한 영양 곰탕',
    price: 8000,
    category: MenuCategory.meal,
    icon: Icons.soup_kitchen,
  ),
];

/// 분류로 걸러 낸 메뉴 목록. [category]가 null이면 '전체'다.
List<MenuItem> menusIn(MenuCategory? category) {
  if (category == null) {
    return cafeMenu;
  }
  return cafeMenu
      .where((MenuItem menu) => menu.category == category)
      .toList(growable: false);
}
