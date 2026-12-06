// Light / dark theme: system default, manual toggle persists.
(function () {
  var KEY = 'ironward-theme';
  var root = document.documentElement;
  var btn = document.getElementById('theme-toggle');
  var media = window.matchMedia ? window.matchMedia('(prefers-color-scheme: light)') : null;

  function systemTheme() {
    return media && media.matches ? 'light' : 'dark';
  }

  function storedTheme() {
    try {
      var value = localStorage.getItem(KEY);
      return value === 'light' || value === 'dark' ? value : null;
    } catch (e) {
      return null;
    }
  }

  function apply(theme, persist) {
    var next = theme === 'light' ? 'light' : 'dark';
    root.setAttribute('data-theme', next);
    if (persist) {
      try { localStorage.setItem(KEY, next); } catch (e) {}
    }
    if (btn) {
      var toLight = next === 'dark';
      btn.setAttribute('aria-label', toLight ? 'Switch to light mode' : 'Switch to dark mode');
      btn.setAttribute('title', toLight ? 'Switch to light mode' : 'Switch to dark mode');
    }
  }

  apply(storedTheme() || systemTheme(), false);

  if (btn) {
    btn.addEventListener('click', function () {
      var current = root.getAttribute('data-theme') === 'light' ? 'light' : 'dark';
      apply(current === 'light' ? 'dark' : 'light', true);
    });
  }

  if (media) {
    var onChange = function () {
      if (!storedTheme()) apply(systemTheme(), false);
    };
    if (typeof media.addEventListener === 'function') {
      media.addEventListener('change', onChange);
    } else if (typeof media.addListener === 'function') {
      media.addListener(onChange);
    }
  }
})();

// Screenshot / badge lightbox
(function () {
  var box = document.getElementById('lightbox');
  if (!box) return;

  var img = box.querySelector('img');
  var caption = box.querySelector('.lightbox-caption');
  var closeBtn = box.querySelector('.lightbox-close');
  var prevBtn = box.querySelector('.lightbox-prev');
  var nextBtn = box.querySelector('.lightbox-next');
  var group = [];
  var current = 0;

  function render() {
    var btn = group[current];
    if (!btn) return;
    img.src = btn.getAttribute('data-src') || '';
    img.alt = btn.getAttribute('data-alt') || '';
    var fig = btn.closest('figure');
    var cap = fig ? fig.querySelector('figcaption') : null;
    if (caption) {
      caption.textContent = cap ? cap.textContent.trim() : '';
    }
    var canCycle = group.length > 1;
    if (prevBtn) prevBtn.hidden = !canCycle;
    if (nextBtn) nextBtn.hidden = !canCycle;
  }

  function step(delta) {
    if (group.length < 2) return;
    current = (current + delta + group.length) % group.length;
    render();
  }

  function open(btn) {
    var container = btn.closest('.theme-grid, .gallery');
    group = container ? Array.prototype.slice.call(container.querySelectorAll('.shot-btn')) : [btn];
    current = Math.max(0, group.indexOf(btn));
    render();
    box.hidden = false;
    document.body.style.overflow = 'hidden';
    if (closeBtn) closeBtn.focus();
  }

  function close() {
    box.hidden = true;
    img.removeAttribute('src');
    if (caption) caption.textContent = '';
    group = [];
    document.body.style.overflow = '';
  }

  document.querySelectorAll('.shot-btn').forEach(function (btn) {
    btn.addEventListener('click', function () {
      open(btn);
    });
  });

  if (prevBtn) {
    prevBtn.addEventListener('click', function (e) {
      e.stopPropagation();
      step(-1);
    });
  }
  if (nextBtn) {
    nextBtn.addEventListener('click', function (e) {
      e.stopPropagation();
      step(1);
    });
  }

  box.addEventListener('click', function (e) {
    if (e.target === box || e.target === closeBtn) close();
  });

  document.addEventListener('keydown', function (e) {
    if (box.hidden) return;
    if (e.key === 'Escape') close();
    else if (e.key === 'ArrowLeft') step(-1);
    else if (e.key === 'ArrowRight') step(1);
  });
})();

// Live CurseForge download count + daily history SVG graph.
(function () {
  var pill = document.getElementById('cf-downloads');
  var countEl = document.getElementById('cf-downloads-count');
  var card = document.getElementById('dl-chart-card');
  var totalEl = document.getElementById('dl-total');
  var deltaEl = document.getElementById('dl-delta');
  var wrap = document.getElementById('dl-svg-wrap');
  var noteEl = document.getElementById('dl-note');
  if (typeof fetch !== 'function') return;

  var CF_PROJECT_ID = '1854308';

  function renderGraph(rows) {
    if (!card || !wrap || !rows || rows.length === 0) return;
    var latest = rows[rows.length - 1];
    if (totalEl) totalEl.textContent = Number(latest.total).toLocaleString();
    if (pill && countEl) {
      countEl.textContent = Number(latest.total).toLocaleString();
      pill.hidden = false;
    }

    if (deltaEl) {
      if (rows.length >= 2) {
        var prev = rows[rows.length - 2];
        var diff = latest.total - prev.total;
        deltaEl.textContent = (diff >= 0 ? '+' : '') + diff.toLocaleString() + ' today';
      } else {
        deltaEl.textContent = 'Tracking daily';
      }
    }

    var W = 680, H = 150, padL = 44, padR = 16, padT = 16, padB = 26;
    var plotW = W - padL - padR;
    var plotH = H - padT - padB;
    var minV = rows[0].total, maxV = rows[0].total;
    for (var i = 1; i < rows.length; i++) {
      if (rows[i].total < minV) minV = rows[i].total;
      if (rows[i].total > maxV) maxV = rows[i].total;
    }
    var lo = Math.max(0, Math.floor(minV * 0.9));
    var hi = Math.max(lo + 10, Math.ceil(maxV * 1.05));

    function xAt(idx) {
      if (rows.length === 1) return padL + plotW / 2;
      return padL + (idx / (rows.length - 1)) * plotW;
    }
    function yAt(val) {
      return padT + plotH - ((val - lo) / (hi - lo)) * plotH;
    }

    var pts = [];
    for (var j = 0; j < rows.length; j++) {
      pts.push({ x: xAt(j), y: yAt(rows[j].total), date: rows[j].date, total: rows[j].total });
    }

    var linePath = '';
    var areaPath = '';
    if (pts.length >= 2) {
      linePath = pts.map(function (p, idx) { return (idx === 0 ? 'M' : 'L') + p.x.toFixed(1) + ',' + p.y.toFixed(1); }).join(' ');
      areaPath = linePath + ' L' + pts[pts.length - 1].x.toFixed(1) + ',' + (padT + plotH) + ' L' + pts[0].x.toFixed(1) + ',' + (padT + plotH) + ' Z';
    }

    var midVal = Math.round((lo + hi) / 2);
    var firstLabel = rows[0].date.slice(5);
    var lastLabel = latest.date.slice(5);
    var dots = pts.map(function (p, idx) {
      var isLast = idx === pts.length - 1;
      return '<circle cx="' + p.x.toFixed(1) + '" cy="' + p.y.toFixed(1) + '" r="' + (isLast ? '4.5' : '3') + '" fill="' + (isLast ? '#f6dca4' : '#4ef284') + '"><title>' + p.date + ': ' + p.total.toLocaleString() + ' downloads</title></circle>';
    }).join('');

    wrap.innerHTML =
      '<svg viewBox="0 0 ' + W + ' ' + H + '" xmlns="http://www.w3.org/2000/svg">' +
      '<defs><linearGradient id="dlGrad" x1="0" y1="0" x2="0" y2="1">' +
      '<stop offset="0%" stop-color="#4ef284" stop-opacity="0.32"/>' +
      '<stop offset="100%" stop-color="#4ef284" stop-opacity="0"/>' +
      '</linearGradient></defs>' +
      '<line x1="' + padL + '" y1="' + padT + '" x2="' + (W - padR) + '" y2="' + padT + '" stroke="#1a242b" stroke-dasharray="3 3"/>' +
      '<line x1="' + padL + '" y1="' + (padT + plotH / 2) + '" x2="' + (W - padR) + '" y2="' + (padT + plotH / 2) + '" stroke="#1a242b" stroke-dasharray="3 3"/>' +
      '<line x1="' + padL + '" y1="' + (padT + plotH) + '" x2="' + (W - padR) + '" y2="' + (padT + plotH) + '" stroke="#22303a"/>' +
      '<text x="' + (padL - 8) + '" y="' + (padT + 4) + '" fill="#93a3ad" font-size="11" text-anchor="end">' + hi.toLocaleString() + '</text>' +
      '<text x="' + (padL - 8) + '" y="' + (padT + plotH / 2 + 4) + '" fill="#93a3ad" font-size="11" text-anchor="end">' + midVal.toLocaleString() + '</text>' +
      '<text x="' + (padL - 8) + '" y="' + (padT + plotH + 4) + '" fill="#93a3ad" font-size="11" text-anchor="end">' + lo.toLocaleString() + '</text>' +
      (areaPath ? '<path d="' + areaPath + '" fill="url(#dlGrad)"/>' : '') +
      (linePath ? '<path d="' + linePath + '" fill="none" stroke="#4ef284" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/>' : '') +
      dots +
      '<text x="' + padL + '" y="' + (H - 6) + '" fill="#93a3ad" font-size="11" text-anchor="start">' + firstLabel + '</text>' +
      (rows.length > 1 ? '<text x="' + (W - padR) + '" y="' + (H - 6) + '" fill="#93a3ad" font-size="11" text-anchor="end">' + lastLabel + '</text>' : '') +
      '</svg>';

    if (noteEl) {
      noteEl.textContent = rows.length === 1
        ? 'Daily tracking started ' + latest.date + ' — the line will grow automatically each day.'
        : 'Recorded daily via GitHub Actions (' + rows.length + ' days tracked).';
    }
    card.hidden = false;
  }

  var today = new Date().toISOString().slice(0, 10);
  Promise.all([
    fetch('data/downloads.json').then(function (r) { return r.ok ? r.json() : []; }).catch(function () { return []; }),
    fetch('https://api.cfwidget.com/' + CF_PROJECT_ID).then(function (r) { return r.ok ? r.json() : null; }).catch(function () { return null; })
  ]).then(function (res) {
    var rows = Array.isArray(res[0]) ? res[0].slice() : [];
    var live = res[1] && res[1].downloads && Number(res[1].downloads.total);
    if (live && live > 0) {
      if (rows.length > 0 && rows[rows.length - 1].date === today) {
        rows[rows.length - 1].total = Math.max(Number(rows[rows.length - 1].total) || 0, live);
      } else {
        rows.push({ date: today, total: live });
      }
    }
    if (rows.length > 0) renderGraph(rows);
  });
})();
