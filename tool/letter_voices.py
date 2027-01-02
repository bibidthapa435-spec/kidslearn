"""Records every Nepali letter with ElevenLabs: "क, बाट कलम", "ख, बाट खरायो".

    python tool/letter_voices.py

It asks for the API key without showing it. The key is only kept in memory: it
is never written to a file, printed, or put in the app. First a few voices say
three letters, a page opens to listen to them, and the chosen voice then records
all the letters into assets/audio/narration/. Running it again only makes what
is missing; add --again to make everything anew.
"""
import getpass
import html
import json
import os
import re
import shutil
import subprocess
import sys
import time
import urllib.error
import urllib.request
import webbrowser
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LETTERS = json.loads((ROOT / "tool/nepali_letters.json").read_text(encoding="utf-8"))
OUT = ROOT / "assets/audio/narration"
TRIES = ROOT / "build/voice_samples"  # Not kept in git.
API = os.environ.get("ELEVENLABS_TEST_SERVER", "https://api.elevenlabs.io")
MODELS = ["eleven_v4", "eleven_v3"]  # Both speak Nepali. The older multilingual models do not.
TONE = "[warmly] "
SAMPLES = ["क", "ख", "ज्ञ"]


class Refused(Exception):
    pass


def call(key, path, body=None):
    request = urllib.request.Request(
        API + path, data=json.dumps(body).encode() if body else None,
        headers={"xi-api-key": key, "Content-Type": "application/json"})
    for wait in (3, 8, 20, 40, 0):
        try:
            with urllib.request.urlopen(request, timeout=90) as answer:
                return answer.read()
        except urllib.error.HTTPError as error:
            said = error.read().decode("utf-8", "replace")
            if error.code in (429, 500, 502, 503) and wait and "quota" not in said:
                time.sleep(wait)
                continue
            try:
                detail = json.loads(said).get("detail", said)
                said = detail.get("message", said) if isinstance(detail, dict) else str(detail)
            except ValueError:
                pass
            raise Refused(f"{error.code}: {said[:300]}") from None
        except urllib.error.URLError as error:
            if not wait:
                raise Refused(f"इन्टरनेट समस्या: {error.reason}") from None
            time.sleep(wait)


def voices(key):
    """Up to five women's voices: any that the account has for Nepali, then the warmest."""
    found = json.loads(call(key, "/v2/voices?page_size=100"))["voices"]
    warm = ("warm", "gentle", "soft", "friendly", "young", "soothing", "caring", "story", "cheer", "bright")

    def rank(voice):
        labels = voice.get("labels") or {}
        about = " ".join([voice.get("name") or "", voice.get("description") or "", *map(str, labels.values())]).lower()
        speaks = {v.get("language") for v in voice.get("verified_languages") or []} | {labels.get("language")}
        return (-("ne" in speaks or "nepali" in about), -("young" in about), -sum(word in about for word in warm))

    women = [v for v in found if (v.get("labels") or {}).get("gender", "female") == "female"]
    return sorted(women, key=rank)[:5]


def speak(key, model, voice, text):
    return call(key, f"/v1/text-to-speech/{voice}?output_format=mp3_44100_128", {
        "text": TONE + text + "।",
        "model_id": model,
        "language_code": "ne",
        "voice_settings": {"stability": 0.5, "similarity_boost": 0.75},
    })


def save(sound, path):
    """Cuts the silence around the words and evens the loudness. The voice itself is not touched."""
    path.parent.mkdir(parents=True, exist_ok=True)
    if len(sound) < 2000:
        raise Refused("आवाज खाली आयो")
    if not shutil.which("ffmpeg"):
        path.write_bytes(sound)
        return
    trim = "silenceremove=start_periods=1:start_threshold=-50dB:start_silence=0.05"
    done = subprocess.run(
        ["ffmpeg", "-loglevel", "error", "-i", "-", "-af",
         f"{trim},areverse,{trim},areverse,loudnorm=I=-17:TP=-1.5", "-ac", "1", "-ar", "44100",
         "-b:a", "96k", "-map_metadata", "-1", "-f", "mp3", "-"], input=sound, capture_output=True)
    path.write_bytes(done.stdout if len(done.stdout) > 2000 else sound)


def working_model(key, voice):
    for model in MODELS:
        try:
            return model, speak(key, model, voice, LETTERS[0]["say"])
        except Refused as error:
            last = error
            if str(error)[:3] in ("401", "402"):
                break
    raise last


def choose(key):
    wanted = [item for item in LETTERS if item["letter"] in SAMPLES]
    shutil.rmtree(TRIES, ignore_errors=True)
    model, rows, kept = None, "", []
    for voice in voices(key):
        try:
            if model is None:
                model, _ = working_model(key, voice["voice_id"])
            number = len(kept) + 1
            players = ""
            for i, item in enumerate(wanted):
                name = f"{number}_{i}.mp3"
                save(speak(key, model, voice["voice_id"], item["say"]), TRIES / name)
                players += f"<p>{item['say']}<br><audio controls src='{name}'></audio></p>"
        except Refused as error:
            if str(error)[:3] == "401":
                raise
            print(f"  ({voice['name']} चलेन: {error})")
            continue
        kept.append(voice)
        rows += f"<section><h2>{number}. {html.escape(voice['name'])}</h2>{players}</section>"
        print(f"  {number}. {voice['name']}")
    if not kept:
        raise Refused("कुनै पनि आवाज चलेन")
    page = TRIES / "index.html"
    page.write_text(
        "<meta charset=utf-8><title>आवाज छान्नुहोस्</title><style>body{font:20px sans-serif;max-width:640px;"
        "margin:30px auto}section{border:1px solid #ccc;border-radius:14px;padding:4px 20px;margin:16px 0}</style>"
        f"<h1>कुन दिदीको आवाज मन पर्‍यो?</h1><p>नम्बर Terminal मा टाइप गर्नुहोस्।</p>{rows}", encoding="utf-8")
    webbrowser.open(page.as_uri())
    while True:
        answer = input(f"\nमन परेको आवाजको नम्बर (1-{len(kept)}): ").strip()
        if re.fullmatch(r"\d+", answer) and 1 <= int(answer) <= len(kept):
            return model, kept[int(answer) - 1]


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    key = (os.environ.get("ELEVENLABS_API_KEY") or getpass.getpass("ElevenLabs API key (देखिँदैन): ")).strip()
    try:
        print("आवाज खोज्दै...")
        model, voice = choose(key)
        done = ROOT / "tool/letter_voices.json"  # Which voice made which letter.
        made = json.loads(done.read_text(encoding="utf-8")) if done.exists() and "--again" not in sys.argv else {}
        if made.get("voice") != voice["voice_id"]:
            made = {}
        files = made.get("files", {})
        for i, item in enumerate(LETTERS, 1):
            if files.get(item["file"]) != item["say"] or not (OUT / item["file"]).exists():
                save(speak(key, model, voice["voice_id"], item["say"]), OUT / item["file"])
                files[item["file"]] = item["say"]
                done.write_text(json.dumps(
                    {"voice": voice["voice_id"], "name": voice["name"], "model": model, "files": files},
                    ensure_ascii=False, indent=1), encoding="utf-8")
            print(f"  {i}/{len(LETTERS)}  {item['say']}")
        print("\nसकियो! Claude लाई \"आवाज बन्यो\" भन्नुहोस्।")
    except Refused as error:
        hints = {"401": "API key मिलेन वा त्यसमा text-to-speech र voices को अनुमति छैन।",
                 "402": "यो आवाज वा योजनाका लागि पैसा तिर्नुपर्ने रहेछ।"}
        sys.exit(f"\nरोकियो। {hints.get(str(error)[:3], '')}\n{error}\nफेरि चलाउँदा बाँकी अक्षर मात्र बन्छन्।")


if __name__ == "__main__":
    main()
