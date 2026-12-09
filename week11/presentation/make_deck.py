# -*- coding: utf-8 -*-
"""12주차 중간발표 자료(deck.pdf) 생성 스크립트.

- A4 가로(297x210mm) 3쪽
- 한글 폰트: 저장소의 assets/fonts/NotoSansKR.ttf 를 reportlab에 등록
- 2쪽에 week10 화면 캡처 2장(ac1_initial.png 일반 모드, ac5_silver.png 실버 모드)을 실제로 삽입

실행 (reportlab 설치 환경에서):
    python3 week11/presentation/make_deck.py
결과: 같은 폴더의 deck.pdf (A4 가로 3쪽).
한글 폰트는 저장소의 week10/assets/fonts/NotoSansKR.ttf 를 그대로 쓴다(외부 폰트 내려받기 없음).
환경: reportlab 5.1.0 / Python 3.12
"""

import os

from reportlab.pdfgen import canvas
from reportlab.lib.pagesizes import A4, landscape
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.colors import HexColor
from reportlab.lib.utils import ImageReader

# 이 파일은 <저장소>/week11/presentation/make_deck.py 이다. 경로는 이 파일 위치를 기준으로 잡는다.
HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", ".."))
FONT_PATH = os.path.join(REPO, "week10/assets/fonts/NotoSansKR.ttf")
EVID = os.path.join(REPO, "week10/evidence")
WEEK11 = os.path.join(REPO, "week11/presentation")
OUT = os.path.join(WEEK11, "deck.pdf")

pdfmetrics.registerFont(TTFont("KR", FONT_PATH))
pdfmetrics.registerFontFamily("KR", normal="KR", bold="KR", italic="KR", boldItalic="KR")
F = "KR"

W, H = landscape(A4)  # 841.89 x 595.28

BG = "#0E0E0E"
CARD = "#1A1A1A"
CARD_LINE = "#3A3A3A"
WHITE = "#FFFFFF"
YELLOW = "#FFD400"
GREY = "#A8A8A8"
DIM = "#6E6E6E"
RED = "#D32F2F"
MINT = "#7BE3A6"


# ---------------------------------------------------------------- helpers
def wrap(text, size, maxw, font=F):
    lines, cur = [], ""
    for word in text.split(" "):
        trial = word if not cur else cur + " " + word
        if pdfmetrics.stringWidth(trial, font, size) <= maxw:
            cur = trial
            continue
        if cur:
            lines.append(cur)
        if pdfmetrics.stringWidth(word, font, size) > maxw:
            buf = ""
            for ch in word:
                if pdfmetrics.stringWidth(buf + ch, font, size) <= maxw:
                    buf += ch
                else:
                    lines.append(buf)
                    buf = ch
            cur = buf
        else:
            cur = word
    if cur:
        lines.append(cur)
    return lines


def txt(c, x, y, s, size=10.5, color=WHITE, bold=False, align="l"):
    """한 줄 텍스트. bold=True 는 같은 색 외곽선을 겹쳐 굵게 보이게 한다(폰트가 한 가지 무게뿐이라)."""
    c.setFont(F, size)
    col = HexColor(color)
    c.setFillColor(col)
    kw = {}
    if bold:
        c.setStrokeColor(col)
        c.setLineWidth(max(0.3, size * 0.032))
        kw["mode"] = 2
    if align == "c":
        c.drawCentredString(x, y, s, **kw)
    elif align == "r":
        c.drawRightString(x, y, s, **kw)
    else:
        c.drawString(x, y, s, **kw)


def par(c, text, x, y, maxw, size=10.5, leading=15, color=GREY, font=F, bold=False):
    for line in wrap(text, size, maxw, font):
        txt(c, x, y, line, size, color, bold=bold)
        y -= leading
    return y


def card(c, x, y, w, h, fill=CARD, stroke=CARD_LINE, r=10, lw=1):
    c.setFillColor(HexColor(fill))
    c.setStrokeColor(HexColor(stroke))
    c.setLineWidth(lw)
    c.roundRect(x, y, w, h, r, stroke=1, fill=1)


def chip(c, x, y, w, h, text, size=10.5, fill=CARD, stroke=CARD_LINE, color=WHITE):
    card(c, x, y, w, h, fill=fill, stroke=stroke, r=h / 2.0, lw=1)
    txt(c, x + w / 2.0, y + h / 2.0 - size * 0.36, text, size, color, align="c")


def arrow(c, x, y, w=18, color=YELLOW):
    c.setStrokeColor(HexColor(color))
    c.setFillColor(HexColor(color))
    c.setLineWidth(2)
    c.line(x, y, x + w - 5, y)
    p = c.beginPath()
    p.moveTo(x + w, y)
    p.lineTo(x + w - 6, y + 3.4)
    p.lineTo(x + w - 6, y - 3.4)
    p.close()
    c.drawPath(p, stroke=0, fill=1)


def page_bg(c):
    c.setFillColor(HexColor(BG))
    c.rect(0, 0, W, H, fill=1, stroke=0)


def footer(c, num):
    c.setFont(F, 8)
    c.setFillColor(HexColor(DIM))
    c.drawString(40, 22, "2023136068 강명진 · SilverMode Kiosk · 12주차 중간발표")
    c.drawRightString(W - 40, 22, "%d / 3" % num)


def section_label(c, x, y, text, color=YELLOW):
    txt(c, x, y, text, 10, color, bold=True)


# ---------------------------------------------------------------- page 1
def page1(c):
    page_bg(c)
    c.setStrokeColor(HexColor(YELLOW))
    c.setLineWidth(3)
    c.line(40, H - 38, 40 + 46, H - 38)

    c.setFont(F, 10.5)
    c.setFillColor(HexColor(GREY))
    c.drawString(96, H - 42, "12주차 중간발표 · 개인 프로젝트")

    txt(c, 40, H - 96, "SilverMode Kiosk", 36, WHITE, bold=True)
    txt(c, 40, H - 122, "키오스크 앞에서 멈추는 어르신을 위한 '어르신 쉬운 화면'", 13, YELLOW, bold=True)

    # three cards
    top = H - 150
    ch = 192
    cy = top - ch
    gap = 14
    cw = (W - 80 - gap * 2) / 3.0
    items = [
        (
            "01  주제",
            "카페 키오스크에\n어르신 쉬운 화면을 둔다",
            [
                "큰 글씨 24pt 이상 · 카페 메뉴 6개",
                "무입력 120초 · 남은 10초에 복귀 안내",
                "같은 메뉴·같은 3단계, 테마만 바꿔",
            ],
        ),
        (
            "02  해결할 문제",
            "작은 글씨 · 많은 단계 ·\n시간 초과 초기화",
            [
                "읽지 못해 멈추고, 단계를 놓치고,",
                "뒤에 선 사람 눈치에 주문을 포기한다",
                "공개 지침도 '초기화 전 사전 안내'를 요구",
            ],
        ),
        (
            "03  나만의 핵심 가치",
            "디지털 포용 · 평등권 —\n주문을 포기하지 않는다",
            [
                "끝내지 못해도 직원에게 넘어가고,",
                "화면을 아예 안 쓰려는 사람은 창구로",
                "작은 글씨가 아니라 '포기하지 않을 권리'",
            ],
        ),
    ]
    for i, (label, title, bullets) in enumerate(items):
        x = 40 + i * (cw + gap)
        card(c, x, cy, cw, ch)
        section_label(c, x + 16, cy + ch - 24, label)
        yy = cy + ch - 52
        for line in title.split("\n"):
            txt(c, x + 16, yy, line, 14.5, WHITE, bold=True)
            yy -= 21
        yy -= 4
        for b in bullets:
            for line in wrap("· " + b, 10, cw - 32):
                txt(c, x + 16, yy, line, 10, GREY)
                yy -= 14

    # goal band
    gb_h = 92
    gb_y = 146
    card(c, 40, gb_y, W - 80, gb_h, fill="#241E00", stroke=YELLOW, r=10, lw=2)
    txt(c, 58, gb_y + gb_h - 24, "15주차 목표 성과 — 발표 때 실제로 시연할 행동", 10.5, YELLOW, bold=True)
    txt(c, 58, gb_y + gb_h - 52, "시니어 사용자가 카페 메뉴 6개 중 하나를 골라 결제 완료까지 90초 안에 끝낸다", 16.5, WHITE, bold=True)
    txt(
        c,
        58,
        gb_y + 14,
        "※ 아직 목표입니다. 시니어 사용자 검증 0명 — 지금 확인된 것은 화면 동작과 위젯 테스트까지입니다.",
        9.5,
        GREY,
    )

    # facts vs assumption strip
    fs_y, fs_h = 78, 56
    card(c, 40, fs_y, W - 80, fs_h, fill="#141414", stroke="#2E2E2E")
    half = (W - 80) / 2.0
    txt(c, 56, fs_y + fs_h - 18, "확인된 사실 (직접 실행)", 9.5, MINT, bold=True)
    txt(c, 40 + half + 16, fs_y + fs_h - 18, "아직 가정 (검증 전)", 9.5, YELLOW, bold=True)
    txt(c, 56, fs_y + 16, "테스트 31개 통과(위젯 22 + 단위 6 + 캡처 3) · 캡처 6장 · analyze 오류 0 (2026-12-09, Flutter 3.50.2)", 8.6, "#CFCFCF")
    txt(c, 40 + half + 16, fs_y + 16, "시니어가 90초 안에 주문을 끝낸다 · 사용자 관찰 0명", 9.2, "#CFCFCF")

    footer(c, 1)


# ---------------------------------------------------------------- page 2
def page2(c):
    page_bg(c)
    txt(c, 40, H - 62, "사용 장면 · 불편이 생기는 과정 · 해결 전후", 22, WHITE, bold=True)
    c.setStrokeColor(HexColor(YELLOW))
    c.setLineWidth(3)
    c.line(40, H - 74, 86, H - 74)

    lx, lw = 40, 404

    section_label(c, lx, H - 106, "사용 장면")
    scene = [
        ("1", "점심시간, 뒤에 세 사람이 줄을 선 카페 키오스크 앞"),
        ("2", "화면 글씨가 작고 '포장/매장 → 옵션 → 적립' 단계가 이어진다"),
        ("3", "잠깐 멈칫하는 사이 화면이 처음으로 돌아간다"),
    ]
    y = H - 132
    for num, text in scene:
        txt(c, lx, y, num, 12, YELLOW, bold=True)
        yy = par(c, text, lx + 18, y, lw - 18, size=11, leading=15, color=WHITE)
        y = min(yy, y - 15) - 10

    section_label(c, lx, y - 2, "불편이 커지는 과정")
    y -= 34
    chips = ["글씨를 못 읽음", "단계를 놓침", "시간 초과", "직원 호출·나감"]
    ch = 26
    csize = 9
    widths = [pdfmetrics.stringWidth(t, F, csize) + 18 for t in chips]
    arrows = 3
    total = sum(widths) + arrows * 28
    if total > lw:
        csize = 8.4
        widths = [pdfmetrics.stringWidth(t, F, csize) + 18 for t in chips]
        total = sum(widths) + arrows * 28
    cx = lx
    for i, t in enumerate(chips):
        chip(c, cx, y, widths[i], ch, t, size=csize, fill="#1F1F1F", stroke="#4A4A4A",
             color=WHITE if i < 3 else "#FF8A80")
        cx += widths[i]
        if i < len(chips) - 1:
            arrow(c, cx + 11, y + ch / 2.0, 10)
            cx += 28

    section_label(c, lx, y - 38, "해결 — 같은 메뉴·같은 3단계, 크기와 대비만 바꾼다")
    y2 = y - 66
    sol = [
        "큰 글씨(24pt 이상)와 1열 큰 목록으로 고를 것을 줄인다",
        "남은 10초에 '곧 처음 화면으로 돌아갑니다'를 알린다",
        "끝내지 못하면 직원 도움 요청 한 번으로 사람에게 넘긴다",
    ]
    for t in sol:
        txt(c, lx, y2 + 1, "✓", 11, MINT, bold=True)
        y2 = par(c, t, lx + 16, y2, lw - 20, size=10.5, leading=14, color="#D6D6D6") - 10

    # number card
    cy, ch2 = 108, 92
    card(c, lx, cy, lw, ch2, fill="#141414", stroke="#2E2E2E")
    txt(c, lx + 16, cy + ch2 - 20, "해결 전후 — 숫자로", 9.5, YELLOW, bold=True)
    stats = [("글씨", "13~14pt → 24pt"), ("대비", "3.12:1 → 21:1"), ("선택지", "3열 → 1열 목록")]
    for i, (k, v) in enumerate(stats):
        sx = lx + 16 + i * 128
        txt(c, sx, cy + 40, k, 9.5, GREY)
        txt(c, sx, cy + 18, v, 13, WHITE, bold=True)

    # before / after images
    iw = 170
    ih = iw * 2001.0 / 1080.0
    ix1 = W - 40 - (iw * 2 + 14)
    ix2 = ix1 + iw + 14
    iy = H - 100 - ih
    for ix, name, label, color in [
        (ix1, "ac1_initial.png", "일반 화면", "#8C8C8C"),
        (ix2, "ac5_silver.png", "실버 모드", YELLOW),
    ]:
        c.drawImage(ImageReader(os.path.join(EVID, name)), ix, iy, iw, ih)
        c.setStrokeColor(HexColor(CARD_LINE))
        c.setLineWidth(1)
        c.rect(ix, iy, iw, ih, stroke=1, fill=0)
        txt(c, ix + iw / 2.0, iy - 18, label, 11.5, color, bold=True, align="c")

    c.setFont(F, 9)
    c.setFillColor(HexColor(GREY))
    c.drawCentredString(ix1 + iw / 2.0, iy - 38, "메뉴명 14pt · 주황 가격 3.12:1")
    c.drawCentredString(ix2 + iw / 2.0, iy - 38, "메뉴명 24pt · 흰 글자 21:1")

    c.setFont(F, 8.5)
    c.setFillColor(HexColor(DIM))
    c.drawString(ix1, iy - 88, "10주차 위젯 테스트 렌더링 캡처 (실기기·키오스크 화면 아님)")
    c.drawString(ix1, iy - 101, "두 화면은 같은 메뉴 6개와 같은 3단계를 쓰고 테마 값만 다르다")
    footer(c, 2)


# ---------------------------------------------------------------- page 3
def page3(c):
    page_bg(c)
    txt(c, 40, H - 62, "핵심 흐름 3단계와 현재 상태", 22, WHITE, bold=True)
    c.setStrokeColor(HexColor(YELLOW))
    c.setLineWidth(3)
    c.line(40, H - 74, 86, H - 74)

    # flow
    gap = 16
    bw = (W - 80 - gap * 2) / 3.0
    bh = 104
    by = H - 112 - bh
    steps = [
        ("①  들어간다", "오른쪽 위 '어르신 쉬운 화면' 버튼 한 번", "같은 메뉴가 큰 글씨·고대비 1열 목록으로 바뀐다"),
        ("②  고른다", "큰 메뉴 카드의 '담기'를 누른다", "아래 '장바구니 N개 · N원'이 바로 바뀐다"),
        ("③  끝낸다", "'수량 확인'에서 수량을 고치고 '결제하기'", "'주문이 완료되었습니다'까지, 어려우면 직원 호출"),
    ]
    for i, (head, act, res) in enumerate(steps):
        x = 40 + i * (bw + gap)
        card(c, x, by, bw, bh)
        txt(c, x + 16, by + bh - 24, head, 12, YELLOW, bold=True)
        par(c, act, x + 16, by + bh - 46, bw - 32, size=11, leading=14, color=WHITE, bold=True)
        par(c, res, x + 16, by + 20, bw - 32, size=9.5, leading=12, color=GREY)
        if i < 2:
            arrow(c, x + bw + 2, by + bh / 2.0, 12)

    # timeout row
    ty = by - 40
    card(c, 40, ty, W - 80, 34, fill="#241E00", stroke="#8A7400", r=8, lw=1)
    txt(c, 56, ty + 12, "시간이 없을 때", 10.5, WHITE, bold=True)
    txt(c, 156, ty + 12, "남은 10초 '곧 처음 화면으로 돌아갑니다' 안내  →  0초에 처음 화면 복귀   (12주차 구현·테스트 완료, 두 모드 공통)", 10, YELLOW)

    # status cards
    sy = 126
    sh = ty - 14 - sy
    cw = (W - 80 - 14) / 2.0
    # left: implemented
    card(c, 40, sy, cw, sh, fill="#0F1B14", stroke="#2E5B41")
    txt(c, 56, sy + sh - 22, "구현 · 확인함", 11, MINT, bold=True)
    done = [
        "카페 화면: 메뉴 6개 · 3단계 탭 · 카테고리 칩 · 장바구니",
        "담기 → 수량 누적, 카테고리 필터(2·3·1개)",
        "2 수량 확인(빼기·더하기·합계) · 3 결제 완료 화면",
        "실버 모드 1열 큰 글씨(24pt 이상) · 직원 도움 요청",
        "무입력 120초 · 남은 10초 안내 · 0초 자동 복귀",
        "근거: evidence/ac1~ac6.png · test.txt (위젯 렌더링), 기기 미확인",
    ]
    yy = sy + sh - 44
    for i, t in enumerate(done):
        marker, mcol, tcol = ("✓", MINT, "#D6D6D6") if i < 5 else ("·", GREY, GREY)
        txt(c, 56, yy + 1, marker, 10, mcol, bold=True)
        yy = par(c, t, 70, yy, cw - 40, size=10, leading=13, color=tcol) - 7
    txt(c, 56, sy + 12, "flutter test 31개 통과(위젯 22 + 단위 6 + 캡처 3) · analyze 오류 0 (2026-12-09, Flutter 3.50.2)", 9, GREY)

    # right: not implemented
    card(c, 40 + cw + 14, sy, cw, sh, fill="#1C1212", stroke="#6B2A2A")
    txt(c, 56 + cw + 14, sy + sh - 22, "미구현 · 목표 (13~15주차)", 11, "#FF8A80", bold=True)
    todo = [
        "TTS 단계별 음성 안내 (패키지 동작 확인 전)",
        "대면 창구 안내 화면",
        "결제 카드 투입구 안내 화면 (결제는 화면 시뮬레이션)",
        "실제 직원 알림(POS·기기) — 이번 학기 범위 밖",
        "시니어 사용자 관찰 1명 이상 (현재 0명)",
        "27인치 세로 화면에서의 배치·실버 1열 스크롤 미확인",
    ]
    yy = sy + sh - 44
    for t in todo:
        txt(c, 56 + cw + 14, yy + 1, "·", 10, "#FF8A80", bold=True)
        yy = par(c, t, 70 + cw + 14, yy, cw - 46, size=10, leading=13, color="#CFCFCF") - 7

    # goal band
    gy, gh = 70, 34
    card(c, 40, gy, W - 80, gh, fill="#241E00", stroke=YELLOW, r=8, lw=1.5)
    txt(c, 56, gy + 20, "15주차 목표(시연)", 10.5, YELLOW, bold=True)
    txt(c, 168, gy + 20, "90초 안에 카페 메뉴 6개 중 하나를 골라 결제 완료까지", 10.5, WHITE, bold=True)
    txt(c, 56, gy + 7, "13주차 TTS·대면 창구  →  14주차 결제 안내·시니어 1명 관찰  →  15주차 90초 주문 시연", 9.8, GREY)
    footer(c, 3)


def main():
    os.makedirs(WEEK11, exist_ok=True)
    c = canvas.Canvas(OUT, pagesize=(W, H))
    c.setTitle("SilverMode Kiosk — 12주차 중간발표")
    c.setAuthor("2023136068 강명진")
    c.setSubject("주제·문제·핵심 가치와 15주차 목표")
    page1(c)
    c.showPage()
    page2(c)
    c.showPage()
    page3(c)
    c.showPage()
    c.save()
    print("wrote", OUT)


if __name__ == "__main__":
    main()
