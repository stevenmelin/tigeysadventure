// Tigey's Adventure - make audio work on iPhone/iPad (even with the silent switch on),
// and pause + silence the game when you leave the app.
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
  // Leaving the app (home screen, app switcher, lock): silence everything and tell the game to pause.
  function hide() {
    ctxs.forEach(function (c) { if (c.state === "running") c.suspend().catch(function () {}); });
    if (silent) { try { silent.pause(); } catch (e) {} }
    if (window.tigeyOnVisibility) window.tigeyOnVisibility(false);
  }
  function show() {
    if (silent) { var p = silent.play(); if (p && p.catch) p.catch(function () {}); }
    ctxs.forEach(function (c) { if (c.state !== "running") c.resume().catch(function () {}); });
    if (window.tigeyOnVisibility) window.tigeyOnVisibility(true);
    if (window.tigeyCheckVersion) window.tigeyCheckVersion();
  }
  document.addEventListener("visibilitychange", function () { if (document.hidden) hide(); else show(); });
  window.addEventListener("pagehide", hide);
  window.addEventListener("pageshow", function (e) { if (e.persisted) show(); });
  window.tigeyUnlockAudio = unlock;
  window.tigeyAudioContexts = ctxs;
})();
