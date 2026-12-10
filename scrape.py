import requests
from bs4 import BeautifulSoup

URL = "https://example.com/page"   # حط رابط موقعك
resp = requests.get(URL, timeout=30)
resp.raise_for_status()

soup = BeautifulSoup(resp.text, "html.parser")
items = [el.get_text(strip=True) for el in soup.select(".your-css-selector")]

with open("data.txt", "w", encoding="utf-8") as f:
    f.write("\n".join(items))
