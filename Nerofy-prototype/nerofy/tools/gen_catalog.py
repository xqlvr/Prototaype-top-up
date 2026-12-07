#!/usr/bin/env python3
"""Membuat assets/catalog.json + gambar placeholder orisinal assets/games/<id>.png.
Ganti gambar dengan file bernama sama untuk memakai artwork sendiri."""
import json, os, re, colorsys
from PIL import Image, ImageDraw, ImageFont
os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
os.makedirs('assets/games', exist_ok=True)
CATN = {'M': 'MOBA', 'B': 'Battle Royale', 'F': 'FPS', 'R': 'RPG', 'S': 'Strategi', 'C': 'Kasual',
        'K': 'Kartu & Board', 'X': 'Olahraga & Balap', 'V': 'Voucher'}
DEF_CUR = {'M': 'Diamonds', 'B': 'Diamonds', 'F': 'Credits', 'R': 'Gems', 'S': 'Gems', 'C': 'Coins', 'K': 'Chips', 'X': 'Coins'}
DEF_PASS = {'M': ['Weekly Pass', 'Monthly Pass', 'Battle Pass'], 'B': ['Membership Mingguan', 'Membership Bulanan', 'Battle Pass'],
            'F': ['Battle Pass', 'Battle Pass Premium+'], 'R': ['Monthly Card', 'Battle Pass', 'Growth Fund'],
            'S': ['Gold Pass', 'Starter Pack', 'Season Pass'], 'C': ['Starter Pack', 'VIP Mingguan'],
            'K': ['Starter Pack', 'VIP Bulanan'], 'X': ['Starter Pack', 'Season Pass'], 'V': []}
PASSBASE = {'Weekly Pass': 28000, 'Monthly Pass': 150000, 'Battle Pass': 149000, 'Membership Mingguan': 30000,
            'Membership Bulanan': 150000, 'Battle Pass Premium+': 249000, 'Monthly Card': 79000, 'Growth Fund': 199000,
            'Gold Pass': 79000, 'Starter Pack': 15000, 'Season Pass': 119000, 'VIP Mingguan': 25000, 'VIP Bulanan': 99000,
            'Express Supply Pass': 79000, 'Nameless Honor': 149000, 'Inter-Knot Membership': 79000, 'Lunar Subscription': 79000,
            'Brawl Pass': 79000, 'Brawl Pass Plus': 119000, 'Pass Royale': 79000}
FIRST_CATS = {'M', 'B', 'F', 'R'}
SRV = {'Mobile Legends', 'Genshin Impact', 'Honkai: Star Rail', 'Zenless Zone Zero', 'Magic Chess Go Go', 'Ragnarok M Eternal Love',
       'Ragnarok X Next Generation', 'Lineage 2M', 'Black Desert Mobile', 'Honkai Impact 3rd', 'Wuthering Waves', 'Tower of Fantasy'}
NAMEID = {'Roblox', 'Minecraft', 'Fortnite', 'Brawlhalla', 'Among Us'}
POP = {'Mobile Legends', 'Free Fire', 'PUBG Mobile', 'Genshin Impact', 'Honor of Kings', 'Valorant', 'Call of Duty Mobile',
       'Honkai: Star Rail', 'Roblox', 'Clash of Clans', 'Brawl Stars', 'Zenless Zone Zero', 'Delta Force', 'eFootball', 'Google Play Gift Card'}

def num(q): return f"{q:,}".replace(',', '.')
def T(rows, cur): return [(f"{num(q)} {cur}", p) for q, p in rows]
def F(rows, cur): return [(f"{num(q)} + {num(q)} Bonus {cur}", p) for q, p in rows]
H = {
 'Mobile Legends': ('Diamonds', T([(5,1500),(12,3500),(19,5500),(28,8000),(44,12500),(59,16500),(85,23500),(170,46500),(240,65000),(296,80000),(408,110000),(568,150000),(875,225000),(2010,520000),(4830,1230000)],'Diamonds'),
   F([(50,14000),(150,40000),(250,66000),(500,130000)],'Diamonds'),
   [('Weekly Diamond Pass',28000),('Twilight Pass',150000),('Starlight Member',150000),('Starlight Member Plus',295000)]),
 'Free Fire': ('Diamonds', T([(5,1000),(12,2000),(50,7000),(70,10000),(140,20000),(355,50000),(720,100000),(1450,200000),(2180,300000),(3640,500000),(7290,1000000)],'Diamonds'),
   F([(70,10000),(140,20000),(355,50000),(720,100000)],'Diamonds'),
   [('Membership Mingguan',30000),('Membership Bulanan',150000),('Level Up Pass',15000),('Booyah Pass',150000)]),
 'PUBG Mobile': ('UC', T([(60,15000),(120,30000),(325,75000),(660,150000),(1800,400000),(3850,800000),(8100,1600000)],'UC'),
   F([(60,15000),(300,75000),(600,150000)],'UC'),
   [('Elite Pass',150000),('Elite Pass Plus',450000),('Prime',15000),('Prime Plus',75000)]),
 'Genshin Impact': ('Genesis Crystals', T([(60,16000),(300,79000),(980,249000),(1980,479000),(3280,799000),(6480,1599000)],'Genesis Crystals'),
   F([(60,16000),(300,79000),(980,249000),(1980,479000),(3280,799000),(6480,1599000)],'Crystals'),
   [('Blessing of the Welkin Moon',79000),('Gnostic Hymn',149000),('Gnostic Chorus',459000)]),
 'Honor of Kings': ('Tokens', T([(16,3000),(80,15000),(240,45000),(400,75000),(560,105000),(830,155000),(1245,230000),(2508,460000),(4180,750000)],'Tokens'),
   F([(80,15000),(240,45000),(400,75000)],'Tokens'),
   [('Weekly Card',15000),('Monthly Card',60000),('Growth Pass',75000)]),
 'Valorant': ('VP', T([(125,15000),(420,50000),(700,80000),(1375,150000),(2400,250000),(4000,400000),(8150,800000)],'VP'), [],
   [('Battle Pass Premium',140000),('Battle Pass Bundle',250000)]),
}
RAW = """Mobile Legends|M
Honor of Kings|M|Tokens
Arena of Valor|M|Vouchers
Wild Rift|M|Wild Cores
Pokemon UNITE|M|Aeos Gems
Magic Chess Go Go|M|Diamonds
Mobile Legends Adventure|M|Diamonds
Heroes Evolved|M|Gems
Onmyoji Arena|M|Jade
Auto Chess|M|Gems
Super Mecha Champions|M|Crystals
Vainglory|M|ICE
Free Fire|B|Diamonds
Free Fire MAX|B|Diamonds
PUBG Mobile|B|UC
PUBG Mobile Lite|B|BP
PUBG New State|B|NC
Farlight 84|B|Diamonds
Blood Strike|B|Gold
Rules of Survival|B|Diamonds
Knives Out|B|Gold
Cyber Hunter|B|Diamonds
Fortnite|B|V-Bucks
Apex Legends Mobile|B|Syndicate Gold
Sausage Man|B|Candy
Hyper Front|B|Gold
Standoff 2|B|Gold
Bullet Echo|B|Gold
Critical Ops|B|Credits
Pixel Gun 3D|B|Gems
Valorant|F|VP
Call of Duty Mobile|F|CP|Battle Pass,Battle Pass Premium+
Delta Force|F|Delta Coins
Point Blank|F|PB Cash
Arena Breakout|F|Bonds
Rainbow Six Mobile|F|R6 Credits
Warface|F|Kredit
CrossFire Mobile|F|Diamonds
Special Force 2|F|Cash
Modern Combat 5|F|Gold
Modern Strike Online|F|Gold
Gunship Battle|F|Gold
Dead Trigger 2|F|Gold
Genshin Impact|R|Genesis Crystals
Honkai: Star Rail|R|Oneiric Shard|Express Supply Pass,Nameless Honor
Zenless Zone Zero|R|Monochrome|Inter-Knot Membership,Battle Pass
Honkai Impact 3rd|R|Crystals
Wuthering Waves|R|Lunite|Lunar Subscription,Battle Pass
Tower of Fantasy|R|Tanium
Ragnarok M Eternal Love|R|Mystic Coins
Ragnarok X Next Generation|R|Gems
Ragnarok Origin|R|Diamonds
Ragnarok Online|R|Cash
Lineage 2M|R|Diamonds
Lineage W|R|Diamonds
Black Desert Mobile|R|Pearls
Blade & Soul Revolution|R|Gems
Seven Knights|R|Rubies
Seven Knights 2|R|Rubies
Epic Seven|R|Skystones
Fate/Grand Order|R|Saint Quartz
Blue Archive|R|Pyroxene
Arknights|R|Orundum
Azur Lane|R|Gems
Girls Frontline|R|Gems
Punishing Gray Raven|R|Black Cards
Reverse 1999|R|Clear Drops
Dragon Nest M|R|Diamonds
AFK Arena|R|Diamonds
AFK Journey|R|Diamonds
Raid Shadow Legends|R|Gems
Diablo Immortal|R|Eternal Orbs
Cookie Run Kingdom|R|Crystals
Cookie Run Ovenbreak|R|Crystals
Black Clover M|R|Gems
One Punch Man World|R|Diamonds
Dragon Ball Legends|R|Chrono Crystals
Dokkan Battle|R|Dragon Stones
Bleach Brave Souls|R|Spirit Orbs
Seven Deadly Sins Grand Cross|R|Rubies
Saint Seiya Awakening|R|Diamonds
Goddess of Victory Nikke|R|Gems
Solo Leveling Arise|R|Diamonds
Persona 5 The Phantom X|R|Meta Jewels
Mir4|R|Dark Steel
Night Crows|R|Diamonds
Brown Dust 2|R|Gems
Limbus Company|R|Lunacy
Counter Side|R|Gems
Sword of Convallaria|R|Gems
LifeAfter|R|Gems
Undawn|R|Gems
Echocalypse|R|Gems
Girls Frontline 2 Exilium|R|Gems
Etheria Restart|R|Gems
Dragon Raja|R|Gems
Odin Valhalla Rising|R|Diamonds
Final Fantasy VII Ever Crisis|R|Mythril
Final Fantasy Brave Exvius|R|Lapis
Pokemon Masters EX|R|Gems
Monster Hunter Now|R|Gems
Pokemon GO|R|PokeCoins
Harry Potter Magic Awakened|R|Gems
Clash of Clans|S|Gems|Gold Pass
Clash Royale|S|Gems|Pass Royale
Brawl Stars|S|Gems|Brawl Pass,Brawl Pass Plus
Rise of Kingdoms|S|Gems
Lords Mobile|S|Gems
State of Survival|S|Gems
Whiteout Survival|S|Gems
Last War Survival|S|Diamonds
Evony|S|Gold
Mobile Strike|S|Gold
Top War|S|Diamonds
Call of Dragons|S|Gems
Art of War 3|S|Diamonds
Age of Empires Mobile|S|Gold
Boom Beach|S|Diamonds
Hay Day|S|Diamonds
Plants vs Zombies 2|S|Gems
Last Day on Earth|S|Gold
Kingshot|S|Gems
Infinity Kingdom|S|Gems
Vikings War of Clans|S|Gems
Total Battle|S|Gems
Warpath|S|Gold
War and Order|S|Gold
Castle Clash|S|Gems
Hero Wars|S|Emeralds
Empires & Puzzles|S|Gems
Puzzles & Survival|S|Gems
Survivor.io|S|Gems
Clash Mini|S|Gems
Age of Origins|S|Gems
Rise of Civilizations|S|Gems
Bloons TD 6|S|Monkey Money
Roblox|C|Robux
Minecraft|C|Minecoins
Among Us|C|Beans
Stumble Guys|C|Gems
Subway Surfers|C|Coins
Candy Crush Saga|C|Gold Bars
Coin Master|C|Spins
Township|C|T-Cash
Royal Match|C|Coins
Monopoly Go|C|Dice
Toca Boca World|C|Toca Coins
Zepeto|C|Zem
Eggy Party|C|Eggy Coins
Super Sus|C|Diamonds
Identity V|C|Echoes
Dead by Daylight Mobile|C|Auric Cells
Gardenscapes|C|Coins
Homescapes|C|Coins
Fishdom|C|Gems
Fishing Clash|C|Pearls
Hungry Shark Evolution|C|Gems
Bubble Witch 3 Saga|C|Gold
8 Ball Pool|C|Cash
Carrom Pool|C|Gems
Mini World|C|Mini Beans
Blockman Go|C|Gcubes
PK XD|C|Diamonds
Avakin Life|C|Avacoins
Love and Deepspace|C|Gems
Infinity Nikki|C|Diamonds
Love Nikki|C|Diamonds
Shining Nikki|C|Diamonds
My Talking Tom 2|C|Diamonds
Angry Birds 2|C|Gems
Brawlhalla|C|Mammoth Coins
Higgs Domino Island|K|Chips
Zynga Poker|K|Chips
UNO|K|Diamonds
Ludo King|K|Gems
Yu-Gi-Oh Duel Links|K|Gems
Marvel Snap|K|Gold
Legends of Runeterra|K|Coins
Pokemon TCG Pocket|K|Poke Gold
Hearthstone|K|Gold
Shadowverse|K|Crystals
eFootball|X|eFootball Coins
EA Sports FC Mobile|X|FC Points
Dream League Soccer|X|Diamonds
Score Hero 2|X|Gold
NBA 2K Mobile|X|VC
MLB 9 Innings 24|X|Stars
Madden NFL Mobile|X|Cash
WWE SuperCard|X|Credits
Real Racing 3|X|Gold
Asphalt 9 Legends|X|Tokens
CSR Racing 2|X|Gold
Need for Speed No Limits|X|Gold
Garena Speed Drifters|X|Diamonds
Top Eleven|X|Tokens
Golf Clash|X|Gems
Rocket League Sideswipe|X|Credits
Hill Climb Racing 2|X|Gems
Google Play Gift Card|V
Steam Wallet Code|V
Garena Shells|V
Razer Gold|V
UniPin Voucher|V
Apple Gift Card|V
PlayStation Store Card|V
Xbox Gift Card|V
Nintendo eShop Card|V
Roblox Gift Card|V"""

def nice(q):
    if q < 20: return max(1, round(q))
    if q < 1000: return round(q / 10) * 10
    if q < 10000: return round(q / 50) * 50
    return round(q / 100) * 100

def rows_for(name, cat, cur, passes, h):
    first, pas, reg = [], [], []
    if name in H:
        cur, reg, first, plist = H[name]
        pas = plist
    elif cat == 'V':
        for v in [10000, 20000, 50000, 100000, 150000, 300000, 500000, 1000000]:
            reg.append((f"Voucher Rp{num(v)}", v))
    else:
        u = [100, 150, 200, 250, 300, 400, 500][h % 7]
        for i, p in enumerate([5000, 10000, 15000, 25000, 50000, 75000, 100000, 150000, 250000, 500000, 1000000]):
            reg.append((f"{num(nice(p / u * (1 + 0.012 * i)))} {cur}", p))
        if cat in FIRST_CATS:
            for p in [10000, 25000, 50000, 100000]:
                q = nice(p / u)
                first.append((f"{num(q)} + {num(q)} Bonus {cur}", p))
        for pn in passes:
            b = PASSBASE.get(pn, 79000) * (0.8 + (h % 50) / 100)
            pas.append((pn, max(5000, int(round(b / 500) * 500))))
    return ([[l, p, 0] for l, p in first] + [[l, p, 1] for l, p in pas] + [[l, p, 2] for l, p in reg]), cur

def font(sz):
    for p in ['/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', '/usr/share/fonts/dejavu/DejaVuSans-Bold.ttf']:
        if os.path.exists(p): return ImageFont.truetype(p, sz)
    return ImageFont.load_default(sz)

def art(gid, name, cat, rgb, h):
    W, H2 = 400, 250
    c1 = tuple(int(v * 0.95) for v in rgb); c2 = tuple(int(v * 0.55) for v in rgb)
    mask = Image.linear_gradient('L').resize((W, H2))
    im = Image.composite(Image.new('RGB', (W, H2), c2), Image.new('RGB', (W, H2), c1), mask).convert('RGBA')
    ov = Image.new('RGBA', (W, H2), (0, 0, 0, 0)); d = ImageDraw.Draw(ov)
    for k in range(5):
        r = 60 + ((h >> k) % 90); x = (h * (k + 3) * 37) % (W + 80) - 60; y = (h * (k + 5) * 53) % (H2 + 60) - 40
        d.ellipse((x, y, x + r * 2, y + r * 2), fill=(255, 255, 255, 22 + 8 * (k % 3)))
    d.polygon([(W - 140, H2), (W, H2), (W, H2 - 140)], fill=(255, 255, 255, 30))
    words = [w for w in re.split(r'[^A-Za-z0-9]+', name) if w and w.lower() not in ('of', 'the', 'and', 'vs')]
    ini = (words[0][:2] if len(words) == 1 else ''.join(w[0] for w in words[:2])).upper() or name[0]
    f = font(120); bb = d.textbbox((0, 0), ini, font=f)
    tx, ty = (W - (bb[2] - bb[0])) / 2 - bb[0], (H2 - (bb[3] - bb[1])) / 2 - bb[1] - 12
    d.text((tx + 3, ty + 4), ini, font=f, fill=(0, 0, 0, 55)); d.text((tx, ty), ini, font=f, fill=(255, 255, 255, 245))
    d.text((18, H2 - 38), CATN[cat].upper(), font=font(17), fill=(255, 255, 255, 190))
    Image.alpha_composite(im, ov).convert('RGB').save(f'assets/games/{gid}.png', optimize=True)

out, seen, idx = [], set(), []
for line in RAW.strip().splitlines():
    p = line.split('|'); name, cat = p[0], p[1]
    cur = p[2] if len(p) > 2 else DEF_CUR.get(cat, 'Coins')
    passes = p[3].split(',') if len(p) > 3 else DEF_PASS[cat]
    gid = re.sub(r'[^a-z0-9]', '', name.lower()); assert gid not in seen, gid; seen.add(gid)
    h = sum(ord(c) * (i + 7) for i, c in enumerate(name))
    rows, cur = rows_for(name, cat, cur, passes, h)
    r, g, b = [int(v * 255) for v in colorsys.hsv_to_rgb((h % 360) / 360, 0.55, 0.72)]
    idl, idr = 'User ID', r'^\d{6,12}$'
    if name == 'Valorant': idl, idr = 'Riot ID (Nama#TAG)', r'^.{3,16}#[A-Za-z0-9]{3,5}$'
    elif name == 'Genshin Impact': idl, idr = 'UID', r'^\d{9,10}$'
    elif name in NAMEID: idl, idr = 'Username', r'^[A-Za-z0-9_ .#-]{3,24}$'
    elif cat == 'V': idl, idr = 'Nomor HP penerima kode', r'^\d{9,14}$'
    d = f"Voucher {name} (data demo)." if cat == 'V' else f"Top up {cur} untuk {name}, lengkap dengan paket khusus dan bonus (data demo)."
    out.append({'id': gid, 'name': name, 'cat': CATN[cat], 'd': d, 'idl': idl, 'idr': idr, 'srv': 1 if name in SRV else 0,
                'pop': 1 if name in POP else 0, 'c': (0xFF << 24) | (r << 16) | (g << 8) | b, 'p': rows})
    art(gid, name, cat, (r, g, b), h); idx.append(f"{gid},{name}")
json.dump(out, open('assets/catalog.json', 'w'), ensure_ascii=False, separators=(',', ':'))
open('tools/game_ids.txt', 'w').write('\n'.join(idx))
print(len(out), 'game,', sum(len(g['p']) for g in out), 'produk')
