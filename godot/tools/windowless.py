#!/usr/bin/env python3
"""Runs godot with a real renderer and no window, on a Mac (Tom, 2026-12-28:
"faire ça en fond"): as its editor runs a game inside itself. Nothing on the
screen, nothing in front, and no window for macOS to put to sleep. A game run
so talks to its editor; this stands there, gives it its size and drops the
rest.

    python3 tools/windowless.py <godot's own arguments>
"""
import socket
import struct
import subprocess
import sys
import threading


def sized(wide: int, high: int) -> bytes:
    """What the editor says to a game it holds when its view has a new size:
    ["embed:window_size", the main thread, [Vector2i]], in Godot's own form."""
    word = b"embed:window_size"
    said = struct.pack("<II", 28, 3)
    said += struct.pack("<II", 4, len(word)) + word + b"\0" * (-len(word) % 4)
    said += struct.pack("<IQ", 2 | 1 << 16, 1)
    said += struct.pack("<II", 28, 1) + struct.pack("<Iii", 6, wide, high)
    return struct.pack("<I", len(said)) + said


def _stand(seat: socket.socket, hello: bytes) -> None:
    try:
        seat.sendall(hello)
        while seat.recv(1 << 16):
            pass
    except OSError:
        pass


def _listen(server: socket.socket, hello: bytes) -> None:
    while True:
        seat, _ = server.accept()
        threading.Thread(target=_stand, args=(seat, hello), daemon=True).start()


def main() -> int:
    words = sys.argv[1:]
    size = words[words.index("--resolution") + 1] if "--resolution" in words else "1280x720"
    server = socket.create_server(("127.0.0.1", 0))
    threading.Thread(target=_listen, args=(server, sized(*map(int, size.split("x")))), daemon=True).start()
    # A script's error is printed, not a breakpoint that waits for an editor.
    own = ["--embedded", "--ignore-error-breaks", "--remote-debug", "tcp://127.0.0.1:%d" % server.getsockname()[1], "--audio-driver", "Dummy", "--resolution", size]
    return subprocess.run(["godot", *own, *words]).returncode


if __name__ == "__main__":
    sys.exit(main())
