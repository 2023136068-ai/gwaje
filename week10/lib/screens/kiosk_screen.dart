import 'package:flutter/material.dart';
import 'package:silvermode_kiosk/models/menu_item.dart';
import 'package:silvermode_kiosk/theme/kiosk_style.dart';
import 'package:silvermode_kiosk/widgets/menu_card.dart';

/// 실버 모드 키오스크의 첫 화면(10주차 구현 범위).
///
/// - 앱을 켜면 실버 모드 첫 화면이 뜬다(대표 메뉴 4개 · 큰 글씨 · 고대비).
/// - 위쪽 전환 버튼으로 같은 메뉴를 일반 모드(작은 글씨·낮은 대비)로 바꿔 볼 수 있다.
/// - 메뉴 카드를 누르면 선택한 메뉴와 수량이 아래 요약 줄에 나타나고, 다시 누르면 수량이 는다.
/// - '직원 도움 요청'은 화면 안내만 띄운다. 실제 직원 알림은 연결하지 않았다(가짜 연동 없음).
///
/// 모든 상태는 이 위젯의 메모리에만 있다. 앱을 다시 시작하면 초기 화면으로 돌아간다(키오스크 의도).
class KioskScreen extends StatefulWidget {
  const KioskScreen({super.key});

  @override
  State<KioskScreen> createState() => _KioskScreenState();
}

class _KioskScreenState extends State<KioskScreen> {
  /// 앱을 켜면 실버 모드로 시작한다(10주차 첫 화면 = 실버 모드 메인).
  bool _isSilverMode = true;

  /// 선택한 메뉴의 id. null이면 빈 상태.
  String? _selectedMenuId;

  /// 선택한 메뉴의 수량. 선택이 없으면 0.
  int _quantity = 0;

  /// 직원 도움 요청을 한 번이라도 눌렀는지.
  bool _callRequested = false;

  KioskStyle get _style => _isSilverMode ? KioskStyle.silver : KioskStyle.normal;

  MenuItem? get _selectedMenu {
    final id = _selectedMenuId;
    if (id == null) {
      return null;
    }
    for (final menu in sampleMenus) {
      if (menu.id == id) {
        return menu;
      }
    }
    return null;
  }

  void _toggleMode() {
    setState(() {
      _isSilverMode = !_isSilverMode;
    });
  }

  void _onMenuTapped(MenuItem menu) {
    setState(() {
      if (_selectedMenuId == menu.id) {
        _quantity += 1;
      } else {
        _selectedMenuId = menu.id;
        _quantity = 1;
      }
    });
  }

  void _increaseQuantity() {
    if (_selectedMenuId == null) {
      return;
    }
    setState(() {
      _quantity += 1;
    });
  }

  /// 수량이 1일 때 '빼기'를 누르면 0이나 음수로 가지 않고 선택이 해제된다.
  void _decreaseQuantity() {
    if (_selectedMenuId == null) {
      return;
    }
    setState(() {
      if (_quantity <= 1) {
        _selectedMenuId = null;
        _quantity = 0;
      } else {
        _quantity -= 1;
      }
    });
  }

  void _requestStaff() {
    if (_callRequested) {
      return;
    }
    setState(() {
      _callRequested = true;
    });
  }

  /// 요약 줄 문구. 선택이 없으면 빈 상태 안내를 보여 준다.
  String get _summaryText {
    final menu = _selectedMenu;
    if (menu == null) {
      return '아직 고른 메뉴가 없습니다';
    }
    final price = menu.price;
    final priceLine = price == null
        ? '가격 미정'
        : '${formatWon(price * _quantity)}원';
    // 가격은 둘째 줄에 둔다. 360 폭에서 한 줄에 넣으면 '·'만 앞 줄 끝에 남는다.
    return '선택한 메뉴: ${menu.name} $_quantity개\n$priceLine';
  }

  @override
  Widget build(BuildContext context) {
    final style = _style;

    return Scaffold(
      backgroundColor: style.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(style.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _buildHeader(style),
              SizedBox(height: style.cardGap),
              _buildStatusArea(style),
              SizedBox(height: style.cardGap),
              Expanded(child: _buildMenuGrid(style)),
              SizedBox(height: style.cardGap),
              _buildSummaryBar(style),
              SizedBox(height: style.cardGap),
              _buildStaffButton(style),
            ],
          ),
        ),
      ),
    );
  }

  /// 상단: 화면 제목과 모드 전환 버튼.
  Widget _buildHeader(KioskStyle style) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          _isSilverMode ? '어르신 쉬운 화면' : '메뉴 선택',
          key: const Key('screen-title'),
          overflow: TextOverflow.visible,
          style: style.titleStyle,
        ),
        const SizedBox(height: 4),
        OutlinedButton(
          key: const Key('mode-toggle'),
          onPressed: _toggleMode,
          style: OutlinedButton.styleFrom(
            minimumSize: Size.fromHeight(style.isSilver ? 48 : 30),
            side: BorderSide(
              color: style.toggleBorderColor,
              width: style.isSilver ? 3 : 1,
            ),
            foregroundColor: style.titleColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: Text(
            _isSilverMode ? '일반 화면으로' : '어르신 쉬운 화면으로',
            overflow: TextOverflow.visible,
            style: style.buttonStyle,
          ),
        ),
      ],
    );
  }

  /// 안내 문구 자리. 직원 호출 뒤에는 같은 자리에 호출 안내가 뜬다(화면 높이는 고정).
  Widget _buildStatusArea(KioskStyle style) {
    final double height = style.isSilver ? 58 : 40;

    return SizedBox(
      height: height,
      child: _callRequested
          ? Container(
              key: const Key('staff-notice'),
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: 10,
                vertical: style.isSilver ? 4 : 2,
              ),
              decoration: BoxDecoration(
                color: style.noticeColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      '직원을 불렀습니다',
                      overflow: TextOverflow.visible,
                      style: TextStyle(
                        fontSize: style.bodySize,
                        height: 1,
                        fontWeight: FontWeight.w800,
                        color: style.noticeTextColor,
                      ),
                    ),
                    Text(
                      '잠시만 기다려 주세요',
                      overflow: TextOverflow.visible,
                      style: TextStyle(
                        fontSize: style.bodySize,
                        height: 1,
                        fontWeight: FontWeight.w800,
                        color: style.noticeTextColor,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '메뉴를 고르세요',
                key: const Key('instruction'),
                overflow: TextOverflow.visible,
                style: TextStyle(
                  fontSize: style.bodySize,
                  fontWeight: FontWeight.w700,
                  color: style.mutedColor,
                ),
              ),
            ),
    );
  }

  /// 대표 메뉴 4개를 2×2로 배치한다(한 화면 선택 요소 4개 이하).
  Widget _buildMenuGrid(KioskStyle style) {
    Widget row(MenuItem left, MenuItem right) {
      return Row(
        children: <Widget>[
          Expanded(child: _card(left, style)),
          SizedBox(width: style.cardGap),
          Expanded(child: _card(right, style)),
        ],
      );
    }

    return Column(
      children: <Widget>[
        Expanded(child: row(sampleMenus[0], sampleMenus[1])),
        SizedBox(height: style.cardGap),
        Expanded(child: row(sampleMenus[2], sampleMenus[3])),
      ],
    );
  }

  Widget _card(MenuItem menu, KioskStyle style) {
    return MenuCard(
      menu: menu,
      style: style,
      isSelected: _selectedMenuId == menu.id,
      onTap: () => _onMenuTapped(menu),
    );
  }

  /// 하단 바: 선택한 메뉴·수량 요약과 수량 조절.
  Widget _buildSummaryBar(KioskStyle style) {
    final bool hasSelection = _selectedMenu != null;

    return Container(
      padding: EdgeInsets.all(style.isSilver ? 8 : 6),
      decoration: BoxDecoration(
        color: style.isSilver ? const Color(0xFF141414) : style.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: style.cardBorderColor,
          width: style.isSilver ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            _summaryText,
            key: const Key('summary-text'),
            maxLines: 2,
            style: TextStyle(
              fontSize: style.bodySize,
              height: 1.1,
              fontWeight: FontWeight.w700,
              color: hasSelection ? style.bodyColor : style.mutedColor,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              _quantityButton(
                style: style,
                key: const Key('reduce-button'),
                label: '빼기',
                onPressed: hasSelection ? _decreaseQuantity : null,
              ),
              Expanded(
                child: Center(
                  child: Text(
                    '$_quantity개',
                    key: const Key('quantity-text'),
                    overflow: TextOverflow.visible,
                    style: TextStyle(
                      fontSize: style.menuNameSize,
                      fontWeight: FontWeight.w800,
                      color: style.priceColor,
                    ),
                  ),
                ),
              ),
              _quantityButton(
                style: style,
                key: const Key('increase-button'),
                label: '더하기',
                onPressed: hasSelection ? _increaseQuantity : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _quantityButton({
    required KioskStyle style,
    required Key key,
    required String label,
    required VoidCallback? onPressed,
  }) {
    final bool enabled = onPressed != null;
    return OutlinedButton(
      key: key,
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: Size(style.isSilver ? 76 : 40, style.isSilver ? 52 : 30),
        padding: EdgeInsets.symmetric(horizontal: style.isSilver ? 6 : 4),
        side: BorderSide(
          width: style.isSilver ? 2 : 1,
          color: enabled ? style.toggleBorderColor : style.disabledColor,
        ),
        foregroundColor: style.titleColor,
        disabledForegroundColor: style.disabledColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(
        label,
        overflow: TextOverflow.visible,
        style: style.buttonStyle,
      ),
    );
  }

  /// '직원 도움 요청' 버튼. 누르면 화면 안내만 표시하고, 실제 알림은 보내지 않는다.
  Widget _buildStaffButton(KioskStyle style) {
    return SizedBox(
      height: style.isSilver ? 56 : 30,
      child: FilledButton.icon(
        key: const Key('staff-call-button'),
        onPressed: _callRequested ? null : _requestStaff,
        style: FilledButton.styleFrom(
          backgroundColor: style.staffColor,
          foregroundColor: style.staffTextColor,
          disabledBackgroundColor: style.staffColor,
          disabledForegroundColor: style.staffTextColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        icon: Icon(
          Icons.support_agent,
          size: style.isSilver ? 26 : 14,
        ),
        label: Text(
          _callRequested ? '직원 호출됨' : '직원 도움 요청',
          overflow: TextOverflow.visible,
          style: style.buttonStyle,
        ),
      ),
    );
  }
}
