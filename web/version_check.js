// Tigey's Adventure - keeps the one playtest link on the newest build.
// version.txt (written by tools/stamp_web_build.sh) holds the latest build id. If this page is older,
// it reloads itself once, then cleans the address bar back to the plain link.
(function () {
  var mine = window.TIGEY_BUILD || "";
  function clean() {
    if (location.search) history.replaceState(null, "", location.pathname + location.hash);
  }
  function check() {
    fetch("version.txt?t=" + Date.now(), { cache: "no-store" })
      .then(function (r) { return r.ok ? r.text() : ""; })
      .then(function (t) {
        var latest = (t || "").trim();
        if (!latest || !mine || latest === mine) { clean(); return; }
        var key = "tigey_reloaded_" + latest;
        try {
          if (sessionStorage.getItem(key)) { clean(); return; }
          sessionStorage.setItem(key, "1");
        } catch (e) {}
        location.replace(location.pathname + "?b=" + latest);
      })
      .catch(function () { clean(); });
  }
  check();
  window.tigeyCheckVersion = check;   // also called when you come back to the app (ios_audio.js)
})();
