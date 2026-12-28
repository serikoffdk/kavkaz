#!/bin/sh
# Разово ставит метатег и файл Google Search Console в папку домена. Прежние страницы сохраняет в zgoogle/old. Повторный запуск ничего не делает.
H=/home/h618143541; C=$H/arkhyz-kavkaz.ru/docs; W=$H/zgoogle
[ -f "$W/ok" ] && exit 0
umask 022; mkdir -p "$W/old" && cd "$W" || exit 1
{
date; [ -f "$C/index.html" ] || { echo "нет папки сайта"; exit 1; }
curl -fsSL -o google.zip "https://raw.githubusercontent.com/serikoffdk/kavkaz/5a83182fd13e1e0663b41444389a6217065dad07/google.zip" || exit 1
echo "289ca59f8acbf17043d81067d8ceef802d9e35b91b36b6a9c087c2d13129d459  google.zip" | sha256sum -c - || exit 1; unzip -tq google.zip || exit 1
cp -p "$C/index.html" "$C/index-leto.html" old/ || exit 1
unzip -oq google.zip -d "$C" || { cp -p old/*.html "$C/"; exit 1; }
echo ГОТОВО; : > "$W/ok"
} > "$W/log.txt" 2>&1
