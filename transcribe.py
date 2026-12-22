#!/usr/bin/env python3
import os
import sys
import wave
import shutil
import subprocess
import numpy as np
import ctranslate2
from faster_whisper import WhisperModel
from opencc import OpenCC

if len(sys.argv) < 2:
    sys.exit(1)

audio_path = sys.argv[1]
with wave.open(audio_path, "rb") as wf:
    frames = wf.readframes(wf.getnframes())
    audio = np.frombuffer(frames, dtype=np.int16).astype(np.float32) / 32768.0

if audio.size == 0:
    sys.exit(0)

has_cuda = False
try:
    has_cuda = ctranslate2.get_cuda_device_count() > 0
except Exception:
    has_cuda = False

if has_cuda:
    model = WhisperModel("large-v3-turbo", device="cuda", compute_type="float16")
else:
    model = WhisperModel("small", device="cpu", compute_type="int8")

segments, info = model.transcribe(
    audio,
    beam_size=5,
    vad_filter=False,
    initial_prompt="以下是繁體中文、Português do Brasil、English 的語音輸入。"
)

text = "".join(seg.text for seg in segments).strip()
if not text:
    sys.exit(0)

if info.language == "zh":
    cc = OpenCC("s2twp")
    text = cc.convert(text)

session_type = os.environ.get("XDG_SESSION_TYPE", "").lower()

# Copy to clipboard
if session_type == "wayland" or os.environ.get("WAYLAND_DISPLAY"):
    if shutil.which("wl-copy"):
        subprocess.run(["wl-copy"], input=text.encode("utf-8"), check=False)
    elif shutil.which("qdbus6"):
        subprocess.run(["qdbus6", "org.kde.klipper", "/klipper", "setClipboardContents", text], check=False)
    if shutil.which("wtype"):
        subprocess.run(["wtype", "-M", "ctrl", "-k", "v", "-m", "ctrl"], check=False)
else:
    if shutil.which("xclip"):
        subprocess.run(["xclip", "-selection", "clipboard"], input=text.encode("utf-8"), check=False)
    elif shutil.which("xsel"):
        subprocess.run(["xsel", "--clipboard", "--input"], input=text.encode("utf-8"), check=False)
    if shutil.which("xdotool"):
        subprocess.run(["xdotool", "key", "--clearmodifiers", "ctrl+v"], check=False)

print(text)
