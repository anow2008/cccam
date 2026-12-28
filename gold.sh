#!/bin/sh
# DEVELOPED BY KHALED © 2026 - CCCAM.CFG DIRECT WRITER
LOG_FILE="/tmp/downloader.log"
CCCAM_CFG="/etc/tuxbox/config/CCcam.cfg"

URLS="
https://cccam-premium.pro/free-cccam/
https://cccamsate.com/free
https://cccamiptv.tv/cccamfree/#page-content
https://cccam.net/freecccam
https://cccamia.com/cccam-free/
https://cccamhub.com/cccamfree/
https://kinghd.info/test2.php
https://cccamgalaxy.com/
https://cccamfree48h.yolasite.com/server-2.php
https://raw.githubusercontent.com/levi-45/free-cccam/main/servers.txt
"

YESTERDAY=$(python3 -c "from datetime import datetime, timedelta; print((datetime.now() - timedelta(days=1)).strftime('%Y-%m-%d'))" 2>/dev/null || python -c "from datetime import datetime, timedelta; print((datetime.now() - timedelta(days=1)).strftime('%Y-%m-%d'))" 2>/dev/null)
TODAY=$(python3 -c "from datetime import datetime; print(datetime.now().strftime('%Y-%m-%d'))" 2>/dev/null || python -c "from datetime import datetime; print(datetime.now().strftime('%Y-%m-%d'))" 2>/dev/null)

[ -n "$YESTERDAY" ] && URLS="$URLS https://testious.com/old-free-cccam-servers/$YESTERDAY/"
[ -n "$TODAY" ] && URLS="$URLS https://testious.com/old-free-cccam-servers/$TODAY/"

TEMP_FILE="/tmp/servers_temp.txt"
FINAL_FILE="/tmp/cccam_lines.txt"
DL_FILE="/tmp/servers_download.html"

: > "$TEMP_FILE"
: > "$FINAL_FILE"
: > "$LOG_FILE"

echo "=== Scraping Live Feeds for CCcam.cfg ===" | tee -a "$LOG_FILE"

parse_cccam() {
    local content="$1"
    local clean_content
    clean_content=$(printf '%s' "$content" | sed 's/<[^>]*>//g; s/&nbsp;/ /g; s/&amp;/\&/g' | tr -d '\r')

    # يلتقط C: host port user pass [comment اختياري]
    printf '%s\n' "$clean_content" | grep -oE '[Cc]:[[:space:]]*[A-Za-z0-9.-]+[[:space:]]+[0-9]+[[:space:]]+[^[:space:]]+[[:space:]]+[^[:space:]]+([[:space:]]+[^[:space:]]+)?' >> "$TEMP_FILE"
}

for URL in $URLS; do
    echo "Downloading: $URL" | tee -a "$LOG_FILE"
    if wget -q --no-check-certificate --timeout=6 --user-agent="Mozilla/5.0 (Windows NT 10.0; Win64; x64)" "$URL" -O "$DL_FILE"; then
        if [ -s "$DL_FILE" ]; then
            parse_cccam "$(cat "$DL_FILE")"
        fi
        rm -f "$DL_FILE"
    else
        echo "--> Skip: $URL" | tee -a "$LOG_FILE"
    fi
done

if [ -s "$TEMP_FILE" ]; then
    awk '
    {
        gsub(/^[Cc]:[[:space:]]*/, "", $0)
        gsub(/[[:space:]]+$/, "", $0)
        host = $1; port = $2; user = $3; pass = $4
        if (host == "" || port == "" || user == "" || pass == "") next
        comment = ($5 != "" ? $5 : host)
        line = "C: " host " " port " " user " " pass " " comment
        if (!seen[line]++) print line
    }' "$TEMP_FILE" > "$FINAL_FILE"

    COUNT=$(wc -l < "$FINAL_FILE")
    if [ "$COUNT" -gt 0 ]; then
        START_MARKER="#--- KHALED CCCAM START ---"
        END_MARKER="#--- KHALED CCCAM END ---"

        mkdir -p "$(dirname "$CCCAM_CFG")"
        [ -f "$CCCAM_CFG" ] && cp "$CCCAM_CFG" "${CCCAM_CFG}.bak" || : > "$CCCAM_CFG"

        awk -v s="$START_MARKER" -v e="$END_MARKER" '
            $0 == s { skip = 1; next }
            $0 == e { skip = 0; next }
            !skip { print }
        ' "$CCCAM_CFG" > "${CCCAM_CFG}.tmp"

        {
            cat "${CCCAM_CFG}.tmp"
            echo "$START_MARKER"
            cat "$FINAL_FILE"
            echo "$END_MARKER"
        } > "$CCCAM_CFG"

        rm -f "${CCCAM_CFG}.tmp"
        echo "=== Done! Updated $CCCAM_CFG with $COUNT lines ===" | tee -a "$LOG_FILE"
    else
        echo "--> No valid C: lines found." | tee -a "$LOG_FILE"
    fi
else
    echo "--> No content scraped." | tee -a "$LOG_FILE"
fi

rm -f "$TEMP_FILE" "$FINAL_FILE" "$DL_FILE" 2>/dev/null
