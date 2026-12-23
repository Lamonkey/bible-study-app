#!/bin/bash
# Compose 2880x1800 Mac App Store screenshots from the real UI renders in docs/ui/shots
# (refresh those first with `make ui-shots`). Uses headless Chrome with a throwaway profile.
set -euo pipefail
cd "$(dirname "$0")"
CHROME=${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}
WORK=$(mktemp -d); trap 'rm -rf "$WORK"' EXIT
SHOTS="file://$(cd ../../docs/ui/shots && pwd)"

win() { # title image width extra-style
    echo "<div class=w style='width:$3px;$4'><div class=t><i></i><i></i><i></i><b>$1</b></div><img src='$SHOTS/$2.png'></div>"
}
page() { # file theme headline subline windows
    cat > "$WORK/$1.html" <<H
<meta charset=utf-8><style>
*{box-sizing:border-box;margin:0}body{width:1440px;height:900px;overflow:hidden;font-family:"PingFang SC",sans-serif;text-align:center;padding-top:62px}
.light{background:linear-gradient(160deg,#fbf6ec,#ead9bd);color:#3b2a1a}.dark{background:linear-gradient(160deg,#2b2320,#120f0e);color:#f3e7d3}
h1{font-size:50px;font-weight:600}p{font-size:23px;opacity:.75;margin:12px 0 36px}
.r{display:flex;justify-content:center;gap:36px}.w{border-radius:12px;overflow:hidden;box-shadow:0 24px 60px #0006;background:#fff}
.w img{display:block;width:100%}.t{height:30px;background:#ececec;position:relative;font-size:13px;line-height:30px;color:#444;text-align:center}
.dark .t{background:#363636;color:#ccc}.t i{float:left;width:12px;height:12px;border-radius:6px;margin:9px 0 0 8px;background:#ff5f57}
.t i+i{background:#febc2e}.t i+i+i{background:#28c840}.t b{position:absolute;left:0;right:0;font-weight:600}
</style><body class=$2><h1>$3</h1><p>$4</p><div class=r>$5</div>
H
    "$CHROME" --headless=new --disable-gpu --no-first-run --user-data-dir="$WORK/profile" --hide-scrollbars \
        --allow-file-access-from-files --force-device-scale-factor=2 --window-size=1440,900 \
        --screenshot="$WORK/$1.png" "file://$WORK/$1.html" >/dev/null 2>&1
    # The store rejects images with transparency; a JPEG has no alpha channel.
    sips -s format jpeg -s formatOptions 92 "$WORK/$1.png" --out "screenshots/$1.jpg" >/dev/null
}
page 1-search light "几个字母，直达经文" "输入拼音首字母加章节，lq 13:4-8 就是哥林多前书 13:4-8" "$(win 好查经 search-result-verse.light 960 '')"
page 2-candidates light "只列出真正对得上的书卷" "拼音首字母、完整拼音、中文简称都能查，用方向键选择" "$(win 好查经 search-result-multi.light 960 '')"
page 3-readers light "多个窗口，对照着读" "想开几处就开几处，← → 翻章" "$(win '哥林多前书 13:4-8' reader-highlight.light 560 '')$(win '约翰福音 3' reader-chapter.light 560 '')"
page 4-dark dark "按 ⌥Space，随时呼出" "完全离线，不收集任何数据，支持深色模式" "$(win 好查经 search-result-chapter.dark 960 '')"
