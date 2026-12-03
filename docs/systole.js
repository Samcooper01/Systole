/* Systole project page: the interactive figures. */
var REDUCED = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;

/* Hero: a slow zoom through renders of the real layout, from the whole chip to one cell. */
(function () {
  var fig = document.getElementById('hero-zoom');
  if (!fig) return;
  var imgs = fig.querySelectorAll('.hz-img'), cap = document.getElementById('hz-cap'), dots = document.getElementById('hz-dots');
  var caps = [].map.call(imgs, function (i) { return i.getAttribute('data-cap'); });
  var cur = 0, timer = null;
  imgs.forEach(function (im, i) {
    var b = document.createElement('button'); b.type = 'button'; b.setAttribute('aria-label', im.getAttribute('data-short'));
    b.addEventListener('click', function () { stop(); show(i); }); dots.appendChild(b);
  });
  function show(i) {
    cur = i;
    imgs.forEach(function (im, k) { im.classList.toggle('on', k === i); });
    [].forEach.call(dots.children, function (b, k) { b.classList.toggle('on', k === i); });
    cap.innerHTML = caps[i];
  }
  function start() { if (!REDUCED && !timer) timer = setInterval(function () { show((cur + 1) % imgs.length); }, 3800); }
  function stop() { if (timer) { clearInterval(timer); timer = null; } }
  fig.addEventListener('mouseenter', stop); fig.addEventListener('mouseleave', start);
  show(0); start();
})();

/* A 3x3 output-stationary systolic array multiplying two small matrices. Every input number is one
   element that keeps its identity: at step t, A[i][k] sits in column t - 1 - i - k of row i and
   B[k][j] in row t - 1 - j - k of column j, so the numbers glide one cell per step. */
(function () {
  var svg = document.getElementById('sa-svg');
  if (!svg) return;
  var NS = 'http://www.w3.org/2000/svg';
  var A = [[1, 2, 0], [0, 1, 3], [2, 1, 1]], B = [[2, 0, 1], [1, 3, 0], [0, 1, 2]];
  var N = 3, LAST = 3 * N - 2, CELL = 86, GX = 312, GY = 206, LA = 46, LB = 30, RX = 650, RY = 230, RC = 54;
  var t = 0, timer = null, played = false;
  var cap = document.getElementById('sa-cap'), cnt = document.getElementById('sa-count'), dots = document.getElementById('sa-dots');
  var play = document.getElementById('sa-play'), prev = document.getElementById('sa-prev'), next = document.getElementById('sa-next');
  function el(name, attrs, text, parent) {
    var e = document.createElementNS(NS, name);
    for (var k in attrs) e.setAttribute(k, attrs[k]);
    if (text !== undefined) e.textContent = text;
    (parent || svg).appendChild(e); return e;
  }
  /* static scene */
  el('text', { x: GX, y: 18, 'class': 'dg-k' }, 'MATRIX B ENTERS FROM THE TOP, ONE COLUMN PER CELL COLUMN');
  el('text', { x: 10, y: GY - 16, 'class': 'dg-k' }, 'MATRIX A ENTERS');
  el('text', { x: 10, y: GY - 2, 'class': 'dg-k' }, 'FROM THE LEFT');
  el('text', { x: RX, y: RY - 18, 'class': 'dg-k' }, 'THE PRODUCT, A × B');
  for (var i = 0; i < N; i++) el('rect', { x: GX - 5 * LA - 4, y: GY + i * CELL + CELL / 2 - 17, width: 5 * LA, height: 34, rx: 17, 'class': 'sa-lane' });
  for (var j = 0; j < N; j++) el('rect', { x: GX + j * CELL + CELL / 2 - 17, y: GY - 5 * LB - 4, width: 34, height: 5 * LB, rx: 17, 'class': 'sa-lane' });
  var cells = [], sums = [], res = [], resT = [];
  for (i = 0; i < N; i++) for (j = 0; j < N; j++) {
    var x = GX + j * CELL, y = GY + i * CELL;
    cells.push(el('rect', { x: x + 4, y: y + 4, width: CELL - 8, height: CELL - 8, rx: 9, 'class': 'dg-cell' }));
    el('text', { x: x + CELL / 2, y: y + 46, 'class': 'dg-m', 'text-anchor': 'middle' }, '×');
    sums.push(el('text', { x: x + CELL / 2, y: y + 70, 'class': 'dg-sum', 'text-anchor': 'middle' }, '0'));
    res.push(el('rect', { x: RX + j * RC, y: RY + i * RC, width: RC - 6, height: RC - 6, rx: 6, 'class': 'dg-res' }));
    resT.push(el('text', { x: RX + j * RC + (RC - 6) / 2, y: RY + i * RC + RC / 2 + 3, 'class': 'dg-m', 'text-anchor': 'middle' }, '?'));
  }
  el('text', { x: RX, y: RY + 3 * RC + 18, 'class': 'dg-m' }, 'fills in as each cell finishes');
  /* moving numbers */
  var movers = [];
  for (i = 0; i < N; i++) for (var k = 0; k < N; k++) movers.push({ kind: 'a', i: i, k: k, e: el('text', { 'class': 'dg-a sa-mv', 'text-anchor': 'middle' }, A[i][k]) });
  for (j = 0; j < N; j++) for (k = 0; k < N; k++) movers.push({ kind: 'b', j: j, k: k, e: el('text', { 'class': 'dg-bv sa-mv', 'text-anchor': 'middle' }, B[k][j]) });
  function place(m) {
    var x, y, vis = 1;
    if (m.kind === 'a') {
      var c = t - 1 - m.i - m.k;
      if (c < 0) { x = GX - 4 - (-c - 0.5) * LA; y = GY + m.i * CELL + CELL / 2 + 5; }
      else if (c < N) { x = GX + c * CELL + 22; y = GY + m.i * CELL + 32; }
      else { x = GX + N * CELL + 14; y = GY + m.i * CELL + 32; vis = 0; }
    } else {
      var r = t - 1 - m.j - m.k;
      if (r < 0) { x = GX + m.j * CELL + CELL / 2; y = GY - 4 - (-r - 0.5) * LB + 5; }
      else if (r < N) { x = GX + m.j * CELL + CELL - 22; y = GY + r * CELL + 32; }
      else { x = GX + m.j * CELL + CELL - 22; y = GY + N * CELL + 14; vis = 0; }
    }
    m.e.style.transform = 'translate(' + x + 'px,' + y + 'px)';
    m.e.style.opacity = vis;
  }
  function kAt(i, j) { return t - 1 - i - j; }
  function sumAt(i, j, upto) { var v = 0; for (var k = 0; k <= Math.min(N - 1, upto); k++) v += A[i][k] * B[k][j]; return v; }
  for (var d = 0; d <= LAST; d++) (function (n) {
    var b = document.createElement('button'); b.type = 'button'; b.setAttribute('aria-label', 'Step ' + n);
    b.addEventListener('click', function () { stop(); go(n); }); dots.appendChild(b);
  })(d);
  function draw() {
    var busy = 0;
    for (var i = 0; i < N; i++) for (var j = 0; j < N; j++) {
      var n = i * N + j, k = kAt(i, j), on = t > 0 && k >= 0 && k < N, fin = k >= N - 1;
      if (on) busy++;
      cells[n].setAttribute('class', 'dg-cell' + (on ? ' busy' : fin ? ' done' : ''));
      sums[n].textContent = t > 0 && k >= 0 ? sumAt(i, j, k) : 0;
      res[n].setAttribute('class', 'dg-res' + (fin ? ' done' : ''));
      resT[n].setAttribute('class', fin ? 'dg-sum' : 'dg-m'); resT[n].textContent = fin ? sumAt(i, j, N - 1) : '?';
    }
    movers.forEach(place);
    cnt.textContent = 'Step ' + t + ' of ' + LAST + ' · ' + busy + ' of 9 cells busy';
    cap.innerHTML = say(busy);
    prev.disabled = t === 0; next.disabled = t === LAST;
    [].forEach.call(dots.children, function (b, n) { b.classList.toggle('on', n === t); });
  }
  function say(busy) {
    if (t === 0) return '<b>Ready.</b> Each row of A waits in a lane on the left, each column of B in a lane on top. Every lane starts one step after the one before it, so the right pairs of numbers meet in the right cell.';
    if (t === 1) return '<b>Step 1.</b> One pair has arrived, in the top-left cell. It multiplies them and starts its running sum.';
    if (t === LAST) return '<b>Step ' + t + '.</b> The last cell finishes. Every cell holds one entry of A × B, and each input number was read once and used by three cells on its way through.';
    return '<b>Step ' + t + '.</b> Every number moved one cell: A values to the right, B values down. ' + busy + ' cells hold a pair, multiply it, and add the product to their own sum.';
  }
  function stop() { if (timer) { clearInterval(timer); timer = null; } play.textContent = '▶ Play'; }
  function go(n) { t = Math.max(0, Math.min(LAST, n)); draw(); }
  function start() {
    if (timer) return;
    if (t === LAST) go(0);
    play.textContent = '❚❚ Pause';
    timer = setInterval(function () { if (t >= LAST) { stop(); return; } go(t + 1); }, 1400);
  }
  play.addEventListener('click', function () { timer ? stop() : start(); });
  next.addEventListener('click', function () { stop(); go(t + 1); });
  prev.addEventListener('click', function () { stop(); go(t - 1); });
  svg.classList.add('instant'); draw(); requestAnimationFrame(function () { svg.classList.remove('instant'); });
  if (!REDUCED && 'IntersectionObserver' in window) {
    new IntersectionObserver(function (es) {
      es.forEach(function (e) { if (e.isIntersecting && !played) { played = true; setTimeout(start, 500); } });
    }, { threshold: 0.6 }).observe(svg);
  }
})();

/* Clickable floorplan. Block outlines in micrometres, read from the routed layout (die 5128 x 3888). */
(function () {
  var svg = document.getElementById('fp-svg');
  if (!svg) return;
  var NS = 'http://www.w3.org/2000/svg', DIE_H = 3888;
  var PROC = 'In the chip: processor clock, half rate (500 MHz).', FAST = 'In the chip: the 1 GHz clock.';
  var B = [
    { g: 'Accelerator', n: 'Matrix array, 128x128', x: 1616.928, y: 200.016, w: 3488, h: 3488, typ: 1344, slow: 1017,
      d: '16,384 multiply-add cells in four 64x64 clusters. In the layout it is the 8-bit integer version of the array.',
      c: 'Setup only: hold is not met between its four clusters. ' + FAST },
    { g: 'Accelerator', n: 'Scratchpad', x: 340.008, y: 209.184, w: 1080, h: 1824, sp: 'meets 1 GHz', sps: 'typical only',
      d: 'Feeds the array and collects its results. It holds its own hardened accumulator block, closed inside the frozen Scratchpad.',
      c: 'Setup +22 ps, hold +2 ps at typical; not met at slow. ' + FAST },
    { g: 'Accelerator', n: 'Transposer', x: 1150.032, y: 2066.592, w: 418.43, h: 418.43, typ: 1540, slow: 1220, d: 'Turns rows into columns on the way into the array.', c: FAST },
    { g: 'Accelerator', n: 'Convolution unroller', x: 460.032, y: 2066.592, w: 203.584, h: 203.584, typ: 1052, slow: 762, d: 'Turns one convolution command into the sequence of array operations it needs. Rebuilt to run its control at half rate.', c: FAST },
    { g: 'Accelerator', n: 'Matrix multiply unroller', x: 340.032, y: 2066.592, w: 85.799, h: 85.799, typ: 1647, slow: 1196, d: 'Splits a large matrix multiply into array-sized tiles.', c: FAST },
    { g: 'Accelerator', n: 'Reservation station', x: 700.032, y: 2066.592, w: 103.8, h: 103.8, typ: 1019, slow: 748, d: 'Queues the accelerator’s commands and tracks which ones depend on each other.', c: FAST },
    { g: 'Accelerator', n: 'Accelerator address translation', x: 840, y: 2066.592, w: 31.76, h: 31.76, typ: 1820, slow: 1335, d: 'Translates the accelerator’s virtual addresses into physical ones.', c: FAST },
    { g: 'Processor', n: 'Rocket control core', x: 520.032, y: 2902.512, w: 104.939, h: 104.939, typ: 1334, slow: 978, d: 'Runs the generation loop and sends commands to the array and the vector unit. Its bit-count instructions were removed to reach this speed.', c: PROC },
    { g: 'Processor', n: 'Floating-point unit', x: 340.032, y: 2902.512, w: 131.467, h: 131.467, typ: 1168, slow: 863, d: 'Floating-point math for the control core, shared with the vector unit for its multiply-adds. Pipelined inside the multiplier.', c: PROC },
    { g: 'Processor', n: 'Data cache', x: 680.016, y: 2563.392, w: 249.089, h: 249.089, typ: 1177, slow: 885, d: 'The control core’s data cache.', c: PROC },
    { g: 'Processor', n: 'Instruction fetch', x: 980.016, y: 2563.392, w: 199.579, h: 199.579, typ: 1286, slow: 960, d: 'Fetches and predicts the control core’s instructions.', c: PROC },
    { g: 'Processor', n: 'Page-table walker', x: 1230, y: 2568.528, w: 140, h: 140, typ: 1662, slow: 1239, d: 'Finds address translations in memory when they are not already cached.', c: PROC },
    { g: 'Processor', n: 'Vector backend', x: 340.032, y: 2563.392, w: 293.347, h: 293.347, typ: 1012, slow: 734, d: 'The Saturn vector unit’s math: softmax, normalization, activations, position encoding. Re-pipelined in 19 verified steps.', c: PROC },
    { g: 'Processor', n: 'Vector memory unit', x: 680.016, y: 2908.992, w: 93.055, h: 93.055, typ: 1087, slow: 795, d: 'Moves vector data between memory and the vector unit.', c: PROC },
    { g: 'System', n: 'Timer and software interrupts', x: 420, y: 40.512, w: 20.806, h: 20.806, typ: 1981, slow: 1337, d: 'Keeps time and raises software interrupts.', c: FAST },
    { g: 'System', n: 'Interrupt controller', x: 470.016, y: 40.512, w: 13.087, h: 13.087, typ: 2965, slow: 2042, d: 'Routes external interrupts to the control core.', c: FAST },
    { g: 'System', n: 'Debug module', x: 340.032, y: 46.992, w: 46.98, h: 46.98, typ: 2318, slow: 1729, d: 'Lets a debugger halt the core and read its state.', c: 'In the chip: the 1 GHz clock, through its own gate.' },
    { g: 'System', n: 'Serial link', x: 520.032, y: 46.992, w: 82.202, h: 82.202, sp: 'no path', sps: 'nothing to time', d: 'The link to the host: model and prompts in, results out. It has no register-to-register path.', c: FAST }
  ];
  var panel = document.getElementById('fp-panel'), list = document.getElementById('fp-list'), rects = [], btns = [];
  function show(i) {
    var b = B[i], top = b.sp || (b.typ + ' MHz'), sub = b.sps || (b.slow + ' MHz slow');
    panel.innerHTML = '';
    var h = document.createElement('h4'); h.textContent = b.n;
    var sp = document.createElement('div'); sp.className = 'sp';
    var big = document.createElement('b'); big.textContent = top; sp.appendChild(big);
    sp.appendChild(document.createTextNode(b.sp ? sub : 'typical · ' + sub));
    var p = document.createElement('p'); p.textContent = b.d;
    var c = document.createElement('p'); c.className = 'clk'; c.textContent = b.c;
    panel.appendChild(h); panel.appendChild(sp); panel.appendChild(p); panel.appendChild(c);
    rects.forEach(function (r, k) { r.classList.toggle('sel', k === i); });
    btns.forEach(function (x, k) { x.classList.toggle('sel', k === i); });
  }
  var lastG = '';
  B.forEach(function (b, i) {
    var pad = Math.max(0, (70 - Math.min(b.w, b.h)) / 2), r = document.createElementNS(NS, 'rect');
    r.setAttribute('x', b.x - pad); r.setAttribute('y', DIE_H - b.y - b.h - pad);
    r.setAttribute('width', b.w + 2 * pad); r.setAttribute('height', b.h + 2 * pad);
    r.setAttribute('tabindex', '0'); r.setAttribute('role', 'button'); r.setAttribute('aria-label', b.n);
    var tt = document.createElementNS(NS, 'title'); tt.textContent = b.n; r.appendChild(tt);
    r.addEventListener('click', function () { show(i); });
    r.addEventListener('keydown', function (e) { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); show(i); } });
    rects.push(r);
    if (b.g !== lastG) { var g = document.createElement('span'); g.className = 'grp'; g.textContent = b.g; list.appendChild(g); lastG = b.g; }
    var bt = document.createElement('button'); bt.type = 'button'; bt.textContent = b.n;
    bt.addEventListener('click', function () { show(i); }); btns.push(bt); list.appendChild(bt);
  });
  rects.map(function (r, i) { return [r, B[i].w * B[i].h]; }).sort(function (a, b) { return b[1] - a[1]; })
    .forEach(function (p) { svg.appendChild(p[0]); });
  show(0);
})();

/* Results chart: every block's register-to-register maximum frequency, typical or slow corner. */
(function () {
  var svg = document.getElementById('rc-svg');
  if (!svg) return;
  var NS = 'http://www.w3.org/2000/svg';
  var G = [
    ['THE ARRAY, BOTTOM TO TOP', [['Multiply-add cell', 2672.5, 1955.6], ['4x4 cluster', 1596.8, 1178.7], ['16x16 cluster', 1430.4, 1065.4],
      ['64x64 cluster', 1185.0, 901.0, 'After the hand-built clock tree; 852 MHz with the tool’s tree.'], ['128x128 array', 1344, 1017.4, 'Setup only: hold is not met between its four clusters.']]],
    ['ACCELERATOR', [['Transposer', 1540.1, 1219.5], ['Matrix multiply unroller', 1647.3, 1195.9], ['Convolution unroller', 1051.7, 762.2, 'Control rebuilt to run at half rate.'],
      ['Reservation station', 1019.2, 748.0], ['Accumulator memory', 1497.6, 1179.3, 'Built standalone; in the chip it sits inside the Scratchpad.'], ['Accumulator scaling', 1123.7, 903.6, 'Built standalone; in the chip it sits inside the Scratchpad.'],
      ['Accelerator address translation', 1819.7, 1334.8]]],
    ['PROCESSOR AND VECTOR UNIT', [['Rocket control core', 1334.1, 978.2, '974 MHz before the bit-count instructions were removed.'], ['Floating-point unit', 1168.4, 862.7, '636 MHz before the multiplier was split.'], ['Data cache', 1177.4, 884.6, '744 MHz before the library and density fix.'],
      ['Instruction fetch', 1285.9, 959.5], ['Instruction address translation', 1729.3, 1280.9, 'Built standalone; in the chip it sits inside instruction fetch.'], ['Page-table walker', 1662.0, 1239.1],
      ['Control and status registers', 2136.3, 1615.6, 'Built standalone; in the chip it sits inside the Rocket core.'], ['Vector backend', 1011.8, 733.8, '613 MHz before re-pipelining.'], ['Vector memory unit', 1087.2, 794.5],
      ['Vector compactor', 1520.0, 1130.1, 'An earlier standalone build; in the chip it sits inside the vector memory unit.'], ['Beat merger', 1024.2, 747.9, 'Built standalone; in the chip it sits inside the Scratchpad.']]],
    ['SYSTEM', [['Timer and software interrupts', 1980.9, 1337.0], ['Interrupt controller', 2965.3, 2041.8], ['Debug module', 2318.1, 1729.0]]]
  ];
  var X0 = 240, X1 = 790, MAX = 3000, ROW = 22, GAP = 26, TOP = 24, mode = 0, bars = [], vals = [];
  var tip = document.getElementById('rc-tip'), wrap = document.getElementById('rc-fig');
  function sx(v) { return X0 + (X1 - X0) * v / MAX; }
  function el(n, a, tx) { var e = document.createElementNS(NS, n); for (var k in a) e.setAttribute(k, a[k]); if (tx !== undefined) e.textContent = tx; svg.appendChild(e); return e; }
  var rows = 0; G.forEach(function (g) { rows += g[1].length; });
  var H = TOP + rows * ROW + G.length * GAP + 8;
  svg.setAttribute('viewBox', '0 0 860 ' + H);
  for (var v = 0; v <= MAX; v += 500) {
    el('line', { x1: sx(v), x2: sx(v), y1: TOP - 6, y2: H - 4, 'class': 'ch-gridl' });
    el('text', { x: sx(v), y: TOP - 10, 'class': 'rc-val', 'text-anchor': 'middle' }, v);
  }
  var y = TOP;
  G.forEach(function (g) {
    y += GAP; el('text', { x: 4, y: y - 8, 'class': 'rc-grp' }, g[0]);
    g[1].forEach(function (r) {
      var hit = el('rect', { x: 0, y: y, width: 860, height: ROW, 'class': 'rc-hit' });
      el('text', { x: X0 - 8, y: y + 15, 'class': 'rc-name', 'text-anchor': 'end' }, r[0] + (r[3] ? ' *' : ''));
      var bar = el('rect', { x: X0, y: y + 4, height: ROW - 8, width: 0, rx: 2, 'class': 'rc-bar typ' });
      bars.push([bar, r, hit]); vals.push(el('text', { x: X0, y: y + 15, 'class': 'rc-val' }, ''));
      y += ROW;
    });
  });
  el('line', { x1: sx(1000), x2: sx(1000), y1: TOP - 2, y2: H - 4, 'class': 'rc-goal' });
  el('text', { x: sx(1000) + 5, y: TOP + 12, 'class': 'rc-val' }, '1 GHz');
  bars.forEach(function (p) {
    var r = p[1];
    function showTip(ev) {
      tip.innerHTML = '<b>' + r[0] + '</b><span>' + r[1].toFixed(1) + ' MHz typical · ' + r[2].toFixed(1) + ' MHz slow</span>' + (r[3] ? '<em>' + r[3] + '</em>' : '');
      var box = wrap.getBoundingClientRect();
      tip.style.left = Math.min(ev.clientX - box.left + 14, box.width - 280) + 'px';
      tip.style.top = (ev.clientY - box.top + 14) + 'px';
      tip.classList.add('on'); p[0].classList.add('hot');
    }
    p[2].addEventListener('mousemove', showTip);
    p[2].addEventListener('mouseleave', function () { tip.classList.remove('on'); p[0].classList.remove('hot'); });
  });
  var bt = document.getElementById('rc-typ'), bs = document.getElementById('rc-slow'), note = document.getElementById('rc-note');
  function render() {
    var over = 0;
    bars.forEach(function (p, i) {
      var val = p[1][1 + mode]; if (val >= 1000) over++;
      p[0].setAttribute('width', Math.max(1, sx(val) - X0)); p[0].setAttribute('class', 'rc-bar ' + (mode ? 'slow' : 'typ'));
      vals[i].setAttribute('x', sx(val) + 6); vals[i].textContent = Math.round(val);
    });
    note.textContent = (mode ? 'Slow corner' : 'Typical corner') + ', MHz: ' + over + ' of ' + bars.length + ' blocks at or above 1 GHz. Hover a row for both corners.';
    bt.classList.toggle('on', mode === 0); bs.classList.toggle('on', mode === 1);
    bt.setAttribute('aria-pressed', mode === 0); bs.setAttribute('aria-pressed', mode === 1);
  }
  bt.addEventListener('click', function () { mode = 0; render(); });
  bs.addEventListener('click', function () { mode = 1; render(); });
  requestAnimationFrame(render);
})();

/* Highlight the contents entry for the section being read. */
(function () {
  var links = {};
  document.querySelectorAll('.toc a').forEach(function (a) { links[a.getAttribute('href').slice(1)] = a; });
  if (!('IntersectionObserver' in window)) return;
  var obs = new IntersectionObserver(function (entries) {
    entries.forEach(function (e) {
      if (!e.isIntersecting) return;
      Object.keys(links).forEach(function (k) { links[k].classList.toggle('on', k === e.target.id); });
    });
  }, { rootMargin: '-30% 0px -65% 0px' });
  document.querySelectorAll('.doc main > section').forEach(function (s) { obs.observe(s); });
})();

/* Phones: a hint on any figure wider than its box, since it scrolls sideways. */
(function () {
  var boxes = [].slice.call(document.querySelectorAll('.diagram .scroll'));
  boxes.forEach(function (box) {
    var hint = document.createElement('p');
    hint.className = 'swipe'; hint.textContent = 'Swipe sideways to see the whole figure →';
    box.parentNode.insertBefore(hint, box);
  });
  function mark() { boxes.forEach(function (box) { box.previousSibling.classList.toggle('on', box.scrollWidth > box.clientWidth + 2); }); }
  window.addEventListener('resize', mark); mark();
})();

/* Workload calculator: one Llama 3 8B layer, 8-bit numbers, a 128x128 array at 1 GHz and 1 TB/s
   (1024 GB/s, as in sweeps/scale-sim/phase-b). Weights are read once per step and shared by every
   token in it; attention compares with the cached keys and values (2 x 8 heads x 128 numbers per
   cached token, 32 query heads x 128 x 2 multiply-adds per cached token). */
(function () {
  var fig = document.getElementById('wl-fig');
  if (!fig) return;
  var W = 218.1e6, KVB = 2 * 8 * 128, ATT = 2 * 32 * 128, PEAK = 16384e9, BW = 1024e9, RIDGE = PEAK / BW;
  var pre = document.getElementById('wl-pre'), dec = document.getElementById('wl-dec');
  var sS = document.getElementById('wl-s'), sT = document.getElementById('wl-t');
  var sl = document.getElementById('wl-slabel'), sv = document.getElementById('wl-sval'), tv = document.getElementById('wl-tval');
  var trow = document.getElementById('wl-trow'), mode = 'pre';
  function fmt(n) {
    if (n >= 1e9) return (n / 1e9).toFixed(n >= 1e10 ? 0 : 1) + ' billion';
    if (n >= 1e6) return (n / 1e6).toFixed(n >= 1e7 ? 0 : 1) + ' million';
    return Math.round(n).toLocaleString();
  }
  function bytes(n) { return n >= 1e9 ? (n / 1e9).toFixed(2) + ' GB' : (n / 1e6).toFixed(n >= 1e7 ? 0 : 1) + ' MB'; }
  function ms(s) { return s >= 1 ? s.toFixed(2) + ' s' : (s * 1e3).toFixed(s * 1e3 >= 10 ? 0 : 1) + ' ms'; }
  function render() {
    var n = Math.pow(2, +sS.value), T = Math.pow(2, +sT.value), macs, by;
    if (mode === 'pre') { macs = n * W + ATT * n * (n + 1) / 2; by = W + KVB * n; }
    else { macs = n * (W + ATT * T); by = W + n * KVB * T; }
    var ai = macs / by, tc = macs / PEAK, tm = by / BW, t = Math.max(tc, tm);
    sv.textContent = n.toLocaleString() + (mode === 'pre' ? (n === 1 ? ' token' : ' tokens') : (n === 1 ? ' conversation' : ' conversations'));
    tv.textContent = T.toLocaleString() + ' tokens';
    document.getElementById('wl-macs').textContent = fmt(macs);
    document.getElementById('wl-bytes').textContent = bytes(by);
    document.getElementById('wl-ai').textContent = ai >= 100 ? Math.round(ai).toLocaleString() : ai.toFixed(ai < 10 ? 2 : 1);
    var f = document.getElementById('wl-fill');
    f.style.width = Math.min(100, ai / 64 * 100) + '%';
    f.className = ai >= RIDGE ? 'ok' : '';
    var v;
    if (ai < RIDGE) v = '<b>Memory is the limit.</b> The array sits idle ' + Math.round(100 - ai / RIDGE * 100) + '% of the time, waiting for weights to arrive. ';
    else v = '<b>The array is the limit.</b> Every cell is busy; memory keeps up with ' + Math.round(100 - RIDGE / ai * 100) + '% to spare. ';
    if (mode === 'pre') v += 'The whole prompt takes about ' + ms(32 * t) + ' through all 32 layers.';
    else v += 'About ' + Math.round(n / (32 * t)).toLocaleString() + ' tokens per second in total, ' + (n / (32 * t) / n).toFixed(0) + ' for each conversation.';
    document.getElementById('wl-verdict').innerHTML = v;
  }
  function setMode(m) {
    mode = m; pre.classList.toggle('on', m === 'pre'); dec.classList.toggle('on', m === 'dec');
    sl.textContent = m === 'pre' ? 'Prompt length' : 'Conversations at once';
    sS.max = m === 'pre' ? 11 : 8; sS.value = m === 'pre' ? 9 : 0;
    trow.style.display = m === 'pre' ? 'none' : '';
    render();
  }
  pre.addEventListener('click', function () { setMode('pre'); });
  dec.addEventListener('click', function () { setMode('dec'); });
  sS.addEventListener('input', render); sT.addEventListener('input', render);
  setMode('pre');
})();

/* Full-screen pictures: click a block's layout to see it full screen; click again for actual size, Escape to close. */
(function () {
  var imgs = document.querySelectorAll('.bimg img, .lvl img');
  if (!imgs.length) return;
  var box = document.createElement('div'); box.className = 'lb'; box.setAttribute('role', 'dialog'); box.setAttribute('aria-modal', 'true');
  box.innerHTML = '<button class="lb-x" type="button" aria-label="Close">&times;</button><div class="lb-scroll"><img alt=""></div><p class="lb-cap"></p>';
  document.body.appendChild(box);
  var big = box.querySelector('img'), cap = box.querySelector('.lb-cap'), last = null;
  function close() { box.classList.remove('on', 'actual'); document.body.style.overflow = ''; if (last) last.focus(); }
  function open(img) {
    last = img; big.src = img.dataset.full || img.src; big.alt = img.alt;
    var card = img.closest('.bcard, .lvl'), h = card && card.querySelector('h3, b');
    cap.textContent = (h ? h.textContent + ': ' : '') + 'click the picture for actual size, Escape to close.';
    box.classList.add('on'); document.body.style.overflow = 'hidden'; box.querySelector('.lb-x').focus();
  }
  imgs.forEach(function (img) {
    img.tabIndex = 0; img.setAttribute('role', 'button'); img.title = 'View full screen';
    img.addEventListener('click', function () { open(img); });
    img.addEventListener('keydown', function (e) { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); open(img); } });
  });
  big.addEventListener('click', function (e) { e.stopPropagation(); box.classList.toggle('actual'); });
  box.addEventListener('click', function (e) { if (e.target === box || e.target.classList.contains('lb-scroll')) close(); });
  box.querySelector('.lb-x').addEventListener('click', close);
  document.addEventListener('keydown', function (e) { if (e.key === 'Escape' && box.classList.contains('on')) close(); });
})();
