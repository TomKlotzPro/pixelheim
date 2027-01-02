"""icu_trim.py: the line-breaking data the game ships, without the dictionaries it has no words for.

    python3 -I godot/tools/icu_trim.py WHOLE

WHOLE is the engine's own file (icudt_godot.dat, in any pack exported without ours), and what is written is
godot/icudt_godot.dat, which the export takes in its place. The dictionaries cut Chinese, Japanese, Khmer, Lao, Thai and
Burmese into words: 3 MB of a browser's download, for two languages that put spaces between theirs. Every rule stays.
To run again when the engine changes its ICU: test_text.gd says so."""
import pathlib
import struct
import sys

OUT = pathlib.Path(__file__).resolve().parent.parent / "icudt_godot.dat"


def trimmed(whole):
    """An ICU package (a header, how many items, where each one's name and data lie from there, sorted by name) less its dictionaries."""
    head, = struct.unpack("<H", whole[:2])
    body = whole[head:]
    count, = struct.unpack("<I", body[:4])
    at = [struct.unpack("<II", body[4 + 8 * i: 12 + 8 * i]) for i in range(count)]
    ends = [data for _, data in at[1:]] + [len(body)]
    items = [(body[name: body.index(b"\0", name) + 1], body[data: end]) for (name, data), end in zip(at, ends)]
    items = [(name, data) for name, data in items if not name.endswith(b".dict\0")]
    names, toc, rest = b"", b"", b""
    for name, _ in items:
        names += name
    lead = 4 + 8 * len(items) + len(names)
    names += b"\xaa" * (-lead % 16)
    first, said = 4 + 8 * len(items), 0
    for name, data in items:
        toc += struct.pack("<II", first + said, first + len(names) + len(rest))
        said += len(name)
        rest += data + b"\xaa" * (-len(data) % 16)
    return whole[:head] + struct.pack("<I", len(items)) + toc + names + rest


if __name__ == "__main__":
    OUT.write_bytes(trimmed(pathlib.Path(sys.argv[1]).read_bytes()))
    print(f"wrote {OUT.name}: {OUT.stat().st_size // 1024} kB")
