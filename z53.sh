#!/bin/sh
# Разовая загрузка версии 53 на домен отеля. Меняет только страницы и скрипт, .htaccess не трогает. Прежние страницы в old.tgz.
H=/home/h618143541; C=$H/arkhyz-kavkaz.ru/docs; W=$H/z53
[ -f "$W/ok" ] && exit 0
umask 022; mkdir -p "$W" && cd "$W" || exit 1
{
date; [ -f "$C/index.html" ] || exit 1
curl -fsSL -o site53.zip "https://raw.githubusercontent.com/serikoffdk/kavkaz/a016b0f1275e4a24993872d34f32852eca34f295/site53.zip" || exit 1
echo "808a4bd103fc1de402b6361e46e1c512834cb016400c03e4711b936ebd841e50  site53.zip" | sha256sum -c - || exit 1; unzip -tq site53.zip || exit 1
[ -f old.tgz ] || (cd "$C" && find . -name '*.html' -o -name 'sitemap.xml' | tar czf "$W/old.tgz" -T -) || exit 1
unzip -oq site53.zip 'assets/*' -d "$C" && unzip -oq site53.zip -d "$C" || exit 1
echo ГОТОВО; : > "$W/ok"
} > "$W/log.txt" 2>&1
