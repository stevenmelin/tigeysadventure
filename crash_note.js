// Tigey's Adventure - notices when the phone restarted the page in the middle of a game (iOS does this when memory runs out).
// The game reports where the player is; if the page starts again without having been left on purpose, the title shows a short note.
(function () {
  var KEY = "tigey_alive", last = "", err = "";
  function get() { try { return localStorage.getItem(KEY) || ""; } catch (e) { return ""; } }
  function put(v) { try { if (v) localStorage.setItem(KEY, v); else localStorage.removeItem(KEY); } catch (e) {} }
  var found = get();
  put("");
  window.tigeyCrash = function () { return found; };
  window.tigeyAlive = function (where) { last = where; if (!document.hidden) put(where + err); };
  window.addEventListener("error", function (e) { err = " " + String(e.message || "error").slice(0, 60); if (last) put(last + err); });
  window.addEventListener("unhandledrejection", function (e) { err = " " + String(e.reason).slice(0, 60); if (last) put(last + err); });
  window.addEventListener("pagehide", function () { put(""); });
  document.addEventListener("visibilitychange", function () { put(document.hidden ? "" : last); });
})();
