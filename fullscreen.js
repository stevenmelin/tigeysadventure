// Tigey's Adventure - use the whole phone screen, also under the notch when held sideways.
(function () {
  function cover() {
    var m = document.querySelector('meta[name="viewport"]');
    if (!m) { m = document.createElement("meta"); m.name = "viewport"; document.head.appendChild(m); }
    m.content = "width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no, viewport-fit=cover";
  }
  cover();
  document.addEventListener("DOMContentLoaded", cover);
  // "left,right" safe-area insets as a share of the window width (the game keeps buttons clear of the notch)
  window.tigeyInsets = function () {
    if (!document.body) return "0,0";
    var d = document.createElement("div");
    d.style.cssText = "position:fixed;visibility:hidden;padding-left:env(safe-area-inset-left,0px);padding-right:env(safe-area-inset-right,0px)";
    document.body.appendChild(d);
    var s = getComputedStyle(d), w = window.innerWidth || 1;
    var out = (parseFloat(s.paddingLeft) || 0) / w + "," + (parseFloat(s.paddingRight) || 0) / w;
    d.remove();
    return out;
  };
  // Browsers that allow it (Android, iPad): real fullscreen on the first tap when sideways.
  // iPhone Safari does not allow it: there, Share > Add to Home Screen opens the game without any browser bars.
  document.addEventListener("touchend", function () {
    var r = document.documentElement;
    if (window.innerWidth > window.innerHeight && !document.fullscreenElement && r.requestFullscreen) {
      r.requestFullscreen({ navigationUI: "hide" }).catch(function (e) { console.warn("fullscreen:", e.message); });
    }
  });
  window.addEventListener("orientationchange", function () { setTimeout(function () { window.scrollTo(0, 0); window.dispatchEvent(new Event("resize")); }, 300); });
})();
