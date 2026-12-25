// Собирает два файла с номерами и ценами: yandex/nomera.yml для Яндекс Карт
// и yandex/nomera-2gis.yml для 2ГИС (другая метка в ссылках, без слова «дешевле»: его запрещают правила 2ГИС).
// Цены берёт из календаря TravelLine. Если ответ неполный или странный, файл не меняется.
import { readFileSync, writeFileSync, existsSync } from 'node:fs';

const HOTEL = 61714, DAYS = 60;
const FEEDS = { yandex_maps: 'yandex/nomera.yml', '2gis': 'yandex/nomera-2gis.yml' };
const API = 'https://ru-ibe.tlintegration.ru/ApiWebDistribution/AvailabilityCalendar/room_type_availability_2';
const SITE = 'https://serikoffdk.github.io/kavkaz/img/';
const ROOMS = [
  [377006, '4-uluchshennyy', 'og-r3a', 'Улучшенный номер, 30 м²', 'Самый просторный: высокое окно с видом на горы, большая кровать, диван.'],
  [376921, '1-bolshaya-krovat', 'og-r0a', 'Номер с большой кроватью, 24 м²', 'Выше первого этажа: большая кровать, диван, холодильник.'],
  [377011, '2-dve-krovati-1-etazh', 'og-r1a', 'Номер с двумя кроватями, первый этаж, 24 м²', 'Две отдельные кровати, диван, холодильник.'],
  [377012, '3-bolshaya-krovat-1-etazh', 'og-r2a', 'Номер с большой кроватью, первый этаж, 24 м²', 'Большая кровать, диван, холодильник.'],
  [377009, '5-bolshaya-krovat-tsokol', 'og-r4a', 'Номер с большой кроватью, цокольный этаж, 24 м²', 'Окно под потолком, холодильника нет, поэтому дешевле.'],
  [377010, '6-dve-krovati-tsokol', 'og-r5b', 'Номер с двумя кроватями, цокольный этаж, 24 м²', 'Две кровати, окно под потолком, холодильника нет, поэтому дешевле.'],
];
// 2ГИС не показывал этот номер: название почти совпадало с соседним.
const NAMES_2GIS = { 377012: 'Номер на первом этаже с большой кроватью, 24 м²' };
const MONTHS = 'января февраля марта апреля мая июня июля августа сентября октября ноября декабря'.split(' ');
const esc = s => s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
const day = d => `${+d.slice(8)} ${MONTHS[+d.slice(5, 7) - 1]}`;
const msk = n => new Date(Date.now() + 3 * 36e5 + n * 864e5).toISOString().slice(0, 10);

// Обычная цена: та, что стоит в календаре чаще всего. При равенстве берём меньшую.
export function usual(prices) {
  const count = new Map();
  for (const p of Object.values(prices)) count.set(p, (count.get(p) || 0) + 1);
  const [price] = [...count].sort((a, b) => b[1] - a[1] || a[0] - b[0])[0];
  return { price, date: Object.keys(prices).filter(d => prices[d] === price).sort()[0] };
}

export function parse(json) {
  const byRoom = {};
  for (const type of json.room_type_availability || []) {
    const prices = (byRoom[+type.id_room_type] ??= {});
    for (const d of type.availability_date) {
      const p = d.price?.price_after_tax, date = d.period.start_date.slice(0, 10);
      if (d.is_available && p > 0) prices[date] = Math.min(prices[date] ?? Infinity, p);
    }
  }
  return byRoom;
}

export function build(byRoom, source = 'yandex_maps') {
  const offers = [];
  for (const [id, slug, img, name, about] of ROOMS) {
    const prices = byRoom[id] || {};
    if (!Object.keys(prices).length) continue; // всё занято: номер временно не показываем
    const { price, date } = usual(prices);
    if (price < 2500 || price > 40000) throw new Error(`Странная цена ${price} у номера ${id}`);
    const title = (source === '2gis' && NAMES_2GIS[id]) || name;
    const intro = source === '2gis' ? about.replace(', поэтому дешевле', '') : about;
    const text = `${intro} Завтрак и бассейн в цене. Цена за ночь на двоих, например ${day(date)}. В другие даты цена может отличаться.`;
    if (text.length > 250) throw new Error(`Длинное описание: ${slug}`);
    const url = `https://arkhyz-kavkaz.ru/booking/?room-type=${id}&utm_source=${source}&utm_medium=card&utm_campaign=tovary&utm_content=${slug}`;
    offers.push(`<offer id="${slug}"><name>${esc(title)}</name><vendor>Отель «Кавказ»</vendor><url>${esc(url)}</url><price>${price}</price><currencyId>RUB</currencyId><categoryId>1</categoryId><picture>${SITE}${img}.jpg</picture><description>${esc(text)}</description><shortDescription>${esc(text)}</shortDescription></offer>`);
  }
  if (offers.length < 3) throw new Error(`Номеров с ценами только ${offers.length}`);
  return `<shop><name>Кавказ</name><company>Отель «Кавказ»</company><url>https://arkhyz-kavkaz.ru/</url><currencies><currency id="RUB" rate="1"/></currencies><categories><category id="1">Номера</category></categories><offers>\n${offers.join('\n')}\n</offers></shop>\n</yml_catalog>\n`;
}

if (process.argv[1]?.endsWith('ceny.mjs')) {
  let json;
  if (process.argv[2]) json = JSON.parse(readFileSync(process.argv[2], 'utf8'));
  else {
    const res = await fetch(`${API}?hotel=${HOTEL}&start_date=${msk(1)}&end_date=${msk(DAYS)}&currency=RUB`, { signal: AbortSignal.timeout(20000) });
    if (!res.ok) throw new Error(`TravelLine ответил ${res.status}`);
    json = await res.json();
  }
  const byRoom = parse(json);
  const shops = Object.entries(FEEDS).map(([source, out]) => [out, build(byRoom, source)]);
  for (const [out, shop] of shops) {
    const old = existsSync(out) ? readFileSync(out, 'utf8') : '';
    if (old.endsWith(shop)) console.log(`${out}: цены не изменились`);
    else {
      writeFileSync(out, `<?xml version="1.0" encoding="UTF-8"?>\n<yml_catalog date="${msk(0)}T08:00:00+03:00">\n${shop}`);
      console.log(`${out}: файл обновлён`);
    }
  }
}
