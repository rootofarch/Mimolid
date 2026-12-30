"""Renders the README illustrations from the app's own strings.

Run from the repository root: python3 docs/make_images.py
Requires: pip install playwright pillow && playwright install chromium
"""
import base64
import html
import io
import pathlib
import re

from PIL import Image
from playwright.sync_api import sync_playwright

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "docs"
ICON = base64.b64encode((ROOT / "Resources/icon.png").read_bytes()).decode()

TEXT = {
    "en": {"day": ["1 day"] + [f"{n} days" for n in (2, 3, 5, 7, 14, 30)],
           "end": "Friday, January 1 at 11:12 AM", "host": "my-macbook.local", "temp": "118°F", "user": "you",
           "tag": "Mac mini-style mode for your MacBook",
           "sub": "Lid closed. No screen. Still on your network."},
    "tr": {"day": [f"{n} gün" for n in (1, 2, 3, 5, 7, 14, 30)],
           "end": "1 Ocak Cuma 11:12", "host": "macbook-adim.local", "temp": "48°C", "user": "sen",
           "tag": "MacBook'un için Mac mini tarzı mod",
           "sub": "Kapak kapalı. Ekran yok. Ağdan hâlâ erişilebilir."},
}

CSS = """
*{box-sizing:border-box;margin:0}
body{font-family:Inter,-apple-system,sans-serif;-webkit-font-smoothing:antialiased;background:transparent}
#shot{display:inline-block;padding:44px 48px 52px;border-radius:22px;
 background:linear-gradient(150deg,#3b4a86,#1a2146 60%,#12162e)}
.bar{display:inline-flex;align-items:center;gap:6px;height:28px;padding:0 10px;margin-bottom:7px;border-radius:7px;
 background:#ffffff30;color:#fff;font-size:13.5px;font-weight:500}
.row{display:flex;align-items:flex-start}
.menu{min-width:225px;padding:6px;border-radius:12px;background:#f6f7faf7;box-shadow:0 18px 44px #0007,0 0 0 .5px #0005;
 color:#1c1f2b;font-size:13.5px;white-space:nowrap}
.sub{margin-left:5px}
.i{display:flex;align-items:center;height:25px;padding:0 9px 0 5px;border-radius:7px}
.i .c{width:19px;text-align:center;font-size:12px}
.i .t{flex:1;padding-right:26px}
.dis{color:#9a9eac}
.sel{background:#3f63e0;color:#fff}
hr{border:0;border-top:1px solid #0002;margin:5px 11px}
"""


def strings(lang):
    raw = (ROOT / f"Resources/{lang}.lproj/Localizable.strings").read_text(encoding="utf-8")
    return dict(re.findall(r'^"([\w.]+)" = "(.*)";$', raw, re.M))


def fill(fmt, value):
    return fmt.replace("%@", str(value)).replace("%ld", str(value)).replace("%%", "%")


def item(title, check=False, arrow=False, selected=False, disabled=False):
    cls = "i" + (" sel" if selected else "") + (" dis" if disabled else "")
    return (f'<div class="{cls}"><span class="c">{"✓" if check else ""}</span>'
            f'<span class="t">{html.escape(title)}</span>{"›" if arrow else ""}</div>')


def menu(rows, offset=None):
    style = f' style="margin-top:{offset}px"' if offset is not None else ""
    return f'<div class="menu{" sub" if offset is not None else ""}"{style}>{"".join(rows)}</div>'


GLYPH = ('<svg width="20" height="17" viewBox="0 0 18 16"><rect x="1.75" y="4" width="14.5" height="8" rx="2.2" '
         'fill="#fff"/><circle cx="13" cy="9" r="1" fill="#27305f"/><rect x="4.5" y="12.9" width="9" height="1.2" fill="#fff"/></svg>')


def main_menu(s, t, selected=None):
    rows = [item(fill(s["status.until"], t["end"]), disabled=True),
            item(fill(s["status.temperature"], t["temp"]), disabled=True), "<hr>"]
    rows += [item(d, selected=(selected == "day" and k == 2)) for k, d in enumerate(t["day"])]
    rows += [item(s["menu.custom"]), item(s["menu.forever"]), "<hr>", item(s["menu.off"]),
             item(s["access.title"], arrow=True, selected=selected == "access"),
             item(s["settings.title"], arrow=True, selected=selected == "settings"),
             item(s["menu.login"], check=True), item(s["menu.quit"])]
    return menu(rows)


def access_menu(s, t):
    toggle = lambda k: item(fill(s["access.open"], s[k]))
    copy = lambda v: item(fill(s["access.copy"], v))
    host = t["host"]
    return [copy(host), copy("192.168.1.24"), "<hr>",
            toggle("access.ssh"), toggle("access.screen"), toggle("access.files"), "<hr>",
            copy(f"ssh {t['user']}@{host}"), copy(f"vnc://{host}"), copy(f"smb://{host}")]


def settings_menu(s):
    return [item(s["settings.charging"]), item(s["settings.battery"], arrow=True),
            item(s["settings.heat"], arrow=True, selected=True),
            item(s["settings.temperature"], check=True)]


def heat_menu(s):
    return [item(s["settings.heatOff"]), item(s["settings.heatHigh"]), item(s["settings.heatCritical"], check=True)]


def shot(s, t, *menus):
    badge = fill(s["badge.days"], 3) + " · " + t["temp"]
    return f'<div id="shot"><div class="bar">{GLYPH}{badge}</div><div class="row">{"".join(menus)}</div></div>'


def hero(t):
    waves = "".join(f'<path d="M{620-r*.72} {212-r*.55} A{r} {r} 0 0 1 {620+r*.72} {212-r*.55}" opacity="{o}"/>'
                    for r, o in ((44, 1), (82, .7), (120, .4)))
    return f'''<div id="shot" style="width:1200px;height:440px;padding:0;position:relative;overflow:hidden">
<img src="data:image/png;base64,{ICON}" style="position:absolute;left:64px;top:62px;width:112px">
<div style="position:absolute;left:78px;top:186px;color:#fff;font-size:68px;font-weight:700;letter-spacing:-2px">Mimolid</div>
<div style="position:absolute;left:82px;top:282px;color:#fff;font-size:25px;font-weight:500">{t["tag"]}</div>
<div style="position:absolute;left:82px;top:324px;color:#aab6e8;font-size:19px">{t["sub"]}</div>
<svg style="position:absolute;right:0;top:0" width="560" height="440" viewBox="340 0 560 440">
<defs><linearGradient id="a" x2="0" y2="1"><stop stop-color="#f3f5fa"/><stop offset="1" stop-color="#aeb6cc"/></linearGradient></defs>
<g fill="none" stroke="#8fa4ff" stroke-width="7" stroke-linecap="round">{waves}</g>
<ellipse cx="620" cy="292" rx="215" ry="16" fill="#000" opacity=".35"/>
<rect x="430" y="246" width="380" height="17" rx="8" fill="url(#a)"/>
<rect x="426" y="265" width="388" height="21" rx="9" fill="url(#a)"/>
<circle cx="788" cy="275.500" r="4.500" fill="#2fd07a"/>
<path d="M426 276H340" stroke="#dfe4f5" stroke-width="5"/>
<g fill="none" stroke="#fff" stroke-width="4" opacity=".9">
<rect x="478" y="336" width="46" height="60" rx="8"/><rect x="590" y="342" width="74" height="46" rx="6"/><path d="M578 396h98"/>
<rect x="730" y="336" width="32" height="60" rx="8"/></g></svg></div>'''


def main():
    with sync_playwright() as p:
        browser = p.chromium.launch()
        page = browser.new_page(viewport={"width": 1300, "height": 900}, device_scale_factor=2)
        for lang, t in TEXT.items():
            s = strings(lang)
            pages = {
                "hero": hero(t),
                "menu": shot(s, t, main_menu(s, t, "day")),
                "access": shot(s, t, main_menu(s, t, "access"), menu(access_menu(s, t), 322)),
                "settings": shot(s, t, main_menu(s, t, "settings"), menu(settings_menu(s), 347), menu(heat_menu(s), 397)),
            }
            for name, body in pages.items():
                page.set_content(f'<html lang="{lang}"><style>{CSS}</style>{body}</html>')
                page.evaluate("document.fonts.ready")
                png = page.locator("#shot").screenshot(omit_background=True)
                Image.open(io.BytesIO(png)).save(OUT / f"{name}-{lang}.webp", quality=90, method=6)
        browser.close()


main()
