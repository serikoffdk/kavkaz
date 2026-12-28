#!/bin/sh
# Разово меняет .htaccess домена: Метрике разрешён mc.yandex.com. Если сайт после этого не отвечает, возвращает прежний файл.
H=/home/h618143541; C=$H/arkhyz-kavkaz.ru/docs; W=$H/zcsp
[ -f "$W/ok" ] && exit 0
umask 022; mkdir -p "$W" && cd "$W" || exit 1
{
date; echo "806e1ed2d54c0a218d527e87ff998ab003d27d43fca9e2f5f189356a5aac745f  $C/.htaccess" | sha256sum -c - || { echo "на сайте другой .htaccess, не трогаю"; exit 1; }
curl -fsSL -o htcsp.zip "https://raw.githubusercontent.com/serikoffdk/kavkaz/a0fd291ad39e3fed2463c90c39ecfae40feaced7/htcsp.zip" || exit 1
echo "8df5b92e4035f5b9204bb31a4f3e7b3c61aab78fa4ac0d0a898b6f3b7cef0e01  htcsp.zip" | sha256sum -c - || exit 1; unzip -tq htcsp.zip || exit 1
cp -p "$C/.htaccess" old.htaccess || exit 1; unzip -oq htcsp.zip -d "$C"; sleep 2
for u in https://arkhyz-kavkaz.ru/ https://arkhyz-kavkaz.ru/booking/; do
r=$(curl -s -m 20 -o /dev/null -w '%{http_code}' --resolve arkhyz-kavkaz.ru:443:91.189.114.23 $u); echo "$u $r"
[ "$r" = 200 ] || { cp -p old.htaccess "$C/.htaccess"; echo "вернул прежний"; exit 1; }; done
echo ГОТОВО; : > "$W/ok"
} > "$W/log.txt" 2>&1
