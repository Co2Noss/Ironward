// Ironward Journey → Challenger Spotlight builder.
// Paste the Journey JSON export from the addon to draft a wowchallenges-style interview.

(function () {
  var form = document.getElementById('story-form');
  var input = document.getElementById('story-input');
  var out = document.getElementById('story-output');
  var status = document.getElementById('story-status');
  var copyBtn = document.getElementById('story-copy');
  var clearBtn = document.getElementById('story-clear');
  if (!form || !input || !out) return;

  function setStatus(text, ok) {
    if (!status) return;
    status.textContent = text || '';
    status.classList.toggle('is-error', ok === false);
    status.classList.toggle('is-ok', ok === true);
  }

  function esc(value) {
    return String(value == null ? '' : value)
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;');
  }

  function classLabel(c) {
    if (!c) return 'Unknown';
    if (c.className) return c.className;
    var map = {
      WARRIOR: 'Warrior', PALADIN: 'Paladin', HUNTER: 'Hunter', ROGUE: 'Rogue',
      PRIEST: 'Priest', DEATHKNIGHT: 'Death Knight', SHAMAN: 'Shaman', MAGE: 'Mage',
      WARLOCK: 'Warlock', MONK: 'Monk', DRUID: 'Druid', DEMONHUNTER: 'Demon Hunter',
      EVOKER: 'Evoker'
    };
    return map[c.class] || c.class || 'Unknown';
  }

  function classSpecLabel(c) {
    var base = classLabel(c);
    if (c && c.spec) return base + ' — ' + c.spec;
    return base;
  }

  function pathText(path) {
    if (!path || !path.length) return 'No zone path was recorded yet.';
    return path.join(' → ');
  }

  function levelMarks(levels) {
    if (!levels || !levels.length) return '';
    return levels.map(function (m) {
      var zone = m.zone ? ' in ' + m.zone : '';
      return 'Level ' + m.level + zone;
    }).join('; ');
  }

  // Chromie / timeline notes from the journey export (oldest first).
  function timelineNotes(journey) {
    if (!journey || !journey.length) return [];
    return journey
      .filter(function (e) { return e && e.kind === 'timeline'; })
      .map(function (e) {
        return 'Level ' + (e.level || '?') + ': ' + (e.note || '');
      });
  }

  function timelineSummary(data) {
    var notes = timelineNotes(data.journey);
    if (notes.length) return notes;
    var c = data.character || {};
    if (c.timeline) {
      return ['Timeline: ' + c.timeline + ' (Chromie Time scales starter zones up to level ' + (c.chromieCapLevel || 81) + ').'];
    }
    return [];
  }

  function warningDetailLines(detail, maxLines) {
    maxLines = maxLines || 12;
    detail = detail || {};
    var events = detail.events || [];
    var lines = [];
    if (!events.length) {
      lines.push('No rule warnings were logged in the activity log.');
      return lines;
    }
    var logged = detail.logged != null ? detail.logged : events.length;
    var unique = detail.unique != null ? detail.unique : events.length;
    lines.push('Ironward logged ' + logged + ' warning event' + (logged === 1 ? '' : 's') + ' (' + unique + ' unique):');
    for (var i = 0; i < Math.min(maxLines, events.length); i++) {
      var event = events[i] || {};
      var times = (event.count || 1) > 1 ? (' ×' + event.count) : '';
      var reason = event.reason ? (' — ' + event.reason) : '';
      lines.push('- [' + String(event.severity || 'yellow').toUpperCase() + ']' + times + ' ' + (event.message || 'Warning') + reason);
    }
    if (events.length > maxLines) {
      var more = events.length - maxLines;
      lines.push('- …and ' + more + ' more unique warning' + (more === 1 ? '' : 's') + '.');
    }
    if (detail.active && detail.active.length) {
      lines.push('Still active now: ' + detail.active.length + '.');
    }
    return lines;
  }

  function plainStory(data) {
    var c = data.character || {};
    var name = c.name || 'Unknown';
    var realm = c.realm || 'Unknown';
    var profile = c.profileName || c.profile || 'Challenge';
    var lines = [];
    lines.push(profile + ' Challenger Spotlight: ' + name);
    lines.push('');
    lines.push('What name(s) should we use for you in the blogpost?');
    lines.push(name + '-' + realm + ' (' + (c.race || '?') + ' ' + classSpecLabel(c) + ').');
    lines.push('[Add how you want to be referred to…]');
    lines.push('');
    lines.push('What was the /played time for your character?');
    lines.push(c.played || '[Paste /played if missing.]');
    lines.push('');
    lines.push('Is this your first max-level challenger?');
    lines.push('[Yes / No — add context.]');
    lines.push('');
    lines.push('Why did you choose this challenge to play?');
    lines.push('[Your reason for locking ' + profile + '…]');
    lines.push('');
    lines.push('What race/class/spec did you choose, and why?');
    lines.push((c.race || '?') + ' ' + classSpecLabel(c) + ' · ' + (c.faction || '?') + '.');
    lines.push('[Add why you picked this…]');
    lines.push('');
    lines.push('What path did you take to level, and why?');
    lines.push('Ironward recorded this zone path:');
    lines.push(pathText(data.path));
    var marks = levelMarks(data.levels);
    if (marks) {
      lines.push('Level marks: ' + marks + '.');
    }
    var timelines = timelineSummary(data);
    if (timelines.length) {
      lines.push('Timeline:');
      timelines.forEach(function (line) {
        lines.push(line);
      });
    }
    lines.push('[Add why you took this route…]');
    lines.push('');
    lines.push('Did you have any close calls while leveling?');
    lines.push('Deaths recorded: ' + (c.deaths || 0) + '.');
    warningDetailLines(data.warningsDetail, 12).forEach(function (line) {
      lines.push(line);
    });
    lines.push('[Describe any close calls the log does not capture…]');
    lines.push('');
    lines.push('Do you have any advice for aspiring challengers?');
    lines.push('[Your tips…]');
    lines.push('');
    lines.push('Are you planning any future challenges?');
    lines.push('[What\'s next…]');
    return lines.join('\n');
  }

  function renderHtml(data) {
    var c = data.character || {};
    var name = esc(c.name || 'Unknown');
    var realm = esc(c.realm || 'Unknown');
    var profile = esc(c.profileName || c.profile || 'Challenge');
    var marks = levelMarks(data.levels);
    var warningLines = warningDetailLines(data.warningsDetail, 12);
    var warningBits = [];
    var warningItems = [];
    warningLines.forEach(function (line) {
      if (line.charAt(0) === '-') {
        warningItems.push('<li>' + esc(line.replace(/^- /, '')) + '</li>');
      } else {
        if (warningItems.length) {
          warningBits.push('<ul class="story-gear">' + warningItems.join('') + '</ul>');
          warningItems = [];
        }
        warningBits.push('<p>' + esc(line) + '</p>');
      }
    });
    if (warningItems.length) {
      warningBits.push('<ul class="story-gear">' + warningItems.join('') + '</ul>');
    }
    var warningHtml = warningBits.join('');

    return [
      '<article class="story-article">',
      '<p class="eyebrow">' + profile + ' spotlight draft</p>',
      '<h3>' + profile + ' Challenger Spotlight: ' + name + '</h3>',
      '<p class="story-meta">' + name + '-' + realm + ' · ' + esc(c.race || '?') + ' ' + esc(classSpecLabel(c)) + ' · Level ' + esc(c.level || '?') + ' · ' + esc(c.faction || '') + '</p>',
      '<dl class="story-qa">',
      '<dt>What name(s) should we use for you in the blogpost?</dt>',
      '<dd>' + name + '-' + realm + '. <span class="story-blank">[Add how you want to be referred to…]</span></dd>',
      '<dt>What was the /played time for your character?</dt>',
      '<dd>' + esc(c.played || '[Paste /played if missing.]') + '</dd>',
      '<dt>Is this your first max-level challenger?</dt>',
      '<dd><span class="story-blank">[Yes / No — add context.]</span></dd>',
      '<dt>Why did you choose this challenge to play?</dt>',
      '<dd><span class="story-blank">[Your reason for locking ' + profile + '…]</span></dd>',
      '<dt>What race/class/spec did you choose, and why?</dt>',
      '<dd>' + esc(c.race || '?') + ' ' + esc(classSpecLabel(c)) + ' · ' + esc(c.faction || '?') + '. <span class="story-blank">[Add why you picked this…]</span></dd>',
      '<dt>What path did you take to level, and why?</dt>',
      '<dd><p>Ironward recorded this zone path:</p><p class="story-path">' + esc(pathText(data.path)) + '</p>' +
        (marks ? '<p>Level marks: ' + esc(marks) + '.</p>' : '') +
        (timelineSummary(data).length
          ? '<p>Timeline:</p><ul class="story-gear">' + timelineSummary(data).map(function (t) { return '<li>' + esc(t) + '</li>'; }).join('') + '</ul>'
          : '') +
        '<p class="story-blank">[Add why you took this route…]</p></dd>',
      '<dt>Did you have any close calls while leveling?</dt>',
      '<dd><p>Deaths recorded: ' + esc(c.deaths || 0) + '.</p>' + warningHtml +
        '<p class="story-blank">[Describe any close calls the log does not capture…]</p></dd>',
      '<dt>Do you have any advice for aspiring challengers?</dt>',
      '<dd><span class="story-blank">[Your tips…]</span></dd>',
      '<dt>Are you planning any future challenges?</dt>',
      '<dd><span class="story-blank">[What\'s next…]</span></dd>',
      '</dl>',
      '<p class="muted story-foot">Draft built from Ironward Journey export' + (data.addonVersion ? ' v' + esc(data.addonVersion) : '') + '. Fill the bracketed prompts before posting.</p>',
      '</article>'
    ].join('');
  }

  function parsePayload(raw) {
    raw = String(raw || '').trim();
    if (!raw) throw new Error('Paste a Journey JSON export from the Ironward Journey tab.');
    var data = JSON.parse(raw);
    if (!data || typeof data !== 'object') throw new Error('Export must be a JSON object.');
    if (!data.character && !data.path && !data.journey) {
      throw new Error('Missing character/path fields. Use Copy journey JSON in-game.');
    }
    return data;
  }

  form.addEventListener('submit', function (event) {
    event.preventDefault();
    try {
      var data = parsePayload(input.value);
      out.innerHTML = renderHtml(data);
      out.hidden = false;
      out.dataset.plain = plainStory(data);
      setStatus('Spotlight draft ready. Fill the bracketed prompts, then copy.', true);
      if (copyBtn) copyBtn.hidden = false;
    } catch (err) {
      out.hidden = true;
      out.innerHTML = '';
      out.dataset.plain = '';
      if (copyBtn) copyBtn.hidden = true;
      setStatus(err && err.message ? err.message : 'Could not parse that export.', false);
    }
  });

  if (clearBtn) {
    clearBtn.addEventListener('click', function () {
      input.value = '';
      out.hidden = true;
      out.innerHTML = '';
      out.dataset.plain = '';
      if (copyBtn) copyBtn.hidden = true;
      setStatus('');
      input.focus();
    });
  }

  if (copyBtn) {
    copyBtn.addEventListener('click', function () {
      var text = out.dataset.plain || out.innerText || '';
      if (!text) return;
      if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(text).then(function () {
          setStatus('Copied the plain-text spotlight draft.', true);
        }).catch(function () {
          setStatus('Could not copy automatically — select the draft and copy manually.', false);
        });
      } else {
        setStatus('Clipboard unavailable — select the draft and copy manually.', false);
      }
    });
  }
})();
