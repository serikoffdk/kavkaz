#!/bin/sh
# Разово ставит .htaccess с https в папку домена. Прежний сохраняет. Повторный запуск ничего не делает.
H=/home/h618143541; C=$H/arkhyz-kavkaz.ru/docs; W=$H/zhttps
[ -f "$W/ok" ] && exit 0
umask 022; mkdir -p "$W" && cd "$W" || exit 1
{
date; [ -f "$C/index.html" ] || { echo "нет папки сайта"; exit 1; }
curl -fsSL -o hthttps.zip "https://raw.githubusercontent.com/serikoffdk/kavkaz/22e5bc0576a8372ea6f6febc1b3acdca7be8605e/hthttps.zip" || exit 1
echo "ac9bc5b9913c299e2c69d169461abe1a9dabef0bfcae5fab4910aa38254cdb2e  hthttps.zip" | sha256sum -c - || exit 1; unzip -tq hthttps.zip || exit 1
cp -p "$C/.htaccess" old-dom.htaccess && unzip -oq hthttps.zip -d "$C" || exit 1
echo ГОТОВО; : > "$W/ok"
} > "$W/log.txt" 2>&1
