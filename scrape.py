import requests
from bs4 import BeautifulSoup

URL = "https://kinghd.info/oscamfree.php"      # حط رابط موقعك هنا
SELECTOR = ".your-css-selector"       # العنصر اللي عايز تسحبه

resp = requests.get(URL, timeout=30)
resp.raise_for_status()

soup = BeautifulSoup(resp.text, "html.parser")
items = [el.get_text(strip=True) for el in soup.select(SELECTOR)]

with open("server", "w", encoding="utf-8") as f:
    f.write("\n".join(items))
