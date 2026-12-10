import re
import requests
from bs4 import BeautifulSoup

URL = "https://kinghd.info/oscamfree.php"

HEADERS = {
    "User-Agent": (
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) "
        "AppleWebKit/537.36 (KHTML, like Gecko) "
        "Chrome/124.0.0.0 Safari/537.36"
    )
}

resp = requests.get(URL, headers=HEADERS, timeout=30)
resp.raise_for_status()

soup = BeautifulSoup(resp.text, "html.parser")

# نجمع النصوص من العناصر (input, code, pre, div, span, td, p...)
candidates = []
for el in soup.find_all(["input", "textarea", "code", "pre", "div", "span", "p", "td", "li"]):
    val = el.get("value") if el.name in ("input", "textarea") else el.get_text(" ", strip=True)
    if not val:
        continue
    cleaned = re.sub(r"\s+", " ", val).strip()
    # مطابقة السطر اللي يبدأ بـ C: ويتبعه هوست وبورت وبيانات
    if re.match(r"^C:\s+\S+\s+\d+\s+\S+\s+\S+", cleaned):
        candidates.append(cleaned)

line = candidates[0] if candidates else ""

with open("server", "w", encoding="utf-8") as f:
    f.write(line)
