/* Share button on story pages: phone share sheet on touch devices, otherwise copy the link. */
(function () {
  var btn = document.getElementById('shareBtn');
  if (!btn) return;
  var status = document.getElementById('shareStatus');
  var url = btn.getAttribute('data-url') || location.href;
  var title = btn.getAttribute('data-title') || document.title;

  function say(text) {
    status.textContent = '';
    setTimeout(function () { status.textContent = text; }, 60);
  }

  function legacyCopy() {
    var ta = document.createElement('textarea');
    ta.value = url;
    ta.setAttribute('readonly', '');
    ta.style.position = 'fixed';
    ta.style.opacity = '0';
    document.body.appendChild(ta);
    ta.select();
    var ok = false;
    try { ok = document.execCommand('copy'); } catch (e) { ok = false; }
    document.body.removeChild(ta);
    return ok;
  }

  function copied(ok) {
    say(ok ? 'הקישור לסיפור הועתק – אפשר להדביק ולשלוח' : 'לא הצלחנו להעתיק. הקישור: ' + url);
  }

  btn.addEventListener('click', function () {
    var touch = window.matchMedia && window.matchMedia('(pointer: coarse)').matches;
    if (touch && navigator.share) {
      navigator.share({ title: title, url: url }).catch(function () {});
      return;
    }
    if (navigator.clipboard && window.isSecureContext) {
      navigator.clipboard.writeText(url).then(function () { copied(true); }, function () { copied(legacyCopy()); });
    } else {
      copied(legacyCopy());
    }
  });
})();
