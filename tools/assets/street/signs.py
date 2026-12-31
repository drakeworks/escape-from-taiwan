#!/usr/bin/env python3
"""The street's signs (WP-208): shop signs of every age, menus, banners, posters, plates and the paint on the road, all with invented
names. Writes assets/street/signs.png + signs.json (each sign: its place in the picture, its size in metres, its kind, whether it
is a light box) and assets/street/paint.png + the "paint" part of the json. Old telephone numbers have seven digits, as they
had before 1998, so none can be dialled. Fonts (all OFL): see assets/LICENSES.md, sign_fonts.
Usage (project root): python3 tools/assets/street/signs.py"""
import json, math, os, sys
import numpy as np, cv2, cairocffi as cairo
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(HERE, "..", "items")); ROOT = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
from item_lib import Pen
SIDE = 4096; HIGH = 3584; PPM = 280          # dots a metre (small things finer)
GO, KAI, BRUSH, DELA, SERIF, HAND, ROUND, LUBE = "Noto Sans CJK TC Black", "SignKai", "SignBrush", "SignDela", "SignSerifTC", "SignHand", "SignRound", "SignLube"
W, K, R, Y, B, G = (.95, .94, .90), (.07, .07, .08), (.78, .09, .07), (.97, .80, .12), (.08, .20, .55), (.06, .38, .20)
SIGNS = []          # name, w, h, kind, lit, age, draw


def sign(name, w, h, kind, draw, lit=True, age=.35, ppm=PPM): SIGNS.append((name, w, h, kind, lit, age, draw, ppm))


HAS = {}


def able(font, s):
    """The font, or the regular-script one (then the heavy one) where it lacks a character."""
    from fontTools.ttLib import TTFont
    for f in (font, KAI, GO):
        if f == GO: return f
        if f not in HAS: HAS[f] = set(TTFont(os.path.expanduser("~/.fonts/%s.ttf" % f)).getBestCmap())
        if all(ord(ch) in HAS[f] or ch in " 　·-:" for ch in s): return f


def fit(p, s, x, y, w, h, font, col, edge=None):
    """Words as large as fit in w x h, their middle at x, y."""
    font = able(font, s)
    size = h * 1.05; c = p.c; c.select_font_face(font, 0, 0); c.set_font_size(size); e = c.text_extents(s); size *= min(1, w / max(e[2], 1), h / max(e[3], 1)) if e[2] else 1
    if edge: [p.text(s, x + math.cos(a) * size * .045, y + math.sin(a) * size * .045, size, edge, False, font) for a in np.arange(0, 6.28, .52)]
    p.text(s, x, y, size, col, False, font)


def column(p, s, x, y0, y1, w, font, col, edge=None):
    n = len(s); step = (y1 - y0) / n; z = min(step * .96, w); font = able(font, s)
    for i, ch in enumerate(s): fit(p, ch, x, y0 + step * (i + .5), z, z, font, col, edge)


def vertical(name, words, sub="", font=GO, bg=Y, ink=R, w=.62, h=None, frame=None, tel="", **o):
    h = h or .62 * len(words) * .92 + (.34 if sub else .12)
    def draw(p):
        p.fill(bg); m = p.w * .06
        if frame: p.rect(m * .5, m * .5, p.w - m, p.h - m, frame); p.rect(m, m, p.w - 2 * m, p.h - 2 * m, bg)
        low = p.h - (p.w * .42 if sub else m * 1.2); column(p, words, p.w / 2, m * 1.6, low, p.w * .80, font, ink)
        if sub: q = o.get("band"); (p.rect(0, low + m * .4, p.w, p.h - low, q) if q else None); fit(p, sub, p.w / 2, (low + p.h) / 2 + m * .3, p.w * .84, p.w * .24, GO, o.get("sub_ink", W if q else ink))
    sign(name, w, h, "v", draw, o.get("lit", True), o.get("age", .35))


def board(name, words, w=3.4, h=.72, font=GO, bg=R, ink=W, left="", right="", under="", edge=None, stripes=None, **o):
    def draw(p):
        p.fill(bg)
        if stripes: p.rect(0, 0, p.w, p.h * .10, stripes); p.rect(0, p.h * .90, p.w, p.h * .10, stripes)
        x0, x1 = p.w * .03, p.w * .97
        if left: column(p, left, p.w * .06, p.h * .14, p.h * .86, p.h * .34, GO, o.get("side", ink)); x0 = p.w * .11
        if right: column(p, right, p.w * .94, p.h * .14, p.h * .86, p.h * .34, GO, o.get("side", ink)); x1 = p.w * .89
        fit(p, words, (x0 + x1) / 2, p.h * (.42 if under else .5), (x1 - x0) * .96, p.h * (.56 if under else .70), font, ink, edge)
        if under: fit(p, under, (x0 + x1) / 2, p.h * .83, (x1 - x0) * .9, p.h * .16, GO, o.get("under_ink", ink))
    sign(name, w, h, "h", draw, o.get("lit", True), o.get("age", .35))


# ---- upright signs over the lane
vertical("v_hardware", "永興五金行", "水電材料", bg=Y, ink=R, band=R)
vertical("v_hair", "美珍髮廊", "2F", font=ROUND, bg=(.90, .32, .50), ink=W, frame=W)
vertical("v_scribe", "維安代書", font=BRUSH, bg=(.86, .74, .42), ink=K, frame=(.35, .22, .10), lit=False, age=.6)
vertical("v_tea", "雲來茶莊", "老茶 新茶", font=KAI, bg=(.10, .26, .18), ink=(.92, .82, .50), frame=(.92, .82, .50))
vertical("v_cloth", "吉祥布行", "752-0417", bg=(.96, .82, .10), ink=(.75, .10, .08), age=.55)
vertical("v_pharm", "康健藥局", "處方 調劑", bg=W, ink=G, band=G)
vertical("v_glasses", "明光眼鏡", "驗光 配鏡", bg=B, ink=W, band=Y, sub_ink=B)
vertical("v_noodle", "老張牛肉麵", font=BRUSH if False else KAI, bg=R, ink=(.98, .88, .55), frame=(.98, .88, .55))
vertical("v_clinic", "仁德診所", "內科 小兒科", bg=(.93, .95, .96), ink=B, band=B)
vertical("v_dent", "安和牙醫", "3F", font=ROUND, bg=(.62, .84, .90), ink=(.06, .26, .42), frame=W)
vertical("v_fortune", "易安堂", "命理 擇日", font=KAI, bg=(.45, .06, .06), ink=(.95, .78, .30), frame=(.95, .78, .30))
vertical("v_school", "英數補習班", "國中 高中 4F", bg=(.12, .16, .42), ink=Y, band=R)
vertical("v_keys", "福氣鎖印", "配鎖 刻印", bg=Y, ink=K, band=K, w=.50)
vertical("v_laundry", "白雲洗衣", "乾洗 水洗", font=ROUND, bg=(.86, .92, .96), ink=(.10, .36, .66), band=(.10, .36, .66))
vertical("v_inn", "春風旅社", "住宿 休息", font=SERIF, bg=(.55, .10, .12), ink=W, frame=W, age=.75)
vertical("v_pawn", "泰昌當舖", font=SERIF, bg=(.92, .90, .84), ink=(.70, .08, .06), frame=(.70, .08, .06), age=.5)
vertical("v_moto", "宏大機車", "修理 保養", bg=(.10, .10, .12), ink=Y, band=R)
vertical("v_suit", "金華西服", "手工訂做", font=SERIF, bg=(.20, .14, .10), ink=(.86, .74, .48), age=.7, lit=False)
vertical("v_ktv", "金嗓歌唱", "B1", font=GO, bg=(.40, .08, .48), ink=(1, .90, .30), frame=(.98, .45, .70))
vertical("v_betel", "檳榔", "", font=DELA, bg=(.04, .42, .22), ink=(1, .95, .35), w=.70, h=1.45, frame=(.95, .20, .30))
vertical("v_massage", "舒活養生館", "腳底按摩", font=KAI, bg=(.30, .12, .06), ink=(.98, .80, .35), band=(.62, .10, .06))
vertical("v_photo", "佳美照相", "快照 證件", bg=(.94, .76, .16), ink=B, band=B, age=.6)
vertical("v_steady", "穩中", "", font=BRUSH, bg=(.58, .36, .26), ink=K, w=.72, h=1.5, age=.5, lit=False)
vertical("v_coffee", "小巷咖啡", "", font=HAND, bg=(.09, .09, .09), ink=(.90, .86, .76), w=.46)
vertical("v_acc", "誠信會計", "記帳 稅務 5F", bg=(.94, .94, .90), ink=(.10, .30, .24), band=(.10, .30, .24), w=.54)
vertical("v_floor3", "請上3樓", "", font=GO, bg=W, ink=B, w=.70, h=.80 * 1.6, age=.8)
vertical("v_blank", "　　", "", bg=(.80, .79, .74), ink=W, w=.72, h=2.2, age=1.0, lit=False)
vertical("v_blank2", "美　美", "", font=BRUSH, bg=(.84, .82, .76), ink=(.62, .52, .40), w=.72, h=2.4, age=1.0, lit=False)
# ---- boards over the shops
board("h_grocery", "阿英雜貨", bg=(.05, .36, .18), ink=W, left="菸酒", right="公賣", under="日用百貨 · 冷飲 · 冰品", edge=None)
board("h_breakfast", "晨光早餐", font=ROUND, bg=(.98, .74, .10), ink=R, edge=W, under="漢堡 · 蛋餅 · 奶茶")
board("h_noodle", "老張牛肉麵", font=KAI, bg=R, ink=Y, left="紅燒", right="清燉", stripes=Y)
board("h_hardware", "安和五金", bg=B, ink=W, under="水電 · 油漆 · 工具 · 鎖匙", right="批發", left="零售")
board("h_laundry", "自助洗衣", font=ROUND, bg=(.80, .90, .96), ink=(.08, .34, .64), under="24H  COIN LAUNDRY")
board("h_moto", "宏大機車行", bg=(.93, .92, .88), ink=R, under="保養 · 補胎 · 換機油  752-0417", age=.6)
board("h_rice", "阿水油飯", font=BRUSH, bg=Y, ink=R, left="彌月", right="滷味")
board("h_soy", "清晨豆漿", font=SERIF, bg=W, ink=R, under="燒餅 · 油條 · 飯糰 · 蛋餅", stripes=R)
board("h_drink", "茶山村", font=LUBE, bg=(.08, .30, .20), ink=W, under="手搖茶飲  TEA MOUNTAIN", w=2.8)
board("h_pharm", "康健藥局", bg=W, ink=G, left="處方", right="調劑", stripes=G)
board("h_hair", "美珍家庭理髮", font=ROUND, bg=(.94, .90, .90), ink=(.72, .12, .30), under="洗 · 剪 · 燙 · 染")
board("h_fruit", "大豐水果行", bg=(.96, .52, .08), ink=W, edge=(.45, .10, .02), left="當季", right="禮盒")
board("h_dumpling", "巧手水餃", font=KAI, bg=(.93, .90, .80), ink=(.55, .06, .05), under="手工現包 · 酸辣湯 · 小菜", age=.45)
board("h_temple", "金紙香燭", font=KAI, bg=(.62, .06, .05), ink=(.98, .82, .30), left="佛具", right="禮品")
board("h_paint", "彩虹油漆行", bg=(.94, .94, .92), ink=B, stripes=(.90, .16, .12), age=.7)
board("h_fry", "海哥快炒", font=DELA, bg=(.06, .10, .30), ink=(1, .84, .18), left="生猛", right="海鮮", under="熱炒 100")
board("h_books", "書香租書", font=HAND, bg=(.22, .34, .30), ink=(.94, .90, .76), w=2.6, age=.55)
board("h_acu", "長青中醫診所", font=SERIF, bg=(.92, .88, .74), ink=(.16, .22, .14), under="針灸 · 推拿 · 傷科")
board("h_house", "安家房屋", bg=(.10, .46, .30), ink=W, right="買賣", left="租售", w=2.8)
board("h_lottery", "鴻福彩券行", font=ROUND, bg=(.92, .14, .12), ink=(1, .92, .2), edge=(.45, .02, .02), w=2.8, under="福氣滿滿")
board("h_old", "合益商號", font=SERIF, bg=(.74, .70, .58), ink=(.40, .18, .12), age=1.0, lit=False)
board("h_modern", "YUAN 圓", font=LUBE, bg=(.12, .12, .13), ink=(.92, .91, .88), w=3.0, h=.6, age=.1, lit=False)
board("h_clothes", "衣櫥間", font=HAND, bg=(.90, .86, .80), ink=(.24, .20, .18), w=2.4, h=.55, age=.1, under="select shop")
board("h_soup", "豬肝湯 腰只湯", font=GO, bg=(.80, .20, .06), ink=W, edge=(.35, .04, .02), left="麻油", right="米糕")
board("h_herb", "青草茶", font=GO, bg=(.02, .28, .16), ink=(.98, .78, .15), w=2.2, h=.7, edge=(.02, .12, .06))


# ---- square light boxes, round ones
def boxed(name, lines, w, h, bg, inks, fonts, **o):
    def draw(p):
        p.fill(bg); p.rect(p.w * .03, p.h * .03, p.w * .94, p.h * .94, o.get("frame", bg)); p.rect(p.w * .055, p.h * .055, p.w * .89, p.h * .89, bg); n = sum(l[1] for l in lines); y = p.h * .08
        for k, (s, q) in enumerate(lines): hh = p.h * .84 * q / n; fit(p, s, p.w / 2, y + hh / 2, p.w * .80, hh * .82, fonts[k % len(fonts)], inks[k % len(inks)]); y += hh
    sign(name, w, h, o.get("kind", "box"), draw, o.get("lit", True), o.get("age", .3), o.get("ppm", PPM * 1.3))


boxed("b_hair", [("鉑悅", 3), ("剪藝工坊", 2)], .95, .95, R, [W], [SERIF], frame=W)
boxed("b_vintage", [("VINTAGE", 1), ("O·P·Q", 3), ("古著", 1.6)], .80, .72, (.93, .88, .76), [(.45, .08, .08)], [SERIF], frame=(.45, .08, .08))
boxed("b_dessert", [("豆花", 3), ("剉冰 · 湯圓", 1.4)], .80, .70, W, [(.70, .10, .10), B], [ROUND])
boxed("b_nail", [("美甲 美睫", 2), ("2F 預約", 1.2)], .62, .62, (.96, .80, .84), [(.50, .10, .26)], [HAND])
boxed("b_parking", [("P", 3), ("停車場", 1)], .70, .95, B, [W], [GO], age=.2)
boxed("b_drink", [("茶", 1)], .66, .66, (.08, .30, .20), [W], [BRUSH])
boxed("b_eat", [("內用", 1), ("請進", 1)], .40, .70, (.98, .94, .86), [R], [GO], ppm=300)
boxed("b_pet", [("毛孩樂園", 2), ("寵物美容", 1.4)], .80, .62, (.98, .82, .20), [(.30, .16, .06)], [ROUND])


# ---- menus
def menu(name, title, items, w, h, head=R):
    def draw(p):
        p.fill((.92, .97, .96)); p.rect(0, 0, p.w, p.h * .30, head); fit(p, title, p.w / 2, p.h * .15, p.w * .9, p.h * .22, KAI, W); n = len(items)
        for k, (s, cost) in enumerate(items): x = p.w * (k + .5) / n; col = (R, G, B)[k % 3]; column(p, s, x, p.h * .34, p.h * .86, p.w / n * .78, KAI, col); fit(p, str(cost), x, p.h * .925, p.w / n * .7, p.h * .07, GO, K)
    sign(name, w, h, "menu", draw, True, .25, 260)


menu("m_soup", "麻油腰只 · 筒仔米糕", [("清湯豬肝", 40), ("清湯赤肉", 60), ("酸菜豬肚", 80), ("清湯豬心", 80), ("清湯綜合", 110), ("現煮", "") if False else ("麻油腰只", 110), ("麻油綜合", 110), ("麻油豬肝", 60), ("麻油赤肉", 60), ("筒仔米糕", 40)], 2.8, 1.1)
menu("m_soy", "清晨豆漿 早點", [("熱豆漿", 15), ("冰豆漿", 15), ("燒餅", 20), ("油條", 15), ("蛋餅", 30), ("飯糰", 35), ("小籠包", 60), ("米漿", 15)], 2.2, .9, (.10, .30, .56))
menu("m_drink", "鮮果汁 牛奶", [("木瓜牛奶", 50), ("西瓜原汁", 40), ("番茄汁", 45), ("酪梨牛奶", 60), ("柳橙汁", 50)], 1.5, .9, (.95, .48, .08))
menu("m_rice", "便當 自助餐", [("排骨飯", 85), ("雞腿飯", 95), ("爌肉飯", 85), ("魚排飯", 80), ("素食飯", 70), ("滷肉飯", 35)], 1.9, .9, G)


# ---- banners and what is stuck on walls
def thanks(p):
    p.fill((.98, .88, .08)); w, h = p.w, p.h
    for k, s in enumerate(("熱心", "服務", "建設", "團結")): x = w * (.15 + k * .235); p.disc(x, h * .10, h * .085, (R, G, B, (.55, .12, .5))[k], h * .055); fit(p, s, x, h * .10, h * .14, h * .07, GO, W)
    fit(p, "感謝 里民支持", w / 2, h * .30, w * .88, h * .20, ROUND, R); fit(p, "因為有您 所以我們又是第一名", w / 2, h * .50, w * .86, h * .11, ROUND, G); p.rect(w * .06, h * .62, w * .36, h * .14, R, 8); fit(p, "里長 陳順福", w * .24, h * .69, w * .32, h * .09, GO, W); fit(p, "感恩您", w * .70, h * .70, w * .46, h * .18, ROUND, (.86, .10, .46)); fit(p, "感恩茶會 敬請蒞臨指導", w / 2, h * .90, w * .8, h * .07, GO, K)


sign("w_thanks", 4.6, 3.2, "banner", thanks, False, .30, 120)
sign("w_estate", 4.6, 1.8, "banner", lambda p: (p.fill((.95, .74, .10)), p.poly([(0, p.h), (p.w * .10, p.h * .4), (p.w * .22, p.h)], (.20, .48, .22)), fit(p, "城心品苑", p.w * .36, p.h * .34, p.w * .40, p.h * .42, SERIF, (.36, .12, .06)), fit(p, "即將公開", p.w * .78, p.h * .32, p.w * .34, p.h * .34, GO, R), p.rect(p.w * .24, p.h * .66, p.w * .72, p.h * .20, B), fit(p, "18-29坪 雙捷運 雙公園 雙校園", p.w * .60, p.h * .76, p.w * .66, p.h * .13, GO, W)), False, .35, 120)
sign("w_break", 2.4, .8, "banner", lambda p: (p.fill((.98, .80, .16)), fit(p, "活力早午餐", p.w / 2, p.h * .36, p.w * .9, p.h * .50, BRUSH, R), fit(p, "早上 5:30 - 下午 1:30", p.w / 2, p.h * .82, p.w * .8, p.h * .18, GO, B)), False, .35)
sign("w_rent", .62, .90, "poster", lambda p: (p.fill((.86, .10, .10)), column(p, "吉屋出租", p.w * .72, p.h * .04, p.h * .96, p.w * .40, GO, W), column(p, "三房兩廳", p.w * .28, p.h * .06, p.h * .62, p.w * .24, GO, (.98, .9, .3)), fit(p, "752-0417", p.w * .28, p.h * .84, p.w * .46, p.h * .08, GO, W)), False, .5, 300)
sign("p_missing", .42, .60, "poster", lambda p: (p.fill(W), fit(p, "尋人", p.w / 2, p.h * .11, p.w * .8, p.h * .15, GO, R), p.rect(p.w * .2, p.h * .22, p.w * .6, p.h * .44, (.72, .76, .78)), p.disc(p.w / 2, p.h * .42, p.w * .13, (.72, .58, .48), p.w * .16), p.disc(p.w / 2, p.h * .34, p.w * .15, K, p.w * .09), p.disc(p.w / 2, p.h * .66, p.w * .24, (.3, .36, .5), p.w * .11), p.rect(0, p.h * .66, p.w, p.h * .34, W), p.lines(p.w * .12, p.h * .72, p.w * .76, 5, p.h * .05, h=4)), False, .45, 420)
sign("p_health", .42, .60, "poster", lambda p: (p.fill((.98, .88, .20)), fit(p, "防疫公告", p.w / 2, p.h * .14, p.w * .84, p.h * .16, GO, R), fit(p, "發燒 咬傷", p.w / 2, p.h * .34, p.w * .8, p.h * .12, GO, K), fit(p, "請勿外出", p.w / 2, p.h * .50, p.w * .8, p.h * .13, GO, K), p.lines(p.w * .12, p.h * .64, p.w * .76, 4, p.h * .05, h=4), fit(p, "臺北市政府", p.w / 2, p.h * .92, p.w * .6, p.h * .07, GO, B)), False, .35, 420)
sign("p_show", .52, .74, "poster", lambda p: (p.fill((.10, .12, .34)), p.disc(p.w * .5, p.h * .42, p.w * .36, (.95, .50, .16)), p.poly([(0, p.h * .70), (p.w * .3, p.h * .44), (p.w * .55, p.h * .66), (p.w * .8, p.h * .38), (p.w, p.h * .6), (p.w, p.h * .8), (0, p.h * .8)], (.06, .06, .16)), fit(p, "夏夜音樂祭", p.w / 2, p.h * .14, p.w * .84, p.h * .13, LUBE, W), fit(p, "7.18 大安", p.w / 2, p.h * .90, p.w * .6, p.h * .09, GO, Y)), False, .4, 380)
sign("p_moving", .30, .42, "poster", lambda p: (p.fill((.96, .94, .30)), fit(p, "搬家", p.w / 2, p.h * .28, p.w * .8, p.h * .34, GO, R), fit(p, "通水管", p.w / 2, p.h * .60, p.w * .8, p.h * .20, GO, B), fit(p, "752-0417", p.w / 2, p.h * .86, p.w * .8, p.h * .13, GO, K)), False, .6, 420)
sign("p_couplet", .24, 1.1, "poster", lambda p: (p.fill((.76, .07, .06)), column(p, "春滿乾坤福滿門", p.w / 2, p.h * .03, p.h * .97, p.w * .72, KAI, K)), False, .55, 300)
PLATES = {"an": ("安和路78巷", "大安區"), "lj": ("臨江街40巷", "大安區"), "wx": ("吳興街220巷", "信義區"), "yh": ("永和路61巷", "永和區"), "zh": ("景平路38巷", "中和區"), "ts": ("中正路14巷", "淡水區"), "kl": ("仁三路9巷", "仁愛區")}   # a district's door plates (StreetKit.plates)
for _p, (_road, _area) in PLATES.items():
    for _n in ("3", "7", "9", "12", "15", "18"): sign("n_%s_%s" % (_p, _n), .30, .18, "plate", lambda p, n=_n, road=_road, area=_area: (p.fill((.02, .42, .36)), p.rect(5, 5, p.w - 10, p.h - 10, W, 4), p.rect(9, 9, p.w - 18, p.h - 18, (.02, .42, .36), 3), fit(p, road, p.w * .36, p.h * .30, p.w * .54, p.h * .22, GO, W), fit(p, n, p.w * .80, p.h * .52, p.w * .26, p.h * .62, GO, W), fit(p, area, p.w * .36, p.h * .68, p.w * .40, p.h * .22, GO, W)), False, .3, 420)
sign("r_lane", 1.1, .30, "plate", lambda p: (p.fill((.02, .42, .28)), p.rect(5, 5, p.w - 10, p.h - 10, W, 5), p.rect(9, 9, p.w - 18, p.h - 18, (.02, .42, .28), 4), fit(p, "安和路78巷", p.w / 2, p.h * .38, p.w * .84, p.h * .42, GO, W), fit(p, "Ln. 78, Anhe Rd.", p.w / 2, p.h * .78, p.w * .7, p.h * .18, GO, W)), False, .15, 300)
sign("r_stop", .60, .60, "disc", lambda p: (p.fill(W), p.disc(p.w / 2, p.h / 2, p.w * .5, (.78, .06, .05)), p.disc(p.w / 2, p.h / 2, p.w * .44, W), p.disc(p.w / 2, p.h / 2, p.w * .42, (.78, .06, .05)), fit(p, "停", p.w / 2, p.h * .50, p.w * .5, p.h * .5, GO, W)), False, .15, 300)
sign("r_noentry", .60, .60, "disc", lambda p: (p.fill(W), p.disc(p.w / 2, p.h / 2, p.w * .5, (.78, .06, .05)), p.rect(p.w * .16, p.h * .42, p.w * .68, p.h * .16, W)), False, .15, 300)
LED = lambda s: (lambda p: (p.fill((.03, .03, .035)), fit(p, s, p.w / 2, p.h / 2, p.w * .9, p.h * .8, GO, (1, .22, .06)), [p.rect(x, 0, 1.4, p.h, (.03, .03, .035)) for x in range(0, int(p.w), 4)], [p.rect(0, y, p.w, 1.4, (.03, .03, .035)) for y in range(0, int(p.h), 4)]))
sign("led_open", 1.0, .26, "led", LED("營業中 歡迎光臨"), True, 0, 260); sign("led_fruit", 1.2, .30, "led", LED("草莓多多 現打"), True, 0, 260)

# ---- paint on the road: white where there is paint
PAINT = [("30", 1.2, 2.4, "SignRound"), ("慢", 1.6, 2.6, "Noto Sans CJK TC"), ("停", 1.6, 2.6, "Noto Sans CJK TC"), ("消", 1.3, 2.0, "Noto Sans CJK TC"), ("防", 1.3, 2.0, "Noto Sans CJK TC"), ("通", 1.3, 2.0, "Noto Sans CJK TC"), ("道", 1.3, 2.0, "Noto Sans CJK TC"), ("arrow", .7, 2.8, ""), ("moto", 1.0, 2.0, ""), ("box", 1.6, 1.6, ""), ("bike", .9, 1.5, ""), ("hatch", 2.0, 2.0, ""), ("splat", 1.4, 1.1, ""), ("drag", .7, 2.6, "")]


def age(img, a, seed):
    """Sun, rain and rust on a sign: a in 0..1. img: uint8 h x w x 3 (blue first)."""
    if a <= .01: return img
    h, w = img.shape[:2]; g = np.random.default_rng(seed); f = img.astype('f4') / 255
    n = lambda ny, nx: cv2.resize(g.random((max(ny, 2), max(nx, 2))).astype('f4'), (w, h), interpolation=cv2.INTER_CUBIC)
    grey = f.mean(2, keepdims=True); f = f * (1 - a * .42) + (grey * .5 + .36) * a * .42                   # bleached
    streak = np.clip(n(2, w // 5) * .7 + n(6, w // 14) * .5 - .62, 0, 1)[..., None] * np.linspace(1, .45, h)[:, None, None]; f *= 1 - np.clip(streak * 1.4 * a, 0, .5)   # rain
    ed = np.minimum(np.minimum(np.arange(w)[None, :], np.arange(w)[None, ::-1]) , np.minimum(np.arange(h)[:, None], np.arange(h)[::-1, None])).astype('f4') / max(min(w, h), 1)
    dirt = np.clip(1 - ed * 9, 0, 1) * (.3 + .9 * n(h // 16, w // 16)); f *= 1 - np.clip(dirt * a * .75, 0, .7)[..., None]
    if a > .5: r = np.clip(n(h // 20, w // 20) * .6 + n(h // 7, w // 7) * .5 + np.clip(.35 - ed * 3, 0, 1) - (1.12 - a * .22), 0, 1)[..., None] * 6; r = np.clip(r, 0, .85); f = f * (1 - r) + np.array((.10, .19, .36)) * r
    return (np.clip(f, 0, 1) * 255).astype('u1')


# ---- the shops, stations and temples the story names (the regions' *signage.json): the second sheet, with their English line
def icon(p, kind, x, y, r, c, bg):
    if kind == "cross": p.rect(x - r, y - r * .34, r * 2, r * .68, c); p.rect(x - r * .34, y - r, r * .68, r * 2, c)
    elif kind == "bowl": p.poly([(x - r, y), (x + r, y), (x + r * .55, y + r * .8), (x - r * .55, y + r * .8)], c); [p.line([(x + k * r * .4, y - r * .15), (x + k * r * .4 + r * .12, y - r * .5), (x + k * r * .4 - r * .05, y - r * .85)], c, r * .11) for k in (-1, 0, 1)]
    elif kind == "cup": p.poly([(x - r * .55, y - r * .6), (x + r * .55, y - r * .6), (x + r * .38, y + r * .95), (x - r * .38, y + r * .95)], c); p.line([(x + r * .1, y - r * .6), (x + r * .35, y - r * 1.05)], c, r * .14); [p.disc(x + dx * r, y + dy * r, r * .11, bg) for dx, dy in ((-.2, .7), (.05, .75), (.22, .62), (-.08, .5))]
    elif kind == "tooth": p.disc(x, y - r * .25, r * .8, c, r * .6); p.poly([(x - r * .75, y - r * .2), (x - r * .45, y + r * .95), (x - r * .1, y + r * .3), (x + r * .1, y + r * .3), (x + r * .45, y + r * .95), (x + r * .75, y - r * .2)], c)
    elif kind == "eyes": [(p.disc(x + s_ * r * .55, y, r * .5, c), p.disc(x + s_ * r * .55, y, r * .32, bg)) for s_ in (-1, 1)]; p.line([(x - r * .1, y), (x + r * .1, y)], c, r * .14)
    elif kind == "book": p.poly([(x, y - r * .5), (x + r, y - r * .8), (x + r, y + r * .6), (x, y + r * .85), (x - r, y + r * .6), (x - r, y - r * .8)], c); p.line([(x, y - r * .5), (x, y + r * .85)], bg, r * .1)
    elif kind == "wheel": p.disc(x, y, r, c); p.disc(x, y, r * .72, bg); p.disc(x, y, r * .2, c); [p.line([(x, y), (x + math.cos(a) * r * .8, y + math.sin(a) * r * .8)], c, r * .1) for a in np.arange(0, 6.2, 1.047)]
    elif kind == "fish": p.disc(x - r * .1, y, r * .8, c, r * .42); p.poly([(x + r * .5, y), (x + r, y - r * .45), (x + r, y + r * .45)], c); p.disc(x - r * .55, y - r * .08, r * .08, bg)
    elif kind == "drop": p.poly([(x, y - r), (x + r * .6, y + r * .2), (x - r * .6, y + r * .2)], c); p.disc(x, y + r * .3, r * .62, c)
    elif kind == "star": p.poly([(x + math.cos(-1.571 + k * .628) * r * (1 if k % 2 == 0 else .42), y + math.sin(-1.571 + k * .628) * r * (1 if k % 2 == 0 else .42)) for k in range(10)], c)
    elif kind == "gear": p.disc(x, y, r * .72, c); [p.poly([(x + math.cos(a + d) * r * q, y + math.sin(a + d) * r * q) for d, q in ((-.2, .6), (-.13, 1), (.13, 1), (.2, .6))], c) for a in np.arange(0, 6.2, .785)]; p.disc(x, y, r * .3, bg)


HINT = (("藥局", "cross", ROUND), ("藥行", "cross", SERIF), ("診所", "cross", GO), ("醫院", "cross", GO), ("急診", "cross", GO), ("醫療", "cross", GO), ("牙醫", "tooth", ROUND), ("眼鏡", "eyes", GO), ("書", "book", KAI), ("機車", "wheel", GO), ("汽車", "gear", GO), ("精密", "gear", GO), ("五金", "gear", GO), ("油", "drop", GO), ("麵", "bowl", KAI), ("豆漿", "bowl", SERIF), ("豆花", "bowl", ROUND), ("魚", "fish", ROUND), ("蚵", "fish", BRUSH), ("釣", "fish", GO), ("奶茶", "cup", ROUND), ("紅茶", "cup", LUBE), ("茶", "", KAI), ("彩券", "star", ROUND), ("早餐", "star", ROUND), ("蛋糕", "", BRUSH), ("鐵蛋", "", BRUSH), ("臭豆腐", "", BRUSH), ("胡椒餅", "", BRUSH), ("阿給", "", BRUSH), ("鼎邊", "", BRUSH), ("天婦羅", "", BRUSH), ("服飾", "", HAND), ("銀樓", "star", SERIF), ("香", "", KAI), ("宮", "", KAI), ("鞭炮", "star", GO), ("養生", "", KAI), ("雜貨", "", GO), ("柑仔", "", ROUND), ("菜行", "", GO), ("射氣球", "star", ROUND))
TEMPLE = ("宮", "廟口")


def named(name, s):
    zh, en, col = s["zh"], s.get("en", ""), tuple(s["color"]); lum = col[0] * .3 + col[1] * .59 + col[2] * .11; ic, font = next(((i, f) for w_, i, f in HINT if w_ in zh), ("", GO)); seed = sum(map(ord, zh)) % 5
    if any(t in zh for t in TEMPLE): font = KAI
    ink = (W if seed % 2 or lum < .22 else (1, .92, .45)) if lum < .52 else ((.62, .07, .05) if seed % 2 else (.10, .10, .12)); ink = (.98, .82, .32) if any(t in zh for t in TEMPLE) and lum < .5 else ink; edge = tuple(c * .35 for c in col) if font in (ROUND, BRUSH) and lum > .3 and ink[0] > .8 else None
    if s["kind"] == "vertical": h = .66 * len(zh) + .16; sign(name, .66, h, "n", lambda p: (p.fill(col), p.rect(p.w * .05, p.w * .05, p.w * .90, p.h - p.w * .10, ink), p.rect(p.w * .085, p.w * .085, p.w * .83, p.h - p.w * .17, col), column(p, zh, p.w / 2, p.w * .13, p.h - p.w * .13, p.w * .76, font, ink, edge)), True, .30, 165); return
    w = min(max(1.0 * len(zh) * .82 + 1.1 + (.7 if ic else 0), 3.0), 7.5); w = max(w, len(en) * .105 + .5)
    def draw(p):
        p.fill(col); q = p.h
        if seed == 0: p.rect(0, 0, p.w, q * .08, ink); p.rect(0, q * .92, p.w, q * .08, ink)
        elif seed == 1: p.rect(q * .05, q * .05, p.w - q * .10, q * .90, ink); p.rect(q * .08, q * .08, p.w - q * .16, q * .84, col)
        elif seed == 2: p.rect(0, q * .76, p.w, q * .24, tuple(c * .55 for c in col))
        x0 = q * .16
        if ic: icon(p, ic, q * .56, q * .43, q * .27, ink, col); x0 = q * .98
        fit(p, zh, (x0 + p.w - q * .16) / 2, q * (.43 if en else .5), p.w - x0 - q * .30, q * (.54 if en else .68), font, ink, edge)
        if en: fit(p, en, p.w / 2 if seed == 2 else (x0 + p.w - q * .16) / 2, q * .845, p.w * .86, q * .105, GO, W if seed == 2 else ink)
    sign(name, round(w, 2), 1.0, "n", draw, True, .22 + .10 * (seed % 4), 155)


def door(name, s):
    """A room's name in a hospital or a laboratory: a board of enamelled steel, its English line under it, an arrow's bar at the left."""
    zh, en, col = s["zh"], s.get("en", ""), tuple(s["color"]); ink = W if col[0] * .3 + col[1] * .59 + col[2] * .11 < .6 else (.07, .16, .20); dark = tuple(c * .62 for c in col) if ink == W else (.05, .42, .45)
    def draw(p): q = p.h; p.fill(col); p.rect(0, 0, q * .20, q, dark); p.rect(q * .20, q * .955, p.w, q * .045, dark); fit(p, zh, (q * .20 + p.w) / 2, q * .40, p.w - q * .50, q * .50, GO, ink); fit(p, en, (q * .20 + p.w) / 2, q * .79, p.w - q * .50, q * .155, GO, ink)
    sign(name, s["width"], .55, "p", draw, False, .10, 130)


def road_names():
    """The green plates that name a road, on the signals' masts."""
    for n, zh, en in (("xinyi", "信義路五段", "Xinyi Rd. Sec. 5"), ("songshou", "松壽路", "Songshou Rd."), ("shifu", "市府路", "Shifu Rd."), ("songzhi", "松智路", "Songzhi Rd."), ("songren", "松仁路", "Songren Rd."), ("keelung", "基隆路一段", "Keelung Rd. Sec. 1")):
        sign("road_" + n, 2.4, .60, "road", lambda p, zh=zh, en=en: (p.fill((.02, .33, .20)), p.rect(p.w * .012, p.h * .05, p.w * .976, p.h * .90, W), p.rect(p.w * .022, p.h * .09, p.w * .956, p.h * .82, (.02, .33, .20)), fit(p, zh, p.w / 2, p.h * .38, p.w * .86, p.h * .46, GO, W), fit(p, en, p.w / 2, p.h * .77, p.w * .80, p.h * .20, GO, W)), False, .25, 150)


def boards():
    """The great boards on a department store (WP-208): 6 x 11 m, every brand and name on them invented."""
    H = lambda p, f: p.h * f
    def sale(p):
        p.fill((.70, .05, .05)); [p.poly([(p.w * .5, H(p, .30)), (p.w * .5 + math.cos(a) * p.h, H(p, .30) + math.sin(a) * p.h), (p.w * .5 + math.cos(a + .13) * p.h, H(p, .30) + math.sin(a + .13) * p.h)], (.80, .12, .08)) for a in np.arange(0, 6.28, .262)]
        fit(p, "週年慶", p.w / 2, H(p, .26), p.w * .88, H(p, .20), KAI, (1, .86, .35)); fit(p, "全館", p.w / 2, H(p, .43), p.w * .5, H(p, .08), GO, W); fit(p, "5折起", p.w / 2, H(p, .57), p.w * .86, H(p, .18), GO, W); p.rect(p.w * .12, H(p, .70), p.w * .76, H(p, .06), (1, .86, .35)); fit(p, "12.24 - 01.12", p.w / 2, H(p, .73), p.w * .66, H(p, .042), GO, (.70, .05, .05)); fit(p, "遠星百貨", p.w / 2, H(p, .86), p.w * .60, H(p, .07), GO, W); fit(p, "FARSTAR DEPARTMENT STORE", p.w / 2, H(p, .925), p.w * .70, H(p, .022), GO, W)
    def phone(p):
        p.fill((.05, .06, .10)); [p.disc(p.w * x, H(p, y), p.w * r, (.10, .16, .34)) for x, y, r in ((.8, .2, .5), (.1, .7, .4))]; T = lambda q: (p.w * (.30 + q[0] * .40), H(p, .26 + q[1] * .42)); p.poly([T(q) for q in ((0, .06), (1, 0), (1, .94), (0, 1))], (.70, .72, .76)); p.poly([T(q) for q in ((.05, .10), (.95, .045), (.95, .90), (.05, .955))], (.16, .42, .80)); p.poly([T(q) for q in ((.05, .60), (.95, .30), (.95, .90), (.05, .955))], (.86, .42, .52)); fit(p, "看見 更遠", p.w / 2, H(p, .14), p.w * .80, H(p, .10), GO, W); fit(p, "NORVA 9", p.w / 2, H(p, .78), p.w * .74, H(p, .075), GO, W); fit(p, "全新上市", p.w / 2, H(p, .87), p.w * .46, H(p, .05), GO, (.75, .82, .95))
    def trip(p):
        p.fill((.35, .66, .86)); p.disc(p.w * .78, H(p, .16), p.w * .14, (1, .93, .55)); [p.disc(p.w * x, H(p, y), p.w * r, W, p.w * r * .5) for x, y, r in ((.25, .24, .20), (.42, .22, .16), (.80, .36, .15))]; p.poly([(0, H(p, .60)), (p.w * .35, H(p, .47)), (p.w * .62, H(p, .58)), (p.w, H(p, .50)), (p.w, p.h), (0, p.h)], (.16, .46, .34)); p.rect(0, H(p, .66), p.w, H(p, .34), (.10, .50, .62)); [p.line([(p.w * k / 6, H(p, .68 + .02 * (k % 2))), (p.w * (k + 1) / 6, H(p, .68 + .02 * ((k + 1) % 2)))], W, p.w * .012) for k in range(6)]
        fit(p, "冬天 去海島", p.w / 2, H(p, .40), p.w * .86, H(p, .11), ROUND, W, (.05, .25, .42)); fit(p, "四天三夜", p.w / 2, H(p, .75), p.w * .56, H(p, .055), GO, W); fit(p, "8,888元起", p.w / 2, H(p, .84), p.w * .80, H(p, .085), GO, (1, .92, .35)); fit(p, "向陽旅行社", p.w / 2, H(p, .94), p.w * .50, H(p, .04), GO, W)
    def cream(p):
        p.fill((.93, .80, .80)); p.disc(p.w * .5, H(p, .46), p.w * .42, (.97, .90, .89)); p.rect(p.w * .34, H(p, .38), p.w * .32, H(p, .30), W); p.rect(p.w * .34, H(p, .50), p.w * .32, H(p, .09), (.80, .45, .50)); p.rect(p.w * .41, H(p, .30), p.w * .18, H(p, .08), (.78, .66, .42)); fit(p, "水嫩一整天", p.w / 2, H(p, .14), p.w * .84, H(p, .10), KAI, (.55, .18, .25)); fit(p, "玉梨美妍", p.w / 2, H(p, .545), p.w * .28, H(p, .035), GO, W); fit(p, "玉梨", p.w / 2, H(p, .80), p.w * .44, H(p, .12), KAI, (.55, .18, .25)); fit(p, "YULI BEAUTY", p.w / 2, H(p, .90), p.w * .50, H(p, .03), GO, (.55, .18, .25))
    def feast(p):
        p.fill((.90, .52, .10)); [p.rect(0, H(p, .04 + k * .06), p.w, H(p, .012), (.96, .64, .20)) for k in range(16)]; icon(p, "bowl", p.w * .5, H(p, .50), p.w * .36, (.60, .07, .05), (.90, .52, .10)); fit(p, "府城小吃展", p.w / 2, H(p, .15), p.w * .88, H(p, .12), BRUSH, (1, .97, .88), (.40, .10, .03)); fit(p, "B1 美食街", p.w / 2, H(p, .78), p.w * .62, H(p, .07), GO, (.45, .07, .03)); fit(p, "60攤 一次吃遍", p.w / 2, H(p, .88), p.w * .78, H(p, .06), GO, (1, .97, .88))
    def show(p):
        p.fill((.10, .03, .16)); [p.poly([(p.w * x, H(p, 0)), (p.w * (x + d), H(p, .72)), (p.w * (x + d + .22), H(p, .72))], c) for x, d, c in ((.15, -.05, (.30, .08, .40)), (.5, -.12, (.42, .10, .42)), (.85, -.25, (.28, .10, .46)))]; p.disc(p.w * .5, H(p, .44), p.w * .11, (.04, .01, .07)); p.poly([(p.w * .36, H(p, .74)), (p.w * .40, H(p, .52)), (p.w * .60, H(p, .52)), (p.w * .64, H(p, .74))], (.04, .01, .07)); p.line([(p.w * .60, H(p, .55)), (p.w * .74, H(p, .40))], (.04, .01, .07), p.w * .05); fit(p, "林阿芬", p.w / 2, H(p, .16), p.w * .80, H(p, .15), BRUSH, (1, .75, .85)); fit(p, "回家 演唱會", p.w / 2, H(p, .82), p.w * .84, H(p, .08), GO, W); fit(p, "跨年夜  台北場", p.w / 2, H(p, .91), p.w * .62, H(p, .04), GO, (1, .75, .85))
    for n, f in (("bb_sale", sale), ("bb_phone", phone), ("bb_trip", trip), ("bb_cream", cream), ("bb_feast", feast), ("bb_show", show)): sign(n, 6.0, 11.0, "bb", f, False, .30, 24)


def story_signs():
    import glob
    for f in sorted(glob.glob(os.path.join(ROOT, "game", "**", "*signage.json"), recursive=True)):
        r = os.path.basename(f).replace("_signage.json", "").replace("signage.json", "xinyi")
        for s in json.load(open(f))["signs"]:
            if s["kind"] in ("shop", "vertical"): named("%s:%s" % (r, s["id"]), s)
            elif s["kind"] == "plate" and r in ("hospital", "lab"): door("%s:%s" % (r, s["id"]), s)


def pack(out, signs, file, high, sheet):
    """Draws [signs] on one sheet of SIDE x high dots."""
    S = cairo.ImageSurface(cairo.FORMAT_ARGB32, SIDE, high); c = cairo.Context(S); c.set_source_rgb(.5, .5, .5); c.paint()
    todo = sorted(((round(h * q / 4) * 4, round(w * q / 4) * 4, k) for k, (_, w, h, _, _, _, _, q) in enumerate(signs)), reverse=True); x = y = 4; row = 0; where = {}
    for h, w, k in todo:
        if x + w + 8 > SIDE: x, y, row = 4, y + row + 8, 0
        where[k] = (x, y, w, h); x += w + 8; row = max(row, h)
    assert y + row < high, "the sheet %s is full: %d" % (file, y + row)
    for k, (x, y0, w, h) in where.items(): c.save(); c.translate(x, y0); c.rectangle(-3, -3, w + 6, h + 6); c.clip(); signs[k][6](Pen(c, w, h)); c.restore()
    img = np.frombuffer(S.get_data(), 'u1').reshape(high, SIDE, 4)[..., :3].copy(); J = []
    for k, (name, w, h, kind, lit, a, _, _) in enumerate(signs):
        X, Y_, w_, h_ = where[k]; img[Y_ - 3:Y_ + h_ + 3, X - 3:X + w_ + 3] = age(img[Y_ - 3:Y_ + h_ + 3, X - 3:X + w_ + 3], a, k + 1); J.append({"id": name, "kind": kind, "w": w, "h": round(h, 3), "lit": bool(lit), "sheet": sheet, "light": [round(float(v) / 255, 2) for v in img[Y_:Y_ + h_, X:X + w_].reshape(-1, 3).mean(0)[::-1]], "rect": [round(v / q, 6) for v, q in zip((X, Y_, w_, h_), (SIDE, high, SIDE, high))]})
    cv2.imwrite(os.path.join(out, file), img); print(len(signs), "signs,", y + row, "of", high, "rows"); return J


def main():
    boards(); road_names(); out = os.path.join(ROOT, "assets", "street"); os.makedirs(out, exist_ok=True); J = {"signs": pack(out, SIGNS, "signs.png", HIGH, 0)}
    del SIGNS[:]; story_signs(); J["signs"] += pack(out, SIGNS, "signs_story.png", 4096, 1)
    n = 1024; T = cairo.ImageSurface(cairo.FORMAT_ARGB32, n, n); c = cairo.Context(T); c.set_source_rgb(0, 0, 0); c.paint(); J["paint"] = {}; cell = 256; O = (1, 1, 1)
    for k, (s, w, h, font) in enumerate(PAINT):
        X, Y_ = (k % 4) * cell, (k // 4) * cell; c.save(); c.translate(X + 8, Y_ + 8); q = cell - 16; c.scale(q / 100, q / 100); c.rectangle(0, 0, 100, 100); c.clip(); p = Pen(c, 100, 100)
        if font: c.select_font_face(font, 0, 1 if "Noto" in font else 0); c.set_font_size(100); e = c.text_extents(s); c.save(); c.scale(96 / e[2], 96 / e[3]); c.move_to(-e[0] + 2 * e[2] / 96, -e[1] + 2 * e[3] / 96); c.set_source_rgb(1, 1, 1); c.show_text(s); c.restore()
        elif s == "arrow": p.poly([(50, 2), (92, 36), (62, 36), (62, 98), (38, 98), (38, 36), (8, 36)], O)
        elif s == "moto": [p.rect(*r, O) for r in ((0, 0, 100, 5), (0, 95, 100, 5), (0, 0, 10, 100), (90, 0, 10, 100))]
        elif s == "box": [p.rect(*r, O) for r in ((0, 0, 100, 9), (0, 91, 100, 9), (0, 0, 9, 100), (91, 0, 9, 100))]
        elif s == "bike": [(p.disc(x, 72, 20, O), p.disc(x, 72, 14, (0, 0, 0))) for x in (24, 76)]; p.line([(24, 72), (42, 42), (70, 42), (50, 72), (42, 42)], O, 6); p.line([(76, 72), (66, 30), (80, 26)], O, 6); p.line([(36, 34), (48, 34)], O, 7)
        elif s == "hatch": [p.poly([(x, 100), (x + 12, 100), (x + 112, 0), (x + 100, 0)], O) for x in range(-100, 100, 25)]
        elif s == "splat":   # what dried on a floor
            g = np.random.default_rng(4); p.poly([(46 + math.cos(a) * r, 48 + math.sin(a) * r * .8) for a in np.arange(0, 6.28, .16) for r in [25 + 8 * math.sin(a * 3 + 1) + g.uniform(-4, 5)]], O); [p.disc(46 + math.cos(a) * d, 48 + math.sin(a) * d * .85, g.uniform(.8, 4.2), O) for a, d in zip(g.uniform(0, 6.28, 34), g.uniform(30, 47, 34))]
        elif s == "drag":   # and was dragged along it
            g = np.random.default_rng(9); p.poly([(30, 4), (44, 1), (62, 3), (74, 10), (72, 22), (26, 20)], O); [p.line([(x, 8), (x + g.uniform(-6, 6), 34), (x + g.uniform(-9, 9), g.uniform(45, 99))], O, g.uniform(1.2, 6)) for x in np.arange(27, 74, 3.2)]
        c.restore(); J["paint"][s] = {"w": w, "h": h, "rect": [(X + 8) / n, (Y_ + 8) / n, (cell - 16) / n, (cell - 16) / n]}
    m = np.frombuffer(T.get_data(), 'u1').reshape(n, n, 4)[..., 0].copy(); cv2.imwrite(os.path.join(out, "paint.png"), m); json.dump(J, open(os.path.join(out, "signs.json"), "w"), ensure_ascii=False, indent=0)


main()
