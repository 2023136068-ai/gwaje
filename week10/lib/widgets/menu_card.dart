import 'package:flutter/material.dart';
import 'package:silvermode_kiosk/models/menu_item.dart';
import 'package:silvermode_kiosk/theme/kiosk_style.dart';

/// 메뉴 한 칸(사용자가 만든 카페 키오스크 화면의 카드).
///
/// - 일반 모드: 아이콘 · 메뉴명 · 가격 · 카드 폭 전체의 주황 `담기` 버튼을 세로로 쌓은 카드(3열).
/// - 실버 모드: 같은 정보를 큰 글씨로 보여 주는 1열 목록의 가로 카드(아이콘 · 메뉴명/가격 · `담기`).
///
/// 두 모드가 같은 위젯을 쓰고 [style]만 바꾼다(화면을 두 벌 만들지 않는다).
/// 카드를 누르거나 `담기`를 누르면 [onAdd]가 불린다(같은 메뉴는 장바구니 수량이 1씩 는다).
class MenuCard extends StatelessWidget {
  const MenuCard({
    super.key,
    required this.menu,
    required this.style,
    required this.onAdd,
  });

  final MenuItem menu;
  final KioskStyle style;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: style.cardColor,
        borderRadius: BorderRadius.circular(style.cardRadius),
        border: Border.all(
          color: style.isSilver ? style.borderColor : style.cardColor,
          width: style.isSilver ? 2 : 1,
        ),
        boxShadow: style.cardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: Key('menu-card-${menu.id}'),
          onTap: onAdd,
          child: style.isSilver ? _silverRow() : _normalCard(),
        ),
      ),
    );
  }

  /// 일반 모드 카드: 아이콘 아래 메뉴명·가격, 맨 아래 주황 `담기` 버튼.
  Widget _normalCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
      child: Column(
        children: <Widget>[
          Icon(menu.icon, size: 26, color: style.accentColor),
          const SizedBox(height: 8),
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    menu.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: style.menuNameStyle,
                  ),
                  const SizedBox(height: 6),
                  Text(menu.priceLabel, style: style.priceStyle),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: style.addButtonHeight,
            child: _addButton(),
          ),
        ],
      ),
    );
  }

  /// 실버 모드 카드: 큰 글씨 한 줄 목록.
  Widget _silverRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Row(
        children: <Widget>[
          Icon(menu.icon, size: 30, color: style.accentColor),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  menu.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: style.menuNameStyle,
                ),
                const SizedBox(height: 2),
                Text(menu.priceLabel, style: style.priceStyle),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 76,
            height: style.addButtonHeight,
            child: _addButton(),
          ),
        ],
      ),
    );
  }

  Widget _addButton() {
    return FilledButton(
      key: Key('add-button-${menu.id}'),
      onPressed: onAdd,
      style: FilledButton.styleFrom(
        backgroundColor: style.accentColor,
        foregroundColor: style.onAccentColor,
        padding: EdgeInsets.symmetric(horizontal: style.isSilver ? 8 : 4),
        minimumSize: Size.fromHeight(style.addButtonHeight),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(style.isSilver ? 12 : 8),
        ),
      ),
      child: Text(
        '담기',
        maxLines: 1,
        style: style.buttonStyle.copyWith(color: style.onAccentColor),
      ),
    );
  }
}
