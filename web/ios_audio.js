// Tigey's Adventure - make audio work on iPhone/iPad, even with the silent switch on.
// Loaded from index.html (export_presets.cfg head_include) and copied next to it by CI.
(function () {
  var ctxs = [];
  ["AudioContext", "webkitAudioContext"].forEach(function (n) {
    var Orig = window[n];
    if (!Orig) return;
    var Patched = function () {
      var c = new (Function.prototype.bind.apply(Orig, [null].concat([].slice.call(arguments))))();
      ctxs.push(c);
      return c;
    };
    Patched.prototype = Orig.prototype;
    window[n] = Patched;
  });

  // iOS 16.4+: 'playback' sessions ignore the ring/silent switch (like music apps).
  function playbackSession() {
    try { if (navigator.audioSession) navigator.audioSession.type = "playback"; } catch (e) {}
  }
  playbackSession();

  // Older iOS: a looping silent <audio> element switches the page into playback mode.
  var silent = null;
  function unlock() {
    playbackSession();
    ctxs.forEach(function (c) {
      if (c.state !== "running") c.resume().catch(function () {});
    });
    if (!silent) {
      silent = document.createElement("audio");
      silent.setAttribute("x-webkit-airplay", "deny");
      silent.setAttribute("playsinline", "");
      silent.loop = true;
      silent.src = "data:audio/wav;base64,UklGRkQDAABXQVZFZm10IBAAAAABAAEAQB8AAEAfAAABAAgAZGF0YSADAACAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgA==";
      var p = silent.play();
      if (p && p.catch) p.catch(function () { silent = null; });
    }
  }
  ["touchend", "pointerup", "click", "keydown"].forEach(function (ev) {
    window.addEventListener(ev, unlock, { capture: true, passive: true });
  });
  document.addEventListener("visibilitychange", function () { if (!document.hidden) unlock(); });
  window.tigeyUnlockAudio = unlock;
  window.tigeyAudioContexts = ctxs;
})();
