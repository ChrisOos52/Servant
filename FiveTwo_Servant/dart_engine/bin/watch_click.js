(function() {
  function allBtns(r, out) {
    if (!r) return;
    r.querySelectorAll('button,[role=button]').forEach(function(x) { out.push(x); });
    r.querySelectorAll('*').forEach(function(x) {
      if (x.shadowRoot) allBtns(x.shadowRoot, out);
    });
    r.querySelectorAll('iframe').forEach(function(f) {
      try {
        if (f.contentDocument) allBtns(f.contentDocument, out);
      } catch (_) {}
    });
  }

  function tryClick() {
    var out = [];
    allBtns(document, out);
    var btns = out.filter(function(x) {
      if (x.disabled || x.getAttribute('aria-disabled') === 'true') return false;
      var r = x.getBoundingClientRect();
      return r.width > 0 && r.height > 0;
    });
    var b = btns.find(function(x) {
      return (x.getAttribute('aria-label') || '').trim() === 'Stop';
    }) || btns.find(function(x) {
      var label = ((x.getAttribute('aria-label') || '') + ' ' + (x.textContent || '')).trim().toLowerCase();
      return label === 'stop' || label.indexOf('stop ') === 0 || label.indexOf(' stop') !== -1;
    });
    if (!b) return null;
    var r = b.getBoundingClientRect();
    var cx = r.left + r.width / 2;
    var cy = r.top + r.height / 2;
    var hit = document.elementFromPoint(cx, cy) || b;
    var opts = { bubbles: true, cancelable: true, view: window, clientX: cx, clientY: cy, button: 0 };
    b.focus();
    if (window.PointerEvent) {
      ['pointerdown', 'pointerup'].forEach(function(ev) {
        hit.dispatchEvent(new PointerEvent(ev, Object.assign({}, opts, { pointerId: 1, pointerType: 'mouse', isPrimary: true })));
      });
    }
    ['mousedown', 'mouseup', 'click'].forEach(function(ev) {
      hit.dispatchEvent(new MouseEvent(ev, opts));
    });
    return 'CLICKED:' + (b.className || b.tagName);
  }

  var first = tryClick();
  if (first) return first;
  setTimeout(tryClick, 120);
  setTimeout(tryClick, 260);
  return 'RETRYING';
})();
