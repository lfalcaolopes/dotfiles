"""Speak Claude Code replies with Kokoro.

  serve   run the daemon: keeps Kokoro loaded and plays speech requests
  hook    Claude Code Stop hook: speaks the reply's spoken part
  speak   speak the text on stdin
  stop    stop speaking

The daemon listens on $XDG_RUNTIME_DIR/claude-tts.sock. A request is one
connection carrying "stop" or "speak\\n<text>". A new speak request cuts off
the one playing.
"""

import json
import os
import re
import socket
import subprocess
import sys
import threading
import time
from pathlib import Path

SOCKET = Path(os.environ.get("XDG_RUNTIME_DIR", "/tmp")) / "claude-tts.sock"
VOICE = os.environ.get("CLAUDE_TTS_VOICE", "af_heart")
# Loudness target per sentence. Raw Kokoro sits around -25 dBFS RMS, about
# 10 dB under Piper and XTTS.
TARGET_DB = float(os.environ.get("CLAUDE_TTS_TARGET_DB", "-16"))
PEAK = 0.89  # -1 dBFS ceiling
RATE = 24000
TMUX_SESSION = "claude"
SCREEN_DIVIDER = re.compile(r"^#{1,6}\s*On screen\b.*$", re.I | re.M)


def spoken_part(message):
    """The reply up to "## On screen", with markdown turned into plain speech."""
    text = SCREEN_DIVIDER.split(message, maxsplit=1)[0]
    text = re.sub(r"```.*?(```|$)", " ", text, flags=re.S)
    lines = []
    for line in text.splitlines():
        line = line.strip()
        if line.startswith("|"):
            continue
        line = re.sub(r"^(#{1,6}|[-*+]|\d+[.)])\s+", "", line)
        # A heading or list item has no closing punctuation; give it a pause.
        if line and line[-1] not in ".!?:;,":
            line += "."
        lines.append(line)
    text = "\n".join(lines)
    text = re.sub(r"!?\[([^\]]*)\]\([^)]*\)", r"\1", text)
    text = re.sub(r"`([^`]*)`", r"\1", text)
    text = re.sub(r"(\*\*|__|\*|~~)", "", text)
    return re.sub(r"\s+", " ", text).strip()


def send(request):
    with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as s:
        s.connect(str(SOCKET))
        s.sendall(request.encode())


def send_starting_daemon(request):
    try:
        send(request)
        return
    except (FileNotFoundError, ConnectionRefusedError):
        subprocess.run(["systemctl", "--user", "start", "claude-tts"], check=False)
    for _ in range(100):
        try:
            send(request)
            return
        except (FileNotFoundError, ConnectionRefusedError):
            time.sleep(0.1)
    sys.exit("claude-tts: daemon did not come up")


def in_dictation_session():
    pane = os.environ.get("TMUX_PANE")
    if not pane:
        return False
    name = subprocess.run(["tmux", "display-message", "-p", "-t", pane, "#S"],
                          capture_output=True, text=True).stdout.strip()
    return name == TMUX_SESSION


class Speaker:
    def __init__(self):
        import numpy as np
        import torch
        from kokoro import KPipeline

        self.np = np
        device = "cuda" if torch.cuda.is_available() else "cpu"
        self.pipeline = KPipeline(lang_code="a", device=device, repo_id="hexgrad/Kokoro-82M")
        self.pipeline.load_voice(VOICE)
        self.lock = threading.Lock()
        self.generation = 0
        self.player = None
        print(f"claude-tts: Kokoro ready on {device}, voice {VOICE}", flush=True)

    def stop(self):
        with self.lock:
            self.generation += 1
            if self.player:
                self.player.kill()
                self.player = None

    def speak(self, text):
        print(f"claude-tts: speaking {len(text)} chars", flush=True)
        self.stop()
        with self.lock:
            generation = self.generation
            self.player = player = subprocess.Popen(
                ["pw-play", "--raw", "--rate", str(RATE), "--channels", "1", "--format", "s16", "-"],
                stdin=subprocess.PIPE)
        threading.Thread(target=self._play, args=(text, generation, player), daemon=True).start()

    def _play(self, text, generation, player):
        np = self.np
        try:
            for result in self.pipeline(text, voice=VOICE, split_pattern=r"(?<=[.!?])\s+"):
                if generation != self.generation:
                    return
                audio = result.audio.numpy()
                rms = float(np.sqrt(np.mean(audio ** 2))) or 1e-9
                gain = 10 ** (TARGET_DB / 20) / rms
                gain = min(gain, PEAK / (float(np.abs(audio).max()) or 1e-9))
                pcm = (np.clip(audio * gain, -1, 1) * 32767).astype(np.int16)
                player.stdin.write(pcm.tobytes())
                player.stdin.flush()
            player.stdin.close()
            player.wait()
        except (BrokenPipeError, ValueError):
            pass  # stopped mid-sentence


def serve():
    speaker = Speaker()
    SOCKET.unlink(missing_ok=True)
    server = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
    server.bind(str(SOCKET))
    server.listen()
    while True:
        conn, _ = server.accept()
        with conn:
            data = b""
            while chunk := conn.recv(65536):
                data += chunk
        command, _, text = data.decode(errors="replace").partition("\n")
        if command == "stop":
            speaker.stop()
        elif command == "speak" and text.strip():
            speaker.speak(text)


def main():
    command = sys.argv[1] if len(sys.argv) > 1 else ""
    if command == "serve":
        serve()
    elif command == "stop":
        try:
            send("stop")
        except (FileNotFoundError, ConnectionRefusedError):
            pass
    elif command == "speak":
        send_starting_daemon("speak\n" + sys.stdin.read())
    elif command == "hook":
        event = json.load(sys.stdin)
        if not in_dictation_session():
            return
        text = spoken_part(event.get("last_assistant_message") or "")
        if text:
            send_starting_daemon("speak\n" + text)
    else:
        sys.exit(__doc__)


if __name__ == "__main__":
    main()
