#!/bin/sh
# Ставит .htaccess с https в папку домена, если https на хостинге уже работает. При ошибке возвращает прежний. Повторный запуск ничего не делает.
H=/home/h618143541; C=$H/arkhyz-kavkaz.ru/docs; W=$H/zhttps; D=arkhyz-kavkaz.ru; I=91.189.114.23
[ -f "$W/ok" ] && exit 0
umask 022; mkdir -p "$W" && cd "$W" || exit 1
q(){ curl -sS -m 20 -o "$2" -w '%{http_code} %{redirect_url}' --resolve $D:443:$I --resolve www.$D:443:$I --resolve $D:80:$I --resolve www.$D:80:$I "$1"; }
{
date; [ -f "$C/index.html" ] || { echo "нет папки сайта"; exit 1; }
r=$(q https://$D/ b.html); echo "до: $r"; case "$r" in 200*) ;; *) echo "https не работает"; exit 1;; esac
r=$(q https://www.$D/ b2.html); echo "до www: $r"; case "$r" in 000*|"") echo "https www не работает"; exit 1;; esac
curl -fsSL -o hthttps.zip "https://raw.githubusercontent.com/serikoffdk/kavkaz/22e5bc0576a8372ea6f6febc1b3acdca7be8605e/hthttps.zip" || exit 1
echo "ac9bc5b9913c299e2c69d169461abe1a9dabef0bfcae5fab4910aa38254cdb2e  hthttps.zip" | sha256sum -c - || exit 1; unzip -tq hthttps.zip || exit 1
[ -f old-dom.htaccess ] || cp -p "$C/.htaccess" old-dom.htaccess; unzip -oq hthttps.zip -d "$C" || exit 1; sleep 2
r=$(q https://$D/ c.html); echo "после: $r"
case "$r" in 200*) grep -q 'app.1017f33a.js' c.html || r=плохо;; esac
case "$r" in 200*) ;; *) cp -p old-dom.htaccess "$C/.htaccess"; echo "вернул прежний"; exit 1;; esac
for u in http://$D/ http://www.$D/zima/ https://www.$D/ https://$D/rooms/ https://$D/zima/ https://$D/booking/ https://$D/guest-account/ https://$D/sitemap.xml https://$D/net-takoy/; do echo "$u $(q $u c.html)"; done
echo ГОТОВО; : > "$W/ok"
} > "$W/log.txt" 2>&1
