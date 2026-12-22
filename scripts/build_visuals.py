"""Build the non-chart README graphics: banner, KPI cards, workflow, stack strip,
cropped dashboard screenshots and the animated dashboard tour.

Usage (from the repository root):
    pip install pillow cairosvg
    python scripts/build_visuals.py [folder_with_power_bi_screenshots]

The screenshot step is skipped if no folder is given. Screenshots must be full
Power BI Desktop captures (1920x1019); the crop box below keeps only the report canvas.
"""
import glob
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

A = Path("assets")
(A / "screenshots").mkdir(parents=True, exist_ok=True)
F = 'font-family="Segoe UI, Helvetica, Arial, sans-serif"'

# ---- Banner -----------------------------------------------------------------
bars = "".join(f'<rect x="{760 + i * 42}" y="{250 - h}" width="28" height="{h}" rx="4"/>'
               for i, h in enumerate([40, 70, 55, 95, 85, 120, 105, 150, 135, 185, 170, 215]))
(A / "banner.svg").write_text(f'''<svg xmlns="http://www.w3.org/2000/svg" width="1280" height="320" viewBox="0 0 1280 320" {F}>
<defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#0B1F3A"/><stop offset="1" stop-color="#14498F"/></linearGradient></defs>
<rect width="1280" height="320" rx="18" fill="url(#g)"/>
<g opacity="0.16" fill="#fff">{bars}</g>
<polyline points="774,190 816,170 858,180 900,140 942,150 984,110 1026,120 1068,80 1110,90 1152,52 1194,60 1236,30" fill="none" stroke="#F28C28" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>
<text x="64" y="120" fill="#9CC3F0" font-size="20" letter-spacing="4" font-weight="600">PRODUCT ANALYTICS · COHORT ANALYSIS</text>
<text x="64" y="188" fill="#fff" font-size="54" font-weight="700">Who buys, what sells,</text>
<text x="64" y="248" fill="#fff" font-size="54" font-weight="700">and who comes back?</text>
<text x="64" y="290" fill="#C9D8EE" font-size="20">Python · PostgreSQL · Power BI  |  1 year of UK online retail transactions</text>
</svg>''')

# ---- KPI cards (edit values here if the metrics change) -----------------------
kpis = [("£10.64M", "Gross revenue"), ("19,960", "Orders"), ("4,338", "Identified customers"),
        ("£533", "Average order value"), ("84.6%", "UK share of revenue"), ("23.7%", "Month-1 retention")]
w, g = 200, 16
s = f'<svg xmlns="http://www.w3.org/2000/svg" width="{6 * w + 5 * g}" height="120" {F}>'
for i, (v, label) in enumerate(kpis):
    x = i * (w + g)
    c = "#F28C28" if i == 5 else "#1976D2"
    s += (f'<rect x="{x}" y="0" width="{w}" height="120" rx="14" fill="#F4F8FD" stroke="#D5E3F5"/>'
          f'<rect x="{x}" y="0" width="6" height="120" rx="3" fill="{c}"/>'
          f'<text x="{x + 28}" y="62" font-size="34" font-weight="700" fill="#0B1F3A">{v}</text>'
          f'<text x="{x + 28}" y="92" font-size="15" fill="#5A6B85">{label}</text>')
(A / "kpi_cards.svg").write_text(s + "</svg>")

# ---- Workflow diagram -----------------------------------------------------------
steps = [("Raw CSV", "536K rows"), ("Python", "clean · explore · RFM"), ("PostgreSQL", "KPIs · cohorts"),
         ("Power BI", "model · DAX"), ("Insights", "5-page report")]
bw, gap = 200, 40
s = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{5 * bw + 4 * gap}" height="110" {F}><defs>'
     '<marker id="a" markerWidth="10" markerHeight="10" refX="8" refY="5" orient="auto">'
     '<path d="M0,0 L10,5 L0,10 z" fill="#8A94A6"/></marker></defs>')
for i, (t, sub) in enumerate(steps):
    x = i * (bw + gap)
    fill = "#0B1F3A" if i in (0, 4) else "#1976D2"
    s += (f'<rect x="{x}" y="15" width="{bw}" height="80" rx="14" fill="{fill}"/>'
          f'<text x="{x + bw / 2}" y="52" text-anchor="middle" font-size="20" font-weight="700" fill="#fff">{t}</text>'
          f'<text x="{x + bw / 2}" y="76" text-anchor="middle" font-size="13" fill="#D5E3F5">{sub}</text>')
    if i < 4:
        s += (f'<line x1="{x + bw + 6}" y1="55" x2="{x + bw + gap - 6}" y2="55" stroke="#8A94A6" '
              'stroke-width="2.5" marker-end="url(#a)"/>')
(A / "workflow.svg").write_text(s + "</svg>")

# ---- Technology strip -------------------------------------------------------------
tech = [("Python", "#3776AB"), ("pandas", "#150458"), ("PostgreSQL", "#336791"), ("SQL", "#0B1F3A"),
        ("Power BI", "#C99A00"), ("DAX", "#E8590C"), ("Power Query", "#1B7F4C")]
body, x = "", 0
for name, colour in tech:
    wd = len(name) * 10 + 36
    body += (f'<rect x="{x}" y="4" width="{wd}" height="36" rx="18" fill="{colour}"/>'
             f'<text x="{x + wd / 2}" y="28" text-anchor="middle" font-size="15" font-weight="600" fill="#fff">{name}</text>')
    x += wd + 10
(A / "stack.svg").write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="{x}" height="44" {F}>{body}</svg>')

# ---- Screenshots: crop the report canvas, then build the tour GIF -----------------------
NAMES = ["01_executive_overview", "02_customer_cohort", "03_product_revenue", "04_sales_market", "05_about"]
LABELS = ["Executive Overview", "Customer & Cohort", "Product & Revenue", "Sales & Market", "About"]
CROP = (300, 240, 1529, 931)  # report canvas inside a 1920x1019 Power BI Desktop capture

if len(sys.argv) > 1:
    # Screenshots must be passed in page order, so name them so they sort that way.
    files = sorted(glob.glob(str(Path(sys.argv[1]) / "*.png")))
    assert len(files) == 5, "expected exactly 5 PNG captures, one per dashboard page"
    for f, n in zip(files, NAMES):
        Image.open(f).crop(CROP).save(A / "screenshots" / f"{n}.png")

font = None
for p in ("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", "arial.ttf"):
    try:
        font = ImageFont.truetype(p, 22)
        break
    except OSError:
        pass

frames = []
for n, label in zip(NAMES, LABELS):
    im = Image.open(A / "screenshots" / f"{n}.png").convert("RGB").resize((1000, 562))
    d = ImageDraw.Draw(im)
    d.rectangle((0, 522, 1000, 562), fill=(11, 31, 58))
    d.text((16, 530), label, fill="white", font=font)
    for i in range(5):
        d.ellipse((900 + i * 18, 538, 910 + i * 18, 548),
                  fill=(242, 140, 40) if LABELS[i] == label else (120, 140, 170))
    frames.append(im.quantize(128))
frames[0].save(A / "dashboard_tour.gif", save_all=True, append_images=frames[1:],
               duration=2200, loop=0, optimize=True)
print("Done: banner, KPI cards, workflow, stack strip and tour GIF written to", A)
