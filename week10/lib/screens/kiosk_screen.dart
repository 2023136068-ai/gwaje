import 'dart:async';

import 'package:flutter/material.dart';
import 'package:silvermode_kiosk/models/menu_catalog.dart';
import 'package:silvermode_kiosk/models/menu_item.dart';
import 'package:silvermode_kiosk/models/order_total.dart';
import 'package:silvermode_kiosk/theme/kiosk_style.dart';
import 'package:silvermode_kiosk/widgets/menu_card.dart';

/// 카페 키오스크 화면(10주차 구현 범위).
///
/// 앱을 켜면 **일반 모드(사용자가 직접 만든 카페 키오스크 화면)** 로 시작한다.
/// - 머리말: '스마트 키오스크' + '편리한 키오스크, 안전한 주문' + 남색 '어르신 쉬운 화면 (실버 모드)' 버튼
/// - 3단계 탭: 1 메뉴 선택 / 2 수량 확인 / 3 결제 완료 (탭을 눌러 단계 이동)
/// - 카테고리 칩: 전체 / 커피·음료 / 베이커리 / 식사류
/// - 메뉴 카드 3열×2행: 아이콘·메뉴명·가격·`담기` (담으면 장바구니 수량 +1, 같은 메뉴는 수량 누적)
/// - 하단 장바구니 요약(총 수량·총액)과 '2 수량 확인'으로 이동
/// - 2단계: 담은 항목·수량 조절·합계·결제하기, 3단계: 주문 내역·총액·처음으로
///
/// 실버 모드(고대비·본문 24pt 이상)는 같은 메뉴 데이터로 같은 흐름(메뉴 → 수량 → 완료)을
/// 큰 글씨로 보여 준다. '일반 화면으로' 버튼으로 돌아온다.
///
/// 120초(기본) 동안 아무 입력이 없으면 남은 10초에 복귀 안내를 띄우고, 0초에 장바구니를 비우고
/// 처음 화면(일반 모드 메뉴 화면)으로 돌아간다. 대기 시간은 [idleSeconds]·[warningSeconds]로
/// 바꿀 수 있어서 테스트에서는 짧은 값으로 확인한다.
///
/// 결제는 화면 안의 주문 완료 표시일 뿐 실제 결제·POS 연동이 아니다. 모든 상태는 이 위젯의
/// 메모리에만 있고, 앱을 다시 시작하면 초기 화면으로 돌아간다(키오스크 의도).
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
  /// 3단계 탭 이름. 단계 번호는 이 목록의 순서(1부터)다.
  static const List<String> _stepTitles = <String>['메뉴 선택', '수량 확인', '결제 완료'];

  /// 앱을 켜면 일반 모드(카페 키오스크 화면)로 시작한다.
  bool _isSilverMode = false;

  /// 0 = 메뉴 선택, 1 = 수량 확인, 2 = 결제 완료.
  int _step = 0;

  /// 고른 카테고리. null이면 '전체'.
  MenuCategory? _category;

  /// 장바구니. 같은 메뉴는 한 줄로 두고 수량을 올린다.
  final List<OrderLine> _cart = <OrderLine>[];

  /// 결제를 마친 주문 내역(3단계 표시용). 결제 전에는 null.
  List<OrderLine>? _completedLines;

  /// 결제를 마친 주문의 총액.
  int _completedTotal = 0;

  /// 이번 실행에서 몇 번째 주문인지(주문번호 표시용, 메모리 카운터).
  int _orderNumber = 0;

  /// 직원 도움 요청을 한 번이라도 눌렀는지(실버 모드).
  bool _staffRequested = false;

  /// 처음 화면으로 돌아가기까지 남은 시간(초).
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

  KioskStyle get _style =>
      _isSilverMode ? KioskStyle.silver : KioskStyle.normal;

  /// 남은 시간이 10초 이하이면 복귀 안내 띠를 보여 준다.
  bool get _isWarning =>
      !_didTimeout && _remainingSeconds <= widget.warningSeconds;

  /// 남은 30초부터는 머리말에 남은 시간을 함께 보여 준다(그 전에는 화면을 단순하게 둔다).
  /// 복귀 안내 띠가 뜨는 동안에는 띠 안에 초가 들어 있으므로 머리말 숫자는 숨긴다.
  bool get _isCountdownVisible =>
      !_didTimeout && !_isWarning && _remainingSeconds <= 30;

  int get _cartCount => cartQuantity(_cart);
  int get _cartTotal => cartTotal(_cart);

  /// 사용자 입력이 있을 때마다 제한시간을 처음부터 다시 센다.
  void _resetCountdown() {
    _remainingSeconds = widget.idleSeconds;
    _didTimeout = false;
  }

  /// 1초마다 한 번. 0초가 되면 장바구니를 비우고 처음 화면(일반 모드 1단계)으로 돌아간다.
  ///
  /// 직원을 부른 뒤에는 제한시간을 멈춘다. 직원이 오기를 기다리는 동안 화면이 초기화되면
  /// 호출 상태가 사라지고 다음 사람 화면처럼 바뀌기 때문이다.
  void _onIdleTick() {
    if (!mounted || _staffRequested) {
      return;
    }
    if (_remainingSeconds > 1) {
      setState(() {
        _remainingSeconds -= 1;
      });
      return;
    }
    setState(() {
      _isSilverMode = false;
      _step = 0;
      _category = null;
      _cart.clear();
      _completedLines = null;
      _completedTotal = 0;
      _staffRequested = false;
      _remainingSeconds = widget.idleSeconds;
      _didTimeout = true;
    });
  }

  void _toggleMode() {
    setState(() {
      _isSilverMode = !_isSilverMode;
      _resetCountdown();
    });
  }

  /// 담기: 같은 메뉴가 이미 있으면 수량을 1 올리고, 없으면 새 줄을 만든다.
  void _addMenu(MenuItem menu) {
    setState(() {
      final int index = _cart.indexWhere(
        (OrderLine line) => line.menu.id == menu.id,
      );
      if (index >= 0) {
        _cart[index] = _cart[index].withQuantity(_cart[index].quantity + 1);
      } else {
        _cart.add(OrderLine(menu: menu, quantity: 1));
      }
      _resetCountdown();
    });
  }

  /// 수량 1에서 빼면 줄이 사라진다(0·음수를 저장하지 않는다).
  void _changeQuantity(OrderLine line, int delta) {
    setState(() {
      final int index = _cart.indexWhere(
        (OrderLine item) => item.menu.id == line.menu.id,
      );
      if (index < 0) {
        return;
      }
      final int next = _cart[index].quantity + delta;
      if (next <= 0) {
        _cart.removeAt(index);
      } else {
        _cart[index] = _cart[index].withQuantity(next);
      }
      _resetCountdown();
    });
  }

  /// 단계 이동. 결제를 마치기 전에는 3단계로 갈 수 없다.
  void _goToStep(int step) {
    if (step == 2 && _completedLines == null) {
      return;
    }
    setState(() {
      _step = step;
      _resetCountdown();
    });
  }

  /// 결제하기: 장바구니를 주문 내역으로 옮기고 3단계(결제 완료)로 간다.
  /// 실제 결제·POS 전송은 하지 않는다(화면 시뮬레이션).
  void _pay() {
    if (_cart.isEmpty) {
      return;
    }
    setState(() {
      _completedLines = List<OrderLine>.unmodifiable(_cart);
      _completedTotal = _cartTotal;
      _orderNumber += 1;
      _cart.clear();
      _step = 2;
      _resetCountdown();
    });
  }

  /// 처음으로: 장바구니·주문 내역을 지우고 1단계 화면으로 돌아간다.
  void _startOver() {
    setState(() {
      _step = 0;
      _category = null;
      _cart.clear();
      _completedLines = null;
      _completedTotal = 0;
      _resetCountdown();
    });
  }

  void _requestStaff() {
    if (_staffRequested) {
      return;
    }
    setState(() {
      _staffRequested = true;
      _resetCountdown();
    });
  }

  @override
  Widget build(BuildContext context) {
    final KioskStyle style = _style;

    return Scaffold(
      backgroundColor: style.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(style.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _buildHeader(style),
              if (_isWarning) ...<Widget>[
                SizedBox(height: style.isSilver ? 8 : 6),
                _buildWarningBand(style),
              ],
              if (_staffRequested && _isSilverMode) ...<Widget>[
                SizedBox(height: style.isSilver ? 8 : 6),
                _buildStaffNotice(style),
              ],
              SizedBox(height: style.gap),
              _buildStepArea(style),
              SizedBox(height: style.gap),
              Expanded(child: _buildStage(style)),
              SizedBox(height: style.gap),
              _buildBottomBar(style),
            ],
          ),
        ),
      ),
    );
  }

  /// 머리말: 제목·부제(또는 남은 시간·복귀 안내)와 모드 전환 버튼.
  Widget _buildHeader(KioskStyle style) {
    final Widget titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          _isSilverMode ? '어르신 쉬운 화면' : '스마트 키오스크',
          key: const Key('screen-title'),
          style: style.titleStyle,
        ),
        const SizedBox(height: 2),
        if (_didTimeout)
          Text(
            '처음 화면으로 돌아왔습니다',
            key: const Key('instruction'),
            style: style.subtitleStyle.copyWith(
              color: style.mutedColor,
              fontWeight: FontWeight.w700,
            ),
          )
        else if (_isCountdownVisible)
          Text(
            '$_remainingSeconds초 남음',
            key: const Key('remaining-time'),
            style: style.subtitleStyle.copyWith(
              color: style.accentColor,
              fontWeight: FontWeight.w800,
            ),
          )
        else if (!_isSilverMode)
          Text(
            '편리한 키오스크, 안전한 주문',
            key: const Key('subtitle'),
            style: style.subtitleStyle,
          ),
      ],
    );

    final Widget modeButton = _isSilverMode
        ? _normalModeButton(style)
        : _silverModeButton(style);

    if (style.isSilver) {
      // 실버 모드는 24pt 글자가 서로 밀리지 않도록 제목과 버튼을 위아래로 둔다.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[titleBlock, const SizedBox(height: 6), modeButton],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(child: titleBlock),
        const SizedBox(width: 8),
        modeButton,
      ],
    );
  }

  /// 일반 모드 → 실버 모드로 들어가는 남색 버튼(사진의 '어르신 쉬운 화면 (실버 모드)').
  Widget _silverModeButton(KioskStyle style) {
    return SizedBox(
      height: 34,
      child: FilledButton(
        key: const Key('mode-toggle'),
        onPressed: _toggleMode,
        style: FilledButton.styleFrom(
          backgroundColor: style.navyColor,
          foregroundColor: style.onNavyColor,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          minimumSize: const Size(0, 34),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.directions_run,
                size: 14,
                color: Color(0xFFFFD54F),
              ),
              const SizedBox(width: 5),
              Text(
                '어르신 쉬운 화면 (실버 모드)',
                maxLines: 1,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: style.onNavyColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 실버 모드 → 일반 화면으로 돌아가는 버튼.
  Widget _normalModeButton(KioskStyle style) {
    return SizedBox(
      height: style.navButtonHeight,
      child: OutlinedButton(
        key: const Key('mode-toggle'),
        onPressed: _toggleMode,
        style: OutlinedButton.styleFrom(
          foregroundColor: style.titleColor,
          side: BorderSide(color: style.titleColor, width: 2.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(style.cardRadius),
          ),
        ),
        child: Text(
          '일반 화면으로',
          style: style.buttonStyle.copyWith(color: style.titleColor),
        ),
      ),
    );
  }

  /// 단계 영역: 일반 모드는 3단계 탭, 실버 모드는 큰 글씨 단계 안내.
  Widget _buildStepArea(KioskStyle style) {
    if (style.isSilver) {
      return SizedBox(
        height: 32,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            '${_step + 1}단계 · ${_stepTitles[_step]}',
            key: const Key('step-label'),
            style: style.bodyStyle.copyWith(color: style.mutedColor),
          ),
        ),
      );
    }
    return _buildStepTabs(style);
  }

  Widget _buildStepTabs(KioskStyle style) {
    final List<Widget> tabs = <Widget>[];
    for (int i = 0; i < _stepTitles.length; i++) {
      if (i > 0) {
        tabs.add(const SizedBox(width: 6));
      }
      tabs.add(Expanded(child: _stepTab(style, i)));
    }
    return Row(children: tabs);
  }

  Widget _stepTab(KioskStyle style, int index) {
    final bool selected = _step == index;
    final bool reachable = index != 2 || _completedLines != null;
    return SizedBox(
      height: style.tabHeight,
      child: Material(
        color: selected ? style.stepSelectedBackground : style.stepBackground,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          key: Key('step-tab-${index + 1}'),
          onTap: () => _goToStep(index),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: selected ? Colors.transparent : style.stepBorder,
              ),
            ),
            child: Text(
              '${index + 1} ${_stepTitles[index]}',
              maxLines: 1,
              style: style.stepStyle.copyWith(
                color: selected
                    ? style.stepSelectedTextColor
                    : (reachable ? style.stepTextColor : style.mutedColor),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 카테고리 칩 줄(일반 모드).
  Widget _buildCategoryChips(KioskStyle style) {
    final List<MenuCategory?> values = <MenuCategory?>[
      null,
      MenuCategory.coffee,
      MenuCategory.bakery,
      MenuCategory.meal,
    ];
    final List<String> keys = <String>[
      'category-chip-all',
      'category-chip-coffee',
      'category-chip-bakery',
      'category-chip-meal',
    ];

    final List<Widget> chips = <Widget>[];
    for (int i = 0; i < values.length; i++) {
      final MenuCategory? value = values[i];
      final bool selected = _category == value;
      if (i > 0) {
        chips.add(const SizedBox(width: 6));
      }
      chips.add(
        Expanded(
          child: SizedBox(
            height: style.chipHeight,
            child: Material(
              color: selected
                  ? style.chipSelectedBackground
                  : style.chipBackground,
              borderRadius: BorderRadius.circular(6),
              child: InkWell(
                key: Key(keys[i]),
                onTap: () => _selectCategory(value),
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: selected ? Colors.transparent : style.chipBorder,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (value == null) ...<Widget>[
                        Icon(
                          Icons.check,
                          size: 12,
                          color: selected
                              ? style.chipSelectedTextColor
                              : style.chipTextColor,
                        ),
                        const SizedBox(width: 3),
                      ],
                      Text(
                        value == null ? '전체' : value.label,
                        maxLines: 1,
                        style: style.chipStyle.copyWith(
                          color: selected
                              ? style.chipSelectedTextColor
                              : style.chipTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    return Row(children: chips);
  }

  void _selectCategory(MenuCategory? value) {
    setState(() {
      _category = value;
      _resetCountdown();
    });
  }

  Widget _buildStage(KioskStyle style) {
    switch (_step) {
      case 1:
        return _buildQuantityStage(style);
      case 2:
        return _buildDoneStage(style);
      default:
        return _buildMenuStage(style);
    }
  }

  /// 1단계: 카테고리 칩 + 메뉴 카드(일반 3열 격자 / 실버 1열 목록).
  Widget _buildMenuStage(KioskStyle style) {
    final List<MenuItem> menus = menusIn(_category);

    final Widget menuList;
    if (style.isSilver) {
      final List<Widget> rows = <Widget>[];
      for (int i = 0; i < menus.length; i++) {
        if (i > 0) {
          rows.add(SizedBox(height: style.cardGap));
        }
        rows.add(
          SizedBox(
            height: style.cardHeight,
            child: MenuCard(
              menu: menus[i],
              style: style,
              onAdd: () => _addMenu(menus[i]),
            ),
          ),
        );
      }
      menuList = SingleChildScrollView(child: Column(children: rows));
    } else {
      final List<Widget> rows = <Widget>[];
      for (int i = 0; i < menus.length; i += 3) {
        if (i > 0) {
          rows.add(SizedBox(height: style.cardGap));
        }
        final List<Widget> cells = <Widget>[];
        for (int c = 0; c < 3; c++) {
          if (c > 0) {
            cells.add(SizedBox(width: style.cardGap));
          }
          final int index = i + c;
          cells.add(
            Expanded(
              child: index < menus.length
                  ? SizedBox(
                      height: style.cardHeight,
                      child: MenuCard(
                        menu: menus[index],
                        style: style,
                        onAdd: () => _addMenu(menus[index]),
                      ),
                    )
                  : SizedBox(height: style.cardHeight),
            ),
          );
        }
        rows.add(
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: cells),
        );
      }
      menuList = SingleChildScrollView(child: Column(children: rows));
    }

    if (style.isSilver) {
      return menuList;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _buildCategoryChips(style),
        SizedBox(height: style.gap),
        Expanded(child: menuList),
      ],
    );
  }

  /// 2단계: 담은 항목·수량 조절.
  Widget _buildQuantityStage(KioskStyle style) {
    if (_cart.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text('장바구니가 비어 있습니다', style: style.bodyStyle),
            const SizedBox(height: 10),
            SizedBox(
              height: style.navButtonHeight,
              child: FilledButton(
                key: const Key('empty-back-button'),
                onPressed: () => _goToStep(0),
                style: FilledButton.styleFrom(
                  backgroundColor: style.accentColor,
                  foregroundColor: style.onAccentColor,
                ),
                child: Text(
                  '메뉴 보기',
                  style: style.buttonStyle.copyWith(color: style.onAccentColor),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final List<Widget> rows = <Widget>[];
    for (int i = 0; i < _cart.length; i++) {
      if (i > 0) {
        rows.add(SizedBox(height: style.cardGap));
      }
      rows.add(
        style.isSilver
            ? _silverCartRow(style, _cart[i])
            : _cartRow(style, _cart[i]),
      );
    }
    return SingleChildScrollView(child: Column(children: rows));
  }

  /// 일반 모드 장바구니 한 줄.
  Widget _cartRow(KioskStyle style, OrderLine line) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: style.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: style.borderColor),
        boxShadow: style.cardShadow,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  line.menu.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: style.titleColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '단가 ${line.menu.priceLabel}',
                  style: TextStyle(fontSize: 10.5, color: style.mutedColor),
                ),
              ],
            ),
          ),
          _smallQtyButton(
            style: style,
            key: Key('qty-minus-${line.menu.id}'),
            label: '-',
            onPressed: () => _changeQuantity(line, -1),
          ),
          SizedBox(
            width: 26,
            child: Text(
              '${line.quantity}',
              key: Key('line-qty-${line.menu.id}'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: style.titleColor,
              ),
            ),
          ),
          _smallQtyButton(
            style: style,
            key: Key('qty-plus-${line.menu.id}'),
            label: '+',
            onPressed: () => _changeQuantity(line, 1),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 62,
            child: Text(
              '${formatWon(line.subtotal)}원',
              key: Key('line-total-${line.menu.id}'),
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: style.accentColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _smallQtyButton({
    required KioskStyle style,
    required Key key,
    required String label,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: 30,
      height: 30,
      child: OutlinedButton(
        key: key,
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: const Size(30, 30),
          side: BorderSide(color: style.borderColor),
          foregroundColor: style.titleColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: style.titleColor,
          ),
        ),
      ),
    );
  }

  /// 실버 모드 장바구니 한 줄(큰 글씨).
  Widget _silverCartRow(KioskStyle style, OrderLine line) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: style.cardColor,
        borderRadius: BorderRadius.circular(style.cardRadius),
        border: Border.all(color: style.borderColor, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  line.menu.name,
                  maxLines: 2,
                  style: style.menuNameStyle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '${formatWon(line.subtotal)}원',
                key: Key('line-total-${line.menu.id}'),
                style: style.priceStyle.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              SizedBox(
                height: 48,
                child: OutlinedButton(
                  key: Key('qty-minus-${line.menu.id}'),
                  onPressed: () => _changeQuantity(line, -1),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: style.titleColor,
                    side: BorderSide(color: style.titleColor, width: 2),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: Text(
                    '빼기',
                    style: style.buttonStyle.copyWith(color: style.titleColor),
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  '${line.quantity}개',
                  key: Key('line-qty-${line.menu.id}'),
                  textAlign: TextAlign.center,
                  style: style.bodyStyle.copyWith(
                    fontSize: 26,
                    color: style.accentColor,
                  ),
                ),
              ),
              SizedBox(
                height: 48,
                child: FilledButton(
                  key: Key('qty-plus-${line.menu.id}'),
                  onPressed: () => _changeQuantity(line, 1),
                  style: FilledButton.styleFrom(
                    backgroundColor: style.accentColor,
                    foregroundColor: style.onAccentColor,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: Text(
                    '더하기',
                    style: style.buttonStyle.copyWith(
                      color: style.onAccentColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 3단계: 주문 완료 화면.
  Widget _buildDoneStage(KioskStyle style) {
    final List<OrderLine>? lines = _completedLines;
    if (lines == null) {
      return Center(child: Text('아직 결제한 주문이 없습니다', style: style.bodyStyle));
    }

    final List<Widget> children = <Widget>[
      Icon(
        Icons.check_circle,
        size: style.isSilver ? 64 : 40,
        color: style.accentColor,
      ),
      const SizedBox(height: 8),
      Text(
        '주문이 완료되었습니다',
        key: const Key('order-done-title'),
        textAlign: TextAlign.center,
        style: style.titleStyle,
      ),
      const SizedBox(height: 4),
      Text(
        '주문번호 $_orderNumber번',
        style: TextStyle(
          fontSize: style.isSilver ? 24 : 11,
          fontWeight: FontWeight.w600,
          color: style.mutedColor,
        ),
      ),
      SizedBox(height: style.isSilver ? 12 : 10),
    ];

    for (final OrderLine line in lines) {
      children.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  '${line.menu.name} × ${line.quantity}',
                  style: style.bodyStyle,
                ),
              ),
              Text('${formatWon(line.subtotal)}원', style: style.bodyStyle),
            ],
          ),
        ),
      );
    }

    children.add(SizedBox(height: style.isSilver ? 10 : 8));
    children.add(
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: style.isSilver ? style.cardColor : style.accentColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                '총 결제 금액',
                style: style.bodyStyle.copyWith(
                  color: style.isSilver
                      ? style.titleColor
                      : style.onAccentColor,
                ),
              ),
            ),
            Text(
              '${formatWon(_completedTotal)}원',
              key: const Key('order-total'),
              style: style.bodyStyle.copyWith(
                fontSize: style.isSilver ? 26 : 16,
                fontWeight: FontWeight.w800,
                color: style.isSilver ? style.accentColor : style.onAccentColor,
              ),
            ),
          ],
        ),
      ),
    );

    return SingleChildScrollView(child: Column(children: children));
  }

  /// 복귀 안내 띠.
  Widget _buildWarningBand(KioskStyle style) {
    final TextStyle textStyle = TextStyle(
      fontSize: style.isSilver ? 24 : 12.5,
      fontWeight: FontWeight.w800,
      color: style.noticeTextColor,
      height: 1.2,
    );
    return Container(
      key: const Key('idle-warning'),
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 12,
        vertical: style.isSilver ? 8 : 5,
      ),
      decoration: BoxDecoration(
        color: style.noticeColor,
        borderRadius: BorderRadius.circular(style.isSilver ? 12 : 8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text('곧 처음 화면으로 돌아갑니다', style: textStyle),
          Text('$_remainingSeconds초 남았습니다', style: textStyle),
        ],
      ),
    );
  }

  /// 직원 호출 안내 띠(실버 모드).
  Widget _buildStaffNotice(KioskStyle style) {
    final TextStyle textStyle = TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w800,
      color: style.noticeTextColor,
      height: 1.2,
    );
    return Container(
      key: const Key('staff-notice'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: style.noticeColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text('직원을 불렀습니다', style: textStyle),
          Text('잠시만 기다려 주세요', style: textStyle),
        ],
      ),
    );
  }

  /// 하단 영역: 단계에 따라 장바구니 요약 / 합계·결제 / 처음으로.
  Widget _buildBottomBar(KioskStyle style) {
    if (_step == 2) {
      return SizedBox(
        height: style.isSilver ? 56 : 40,
        child: FilledButton(
          key: const Key('start-over'),
          onPressed: _startOver,
          style: FilledButton.styleFrom(
            backgroundColor: style.accentColor,
            foregroundColor: style.onAccentColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(style.isSilver ? 12 : 10),
            ),
          ),
          child: Text(
            '처음으로',
            style: style.buttonStyle.copyWith(
              color: style.onAccentColor,
              fontSize: style.isSilver ? 26 : 14,
            ),
          ),
        ),
      );
    }

    if (_step == 1) {
      return _payBar(style);
    }

    return style.isSilver ? _silverCartBar(style) : _cartBar(style);
  }

  /// 1단계 일반 모드: 장바구니 요약과 '수량 확인' 버튼.
  Widget _cartBar(KioskStyle style) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: style.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: style.borderColor),
        boxShadow: style.cardShadow,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              '장바구니 $_cartCount개 · ${formatWon(_cartTotal)}원',
              key: const Key('cart-summary'),
              maxLines: 1,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: style.titleColor,
              ),
            ),
          ),
          SizedBox(
            height: 34,
            child: FilledButton(
              key: const Key('go-step2'),
              onPressed: () => _goToStep(1),
              style: FilledButton.styleFrom(
                backgroundColor: style.accentColor,
                foregroundColor: style.onAccentColor,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                '수량 확인',
                style: style.buttonStyle.copyWith(
                  fontSize: 12,
                  color: style.onAccentColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 1단계 실버 모드: 큰 글씨 장바구니 요약과 '수량 확인'·'직원 도움 요청'.
  Widget _silverCartBar(KioskStyle style) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          '장바구니 $_cartCount개 · ${formatWon(_cartTotal)}원',
          key: const Key('cart-summary'),
          style: style.bodyStyle,
        ),
        const SizedBox(height: 6),
        Row(
          children: <Widget>[
            Expanded(
              child: SizedBox(
                height: style.navButtonHeight,
                child: FilledButton(
                  key: const Key('go-step2'),
                  onPressed: () => _goToStep(1),
                  style: FilledButton.styleFrom(
                    backgroundColor: style.accentColor,
                    foregroundColor: style.onAccentColor,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                  child: Text(
                    '수량 확인',
                    style: style.buttonStyle.copyWith(
                      color: style.onAccentColor,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SizedBox(
                height: style.navButtonHeight,
                child: OutlinedButton(
                  key: const Key('staff-call-button'),
                  onPressed: _staffRequested ? null : _requestStaff,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: style.titleColor,
                    disabledForegroundColor: style.mutedColor,
                    side: BorderSide(color: style.titleColor, width: 2),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                  child: Text(
                    _staffRequested ? '직원 호출됨' : '직원 도움 요청',
                    maxLines: 1,
                    style: style.buttonStyle.copyWith(
                      color: _staffRequested
                          ? style.mutedColor
                          : style.titleColor,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// 2단계: 합계와 '메뉴 더 담기'·'결제하기'.
  Widget _payBar(KioskStyle style) {
    final TextStyle totalStyle = TextStyle(
      fontSize: style.isSilver ? 26 : 16,
      fontWeight: FontWeight.w800,
      color: style.accentColor,
    );

    if (style.isSilver) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            '합계 ${formatWon(_cartTotal)}원',
            key: const Key('cart-total'),
            style: totalStyle,
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              Expanded(
                child: SizedBox(
                  height: style.navButtonHeight,
                  child: OutlinedButton(
                    key: const Key('back-to-menu'),
                    onPressed: () => _goToStep(0),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: style.titleColor,
                      side: BorderSide(color: style.titleColor, width: 2),
                    ),
                    child: Text(
                      '메뉴 더 담기',
                      maxLines: 1,
                      style: style.buttonStyle.copyWith(
                        color: style.titleColor,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: style.navButtonHeight,
                  child: FilledButton(
                    key: const Key('pay-button'),
                    onPressed: _pay,
                    style: FilledButton.styleFrom(
                      backgroundColor: style.accentColor,
                      foregroundColor: style.onAccentColor,
                    ),
                    child: Text(
                      '결제하기',
                      style: style.buttonStyle.copyWith(
                        color: style.onAccentColor,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    }

    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            '합계 ${formatWon(_cartTotal)}원',
            key: const Key('cart-total'),
            style: totalStyle,
          ),
        ),
        SizedBox(
          height: 34,
          child: OutlinedButton(
            key: const Key('back-to-menu'),
            onPressed: () => _goToStep(0),
            style: OutlinedButton.styleFrom(
              foregroundColor: style.titleColor,
              side: BorderSide(color: style.borderColor),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              '메뉴 더 담기',
              style: style.buttonStyle.copyWith(
                fontSize: 12,
                color: style.titleColor,
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        SizedBox(
          height: 34,
          child: FilledButton(
            key: const Key('pay-button'),
            onPressed: _pay,
            style: FilledButton.styleFrom(
              backgroundColor: style.accentColor,
              foregroundColor: style.onAccentColor,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              '결제하기',
              style: style.buttonStyle.copyWith(
                fontSize: 12,
                color: style.onAccentColor,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
