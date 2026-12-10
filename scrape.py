import requests

URL = "https://kinghd.info/oscamfree.php"
HEADERS = {
    "User-Agent": (
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) "
        "AppleWebKit/537.36 (KHTML, like Gecko) "
        "Chrome/124.0.0.0 Safari/537.36"
    )
}

resp = requests.get(URL, headers=HEADERS, timeout=30)
print("Status:", resp.status_code)
print("Length:", len(resp.text))
print("Has kinghd.info:", "kinghd.info" in resp.text)
print("Has C: :", "C:" in resp.text)

idx = resp.text.find("kinghd.info")
if idx != -1:
    print("Snippet around kinghd.info:")
    print(resp.text[max(0, idx - 200):idx + 200])
    
