#!/bin/sh
# Разовая загрузка версии 52 на хостинг. Повторный запуск ничего не делает. .htaccess не меняет.
H=/home/h618143541; B=https://raw.githubusercontent.com/serikoffdk/kavkaz/22e5bc0576a8372ea6f6febc1b3acdca7be8605e
A=$H/h618143541.nichost.ru/docs; C=$H/arkhyz-kavkaz.ru/docs; W=$H/z52
[ -f "$W/ok" ] && exit 0
umask 022; mkdir -p "$W" && cd "$W" || exit 1
{
date; [ -f "$A/index.html" ] && [ -f "$C/index.html" ] || { echo "нет папок сайта"; exit 1; }
curl -fsSL -o site52.zip "$B/site52.zip" || exit 1
echo "172e17cb716be0d4aa0372a4af5cb2a8894070da7f3d8975c31a5571c55c3767  site52.zip" | sha256sum -c - || exit 1; unzip -tq site52.zip || exit 1
unzip -oq site52.zip -d "$A" && unzip -oq site52.zip -d "$C" || exit 1
echo ГОТОВО; : > "$W/ok"
} > "$W/log.txt" 2>&1
