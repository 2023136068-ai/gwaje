import 'package:flutter/material.dart';
import 'package:silvermode_kiosk/models/menu_item.dart';
import 'package:silvermode_kiosk/theme/kiosk_style.dart';

/// 대표 메뉴 한 칸. 누르면 [onTap]이 불리고, 선택된 칸은 테두리·배경으로 구분한다.
///
/// 실버 모드와 일반 모드가 같은 위젯을 쓰고 [style]만 바꾼다(화면을 두 벌 만들지 않는다).
class MenuCard extends StatelessWidget {
  const MenuCard({
    super.key,
    required this.menu,
    required this.style,
    required this.isSelected,
    required this.onTap,
  });

  final MenuItem menu;
  final KioskStyle style;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(style.isSilver ? 14 : 6);
    final borderColor = isSelected
        ? style.selectedBorderColor
        : style.cardBorderColor;
    final borderWidth = isSelected
        ? style.cardBorderWidth + 3
        : style.cardBorderWidth;

    return Material(
      color: isSelected ? style.selectedCardColor : style.cardColor,
      borderRadius: radius,
      child: InkWell(
        key: Key('menu-card-${menu.id}'),
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(width: borderWidth, color: borderColor),
          ),
          padding: EdgeInsets.all(style.isSilver ? 6 : 5),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  menu.name,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.visible,
                  style: style.menuNameStyle,
                ),
                SizedBox(height: style.isSilver ? 4 : 2),
                Text(
                  menu.priceLabel,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.visible,
                  style: style.priceStyle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
