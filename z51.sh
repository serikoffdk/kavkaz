#!/bin/sh
# Разовая загрузка версии 51 на хостинг. Повторный запуск ничего не делает.
H=/home/h618143541; B=https://raw.githubusercontent.com/serikoffdk/kavkaz/3a5cc0a4bd08d16a01c1889760ba8d78ee2b7299
A=$H/h618143541.nichost.ru/docs; C=$H/arkhyz-kavkaz.ru/docs; W=$H/z51; L=$W/log.txt
[ -f "$W/ok" ] && exit 0
umask 022; mkdir -p "$W" && cd "$W" || exit 1
{
date; [ -f "$A/index.html" ] && [ -f "$C/index.html" ] || { echo "нет папок сайта"; exit 1; }
g(){ curl -fsSL -o "$1" "$B/$1" || wget -qO "$1" "$B/$1"; echo "$2  $1" | sha256sum -c - || exit 1; unzip -tq "$1" || exit 1; }
g site51.zip 6f7b5286121140edf8017a3173ce5f14b913d36c9be49191ebd0c550fd282542; g ht50test.zip 0c7c9bf1846bc009606fcf4355720a8abe0339b00d30fecaacbca16e096012b5; g ht50dom.zip 6671cd5f5e890a808ce1001d13039fda77be8d3102869bc7acec79fde7b93e85
cp -p "$A/.htaccess" old-test.htaccess; cp -p "$C/.htaccess" old-dom.htaccess
unzip -oq site51.zip -d "$A" && unzip -oq ht50test.zip -d "$A" && unzip -oq site51.zip -d "$C" && unzip -oq ht50dom.zip -d "$C" || exit 1
for x in "$A" "$C"; do echo "$x"; (cd "$x" && sha256sum index.html zima/index.html tseny/index.html sitemap.xml .htaccess; ls assets); done
echo ГОТОВО; : > "$W/ok"
} > "$L" 2>&1
cp "$L" "$A/z51.txt"
