"""What each trade sells (WP-226): shelves 1.22 m wide, 1.8 high, .38 deep, and counters 1.8 x 1.0 x .56, one for every kind of shop, with goods of shapes and printed
labels of their own (all names invented). They stood under one shelf of plain tins (shelf_goods) before."""
import math
import numpy as np
import item_lib
from modules import module, bar, M, K, W, RED, FAR
NAVY, GREEN, GOLD, TEAL, WINE, INK = (.07, .13, .33), (.06, .34, .18), (.86, .66, .20), (.04, .42, .44), (.48, .06, .10), (.10, .10, .11)
CREAM, SKY, LEMON, PEACH, LILAC, MINT, KRAFT = (.96, .92, .80), (.62, .80, .92), (.98, .86, .24), (.97, .72, .58), (.72, .64, .86), (.66, .88, .78), (.74, .60, .42)
lin = lambda c: tuple(v ** 2.2 for v in c)
M.update({"clay_tea": ((.115, .040, .022), .55, 0, None), "celadon": ((.32, .46, .36), .18, 0, None), "oil_y": ((.62, .42, .05), .08, 0, None), "soy": ((.020, .008, .005), .08, 0, None), "dish_g": ((.30, .55, .10), .12, 0, None), "green_hose": ((.04, .26, .09), .45, 0, None), "bottle_o2": ((.012, .014, .013), .35, .2, None)})

# ---------------------------------------------------------------- labels: key -> (style, name, second line, ground, letters, accent)
L = {
 # a chemist's
 "d_cold": ("med", "感冒膠囊", "COLD RELIEF 24", W, RED, RED), "d_stom": ("med", "胃散", "STOMACH POWDER", W, GREEN, GREEN), "d_pain": ("med", "止痛錠", "PAIN RELIEF 20", W, NAVY, (.92, .50, .10)), "d_vitc": ("burst", "維他命C", "1000 mg", (.98, .62, .10), W, (.95, .32, .06)),
 "d_multi": ("band", "綜合維他命", "MULTI VITAMIN", NAVY, W, GOLD), "d_calc": ("band", "鈣片", "CALCIUM + D", W, TEAL, SKY), "d_eye": ("med", "眼藥水", "EYE DROPS 15 ml", SKY, NAVY, NAVY), "d_patch": ("band", "痠痛貼布", "10 片裝", GREEN, W, LEMON), "d_oil": ("old", "白花油", "", CREAM, RED, GOLD), "d_mask": ("med", "醫用口罩", "50 PCS", MINT, TEAL, TEAL),
 "d_gauze": ("med", "滅菌紗布", "STERILE GAUZE", W, NAVY, TEAL), "d_diaper": ("disc", "成人紙尿褲", "L 13 片", SKY, NAVY, W), "d_milk": ("disc", "成長奶粉", "1.6 kg", LEMON, WINE, W), "d_iod": ("med", "優碘", "POVIDONE", W, WINE, WINE), "d_saline": ("med", "生理食鹽水", "0.9% 500 ml", W, NAVY, SKY), "d_glove": ("med", "檢診手套", "NITRILE 100", SKY, NAVY, NAVY), "d_syr": ("med", "注射針筒", "5 ml x 100", W, TEAL, TEAL), "d_alc": ("med", "藥用酒精", "75%", W, NAVY, RED),
 # a general store's
 "g_noodle": ("burst", "牛肉麵", "紅燒口味", (.75, .10, .06), LEMON, (.95, .50, .06)), "g_noodle2": ("burst", "肉燥麵", "經典原味", LEMON, WINE, (.90, .40, .06)), "g_cracker": ("disc", "蔥油餅乾", "", CREAM, GREEN, LEMON), "g_shrimp": ("burst", "鮮蝦餅", "SHRIMP CHIPS", (.96, .52, .42), W, RED), "g_seaweed": ("band", "海苔片", "", GREEN, W, INK), "g_pudding": ("disc", "布丁粉", "", LEMON, WINE, PEACH),
 "g_tuna": ("band", "鮪魚片", "TUNA", SKY, NAVY, W), "g_corn": ("fruit", "玉米粒", "SWEET CORN", GREEN, W, LEMON), "g_pine": ("fruit", "鳳梨片", "PINEAPPLE", LEMON, GREEN, (.95, .70, .10)), "g_eel": ("old", "紅燒鰻", "", (.80, .14, .08), LEMON, GOLD), "g_bean": ("old", "土豆麵筋", "", CREAM, WINE, RED), "g_milk": ("band", "煉乳", "CONDENSED MILK", W, NAVY, RED), "g_soy": ("old", "古早醬油", "", (.90, .16, .08), LEMON, GOLD), "g_vin": ("old", "糯米醋", "", W, GREEN, GREEN), "g_oil": ("band", "沙拉油", "2 L", LEMON, GREEN, W), "g_wine": ("old", "料理米酒", "", W, RED, RED), "g_sesame": ("old", "黑麻油", "", GOLD, INK, WINE),
 "g_salt": ("band", "精鹽", "1 kg", W, NAVY, NAVY), "g_sugar": ("band", "二號砂糖", "1 kg", PEACH, WINE, W), "g_flour": ("disc", "中筋麵粉", "", SKY, NAVY, W), "g_rice": ("old", "池上米", "5 kg", W, GREEN, RED), "g_tissue": ("disc", "抽取衛生紙", "110 抽", LILAC, NAVY, W), "g_soap": ("band", "洗衣粉", "4.5 kg", (.08, .30, .62), W, LEMON), "g_dish": ("band", "洗碗精", "1 L", LEMON, GREEN, W), "g_sham": ("disc", "洗髮乳", "750 ml", TEAL, W, MINT), "g_paste": ("band", "牙膏", "MINT", W, TEAL, RED), "g_moz": ("burst", "蚊香", "30 捲", GREEN, LEMON, RED), "g_batt": ("band", "乾電池", "AA x 4", INK, GOLD, RED), "g_cola": ("disc", "沙士", "", INK, W, WINE),
 # tea
 "t_oolong": ("old", "凍頂烏龍", "", GREEN, GOLD, GOLD), "t_high": ("old", "高山茶", "", (.10, .24, .20), CREAM, GOLD), "t_iron": ("old", "鐵觀音", "", WINE, GOLD, GOLD), "t_pouch": ("old", "包種", "", CREAM, GREEN, GREEN), "t_black": ("old", "日月紅茶", "", (.62, .12, .06), LEMON, GOLD), "t_gift": ("old", "茗茶", "禮盒", GOLD, WINE, RED), "t_mat": ("disc", "珍珠粉圓", "3 kg", KRAFT, INK, CREAM), "t_syr": ("band", "果糖", "FRUCTOSE", W, WINE, LEMON),
 # temple goods
 "i_gold": ("gold", "壽金", "", (.90, .74, .36), RED, GOLD), "i_gold2": ("gold", "刈金", "", (.88, .70, .32), RED, GOLD), "i_silver": ("gold", "銀紙", "", (.88, .80, .56), GREEN, (.80, .80, .80)), "i_stick": ("old", "沉香", "", RED, LEMON, GOLD), "i_stick2": ("old", "檀香", "", GOLD, WINE, WINE), "i_candle": ("old", "福祿燭", "", W, RED, RED), "i_coil": ("disc", "盤香", "", LEMON, WINE, GOLD), "i_money": ("band", "天地銀行", "冥通銀行", MINT, GREEN, W),
 # fireworks
 "f_rock": ("burst", "沖天炮", "SKY ROCKET", (.80, .08, .10), LEMON, (.98, .50, .05)), "f_wand": ("burst", "仙女棒", "SPARKLERS", (.16, .10, .42), LEMON, (.92, .30, .55)), "f_cake": ("burst", "滿天星", "36 發", INK, GOLD, (.85, .10, .20)), "f_bang": ("burst", "大龍炮", "", RED, LEMON, GOLD), "f_spin": ("burst", "水鴛鴦", "", GREEN, W, LEMON), "f_drop": ("burst", "甩炮", "", LEMON, RED, W),
 # a hardware shop's
 "h_white": ("band", "水泥漆", "百合白 1 gal", W, NAVY, SKY), "h_red": ("band", "調合漆", "大紅", RED, W, W), "h_blue": ("band", "調合漆", "天藍", (.12, .36, .70), W, W), "h_green": ("band", "防水漆", "PU", GREEN, W, LEMON), "h_glue": ("band", "強力膠", "", LEMON, RED, W), "h_screw": ("tag", "螺絲 M5", "", KRAFT, INK, W), "h_screw2": ("tag", "壁虎 3/8", "", KRAFT, INK, LEMON), "h_bulb": ("disc", "省電燈泡", "23 W", SKY, NAVY, LEMON), "h_sili": ("band", "矽利康", "SILICONE", W, NAVY, TEAL), "h_lock": ("tag", "喇叭鎖", "", W, INK, RED), "h_oil": ("burst", "除鏽油", "", (.10, .24, .55), LEMON, RED),
 # clothes, bowls, boxes
 "c_shoe": ("band", "布鞋", "25.5", (.88, .30, .10), W, W), "c_shoe2": ("band", "皮鞋", "26", W, INK, INK), "c_sock": ("band", "棉襪", "3 雙", W, NAVY, RED), "k_chop": ("band", "衛生筷", "100 雙", W, RED, GREEN), "k_msg": ("band", "味素", "", W, RED, RED), "k_rice": ("old", "蓬萊米", "30 kg", W, RED, GREEN), "s_box": ("tag", "易碎", "THIS WAY UP", KRAFT, INK, RED), "s_box2": ("tag", "礦泉水", "24 入", KRAFT, NAVY, TEAL), "s_box3": ("tag", "泡麵", "30 入", KRAFT, RED, RED), "s_box4": ("tag", "衛生紙", "72 包", KRAFT, INK, GREEN)}
SIZE = {}


LACKS = set("麵醬黑沉萊")
def draw(key, inner=1.0):
    st, name, sub, g, f, a = L[key]; brush = "Noto Serif CJK TC" if LACKS & set(name) else "SignBrush"
    def go(p):
        p.fill(g); w, h = p.w * inner, p.h; p.c.translate(p.w * (1 - inner) / 2, 0); p.w = w; n = len(name); s = min(w * .86 / max(n, 1), h * .42)
        if inner < 1 and st in ("band", "med"): (p.rect(-w, h * .26, w * 3, h * .42, a) if st == "band" else (p.rect(-w, 0, w * 3, h * .16, a), p.rect(-w, h * .84, w * 3, h * .05, a)))
        if st == "med": p.rect(0, 0, w, h * .16, a); p.rect(w * .06, h * .84, w * .88, h * .05, a); p.text(name, w * .5, h * .45, s, f); p.text(sub, w * .5, h * .70, min(h * .15, w * 1.5 / max(len(sub), 1)), f); p.rect(w * .05, h * .035, h * .03, h * .09, W); p.rect(w * .05 - h * .03, h * .065, h * .09, h * .03, W)
        elif st == "band": p.rect(0, h * .26, w, h * .42, a); p.text(name, w * .5, h * .47, min(s, h * .34), f if sum(abs(u - v) for u, v in zip(f, a)) > .7 else g if sum(abs(u - v) for u, v in zip(g, a)) > .7 else INK); p.text(sub, w * .5, h * .82, min(h * .15, w * 1.5 / max(len(sub), 1)), f); p.rect(w * .08, h * .08, w * .84, h * .05, f)
        elif st == "disc": p.disc(w * .5, h * .46, min(w, h) * .43, a); p.disc(w * .5, h * .46, min(w, h) * .38, tuple(.5 * u + .5 * v for u, v in zip(a, W))); p.text(name, w * .5, h * .46, min(s, h * .28), f); p.text(sub, w * .5, h * .90, min(h * .13, w * 1.5 / max(len(sub), 1)), f)
        elif st == "burst":
            q = [(w * .5 + math.cos(k * math.pi / 14) * w * (.56 if k % 2 else .40), h * .46 + math.sin(k * math.pi / 14) * h * (.50 if k % 2 else .33)) for k in range(28)]; p.poly(q, a); [p.text(name, w * .5 + d[0], h * .46 + d[1], min(s * 1.05, h * .36), INK) for d in ((1.5, 1.5),)]; p.text(name, w * .5, h * .46, min(s * 1.05, h * .36), f); p.text(sub, w * .5, h * .88, min(h * .14, w * 1.5 / max(len(sub), 1)), f)
        elif st == "fruit": [p.disc(w * (.14 + .18 * k), h * (.80 + .05 * (k % 2)), h * .13, a) for k in range(5)]; [p.disc(w * (.12 + .18 * k), h * (.77 + .05 * (k % 2)), h * .045, tuple(min(v * 1.25, 1) for v in a)) for k in range(5)]; p.text(name, w * .5, h * .32, min(s, h * .34), f); p.text(sub, w * .5, h * .57, min(h * .11, w * 1.4 / max(len(sub), 1)), f)
        elif st == "tag": p.rect(w * .10, h * .22, w * .80, h * .50, a if a != W else W); p.text(name, w * .5, h * .46, min(s * .8, h * .30), f if a in (W, LEMON) else W); p.text(sub, w * .5, h * .86, min(h * .13, w * 1.4 / max(len(sub), 1)), INK)
        elif st == "gold": p.rect(w * .24, h * .20, w * .52, h * .60, a); p.rect(w * .30, h * .26, w * .40, h * .48, tuple(v * .86 for v in a)); p.text(name[0], w * .5, h * .38, h * .22, f, font="SignBrush"); p.text(name[1:], w * .5, h * .61, h * .22, f, font="SignBrush"); [p.rect(0, h * (.05 + .10 * k), w, 1, tuple(v * .82 for v in g)) for k in range(10)]
        else:   # an old house's: a double frame, the name in a column or across
            p.rect(3, 3, w - 6, h - 6, a); p.rect(6, 6, w - 12, h - 12, g)
            if h > w * 1.05: z = min(h * .80 / n, w * .62); [p.text(c, w * .5, h * .5 + (k - (n - 1) / 2) * z * 1.02, z * .92, f, font=brush) for k, c in enumerate(name)]
            else: z = min(w * .84 / n, h * .56); p.text(name, w * .5, h * (.46 if sub else .5), z, f, font=brush); p.text(sub, w * .5, h * .82, h * .15, f)
    return go


def ground(key): return (lin(L[key][3]), .55, 0, None)
def face(i, key, w, h, c, r=(0, 0, 0), rough=.5): px = int(min(max(w * 1150, 40), 190)); i.sticker("shop_%s_%d_%d" % (key, round(w * 200), round(h * 200)), w, h, px, draw(key), c, r, rough)
def round_face(i, key, q, h, c, deg=170, rough=.45): px = int(min(max(math.radians(deg) * q * 1150, 60), 240)); i.wrap("shopw_%s_%d_%d" % (key, round(q * 400), round(h * 200)), q, h, px, draw(key, .56), c, (0, 0, 0), -deg / 2, deg / 2, rough, 0, 20)


# ---------------------------------------------------------------- goods, each standing at (x, y, z): its foot, the middle of its front
def pack(i, x, y, z, w, h, d, key, turn=0.0, rough=.74):
    """A printed carton."""
    s, c = math.sin(math.radians(turn)), math.cos(math.radians(turn)); i.box(w, h, d, (lin(L[key][3]), rough, 0, None), (x - s * d / 2, y + h / 2, z - c * d / 2), (0, turn, 0), bevel=0 if d < .07 or FAR(i) else .0025, segs=1); face(i, key, w * .985, h * .985, (x + s * .0012, y + h / 2, z + c * .0012), (0, turn, 0), rough)
def lump(i, sx, sy, sz, mat, c, r=(0, 0, 0), p=3.2, nu=12, nv=6, **k): item_lib.Item.blob(i, sx, sy, sz, mat, c, r, p, nu=nu, nv=nv, **k)
def plain(i, x, y, z, w, h, d, mat, key, fw, fh, fy):
    """How a round or a soft thing is drawn from afar: a block with its label."""
    i.box(w, h, d, mat, (x, y + h / 2, z - d / 2), bevel=0); face(i, key, fw, fh, (x, y + fy, z + .002)) if key else None
def tin(i, x, y, z, q, h, key, turn=0.0):
    if FAR(i): plain(i, x, y, z, q * 1.7, h, q * 1.5, "alu", key, q * 1.7, h * .84, h / 2); return
    z -= q
    i.lathe([(q * .95, 0), (q, .003), (q, .008), (q * .985, .010), (q * .985, h - .010), (q, h - .008), (q, h - .002), (q * .96, h), (q * .93, h - .004), (0, h - .004)], "alu", (x, y, z), seg=12, smooth=50); round_face(i, key, q * .99 + .0008, h - .022, (x, y + h / 2, z), 178)
def bottle(i, x, y, z, q, h, mat, key, cap="red", neck=.34, low=.10, tall=.46):
    if FAR(i): plain(i, x, y, z, q * 1.7, h * .72, q * 1.5, mat, key, q * 1.7, h * tall, h * (low + tall / 2)); i.box(q * .8, h * .26, q * .8, cap, (x, y + h * .85, z - q * .75), bevel=0); return
    z -= q; i.lathe([(q * .90, 0), (q, .006), (q, h * .60), (q * .92, h * .68), (q * .60, h * .78), (q * neck, h * .84), (q * neck, h * .93)], mat, (x, y, z), seg=12, smooth=55); i.lathe([(q * neck * 1.22, h * .91), (q * neck * 1.22, h * .995), (q * neck * 1.0, h), (0, h)], cap, (x, y, z), seg=9, smooth=50)
    if key: round_face(i, key, q + .0009, h * tall, (x, y + h * (low + tall / 2), z), 165)
def pump(i, x, y, z, w, h, mat, key):
    if FAR(i): plain(i, x, y, z, w, h * .80, w * .5, mat, key, w * .74, h * .46, h * .40); return
    lump(i, w, h * .80, w * .62, mat, (x, y + h * .40, z - w * .31), p=4); i.cyl(w * .16, h * .10, "white", (x, y + h * .83, z - w * .31), seg=8, bevel=0); i.box(w * .5, h * .035, w * .16, "white", (x + w * .12, y + h * .95, z - w * .31), bevel=0); i.rod((x, y + h * .86, z - w * .31), (x, y + h * .95, z - w * .31), .004, "white", 5, 0); face(i, key, w * .74, h * .46, (x, y + h * .40, z + .0015))
def pouch(i, x, y, z, w, h, d, key, lean=-7):
    if FAR(i): plain(i, x, y, z, w, h * .94, d * .7, (lin(L[key][3]), .34, 0, None), key, w * .80, h * .62, h * .5); return
    lump(i, w, h, d, (lin(L[key][3]), .34, 0, None), (x, y + h / 2, z - d / 2), (lean, 0, 0), nu=10, nv=5); face(i, key, w * .80, h * .62, (x, y + h * .5, z + .003), (lean, 0, 0), .32); [i.box(w * .97, .014, .004, (lin(L[key][3]), .30, 0, None), (x, y + (h - .004 if s else .006), z - d / 2 - (math.sin(math.radians(-lean)) * h * .5 * (1 if s else -1))), (lean, 0, 0), 0) for s in (0, 1)]
def jar(i, x, y, z, q, h, seed, lid="red"):
    """A sweet shop's jar: what is in it printed round it."""
    def d(p, s=seed):
        g = np.random.default_rng(s); C = [((.92, .20, .16), (.98, .80, .20), (.30, .70, .30), (.95, .60, .75)), ((.60, .30, .12), (.80, .52, .24), (.45, .20, .08)), ((.95, .90, .80), (.90, .60, .30)), ((.30, .12, .30), (.70, .20, .20)), ((.98, .90, .40), (.98, .70, .20))][s % 5]; p.fill(tuple(v * .5 for v in C[0])); [p.disc(g.uniform(0, p.w), g.uniform(0, p.h), p.h * .075, tuple(np.array(C[g.integers(0, len(C))]) * g.uniform(.72, 1.05))) for _ in range(260)]
    if FAR(i): i.box(q * 1.8, h * .84, q * 1.6, ((.45, .20, .10), .2, 0, None), (x, y + h * .42, z - q), bevel=0); i.box(q * 1.6, h * .13, q * 1.5, lid, (x, y + h * .92, z - q), bevel=0); return
    z -= q; i.wrap("shop_jar_%d" % (seed % 5), q, h * .80, 260, d, (x, y + h * .42, z), (0, 0, 0), -180, 180, .12, 0, 16); i.lathe([(q, h * .81), (q * .86, h * .86)], "clear", (x, y, z), seg=12); i.lathe([(q * .92, h * .85), (q * .92, h * .97), (q * .84, h), (0, h)], lid, (x, y, z), seg=12); i.lathe([(q, 0), (q, h * .022)], "clear", (x, y, z), seg=12)
def bowls(i, x, y, z, q, n, mat="white"):
    if FAR(i): i.cyl(q, .017 * n + q * .4, mat, (x, y + (.017 * n + q * .4) / 2, z - q), seg=6); return
    [i.lathe([(q * .45, 0), (q * .5, .008), (q * .92, q * .52), (q, q * .60), (q * .95, q * .60), (q * .45, .02), (0, .018)] if k == n - 1 else [(q * .45, 0), (q * .5, .008), (q * .92, q * .52), (q, q * .60)] if k == 0 else [(q * .955, q * .50), (q, q * .60)], mat, (x, y + k * .017, z - q), seg=14) for k in range(n)]
def folded(i, x, y, z, w, d, n, mats, seed=1):
    g = np.random.default_rng(seed)
    if FAR(i): i.box(w, .034 * n, d, mats[seed % len(mats)], (x, y + .017 * n, z - d / 2), bevel=0); return
    [i.box(w * g.uniform(.95, 1.02), .036, d * g.uniform(.95, 1.02), mats[int(g.integers(0, len(mats)))], (x + g.uniform(-.006, .006), y + .018 + k * .034, z - d / 2 + g.uniform(-.008, .008)), (g.uniform(-.8, .8), g.uniform(-2.5, 2.5), g.uniform(-.8, .8)), bevel=.014, segs=1) for k in range(n)]


def frame(i, mat="acwhite", levels=(.10, .45, .80, 1.15, 1.50), deep=.36, back=True, high=1.8, wood=False, tags=True):
    """A shelf's frame: two sides, a back, its boards with the price rail along each edge."""
    if wood: [i.box(.03, high, deep, mat, (s * .595, high / 2, 0), bevel=.002, segs=1) for s in (-1, 1)]; i.box(1.22, .03, deep + .02, mat, (0, high - .015, 0), bevel=.003, segs=1)
    else: [i.box(.026, high, .032, mat, (s * .597, high / 2, z), bevel=0) for s in (-1, 1) for z in (-deep / 2 + .016, deep / 2 - .016)]; [i.box(.004, high - .1, deep - .06, mat, (s * .597, high / 2, 0), bevel=0) for s in (-1, 1)]
    if back: i.box(1.18, high - .04, .008, mat, (0, high / 2, -deep / 2 + .006), bevel=0)
    for y in levels:
        i.box(1.17, .020, deep, mat, (0, y - .010, 0), bevel=0)
        if tags: i.sticker("shop_tags", 1.16, .032, 760, lambda p: (p.fill((.93, .93, .90)), [(p.rect(8 + k * 63, 2, 46, 17, (.98, .90, .30) if k % 3 else W), p.text("%d" % (15 + (k * 37) % 180), 31 + k * 63, 10, 13, RED)) for k in range(12)]), (0, y - .012, deep / 2 + .002), (0, 0, 0), .6)


def fill(i, seed, rows, z=.150, x0=-.565, x1=.565, gap=.10):
    """Goods along each board: rows [(y, [(width, put(x, y, z, n) ...)])]. Each kind takes two to four places; some are gone."""
    g = np.random.default_rng(seed)
    for y, kinds in rows:
        x = x0; k = int(g.integers(0, len(kinds)))
        while x < x1 - .04:
            w, put, most = kinds[k % len(kinds)]; k += 1; n = int(g.integers(2, 5)) if most > 1 else 1
            for q in range(min(n, most)):
                if x + w > x1 + .012: break
                if g.random() > gap: put(x + w / 2, y, z + g.uniform(-.012, .008), g)
                x += w + .004
            x += g.uniform(.004, .022)
            if all(x + v[0] > x1 + .012 for v in kinds): break


bx = lambda i, w, h, d, key: (w, lambda x, y, z, g: pack(i, x, y, z, w, h, d, key, g.uniform(-3, 3)), 4)
tn = lambda i, q, h, key: (2 * q, lambda x, y, z, g: tin(i, x, y, z, q, h, key), 4)
bt = lambda i, q, h, mat, key, cap="red", **k: (2 * q, lambda x, y, z, g: bottle(i, x, y, z, q, h, mat, key, cap, **k), 4)
pc = lambda i, w, h, d, key: (w, lambda x, y, z, g: pouch(i, x, y, z, w, h, d, key), 3)
pm = lambda i, w, h, mat, key: (w, lambda x, y, z, g: pump(i, x, y, z, w, h, mat, key), 3)
jr = lambda i, q, h, s: (2 * q, lambda x, y, z, g: jar(i, x, y, z, q, h, s + int(g.integers(0, 5))), 3)


# ---------------------------------------------------------------- shelves
@module("shelf_drug")   # a chemist's
def shelf_drug(i):
    frame(i, "clinwhite", (.10, .46, .76, 1.04, 1.30, 1.54)); b = lambda *a: bx(i, *a)
    fill(i, 1, [(.10, [b(.26, .28, .18, "d_diaper"), b(.17, .24, .16, "d_milk")]), (.46, [b(.11, .19, .10, "d_mask"), tn(i, .055, .17, "d_milk"), b(.13, .12, .12, "d_gauze")]), (.76, [bt(i, .034, .15, "white", "d_multi", "white", neck=.7), bt(i, .032, .13, "white", "d_calc", "teal", neck=.7), b(.075, .14, .07, "d_vitc"), bt(i, .036, .17, "glass_brown", "d_iod", "white")]),
                (1.04, [b(.085, .12, .05, "d_cold"), b(.10, .07, .06, "d_pain"), b(.075, .13, .05, "d_stom"), b(.09, .11, .05, "d_eye")]), (1.30, [b(.12, .15, .03, "d_patch"), b(.05, .10, .04, "d_oil"), b(.085, .11, .05, "d_multi")]), (1.54, [b(.10, .13, .06, "d_cold"), b(.12, .10, .08, "d_gauze"), bt(i, .03, .12, "white", "d_vitc", "orange", neck=.7)])])


@module("shelf_clinic")   # a treatment room's or a cold store's: gloves, saline, needles, bins
def shelf_clinic(i):
    frame(i, "clinwhite", (.10, .48, .86, 1.20, 1.52), tags=False); b = lambda *a: bx(i, *a); bn = (.20, lambda x, y, z, g: (i.box(.19, .13, .26, ("teal", "blue", "clingrey")[int(g.integers(0, 3))], (x, y + .065, z - .14), bevel=.004, segs=1), i.box(.17, .012, .24, "inside", (x, y + .126, z - .14), bevel=0), face(i, "d_syr", .09, .05, (x, y + .07, z - .009))), 3)
    fill(i, 2, [(.10, [b(.30, .26, .26, "d_saline"), b(.24, .22, .24, "d_syr")]), (.48, [bt(i, .042, .22, "water", "d_saline", "blue", tall=.42), bt(i, .040, .19, "white", "d_alc", "red")]), (.86, [b(.24, .125, .12, "d_glove"), b(.19, .10, .10, "d_mask")]), (1.20, [bn]), (1.52, [b(.14, .13, .12, "d_gauze"), bt(i, .036, .16, "glass_brown", "d_iod", "white"), b(.12, .15, .08, "d_syr")])], gap=.16)


@module("shelf_herb")   # 百子櫃: a herbalist's chest of drawers, three names on each, jars of ginseng on top
def shelf_herb(i):
    N = ["當歸", "人參", "熟地", "白芍", "天麻", "黨參", "枸杞", "紅棗", "甘草", "桂枝", "茯苓", "陳皮", "麥冬", "杜仲", "八角", "山藥", "蓮子", "薄荷"]; i.box(1.22, 1.50, .34, "rosewood", (0, .75, -.01), bevel=.004, segs=1); i.box(1.26, .035, .40, "rosewood_d", (0, 1.515, 0), bevel=.006, segs=1); i.box(1.24, .08, .37, "rosewood_d", (0, .04, 0), bevel=.004, segs=1); g = np.random.default_rng(3)
    for r in range(7):
        for c in range(6):
            x, y = -.495 + c * .198, .20 + r * .196; o = .045 if g.random() < .07 else 0; i.box(.182, .180, .030, "walnut", (x, y, .165 + o), bevel=0 if FAR(i) else .003, segs=1); k = (r * 6 + c) % 9
            if o: i.box(.17, .012, .03, "inside", (x, y + .080, .148), bevel=0)
            i.sticker("herb_%d" % k, .145, .060, 120, lambda p, k=k: (p.fill((.93, .87, .72)), p.rect(2, 2, p.w - 4, p.h - 4, RED), p.rect(4, 4, p.w - 8, p.h - 8, (.93, .87, .72)), p.text(N[k * 2], p.w * .28, p.h * .5, 25, INK, font="SignBrush"), p.text(N[k * 2 + 1], p.w * .74, p.h * .5, 25, INK, font="SignBrush")), (x, y + .035, .181 + o), rough=.8)
            if not FAR(i): i.arc(.017, 0, 360, .0028, "brass", (x, y - .045, .188 + o), (12, 0, 0), 10, 4); i.cyl(.009, .008, "brass", (x, y - .028, .183 + o), (90, 0, 0), 8, 0)
    fill(i, 4, [(1.533, [(.15, lambda x, y, z, g: (i.lathe([(.062, 0), (.066, .01), (.066, .17), (.052, .20), (.052, .215)], "clear", (x, y, z - .10), seg=14), i.lathe([(.058, .215), (.058, .235), (.012, .245), (.018, .262), (0, .27)], "glass_green", (x, y, z - .10), seg=14), [i.rod((x + g.uniform(-.03, .03), y + .02, z - .10 + g.uniform(-.03, .03)), (x + g.uniform(-.04, .04), y + .15, z - .10 + g.uniform(-.04, .04)), .008, "wood_pale", 5, 0) for _ in range(5 if not FAR(i) else 0)]), 3), bx(i, .12, .20, .10, "t_gift")])], .12)


@module("shelf_tea")   # a tea house's: painted tins, packets, clay pots and cups
def shelf_tea(i):
    frame(i, "walnut", (.10, .52, .92, 1.26, 1.56), wood=True, tags=False); big = lambda q, h, key: (2 * q, lambda x, y, z, g: (i.lathe([(q * .97, 0), (q, .006), (q, h * .74), (q * .72, h * .84), (q * .70, h * .86)], (lin(L[key][3]), .35, 0, None), (x, y, z - q), seg=16, smooth=45), i.lathe([(q * .74, h * .85), (q * .74, h * .97), (q * .68, h), (0, h)], "brass", (x, y, z - q), seg=14), round_face(i, key, q + .001, h * .52, (x, y + h * .38, z - q), 120)), 2)
    pot = (.19, lambda x, y, z, g: (i.blob(.115, .085, .115, "clay_tea", (x, y + .046, z - .08), nu=14, nv=8), i.lathe([(.034, .082), (.034, .088), (.010, .096), (.012, .108), (0, .112)], "clay_tea", (x, y, z - .08), seg=10), i.tube([(x + .05, y + .035, z - .08), (x + .075, y + .055, z - .08), (x + .088, y + .080, z - .08)], .008, "clay_tea", 6), i.arc(.028, -80, 80, .005, "clay_tea", (x - .055, y + .048, z - .08), (0, 180, 0), 9, 5)), 2); cup = (.075, lambda x, y, z, g: i.lathe([(.018, 0), (.020, .006), (.034, .040), (.031, .040), (.017, .008), (0, .008)], ("porc_w", "celadon")[int(g.integers(0, 2))], (x, y, z - .05), seg=12), 4)
    fill(i, 5, [(.10, [big(.115, .36, "t_oolong"), big(.115, .36, "t_iron"), big(.115, .36, "t_high")]), (.52, [big(.080, .27, "t_black"), big(.080, .27, "t_pouch"), bx(i, .24, .26, .09, "t_gift")]), (.92, [pot, cup]), (1.26, [bx(i, .09, .17, .06, "t_oolong"), bx(i, .09, .17, .06, "t_black"), bx(i, .09, .17, .06, "t_high"), tn(i, .042, .14, "t_iron")]), (1.56, [pc(i, .12, .17, .05, "t_pouch"), bx(i, .16, .15, .10, "t_gift")])], gap=.06)


@module("shelf_drink")   # behind a drinks shop's counter: syrups, tapioca, cups in sleeves, shakers
def shelf_drink(i):
    frame(i, "stainless", (.10, .52, .92, 1.26, 1.56), tags=False, back=False); cups = (.095, lambda x, y, z, g: (i.lathe([(.032, 0), (.045, .34)], "clear", (x, y, z - .06), seg=12), [i.lathe([(.046, .05 + k * .05), (.047, .055 + k * .05)], "white", (x, y, z - .06), seg=12) for k in (0, 2, 4)[:3 if not FAR(i) else 0]]), 4); shk = (.10, lambda x, y, z, g: (i.lathe([(.038, 0), (.044, .13), (.040, .15), (.026, .19), (.026, .215), (0, .22)], "steel", (x, y, z - .06), seg=14)), 3)
    fill(i, 6, [(.10, [pc(i, .24, .34, .14, "t_mat"), bx(i, .28, .30, .24, "t_syr")]), (.52, [bt(i, .060, .30, "tea", "t_syr", "white", neck=.45), bt(i, .055, .28, "soup", "t_syr", "yellow", neck=.45)]), (.92, [cups]), (1.26, [shk, tn(i, .060, .19, "t_black"), jr(i, .06, .20, 1)]), (1.56, [cups, tn(i, .075, .16, "t_oolong")])], gap=.10)


@module("shelf_incense")   # joss paper, incense, candles, coils
def shelf_incense(i):
    frame(i, "wood", (.10, .46, .82, 1.16, 1.48), wood=True, tags=False)
    def joss(key, n): return (.215, lambda x, y, z, g: [(i.box(.205, .058, .20, (lin(L[key][3]), .9, 0, None), (x + g.uniform(-.004, .004), y + .030 + k * .061, z - .105), (0, g.uniform(-3, 3), 0), bevel=0), i.box(.012, .060, .204, "red", (x, y + .030 + k * .061, z - .105), bevel=0), face(i, key, .18, .052, (x, y + .030 + k * .061, z - .003 + .0025))) for k in range(n)] + [face(i, key, .18, .18, (x, y + n * .061 + .0005, z - .105), (-90, 0, 0))], 2)
    stick = lambda key: (.068, lambda x, y, z, g: [pack(i, x, y + k * .047, z, .064, .045, .30, key) for k in range(int(g.integers(3, 6)))], 3); candle = (.085, lambda x, y, z, g: (i.lathe([(.026, 0), (.030, .01), (.034, .20), (.030, .21), (0, .205)], "vermil", (x, y, z - .05), seg=12), i.rod((x, y + .20, z - .05), (x, y + .225, z - .05), .002, "black", 4, 0), round_face(i, "i_candle", .0335, .10, (x, y + .11, z - .05), 120)), 4); coil = (.19, lambda x, y, z, g: pack(i, x, y, z, .185, .185, .05, "i_coil"), 3)
    fill(i, 7, [(.10, [joss("i_gold", 5), joss("i_silver", 4)]), (.46, [joss("i_gold2", 4), joss("i_gold", 4)]), (.82, [stick("i_stick"), stick("i_stick2")]), (1.16, [candle, coil]), (1.48, [bx(i, .15, .08, .10, "i_money"), stick("i_stick"), candle])], gap=.06)


@module("shelf_grocery")   # a corner shop's foods: noodles, tins, sauces, jars of sweets on top
def shelf_grocery(i):
    frame(i, "acwhite", (.10, .50, .84, 1.16, 1.46)); fill(i, 8, [(.10, [bt(i, .055, .31, "oil_y", "g_oil", "yellow", neck=.40), pc(i, .20, .30, .10, "g_rice"), pc(i, .13, .20, .07, "g_sugar"), pc(i, .14, .22, .08, "g_flour")]), (.50, [bt(i, .036, .27, "soy", "g_soy", "red"), bt(i, .036, .27, "glass_green", "g_vin", "white"), bt(i, .036, .28, "water", "g_wine", "red"), bt(i, .030, .22, "soy", "g_sesame", "gold")]),
        (.84, [tn(i, .036, .105, "g_corn"), tn(i, .042, .060, "g_tuna"), tn(i, .040, .110, "g_pine"), tn(i, .036, .100, "g_bean"), tn(i, .036, .085, "g_milk"), tn(i, .045, .040, "g_eel")]), (1.16, [pc(i, .125, .165, .06, "g_noodle"), pc(i, .125, .165, .06, "g_noodle2"), pc(i, .13, .19, .06, "g_shrimp"), bx(i, .12, .17, .05, "g_cracker")]), (1.46, [jr(i, .060, .19, 0), jr(i, .060, .19, 2), bx(i, .11, .15, .05, "g_pudding"), pc(i, .11, .17, .04, "g_seaweed")])], gap=.12)


@module("shelf_daily")   # a corner shop's things for the house: tissue, washing powder, shampoo, mosquito coils
def shelf_daily(i):
    frame(i, "acwhite", (.10, .50, .86, 1.18, 1.48)); fill(i, 9, [(.10, [bx(i, .24, .30, .13, "g_soap"), bx(i, .26, .28, .20, "g_tissue")]), (.50, [bt(i, .044, .26, "dish_g", "g_dish", "white", neck=.45), pm(i, .095, .24, "teal", "g_sham"), pm(i, .095, .24, "pink", "g_sham")]), (.86, [bx(i, .22, .11, .12, "g_tissue"), bx(i, .15, .15, .05, "g_moz")]), (1.18, [bx(i, .20, .045, .04, "g_paste"), pm(i, .080, .19, "white", "g_sham"), bx(i, .08, .11, .02, "g_batt")]), (1.48, [bx(i, .24, .12, .12, "g_tissue"), bx(i, .15, .15, .05, "g_moz")])], gap=.12)


@module("shelf_fire")   # a fireworks seller's
def shelf_fire(i):
    frame(i, "wood_pale", (.10, .50, .86, 1.20, 1.50), wood=True, tags=False); g0 = np.random.default_rng(10); rock = (.16, lambda x, y, z, g: ([(i.rod((x + u, y, z - .06 + v), (x + u * 1.1, y + .28, z - .06 + v), .0022, "bamboo", 4, 0), i.cyl(.009, .075, ("red", "blue", "green", "gold")[int(g.integers(0, 4))], (x + u, y + .235, z - .052 + v), seg=7, bevel=0)) for u, v in ((g.uniform(-.06, .06), g.uniform(-.05, .04)) for _ in range(14 if not FAR(i) else 4))], i.lathe([(.070, 0), (.075, .12)], "red", (x, y, z - .06), seg=12), i.lathe([(.073, .005), (.073, .10)], "inside", (x, y, z - .06), seg=12)), 1)
    fill(i, 10, [(.10, [bx(i, .26, .28, .22, "f_cake"), bx(i, .22, .24, .20, "f_bang")]), (.50, [rock, bx(i, .20, .26, .08, "f_rock")]), (.86, [bx(i, .10, .25, .03, "f_wand"), bx(i, .16, .10, .12, "f_spin"), bx(i, .18, .20, .16, "f_cake")]), (1.20, [bx(i, .12, .09, .08, "f_drop"), bx(i, .10, .22, .03, "f_wand"), bx(i, .15, .12, .10, "f_bang")]), (1.50, [bx(i, .22, .20, .20, "f_cake"), bx(i, .24, .16, .14, "f_rock")])], gap=.08)


@module("shelf_clothes")   # folded shirts and trousers, shoe boxes, hats
def shelf_clothes(i):
    frame(i, "wood_pale", (.10, .48, .86, 1.22, 1.54), wood=True, tags=False); A = ("cloth_white", "cloth_grey", "cloth_navy", "cloth_olive", "cloth_red", "mint", "baize"); sh = lambda n, w=.27: (w, lambda x, y, z, g: folded(i, x, y, z, w - .02, .29, int(g.integers(max(n - 3, 1), n + 1)), A, int(g.integers(1, 999))), 1); je = (.25, lambda x, y, z, g: folded(i, x, y, z, .23, .30, int(g.integers(4, 7)), ("denim", "denim", "cloth_navy", "canvas_d"), int(g.integers(1, 999))), 1)
    hat = (.24, lambda x, y, z, g: (i.lathe([(.115, 0), (.085, .012), (.078, .035), (.060, .080), (0, .092)], ("cloth_navy", "canvas_d", "cloth_red")[int(g.integers(0, 3))], (x, y, z - .12), seg=16), i.blob(.13, .012, .11, "cloth_navy", (x, y + .010, z - .02), nu=10, nv=4)), 2)
    fill(i, 11, [(.10, [(.31, lambda x, y, z, g: [pack(i, x, y + k * .112, z, .30, .108, .20, ("c_shoe", "c_shoe2")[int(g.integers(0, 2))]) for k in range(3)], 2)]), (.48, [je]), (.86, [sh(8)]), (1.22, [sh(7), bx(i, .11, .17, .03, "c_sock")]), (1.54, [hat, sh(5)])], gap=.05)


@module("shelf_bowls")   # an eating place's: bowls, plates, pots, chopsticks, rice
def shelf_bowls(i):
    frame(i, "stainless", (.10, .56, .92, 1.24, 1.54), back=False, tags=False); pt = lambda q, h: (2 * q + .02, lambda x, y, z, g: (i.lathe([(q * .96, 0), (q, .012), (q, h), (q * 1.04, h + .004), (q * 1.04, h + .010), (q * .97, h + .012), (0, h + .04)], "steel", (x, y, z - q), seg=16, smooth=45), i.cyl(.012, .022, "black", (x, y + h + .045, z - q), seg=8, bevel=0), [i.arc(.026, -90, 90, .005, "steel", (x + s * q, y + h * .72, z - q), (90, 0 if s > 0 else 180, 0), 7, 5) for s in (-1, 1)]), 1); bw = lambda q, n, m="white": (2 * q + .012, lambda x, y, z, g: bowls(i, x, y, z, q, int(g.integers(max(n - 4, 2), n + 1)) if not FAR(i) else 3, m), 3)
    pl = (.25, lambda x, y, z, g: [i.lathe([(.112, .011), (.120, .018)] if 0 < k < 9 else [(.05, 0), (.118, .014), (.120, .018), (.112, .017), (.05, .006), (0, .006)], "porc_w", (x, y + k * .009, z - .12), seg=16) for k in range(0 if not FAR(i) else 8, 10)], 2)
    fill(i, 12, [(.10, [(.34, lambda x, y, z, g: (i.blob(.33, .40, .24, "rice_w" if "rice_w" in M else "white", (x, y + .19, z - .12), p=3.4, rough=.010, nu=14, nv=8), face(i, "k_rice", .20, .22, (x, y + .20, z + .004))), 1), pt(.15, .26)]), (.56, [pt(.12, .17), pt(.10, .20)]), (.92, [bw(.075, 9), bw(.062, 10), bw(.075, 8, "melamine")]), (1.24, [pl, bw(.075, 8, "vermil")]), (1.54, [bx(i, .20, .12, .20, "k_chop"), pc(i, .13, .19, .06, "k_msg"), bt(i, .036, .26, "soy", "g_soy", "red")])], gap=.06)


@module("shelf_store")   # a storeroom's: cartons, water, a coil of rope
def shelf_store(i):
    frame(i, "deskgrey", (.10, .66, 1.20), high=1.8, back=False, tags=False); ct = lambda w, h, d, key: (w, lambda x, y, z, g: (pack(i, x, y, z, w - .012, h, d, key, g.uniform(-4, 4), .9), i.box(w - .010, .002, .05, "tape_yellow", (x, y + h + .001, z - d / 2), bevel=0)), 2)
    fill(i, 13, [(.10, [ct(.40, .36, .32, "s_box2"), ct(.34, .44, .30, "s_box3")]), (.66, [ct(.38, .32, .30, "s_box"), ct(.30, .38, .30, "s_box4"), ct(.24, .20, .26, "s_box3")]), (1.20, [ct(.34, .30, .30, "s_box4"), ct(.42, .24, .30, "s_box"), ct(.28, .40, .28, "s_box2")])], gap=.10)


@module("shelf_tools")   # a hardware shop's: paint, screws in their boxes, tools on a board above
def shelf_tools(i):
    frame(i, "deskgrey", (.08, .42, .72, 1.00), high=1.02, deep=.40); i.box(1.22, .86, .018, "ply", (0, 1.46, -.185), bevel=0); g = np.random.default_rng(8); Z = -.172
    if not FAR(i): i.sticker("shop_pegs", 1.20, .84, 512, lambda p: (p.fill((.80, .66, .44)), [p.disc(x, y, 1.6, (.30, .22, .13)) for x in range(8, p.w, 16) for y in range(8, p.h, 16)]), (0, 1.46, -.1755), rough=.8)
    can = lambda key: (.18, lambda x, y, z, g: (i.lathe([(.080, 0), (.084, .004), (.084, .196), (.086, .200), (.080, .204), (.074, .198), (0, .198)], "alu", (x, y, z - .086), seg=16, smooth=45), round_face(i, key, .0848, .165, (x, y + .10, z - .086), 178), i.arc(.075, 0, 180, .0022, "steel", (x, y + .15, z - .086), (0, 0, 0), 9, 4) if not FAR(i) else None), 3)
    fill(i, 14, [(.08, [can("h_white"), can("h_red"), can("h_blue"), can("h_green")]), (.42, [bx(i, .13, .10, .26, "h_screw"), bx(i, .13, .10, .26, "h_screw2"), bx(i, .11, .16, .12, "h_lock")]), (.72, [bx(i, .10, .17, .10, "h_bulb"), bt(i, .028, .21, "white", "h_sili", "teal", neck=.3, tall=.55), tn(i, .033, .20, "h_oil"), tn(i, .040, .09, "h_glue")])], z=.185, gap=.10)
    hd = lambda x, y, L_, m="wood": i.rod((x, y, Z + .018), (x, y - L_, Z + .018), .012, m, 8, .002)
    for k in range(4): x = -.54 + k * .115; hd(x, 1.80, .27, ("wood", "orange", "wood", "blue")[k]); i.box(.095, .030, .028, "steel_dark", (x, 1.80, Z + .018), bevel=.004, segs=1); i.box(.035, .010, .024, "steel_dark", (x - .055, 1.800, Z + .018), (0, 0, 14), .002, 1)
    for k in range(6): x = -.05 + k * .062; L_ = .13 + .022 * k; y = 1.82; i.box(.016, L_, .005, "chrome", (x, y - L_ / 2 - .02, Z + .008), bevel=0); [i.arc(.014 + .0015 * k, 40, 320, .004, "chrome", (x, y - .012 if s else y - L_ - .028, Z + .008), (0, 0, 90 if s else -90), 9, 4) for s in (0, 1)]                      # spanners
    for k in range(3): x = .40 + k * .075; [i.tube([(x + s * .004, 1.80, Z + .012), (x + s * .010, 1.755, Z + .012), (x + s * .022, 1.70, Z + .012), (x + s * .016, 1.62, Z + .012)], .008, ("red", "blue", "yellow")[k], 6) for s in (-1, 1)]; i.box(.018, .045, .012, "steel_dark", (x, 1.82, Z + .012), bevel=.003, segs=1)      # pliers
    for k in range(7): x = -.55 + k * .052; hd(x, 1.44, .085, ("red", "yellow", "black")[k % 3]); i.rod((x, 1.36, Z + .018), (x, 1.25, Z + .018), .0032, "chrome", 5, 0)                                                                 # screwdrivers
    i.slab([(-.19, 0), (.17, -.020), (.17, -.055), (-.19, -.115)], .002, "blade", "z", (.02, 1.45, Z + .010), bevel=0); i.slab([(0, 0), (.10, -.02), (.11, -.13), (.02, -.12), (.015, -.05)], .022, "orange", "z", (.18, 1.46, Z + .012), bevel=.003)                 # a saw
    [i.arc(.055 - .004 * (k % 2), 0, 360, .013, ("orange", "green_hose", "black")[k], (.36 + k * .085, 1.36 - .03 * (k % 2), Z + .022), (0, 0, 0), 18, 6) for k in range(3)]; [i.lathe([(.022, -.012), (.034, -.012), (.034, .012), (.022, .012)], m, (x, 1.20, Z + .014), (90, 0, 0), 14) for x, m in ((.32, "tape_black"), (.40, "tape_yellow"), (.48, "tape_blue"), (.56, "red"))]


# ---------------------------------------------------------------- counters
def counter(i, seed, inside, wood="wood_dark", shelf="wood"):
    """A glazed counter, seen into from the front: a plinth, thin posts, two boards of goods, a thick glass top on which things stand (at y .965)."""
    i.box(1.8, .10, .54, wood, (0, .05, 0), bevel=.003, segs=1); i.box(1.80, .022, .56, "glass_st" if "glass_st" in M else "clear", (0, .954, 0), bevel=.004, segs=1); [i.box(.022, .85, .022, "alu", (sx * .888, .52, sz * .262), bevel=0) for sx in (-1, 1) for sz in (-1, 1)]; [i.box(1.78, .018, .022, "alu", (0, y, .266), bevel=0) for y in (.112, .935)]; [i.box(1.76, .012, .48, shelf, (0, y, -.01), bevel=0) for y in (.36, .65)]; i.box(1.76, .84, .012, wood, (0, .52, -.262), bevel=0); [i.box(.010, .84, .52, wood, (s * .885, .52, 0), bevel=0) for s in (-1, 1)]
    fill(i, seed, [(.10, inside[0]), (.366, inside[1]), (.656, inside[2])], z=.215, x0=-.86, x1=.86, gap=.10)
def till(i, x, ry=180): i.at(x, .965, -.02, 0, ry, 0); i.box(.36, .10, .34, "deskgrey", (0, .05, 0), bevel=.006, segs=1); i.box(.32, .05, .20, "black", (0, .125, .04), (-14, 0, 0), .006, 1); [i.box(.018, .010, .016, "white" if (a + b) % 5 else "red", (-.11 + a * .026, .152 + b * .005, .10 - b * .026), (-14, 0, 0), 0) for a in range(9) for b in range(5)] if not FAR(i) else None; i.box(.20, .11, .02, "black", (.04, .235, -.10), (-12, 0, 0), .006, 1); i.sticker("till_face", .17, .05, 110, lambda p: (p.fill((.05, .12, .09)), p.text("0.00", 74, 17, 25, (.35, 1, .60))), (.04, .240, -.086), (-12, 0, 0), .3); i.rod((.04, .10, -.11), (.04, .20, -.11), .012, "black", 7, 0); i.at()
def scale(i, x): i.at(x, .965, .02); i.box(.26, .10, .24, "acwhite", (0, .05, 0), bevel=.012, segs=1); i.box(.28, .012, .24, "steel", (0, .135, 0), bevel=.003, segs=1); i.cyl(.02, .03, "steel", (0, .115, 0), seg=8, bevel=0); i.round("scale_dial", .042, 90, lambda p: (p.fill(W), p.disc(45, 45, 43, K), p.disc(45, 45, 39, W), [p.line([(45 + math.cos(a) * 30, 45 + math.sin(a) * 30), (45 + math.cos(a) * 36, 45 + math.sin(a) * 36)], K, 2) for a in np.arange(0, 6.2, .39)], p.line([(45, 45), (62, 26)], RED, 3)), (0, .055, .1215), (0, 0, 0)); i.at()


@module("counter_glass")   # a shop's counter: small things, the till
def counter_glass(i): b = lambda *a: bx(i, *a); counter(i, 31, ([b(.20, .14, .16, "g_tissue"), b(.18, .16, .16, "h_bulb")], [b(.12, .14, .08, "g_batt"), b(.10, .12, .08, "g_paste"), b(.09, .13, .06, "g_pudding")], [b(.08, .11, .05, "g_batt"), b(.10, .08, .08, "c_sock"), b(.09, .12, .05, "h_lock")])); till(i, .45); jar(i, -.55, .965, .10, .062, .19, 0); jar(i, -.40, .965, .11, .062, .19, 2); i.box(.22, .012, .30, "paper", (-.02, .972, .04), (0, 8, 0), 0)
@module("counter_drug")
def counter_drug(i): b = lambda *a: bx(i, *a); counter(i, 32, ([b(.20, .22, .16, "d_milk"), b(.22, .20, .16, "d_diaper")], [bt(i, .034, .15, "white", "d_multi", "white", neck=.7), b(.075, .14, .07, "d_vitc"), b(.10, .12, .06, "d_calc")], [b(.085, .12, .05, "d_cold"), b(.10, .07, .06, "d_pain"), b(.05, .10, .04, "d_oil"), b(.12, .15, .03, "d_patch")]), "clinwhite", "clinwhite"); till(i, .50); pack(i, -.62, .965, .14, .19, .10, .10, "d_mask", 8); bottle(i, -.36, .965, .16, .036, .19, "white", "d_alc", "blue"); [bottle(i, -.16 + k * .075, .965, .12 + .02 * (k % 2), .030, .12, "glass_brown", "d_iod", "white") for k in range(3)]
@module("counter_tea")
def counter_tea(i):
    b = lambda *a: bx(i, *a); counter(i, 33, ([b(.24, .20, .12, "t_gift"), tn(i, .075, .22, "t_iron")], [tn(i, .060, .20, "t_oolong"), tn(i, .060, .20, "t_black"), b(.10, .18, .07, "t_high")], [b(.09, .17, .06, "t_oolong"), b(.09, .17, .06, "t_black"), tn(i, .042, .14, "t_pouch")]), "rosewood", "walnut"); scale(i, .55); i.box(.46, .035, .28, "bamboo", (-.34, .985, .04), bevel=.004, segs=1); i.blob(.115, .085, .115, "clay_tea", (-.44, 1.048, .02), nu=14, nv=8); i.lathe([(.034, .082), (.034, .088), (.010, .096), (.012, .108), (0, .112)], "clay_tea", (-.44, 1.003, .02), seg=10); i.tube([(-.39, 1.04, .02), (-.365, 1.06, .02), (-.352, 1.085, .02)], .008, "clay_tea", 6); i.arc(.028, -80, 80, .005, "clay_tea", (-.495, 1.05, .02), (0, 180, 0), 9, 5); [i.lathe([(.018, 0), (.020, .006), (.034, .040), (.031, .040), (.017, .008), (0, .008)], "porc_w", (-.30 + .075 * (k % 2), 1.003, -.03 + .08 * (k // 2)), seg=12) for k in range(4)]; tin(i, .10, .965, .12, .060, .20, "t_high"); tin(i, .24, .965, .12, .060, .20, "t_iron")
@module("counter_shrine")
def counter_shrine(i): b = lambda *a: bx(i, *a); counter(i, 34, ([b(.20, .18, .18, "i_gold"), b(.20, .18, .18, "i_silver")], [b(.064, .20, .10, "i_stick"), b(.064, .20, .10, "i_stick2"), b(.18, .18, .05, "i_coil")], [b(.15, .08, .10, "i_money"), b(.09, .16, .06, "i_candle"), b(.064, .18, .06, "i_stick")]), "rosewood_d", "wood"); till(i, .58); [i.lathe([(.026, 0), (.030, .01), (.034, .20), (.030, .21), (0, .205)], "vermil", (-.62 + k * .09, .965, .08), seg=12) for k in range(3)]; [pack(i, -.16, .965 + k * .062, .16, .205, .058, .20, "i_gold2", 2 * k) for k in range(3)]
@module("counter_fire")
def counter_fire(i): b = lambda *a: bx(i, *a); counter(i, 35, ([b(.22, .20, .18, "f_cake"), b(.20, .22, .10, "f_rock")], [b(.10, .22, .03, "f_wand"), b(.16, .10, .12, "f_spin"), b(.15, .12, .10, "f_bang")], [b(.12, .09, .08, "f_drop"), b(.16, .10, .12, "f_spin")])); till(i, .50); pack(i, -.55, .965, .14, .22, .24, .18, "f_cake", 10); pack(i, -.22, .965, .15, .16, .10, .12, "f_bang", -6)
@module("counter_hard")
def counter_hard(i): b = lambda *a: bx(i, *a); counter(i, 36, ([b(.13, .10, .20, "h_screw"), b(.13, .10, .20, "h_screw2"), b(.18, .20, .16, "h_bulb")], [b(.11, .16, .12, "h_lock"), tn(i, .033, .20, "h_oil"), b(.10, .17, .10, "h_bulb")], [tn(i, .040, .09, "h_glue"), b(.13, .10, .16, "h_screw"), b(.08, .11, .02, "g_batt")]), "deskgrey", "deskgrey"); till(i, .55); [i.lathe([(.022, -.012), (.034, -.012), (.034, .012), (.022, .012)], m, (-.60 + k * .012, .979 + k * .026, .06), seg=14) for k, m in enumerate(("tape_black", "tape_yellow", "red", "tape_blue"))]; i.box(.30, .16, .012, "ply", (-.24, 1.055, -.10), (-10, 0, 0), 0); [i.arc(.009, 0, 360, .003, "brass", (-.36 + (k % 8) * .034, 1.10 - (k // 8) * .055, -.092), (0, 0, 0), 8, 4) for k in range(16 if not FAR(i) else 0)]; [i.box(.007, .028, .002, "brass" if k % 3 else "steel", (-.36 + (k % 8) * .034, 1.078 - (k // 8) * .055, -.090), bevel=0) for k in range(16 if not FAR(i) else 0)]
@module("counter_clothes")
def counter_clothes(i): A = ("cloth_white", "cloth_navy", "cloth_red", "mint", "cloth_grey"); sh = (.27, lambda x, y, z, g: folded(i, x, y, z, .25, .30, int(g.integers(3, 6)), A, int(g.integers(1, 999))), 1); counter(i, 37, ([sh], [sh, bx(i, .11, .17, .03, "c_sock")], [bx(i, .11, .17, .03, "c_sock"), sh]), "wood_pale", "wood_pale"); till(i, .52); folded(i, -.50, .965, .14, .26, .30, 4, A, 77); i.lathe([(.075, 0), (.070, .02), (.014, .03), (.012, .42), (.030, .43), (0, .44)], "brass", (-.10, .965, 0), seg=12)


@module("oxygen_bottle")   # a small bottle of oxygen on its trolley, 1.25 m
def oxygen_bottle(i):
    i.lathe([(.100, .045), (.108, .055), (.108, .86), (.098, .92), (.060, .97), (.032, .99), (.032, 1.03)], "bottle_o2", (0, 0, 0), seg=20, smooth=60); i.lathe([(.109, .70), (.109, .78)], "white", seg=20); i.wrap("o2_label", .1095, .20, 150, lambda p: (p.fill(W), p.rect(0, 0, p.w, p.h * .26, (.05, .40, .20)), p.text("氧氣", p.w / 2, p.h * .54, 40, (.05, .35, .18)), p.text("OXYGEN", p.w / 2, p.h * .84, 17, (.05, .35, .18))), (0, .44, 0), (0, 0, 0), -52, 52, .5)
    i.box(.05, .06, .05, "brass", (0, 1.06, 0), bevel=.004, segs=1); i.lathe([(.030, 0), (.034, .006), (.034, .016), (0, .020)], "green", (0, 1.095, 0), seg=12); i.rod((0, 1.06, .02), (0, 1.06, .09), .012, "brass", 8, 0); i.round("o2_dial", .030, 70, lambda p: (p.fill(W), p.disc(35, 35, 34, K), p.disc(35, 35, 30, W), p.line([(35, 35), (18, 22)], RED, 3), [p.disc(35 + math.cos(a) * 24, 35 + math.sin(a) * 24, 2, K) for a in np.arange(2.4, 7.1, .5)]), (.055, 1.085, .075), (0, 0, 0)); i.cyl(.032, .02, "brass", (.055, 1.085, .063), (90, 0, 0), 14, .001); i.rod((0, 1.06, .06), (.055, 1.085, .06), .006, "brass", 6, 0); i.tube([(0, 1.04, .09), (.02, .98, .13), (.10, .70, .15), (.13, .40, .13), (.06, .34, .13)], .004, "clear", 5)
    [i.tube([(s * .13, .03, -.10), (s * .13, .50, -.13), (s * .11, 1.05, -.16), (s * .06, 1.13, -.17)], .009, "steel", 7) for s in (-1, 1)]; i.rod((-.06, 1.13, -.17), (.06, 1.13, -.17), .011, "rubber", 8, 0); i.box(.27, .012, .27, "steel", (0, .036, 0), bevel=0); [i.arc(.112, -170, -10, .005, "steel", (0, y, 0), (90, 180, 0), 11, 5) for y in (.30, .72)]; [i.cyl(.055, .025, "tyre", (s * .15, .056, -.11), (0, 0, 90), 14, .003) for s in (-1, 1)]; i.rod((-.15, .056, -.11), (.15, .056, -.11), .007, "steel", 6, 0)
