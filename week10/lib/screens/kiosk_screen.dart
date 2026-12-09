import 'dart:async';

import 'package:flutter/material.dart';
import 'package:silvermode_kiosk/models/menu_item.dart';
import 'package:silvermode_kiosk/models/order_total.dart';
import 'package:silvermode_kiosk/theme/kiosk_style.dart';
import 'package:silvermode_kiosk/widgets/menu_card.dart';

/// 실버 모드 키오스크의 첫 화면(10주차 구현 범위).
///
/// - 앱을 켜면 실버 모드 첫 화면이 뜬다(대표 메뉴 4개 · 큰 글씨 · 고대비).
/// - 위쪽 전환 버튼으로 같은 메뉴를 일반 모드(작은 글씨·낮은 대비)로 바꿔 볼 수 있다.
/// - 메뉴 카드를 누르면 선택한 메뉴와 수량이 아래 요약 줄에 나타나고, 다시 누르면 수량이 는다.
/// - '직원 도움 요청'은 화면 안내만 띄운다. 실제 직원 알림은 연결하지 않았다(가짜 연동 없음).
///
/// 120초(기본) 동안 아무 입력이 없으면 남은 10초에 복귀 안내를 띄우고, 0초에 처음 화면으로 돌아간다.
/// 대기 시간은 [idleSeconds]·[warningSeconds]로 바꿀 수 있어서 테스트에서는 짧은 값으로 확인한다.
///
/// 모든 상태는 이 위젯의 메모리에만 있다. 앱을 다시 시작하면 초기 화면으로 돌아간다(키오스크 의도).
class KioskScreen extends StatefulWidget {
  const KioskScreen({
    super.key,
    this.idleSeconds = 120,
    this.warningSeconds = 10,
  });

  /// 입력이 없을 때 처음 화면으로 돌아가기까지의 시간(초). PRD F-102의 120초.
  final int idleSeconds;

  /// 복귀 전 안내를 시작하는 남은 시간(초). PRD F-102의 10초.
  final int warningSeconds;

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

  /// 처음 화면으로 돌아가기까지 남은 시간(초). 계산값을 따로 저장하지 않고 이 값 하나로 관리한다.
  int _remainingSeconds = 120;

  /// 무입력으로 처음 화면으로 돌아간 직후인지. 안내 문구를 바꾸는 데만 쓴다.
  bool _didTimeout = false;

  /// 1초마다 남은 시간을 줄이는 타이머. 화면이 사라질 때 취소한다.
  Timer? _idleTimer;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.idleSeconds;
    _idleTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _onIdleTick(),
    );
  }

  @override
  void dispose() {
    _idleTimer?.cancel();
    super.dispose();
  }

  /// 남은 시간이 10초 이하이면 복귀 안내를 보여 준다.
  bool get _isWarning =>
      !_didTimeout && _remainingSeconds <= widget.warningSeconds;

  /// 사용자 입력이 있을 때마다 제한시간을 처음부터 다시 센다.
  void _resetCountdown() {
    _remainingSeconds = widget.idleSeconds;
    _didTimeout = false;
  }

  /// 1초마다 한 번. 0초가 되면 선택을 모두 지우고 처음 화면으로 돌아간다.
  ///
  /// 직원을 부른 뒤에는 제한시간을 멈춘다. 직원이 오기를 기다리는 동안 화면이 초기화되면
  /// 호출 상태가 사라지고 다음 사람 화면처럼 바뀌기 때문이다.
  void _onIdleTick() {
    if (!mounted) {
      return;
    }
    if (_callRequested) {
      return;
    }
    if (_remainingSeconds > 1) {
      setState(() {
        _remainingSeconds -= 1;
      });
      return;
    }
    setState(() {
      _isSilverMode = true;
      _selectedMenuId = null;
      _quantity = 0;
      _callRequested = false;
      _resetCountdown();
      _didTimeout = true;
    });
  }

  KioskStyle get _style =>
      _isSilverMode ? KioskStyle.silver : KioskStyle.normal;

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
      _resetCountdown();
    });
  }

  void _onMenuTapped(MenuItem menu) {
    setState(() {
      _resetCountdown();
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
      _resetCountdown();
    });
  }

  /// 수량이 1일 때 '빼기'를 누르면 0이나 음수로 가지 않고 선택이 해제된다.
  void _decreaseQuantity() {
    if (_selectedMenuId == null) {
      return;
    }
    setState(() {
      _resetCountdown();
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
      _resetCountdown();
    });
  }

  /// 요약 줄 문구. 선택이 없으면 빈 상태 안내를 보여 준다.
  String get _summaryText {
    final menu = _selectedMenu;
    if (menu == null) {
      return '아직 고른 메뉴가 없습니다';
    }
    // 금액 계산은 lib/models/order_total.dart의 순수 함수가 맡는다(13주차 단위 테스트 대상).
    final int? total = totalPrice(menu, _quantity);
    final priceLine = total == null ? '가격 미정' : '${formatWon(total)}원';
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

  /// 안내 문구 자리(화면 높이는 고정).
  ///
  /// - 직원을 부른 뒤: 노란 띠에 호출 안내
  /// - 남은 시간 10초 이하: 같은 띠에 '곧 처음 화면으로 돌아갑니다' 안내
  /// - 그 밖: '메뉴를 고르세요'와 남은 시간. 무입력으로 돌아온 직후에는 그 사실을 알린다.
  Widget _buildStatusArea(KioskStyle style) {
    final double height = style.isSilver ? 58 : 40;

    if (_callRequested) {
      return SizedBox(
        height: height,
        child: _noticeBand(
          style: style,
          key: const Key('staff-notice'),
          firstLine: '직원을 불렀습니다',
          secondLine: '잠시만 기다려 주세요',
        ),
      );
    }

    if (_isWarning) {
      return SizedBox(
        height: height,
        child: _noticeBand(
          style: style,
          key: const Key('idle-warning'),
          firstLine: '곧 처음 화면으로 돌아갑니다',
          secondLine: '$_remainingSeconds초 남았습니다',
        ),
      );
    }

    return SizedBox(
      height: height,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              _didTimeout ? '처음 화면으로 돌아왔습니다' : '메뉴를 고르세요',
              key: const Key('instruction'),
              overflow: TextOverflow.visible,
              style: TextStyle(
                fontSize: style.bodySize,
                fontWeight: FontWeight.w700,
                color: style.mutedColor,
              ),
            ),
          ),
          // 복귀 안내가 뜨는 동안에는 남은 시간을 따로 적지 않는다(띠 안내에 초가 들어 있다).
          if (!_didTimeout)
            Text(
              '$_remainingSeconds초',
              key: const Key('remaining-time'),
              overflow: TextOverflow.visible,
              style: TextStyle(
                fontSize: style.bodySize,
                fontWeight: FontWeight.w700,
                color: style.mutedColor,
              ),
            ),
        ],
      ),
    );
  }

  /// 노란 안내 띠 두 줄(직원 호출·복귀 안내가 같은 모양을 쓴다).
  Widget _noticeBand({
    required KioskStyle style,
    required Key key,
    required String firstLine,
    required String secondLine,
  }) {
    final TextStyle textStyle = TextStyle(
      fontSize: style.bodySize,
      height: 1,
      fontWeight: FontWeight.w800,
      color: style.noticeTextColor,
    );

    return Container(
      key: key,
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
            Text(firstLine, overflow: TextOverflow.visible, style: textStyle),
            Text(secondLine, overflow: TextOverflow.visible, style: textStyle),
          ],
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
        icon: Icon(Icons.support_agent, size: style.isSilver ? 26 : 14),
        label: Text(
          _callRequested ? '직원 호출됨' : '직원 도움 요청',
          overflow: TextOverflow.visible,
          style: style.buttonStyle,
        ),
      ),
    );
  }
}
