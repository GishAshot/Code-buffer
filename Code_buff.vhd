<!DOCTYPE html>
<html lang="ru">
<head>
<meta charset="UTF-8">
<title>Визуализация распиновки относительно нижнего разъёма (1..50)</title>
<style>
  body { font-family: Segoe UI, Arial, sans-serif; margin: 16px; background: #f5f7fa; color: #222; }
  .toolbar {
    background: #fff; padding: 12px 16px; border-radius: 8px; box-shadow: 0 1px 4px rgba(0,0,0,0.1);
    margin-bottom: 12px; display: flex; flex-wrap: wrap; gap: 10px; align-items: center;
  }
  button {
    padding: 8px 12px; border: 1px solid #cbd5e1; background: #f8fafc; border-radius: 6px;
    cursor: pointer; font-size: 13px; font-weight: 600;
  }
  button.active { background: #1d4ed8; color: #fff; border-color: #1d4ed8; }
  label { font-size: 13px; cursor: pointer; display: inline-flex; align-items: center; gap: 5px; margin-left: 8px; }
  #info {
    background: #1e293b; color: #f8fafc; padding: 10px 16px; border-radius: 8px;
    font-size: 14px; margin-bottom: 12px; min-height: 20px; font-family: Consolas, monospace;
  }
  .canvas-wrap {
    background: #fff; border-radius: 8px; box-shadow: 0 1px 4px rgba(0,0,0,0.1);
    padding: 10px; overflow-x: auto;
  }
  svg { display: block; margin: 0 auto; }
  .pin-row { cursor: pointer; }
  .wire { fill: none; stroke-width: 2.3; transition: opacity 0.12s, stroke-width 0.12s; cursor: pointer; }
  .dimmed { opacity: 0.08 !important; }
  .highlighted { opacity: 1 !important; stroke-width: 4.5 !important; }
  .pin-hl rect { stroke: #000 !important; stroke-width: 2 !important; }
  .legend { display: flex; flex-wrap: wrap; gap: 14px; font-size: 12px; margin-top: 8px; padding: 8px 12px; background: #fff; border-radius: 8px; }
  .leg-item { display: flex; align-items: center; gap: 6px; }
  .leg-color { width: 18px; height: 4px; border-radius: 2px; }
</style>
</head>
<body>

<div class="toolbar">
  <button id="btn-after" class="active" onclick="setMode('after')">ПОСЛЕ перепайки (верх развёрнут 51..1 ↔ низ 1..50)</button>
  <button id="btn-before" onclick="setMode('before')">ДО перепайки (верх стоял 1..51 ↔ низ 1..50)</button>
  <button id="btn-numbers" onclick="setMode('numbers')">Оба по возрастанию (1..51 ↔ 1..50)</button>
  <label><input type="checkbox" id="hideGnd" onchange="render()"> Скрыть GND</label>
  <label><input type="checkbox" id="hideNc" onchange="render()"> Скрыть NC</label>
  <label><input type="checkbox" id="onlyYellow" onchange="render()"> Только жёлтые пары</label>
  <label><input type="checkbox" id="colorMismatch" onchange="render()"> Красить несовпадения красным</label>
</div>

<div id="info">Наведите мышкой на любой контакт или линию (клик — закрепить выделение).</div>

<div class="canvas-wrap">
  <svg id="svg" width="1140" height="1450" xmlns="http://www.w3.org/2000/svg"></svg>
</div>

<div class="legend">
  <div class="leg-item"><div class="leg-color" style="background:#dc2626"></div> 3.3 V</div>
  <div class="leg-item"><div class="leg-color" style="background:#334155"></div> GND</div>
  <div class="leg-item"><div class="leg-color" style="background:#94a3b8"></div> NC</div>
  <div class="leg-item"><div class="leg-color" style="background:#9333ea"></div> RST / MODE</div>
  <div class="leg-item"><div class="leg-color" style="background:#0d9488"></div> ADC</div>
  <div class="leg-item"><div class="leg-color" style="background:#2563eb"></div> D MOSI</div>
  <div class="leg-item"><div class="leg-color" style="background:#ea580c"></div> D MISO</div>
  <div class="leg-item"><div class="leg-color" style="background:#16a34a"></div> D LDAC</div>
  <div class="leg-item"><div class="leg-color" style="background:#d97706"></div> D CLK / SS</div>
  <div class="leg-item"><span style="background:#fef08a;padding:1px 6px;border:1px solid #eab308;border-radius:3px;">Жёлтый фон</span> — нестандартно переставленные пары из таблицы</div>
</div>

<script>
// [topPin, topSig, botPinAfter, botSig, isYellow]
const rows = [
  [51, "GND",       null, "—",          true],
  [49, "NC",        1,  "NC",         false],
  [50, "NC",        2,  "NC",         false],
  [47, "GND",       3,  "GND",        false],
  [48, "GND",       4,  "GND",        false],
  [45, "3.3 V",     5,  "3.3 V",      false],
  [46, "3.3 V",     6,  "3.3 V",      false],
  [43, "3.3 V",     7,  "3.3 V",      false],
  [44, "3.3 V",     8,  "3.3 V",      false],
  [41, "GND",       9,  "GND",        false],
  [42, "GND",       10, "GND",        false],
  [39, "D RST",     11, "D RST",      false],
  [40, "D MODE",    12, "D MODE",     false],
  [37, "D MISO 3+", 13, "D MISO 3+",  false],
  [38, "D MISO 3-", 14, "D MISO 3-",  false],
  [35, "D MISO 2+", 15, "D MISO 2+",  false],
  [36, "D MISO 2-", 16, "D MISO 2-",  false],
  [31, "D MISO 1+", 17, "D MISO 1+",  true],
  [32, "D MISO 1-", 18, "D MISO 1-",  true],
  [33, "D LDAC 3+", 19, "D LDAC 3+",  true],
  [34, "D LDAC 3-", 20, "D LDAC 3-",  true],
  [29, "D LDAC 2+", 21, "D LDAC 2+",  false],
  [30, "D LDAC 2-", 22, "D LDAC 2-",  false],
  [27, "D LDAC 1+", 23, "D LDAC 1+",  false],
  [28, "D LDAC 1-", 24, "D LDAC 1-",  false],
  [25, "D MOSI 3+", 25, "D MOSI 3+",  false],
  [26, "D MOSI 3-", 26, "D MOSI 3-",  false],
  [23, "D MOSI 2+", 27, "D MOSI 2+",  false],
  [24, "D MOSI 2-", 28, "D MOSI 2-",  false],
  [21, "D MOSI 1+", 29, "D MOSI 1+",  false],
  [22, "D MOSI 1-", 30, "D MOSI 1-",  false],
  [17, "D CLK+",    31, "D CLK+",     true],
  [18, "D CLK-",    32, "D CLK-",     true],
  [19, "D SS 3+",   33, "D SS 3+",    true],
  [20, "D SS 3-",   34, "D SS 3-",    true],
  [15, "D SS 2+",   35, "D SS 2+",    false],
  [16, "D SS 2-",   36, "D SS 2-",    false],
  [13, "D SS 1+",   37, "D SS 1+",    false],
  [14, "D SS 1-",   38, "D SS 1-",    false],
  [11, "ADC CS2+",  39, "ADC CS2+",   false],
  [12, "ADC CS2-",  40, "ADC CS2-",   false],
  [9,  "ADC CS1+",  41, "ADC CS1+",   false],
  [10, "ADC CS1-",  42, "ADC CS1-",   false],
  [7,  "ADC MISO+", 43, "ADC MISO+",  false],
  [8,  "ADC MISO-", 44, "ADC MISO-",  false],
  [5,  "ADC MOSI+", 45, "ADC MOSI+",  false],
  [6,  "ADC MOSI-", 46, "ADC MOSI-",  false],
  [3,  "ADC CLK+",  47, "ADC CLK+",   false],
  [4,  "ADC CLK-",  48, "ADC CLK-",   false],
  [1,  "GND",       49, "GND",        false],
  [2,  "GND",       50, "GND",        false]
];

const topFixed = {};
const botFixed = {};
rows.forEach((r) => {
  topFixed[r[0]] = { sig: r[1], yellow: r[4] };
  if (r[2] !== null) botFixed[r[2]] = { sig: r[3], yellow: r[4] };
});

let mode = 'after';
let lockedWireIdx = null;

function setMode(m) {
  mode = m;
  lockedWireIdx = null;
  document.querySelectorAll('.toolbar button').forEach(b => b.classList.remove('active'));
  if (m === 'after') document.getElementById('btn-after').classList.add('active');
  if (m === 'before') document.getElementById('btn-before').classList.add('active');
  if (m === 'numbers') document.getElementById('btn-numbers').classList.add('active');
  render();
}

function sigColor(sig) {
  if (sig.includes("3.3")) return "#dc2626";
  if (sig.includes("GND")) return "#334155";
  if (sig.includes("NC") || sig === "—") return "#94a3b8";
  if (sig.includes("RST") || sig.includes("MODE")) return "#9333ea";
  if (sig.includes("ADC")) return "#0d9488";
  if (sig.includes("MOSI")) return "#2563eb";
  if (sig.includes("MISO")) return "#ea580c";
  if (sig.includes("LDAC")) return "#16a34a";
  if (sig.includes("CLK") || sig.includes("SS")) return "#d97706";
  return "#475569";
}

function svgEl(tag, attrs, text) {
  const el = document.createElementNS("http://www.w3.org/2000/svg", tag);
  for (const [k, v] of Object.entries(attrs || {})) el.setAttribute(k, v);
  if (text !== undefined) el.textContent = text;
  return el;
}

function getConnections() {
  return rows.map(r => {
    const tp = (mode === 'before') ? (52 - r[0]) : r[0];
    return { tp, bp: r[2], yellow: r[4] };
  });
}

function render() {
  const svg = document.getElementById('svg');
  svg.innerHTML = '';
  const hideGnd = document.getElementById('hideGnd').checked;
  const hideNc = document.getElementById('hideNc').checked;
  const onlyYellow = document.getElementById('onlyYellow').checked;
  const colorMismatch = document.getElementById('colorMismatch').checked;

  const rowH = 26, startY = 55;
  const leftX = 40, leftW = 240;
  const rightX = 860, rightW = 240;

  const leftTitle = mode === 'after' ? 'Плата СВЕРХУ (развёрнута 51..1)' :
                    mode === 'before' ? 'Плата СВЕРХУ ДО разворота (1..51)' :
                    'Плата СВЕРХУ (1..51 по порядку)';
  const rightTitle = 'Плата СНИЗУ (1..50, фиксирована)';

  svg.appendChild(svgEl('text', {x: leftX + leftW/2, y: 28, 'text-anchor': 'middle', 'font-size': 15, 'font-weight': 'bold'}, leftTitle));
  svg.appendChild(svgEl('text', {x: rightX + rightW/2, y: 28, 'text-anchor': 'middle', 'font-size': 15, 'font-weight': 'bold'}, rightTitle));

  svg.appendChild(svgEl('rect', {x: leftX-6, y: startY-8, width: leftW+12, height: 51*rowH+12, rx: 8, fill: '#f1f5f9', stroke: '#94a3b8', 'stroke-width': 1.5}));
  svg.appendChild(svgEl('rect', {x: rightX-6, y: startY-8 + rowH, width: rightW+12, height: 50*rowH+12, rx: 8, fill: '#f1f5f9', stroke: '#94a3b8', 'stroke-width': 1.5}));

  const topYMap = {}, botYMap = {};
  for (let p = 1; p <= 51; p++) {
    // В ПОСЛЕ левый разъём развёрнут (51 наверху, 1 внизу); в ДО и в числах 1 наверху, 51 внизу
    const visualRow = (mode === 'after') ? (51 - p) : (p - 1);
    topYMap[p] = startY + visualRow * rowH;
  }
  // Правый разъём ВСЕГДА 1..50 по порядку (смещён на 1 строку вниз, чтобы 1 стоял ровно напротив 50)
  for (let p = 1; p <= 50; p++) {
    botYMap[p] = startY + p * rowH;
  }

  const conns = getConnections();
  const topToConnIdx = {}, botToConnIdx = {};
  conns.forEach((c, idx) => {
    topToConnIdx[c.tp] = idx;
    if (c.bp !== null) botToConnIdx[c.bp] = idx;
  });

  const gWires = svgEl('g');
  const gPins = svgEl('g');
  svg.appendChild(gWires);
  svg.appendChild(gPins);

  // Левые пины
  for (let tp = 1; tp <= 51; tp++) {
    const info = topFixed[tp];
    const yL = topYMap[tp];
    const col = sigColor(info.sig);
    const cIdx = topToConnIdx[tp];

    const gL = svgEl('g', {class: 'pin-row', 'data-idx': cIdx});
    gL.appendChild(svgEl('rect', {
      x: leftX, y: yL, width: leftW, height: rowH - 3, rx: 4,
      fill: info.yellow ? '#fef08a' : '#ffffff', stroke: info.yellow ? '#eab308' : '#cbd5e1'
    }));
    gL.appendChild(svgEl('rect', {x: leftX + leftW - 36, y: yL, width: 36, height: rowH - 3, rx: 4, fill: col}));
    gL.appendChild(svgEl('text', {x: leftX + leftW - 18, y: yL + 16, 'text-anchor': 'middle', fill: '#fff', 'font-size': 12, 'font-weight': 'bold'}, tp));
    gL.appendChild(svgEl('text', {x: leftX + 10, y: yL + 16, fill: '#0f172a', 'font-size': 12, 'font-weight': '600'}, info.sig));
    gPins.appendChild(gL);

    gL.onmouseenter = () => highlight(cIdx);
    gL.onmouseleave = () => { if (lockedWireIdx === null) clearHighlight(); else highlight(lockedWireIdx); };
    gL.onclick = () => { lockedWireIdx = (lockedWireIdx === cIdx ? null : cIdx); if (lockedWireIdx === null) clearHighlight(); else highlight(cIdx); };
  }

  // Правые пины (всегда 1..50 сверху вниз)
  for (let bp = 1; bp <= 50; bp++) {
    const info = botFixed[bp];
    const yR = botYMap[bp];
    const col = sigColor(info.sig);
    const cIdx = botToConnIdx[bp];

    const gR = svgEl('g', {class: 'pin-row', 'data-idx': cIdx});
    gR.appendChild(svgEl('rect', {
      x: rightX, y: yR, width: rightW, height: rowH - 3, rx: 4,
      fill: info.yellow ? '#fef08a' : '#ffffff', stroke: info.yellow ? '#eab308' : '#cbd5e1'
    }));
    gR.appendChild(svgEl('rect', {x: rightX, y: yR, width: 36, height: rowH - 3, rx: 4, fill: col}));
    gR.appendChild(svgEl('text', {x: rightX + 18, y: yR + 16, 'text-anchor': 'middle', fill: '#fff', 'font-size': 12, 'font-weight': 'bold'}, bp));
    gR.appendChild(svgEl('text', {x: rightX + 46, y: yR + 16, fill: '#0f172a', 'font-size': 12, 'font-weight': '600'}, info.sig));
    gPins.appendChild(gR);

    gR.onmouseenter = () => highlight(cIdx);
    gR.onmouseleave = () => { if (lockedWireIdx === null) clearHighlight(); else highlight(lockedWireIdx); };
    gR.onclick = () => { lockedWireIdx = (lockedWireIdx === cIdx ? null : cIdx); if (lockedWireIdx === null) clearHighlight(); else highlight(cIdx); };
  }

  // Линии
  conns.forEach((c, idx) => {
    const topSig = topFixed[c.tp].sig;
    const botSig = c.bp === null ? '—' : botFixed[c.bp].sig;
    const show = !(hideGnd && topSig === "GND" && botSig === "GND") &&
                 !(hideNc && topSig === "NC" && botSig === "NC") &&
                 !(onlyYellow && !c.yellow);

    if (c.bp !== null && show) {
      const y1 = topYMap[c.tp] + (rowH - 3)/2;
      const y2 = botYMap[c.bp] + (rowH - 3)/2;
      const x1 = leftX + leftW, x2 = rightX;
      const isMatch = (topSig === botSig);
      const wireStroke = colorMismatch ? (isMatch ? "#16a34a" : "#dc2626") : sigColor(botSig);

      const path = svgEl('path', {
        d: `M ${x1} ${y1} C ${x1+220} ${y1}, ${x2-220} ${y2}, ${x2} ${y2}`,
        class: 'wire',
        'data-idx': idx,
        stroke: wireStroke,
        'stroke-dasharray': (topSig === 'NC' && botSig === 'NC') ? '4,4' : 'none',
        opacity: c.yellow ? '0.95' : '0.75'
      });
      path.onmouseenter = () => highlight(idx);
      path.onmouseleave = () => { if (lockedWireIdx === null) clearHighlight(); else highlight(lockedWireIdx); };
      path.onclick = () => { lockedWireIdx = (lockedWireIdx === idx ? null : idx); if (lockedWireIdx === null) clearHighlight(); else highlight(idx); };
      gWires.appendChild(path);
    }
  });
}

function highlight(idx) {
  const c = getConnections()[idx];
  const topSig = topFixed[c.tp].sig;
  document.querySelectorAll('.wire').forEach(el => {
    el.classList.toggle('highlighted', Number(el.dataset.idx) === idx);
    el.classList.toggle('dimmed', Number(el.dataset.idx) !== idx);
  });
  document.querySelectorAll('.pin-row').forEach(el => {
    el.classList.toggle('pin-hl', Number(el.dataset.idx) === idx);
  });

  if (c.bp === null) {
    document.getElementById('info').textContent = `Верхний пин ${c.tp} [${topSig}]  ═══►  Не подключен (—)`;
  } else {
    const botSig = botFixed[c.bp].sig;
    const status = (topSig === botSig) ? '✔ СОВПАДАЕТ' : '❌ ОШИБКА (НЕСОВПАДЕНИЕ СИГНАЛОВ!)';
    document.getElementById('info').textContent =
      `Верхний пин ${c.tp} [${topSig}]  ═══►  Нижний пин ${c.bp} [${botSig}]   |   ${status}`;
  }
}

function clearHighlight() {
  document.querySelectorAll('.wire').forEach(el => el.classList.remove('highlighted', 'dimmed'));
  document.querySelectorAll('.pin-row').forEach(el => el.classList.remove('pin-hl'));
  document.getElementById('info').textContent = 'Наведите мышкой на любой контакт или линию (клик — закрепить выделение).';
}

render();
</script>
</body>
</html>