"""Records everything the app says, in two free voices of girls.

    dart run tool/spoken_words.dart > words.json
    python tool/make_voice.py words.json <kokoro folder> <ne_NP-google-medium.onnx> assets/audio/narration

Needs ffmpeg, and the packages numpy, onnx, onnxruntime and piper-tts. A last
argument such as 1/3 records only that share, so that several can run at once.
The voices and their licences are in docs/SOUNDS.md.

The English voice is made younger inside the model, by raising the pitch it is
about to speak with. Changing finished speech instead makes it hoarse: Windows'
speech recognition then understood none of 48 words, and 39 of them this way.
"""
import json
import re
import subprocess
import sys
from pathlib import Path

import numpy as np

HALANT = "्"
CONSONANT = "[क-ह]़?"

# Words its dictionary lacks. Without these it would leave them out.
EXTRA = {
    "macdonald": "m ə k d ˈ ɑ n ə l d",
    "animals": "ˈ æ n ə m ᵊ l z", "vegetables": "v ˈ ɛ ʤ t ə b ə l z", "patterns": "p ˈ æ T ə ɹ n z",
    "belongs": "b ə l ˈ ɔ ŋ z", "broccoli": "b ɹ ˈ ɑ k ə l i",
}

# Words where Nepali drops a vowel that is written in the middle.
MIDDLE = {
    "तरबुजा": "तर्बुजा", "नासपाती": "नास्पाती", "दमकल": "दम्कल", "गोलभेँडा": "गोल्भेँडा",
    "मोटरसाइकल": "मोटर्साइकल", "तरकारी": "तर्कारी", "फलफूल": "फल्फूल", "आइसक्रिम": "आइस्क्रिम",
    "पचपन्न": "पच्पन्न", "एकतीस": "एक्तीस", "एकचालीस": "एक्चालीस", "सतचालीस": "सत्चालीस",
    "अठतीस": "अठ्तीस", "अठचालीस": "अठ्चालीस", "एकसट्ठी": "एक्सट्ठी", "सतसट्ठी": "सत्सट्ठी",
    "अठसट्ठी": "अठ्सट्ठी", "एकदम": "एक्दम", "ज्ञ": "ग्य", "ज्ञान": "ग्यान", "अं": "अम्",
}
# Words that keep the vowel at their end.
KEEPS = {"बाट", "खोज", "राख", "सय", "सिंह", "विद्यालय"}


def nepali_word(word, sentence):
    word = MIDDLE.get(word, word)
    if word in KEEPS or (word == "जोड" and " " in sentence):
        return word
    # "कलम" is said "kalam", but "चन्द्र" and the letter "क" keep their "a".
    if re.search(f"{CONSONANT}$", word) and len(re.findall(CONSONANT + "|[अ-औ]", word)) > 1:
        if not re.search(f"{HALANT}{CONSONANT}$", word):
            return word + HALANT
    return word


def spelled(text):
    """A row of letters, "A B C" or "क ख ग", with a breath after each."""
    letters = text.split(" ")
    # A Nepali letter can be several characters long, such as "क्ष".
    if len(letters) > 2 and all(re.fullmatch("[A-Z]|[क-ह](्[क-ह])?", letter) for letter in letters):
        return ", ".join(letters)
    return text


def nepali_text(text):
    text = spelled(text)
    if text == "कखग":
        return "क, ख, ग"
    return re.sub("[ऀ-ॣॱ-ॿ]+", lambda m: nepali_word(m[0], text), text)


def english_text(text):
    text = text.replace("’", "'")
    text = spelled(text)
    if text == "ABC":
        return "A, B, C!"
    text = text.replace(" & ", " and ")
    return text if text[-1] in ".!?" else text + "!"


def parts(text):
    """The runs of each script, because each voice can only read its own."""
    runs = re.findall(r"[^A-Za-zऀ-ॿ]*[A-Za-z][^ऀ-ॿ]*|[^A-Za-zऀ-ॿ]*[ऀ-ॿ][^A-Za-z]*", text)
    return [("en" if re.search("[A-Za-z]", r) else "ne", r.strip()) for r in runs]


class English:
    """Kokoro's voice "Nova", with the pitch of a lively child: about 300 Hz."""

    rate = 24000

    def __init__(self, folder):
        import onnxruntime

        young = Path(folder, "young.onnx")
        if not young.exists():
            self._make_young(Path(folder, "model.onnx"), young)
        options = onnxruntime.SessionOptions()
        options.intra_op_num_threads = 4
        self.model = onnxruntime.InferenceSession(str(young), options, providers=["CPUExecutionProvider"])
        lines = Path(folder, "tokens.txt").read_text(encoding="utf-8").splitlines()
        self.tokens = {line.rsplit(" ", 1)[0]: int(line.rsplit(" ", 1)[1]) for line in lines if line.strip("\n")}
        self.words = {}
        for line in Path(folder, "lexicon-us-en.txt").read_text(encoding="utf-8").splitlines():
            word, *sounds = line.split()
            self.words.setdefault(word, "".join(sounds))
        self.words |= {k: v.replace(" ", "") for k, v in EXTRA.items()}
        # Voice 7 is Nova. Each row is meant for a length of text. Row 30 is for
        # sentences, and steadies short words.
        voices = np.fromfile(Path(folder, "voices.bin"), "<f4").reshape(-1, 510, 1, 256)
        self.styles = voices[7].astype("f4")
        # Words that speech recognition only understood when said another way.
        self.ways = json.loads(Path(__file__).with_name("voice_ways.json").read_text(encoding="utf-8"))

    @staticmethod
    def _make_young(source, target):
        import onnx
        from onnx import helper

        model = onnx.load(source)
        graph = model.graph
        curve = "/If_output_0"  # The pitch of each moment, in Hz.
        for node in graph.node:
            for i, name in enumerate(node.input):
                if name == curve:
                    node.input[i] = "young_pitch"
        at = next(i for i, node in enumerate(graph.node) if curve in node.output) + 1
        graph.node.insert(at, helper.make_node("Mul", [curve, "pitch"], ["young_pitch"]))
        graph.input.append(helper.make_tensor_value_info("pitch", onnx.TensorProto.FLOAT, [1]))
        onnx.save(model, target)

    def _say(self, text, speed=0.88, pitch=1.75, row=30):
        sounds = ""
        for token in re.findall(r"[A-Za-z']+|[^A-Za-z']", text):
            # A word that is not known stops everything, rather than being left out.
            sounds += self.words[token.lower()] if token[0].isalpha() else token if token in self.tokens else " "
        tokens = [0, *(self.tokens[s] for s in sounds), 0]
        given = {"tokens": np.array([tokens]), "style": self.styles[row],
                 "speed": np.array([speed], "f4"), "pitch": np.array([pitch], "f4")}
        return self.model.run(["audio"], given)[0].ravel()

    def say(self, text, whole):
        way = self.ways.get(text, [])
        text = english_text(text) if whole else text
        said = [self._say(text, *way)]
        return paused(said, self.rate)


class Nepali:
    """Speaker 13 of Piper's Nepali voice, the clearest of its eighteen women."""

    rate = 22050

    def __init__(self, model):
        from piper_tts import PiperVoice

        self.voice = PiperVoice.load(model, config_path=f"{model}.json")

    def _say(self, text, speaker=13):
        from piper_tts import SynthesisConfig

        # A letter alone is held, as a teacher holds it.
        teaching = ", बाट " in text
        slow = 1.5 if len(text) < 4 else 1.8 if teaching else 1.25
        how = SynthesisConfig(speaker_id=speaker, length_scale=slow, noise_scale=0.5, noise_w_scale=0.4)
        said = []
        for sounds in self.voice.phonemize(text):
            line = "".join(sounds)
            if teaching:
                # A teacher of small children sings it: "kaa baaata kalam". The
                # letter and "baa" are drawn out, "ta" is open, nothing stops.
                letter, rest = line.split(",", 1)
                letter = re.sub("ə$", "ʌː", letter)
                line = letter + "ː" + rest.replace("bˈaːʈə", "bˈaːːːʈʌ", 1)
            elif len(text) < 4:
                line = re.sub("ə$", "ʌː", line)
            sounds = list(line)
            audio = self.voice.phoneme_ids_to_audio(self.voice.phonemes_to_ids(sounds), how)
            said.append(np.asarray(audio[0] if isinstance(audio, tuple) else audio).ravel())
        return np.concatenate(said)

    def say(self, text, _):
        # "क, बाट कलम" is said in one breath. Only "।" ends a sentence.
        pieces = [piece.strip() for piece in nepali_text(text).split("।")]
        return paused([self._say(piece) for piece in pieces if piece], self.rate)


def trimmed(x, rate):
    """Without the silence around it, but with every soft beginning and end."""
    width = rate // 100
    level = np.sqrt(np.convolve(x ** 2, np.ones(width) / width, "same"))
    heard = np.nonzero(level > level.max() * 0.025)[0]
    return x[max(0, heard[0] - rate // 28): heard[-1] + rate // 14]


def paused(pieces, rate):
    """The pieces one after another, with time to take each one in."""
    gap = np.zeros(int(rate * 0.16))
    return np.concatenate([part for piece in pieces for part in (trimmed(piece, rate), gap)][:-1])


def encoded(x, rate, out):
    """Writes an MP3. Nothing but its loudness is changed."""
    loud = np.abs(x) > np.abs(x).max() * 0.06
    x = x * min(0.16 / np.sqrt((x[loud] ** 2).mean()), 0.94 / np.abs(x).max())
    edge = rate // 200
    x[:edge] *= np.linspace(0, 1, edge)
    x[-edge:] *= np.linspace(1, 0, edge)
    subprocess.run(
        ["ffmpeg", "-loglevel", "error", "-y", "-f", "s16le", "-ar", str(rate), "-ac", "1", "-i", "-",
         "-ar", "24000", "-b:a", "64k", "-map_metadata", "-1", str(out)],
        input=(x * 32767).astype("<i2").tobytes(), check=True)


def resampled(x, rate, to):
    done = subprocess.run(
        ["ffmpeg", "-loglevel", "error", "-f", "f32le", "-ar", str(rate), "-ac", "1", "-i", "-",
         "-f", "f32le", "-ar", str(to), "-"], input=x.astype("<f4").tobytes(), capture_output=True, check=True)
    return np.frombuffer(done.stdout, "<f4").astype(float)


def main(words, kokoro, piper, out, share="1/1"):
    voices = {"en": English(kokoro), "ne": Nepali(piper)}
    part, of = map(int, share.split("/"))
    for word in json.loads(Path(words).read_text(encoding="utf-8"))[part - 1::of]:
        pieces = [(script, text) for script, text in parts(word["text"])]
        said = []
        for script, text in pieces:
            x = voices[script].say(text, len(pieces) == 1)
            x = x * 0.3 / np.abs(x).max()
            said.append(x if script == "en" else resampled(x, Nepali.rate, English.rate))
            said.append(np.zeros(1200))
        encoded(np.concatenate(said[:-1]), English.rate, Path(out, word["file"] + ".mp3"))


if __name__ == "__main__":
    main(*sys.argv[1:])
