#!/usr/bin/env python3
"""Fixes two memory leaks of Godot 4.3's web audio in the exported index.js (run by CI after the export).
1. Every play / unpause made a full copy of the decoded sound (32 MB for a song). Sounds are now shared.
2. Restarting a sound left the old one running silently for ever, so the browser could never free it.
On phones this ended with iOS killing the page: back to the title in the middle of a level.
Usage: tools/fix_web_audio.py build/web/index.js"""
import sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
for old, new in (
    ("getAudioBuffer(){return this._duplicateAudioBuffer()}", "getAudioBuffer(){return this._audioBuffer}"),
    ("_restart(){if(this._source!=null){this._source.disconnect()}",
     '_restart(){if(this._source!=null){if(this._onended!=null){this._source.removeEventListener("ended",this._onended)}try{this._source.stop()}catch(e){}this._source.disconnect()}'),
):
    if s.count(old) != 1:
        sys.exit(f"fix_web_audio: expected exactly one '{old[:50]}...' in {p}, found {s.count(old)} (did the Godot version change?)")
    s = s.replace(old, new)
open(p, "w", encoding="utf-8").write(s)
print("web audio memory fix applied")
