#!/usr/bin/env python3
"""The game's strings for translation (PIX-195).

English is the source and each string its own key (gettext's msgid). This
gathers every string a player can read into godot/locale/messages.pot and
merges it into each godot/locale/<lang>.po, keeping what is translated:

- the data's words, picked by the rule the game translates them by at load
  (scripts/state/text.gd: a capital or a space, under a key that isn't an id);
- in the scripts, the templates handed to Text.t()/tr(), and the fixed
  strings a label or button shows (Godot translates those by itself), with
  the words of key footers and hints.

Each string's `#:` reference names the file it was found in, never its line
(PIX-273): with lines, editing any script moved every reference below the
edit, and two branches that touched one script conflicted in both catalogues
with no string changed. The entries are sorted by that file, then by the
string, so a branch that adds a string adds its entry and nothing else.

    python3 godot/tools/i18n.py           # write messages.pot, merge the .po files
    python3 godot/tools/i18n.py --check   # fail if messages.pot is stale (CI)
    python3 godot/tools/i18n.py --fr < lines.txt
                                          # and give strings their French: the
                                          # English line, its French under it

It ends on the strings that wait for their French, as --fr takes them.

It also writes each line's rules into the catalogues (`set_line`, PIX-484):
into every msgstr, and for English, its own key, into locale/en.po, which
holds only the strings a rule changes. `--check` fails on a line not set.
"""
import glob
import json
import os
import re
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
LOCALE = os.path.join(ROOT, "locale")
POT = os.path.join(LOCALE, "messages.pot")
DATA = ["march", "last_night", "sit", "trades", "mining", "felling", "joinery", "brewing", "herbs", "tailoring", "fields", "great_fish", "cooking", "catalog", "progression", "npcs", "combat", "economy", "town", "story", "changelog", "hints", "gates", "depths", "post", "camp_stashes", "wayside", "companion", "crowd", "realm", "battles", "roads", "pets", "garrison", "almanac", "postcards", "banquet", "banquet_evening", "play_evening", "afternoons", "thanks", "army", "hands", "loads", "wants", "desk", "jewels", "pebbles", "mercy", "purses", "renown", "leaning", "one_side", "practice", "leash", "courier_post", "retell", "horse"] + sorted(name[:-5] for name in os.listdir(os.path.join(ROOT, "assets", "data")) if name.startswith(("homes_", "isle_", "tale_")))
MAPS_DATA = ["interactables"]
LANGUAGES = ["fr"]
## English's own catalogue: only the strings a line's rules change (`set_line`).
SOURCE = "en"
## Short words the game shows that read like ids (PIX-196): labels, stat
## abbreviations and the words templates are filled with.
SHOWN = [
    "HP", "MP", "EN", "XP", "STR", "INT", "DEX", "DEF", "END", "ATK", "DMG",
    "damage", "healing", "Buy", "Sell", "Craft", "Gear", "Items", "Forge", "%dg",
]
HEADER = {
    "fr": 'Language: fr\\nPlural-Forms: nplurals=2; plural=(n > 1);\\n',
}


## The hyphen before a sentence's last word, the one its ? or ! follows.
_KEPT_HYPHEN = re.compile("-(?=[^\\s-]+\u202f[?!])|(?<=\\b[Ll]à)-(?=[a-z])")


def set_line(text):
    """`text` as a line sets it (PIX-478, PIX-484), written into the catalogues
    so nothing has to set it as the game runs: the spaced hyphen, the house's
    dash, holds to the word before it (a no-break space: a wrapped line ends
    on it, never starts with it), a French question's or cry's last word
    keeps the word hyphened to it (a no-break hyphen: « êtes-vous ? » whole),
    and « là-haut » is never cut in two.
    Setting a set line changes nothing."""
    return _KEPT_HYPHEN.sub("\u2011", text).replace(" - ", "\u00a0- ")


def not_words():
    source = open(os.path.join(ROOT, "scripts/state/text.gd")).read()
    block = source.split("const NOT_WORDS := [", 1)[1].split("]", 1)[0]
    return set(re.findall(r'"([^"]+)"', block))


def is_words(key, value, deny):
    if key in deny or value.startswith("!"):
        return False
    return value != value.lower() or " " in value


def walk(value, key, deny, where, out):
    if isinstance(value, dict):
        for k, v in value.items():
            if isinstance(v, str):
                if is_words(str(k), v, deny):
                    out.setdefault(v, where)
            else:
                walk(v, str(k), deny, where, out)
    elif isinstance(value, list):
        for v in value:
            if isinstance(v, str):
                if is_words(key, v, deny):
                    out.setdefault(v, where)
            else:
                walk(v, key, deny, where, out)


LITERAL = r'"((?:[^"\\\n]|\\.)*)"'
CALLED = re.compile(r'(?:Text\.t|(?<![\w.])tr|tr_n)\(\s*' + LITERAL)
ANY = re.compile(LITERAL)
FOOTER = re.compile(r"UiStyle\.(?:screen_)?footer\(\s*" + LITERAL)
# A footer's line, or a piece of one a screen puts together (PIX-484: its
# keys by the chosen row): keys, two spaces, what they do.
KEYS = r"(?:\{key:[a-z_0-9]+\}|[A-Z0-9][A-Za-z0-9-]*)"
FOOTER_PIECE = re.compile(r"^%s(?:(?: ?/ ?)%s)*  \S" % (KEYS, KEYS))
HINTS = re.compile(r'UiStyle\.hints\(\s*\[([^\]]*)\]')


ESCAPES = {"n": "\n", "t": "\t", '"': '"', "\\": "\\", "'": "'"}


def unescape(text):
    """A GDScript string literal's text, its escapes resolved."""
    def one(match):
        code = match.group(1)
        if code.startswith("u"):
            return chr(int(code[1:], 16))
        return ESCAPES.get(code, code)
    return re.sub(r"\\(u[0-9a-fA-F]{4}|.)", one, text)


def prose(text):
    if not re.search(r"[A-Za-z]{2,}", text):
        return False
    if any(mark in text for mark in ("res://", "user://", ".png", ".json", ".gd", ".wav", ".tscn")):
        return False
    if re.fullmatch(r"[a-z0-9_:/.#-]+|[0-9a-f]{6}(?: [0-9a-f]{6})+", text):
        return False  # an id, an action, a group, a colour or a run of them
    return " " in text.strip() or bool(re.match(r"[A-Z][a-z]", text))


def from_scripts(out):
    for path in sorted(glob.glob(os.path.join(ROOT, "scripts", "**", "*.gd"), recursive=True)):
        name = os.path.relpath(path, ROOT)
        # The harness, its flags' table (PIX-262), its report's (PIX-273),
        # its boot and its steps (PIX-357), play.py's bridge (PIX-423) and the missing
        # packs' error (PIX-558) speak to developers only; the hero doll's
        # are the names of its drawings.
        if name.endswith(("harness.gd", "harness_flags.gd", "harness_report.gd", "harness_boot.gd", "play_bridge.gd", "paid_art.gd", "hero_doll.gd", "monkey_watch.gd", "monkey.gd")) or "harness_steps" in name or "harness_fields" in name:
            continue
        # The file, not the line: see the top.
        where = name
        for line in open(path, encoding="utf-8"):
            stripped = line.strip()
            # A node's class or name is no player's word.
            if stripped.startswith("#") or "print(" in line or "push_" in line or "find_children(" in line or "get_class()" in line:
                continue
            for match in CALLED.finditer(line):
                out.setdefault(unescape(match.group(1)), where)
            for match in FOOTER.finditer(line):
                for command in re.split(r" {4,}", unescape(match.group(1)).strip()):
                    if "  " in command:
                        out.setdefault(command.split("  ", 1)[1].strip(), where)
            for match in HINTS.finditer(line):
                words = re.findall(LITERAL, match.group(1))
                for word in words[1::2]:
                    out.setdefault(unescape(word), where)
            for match in ANY.finditer(line):
                text = match.group(1)
                if FOOTER_PIECE.match(text):
                    for command in re.split(r" {4,}", unescape(text).strip()):
                        word = command.split("  ", 1)[1].strip() if "  " in command else ""
                        if word and "%" not in word:
                            out.setdefault(word, where)
                    continue
                rest = line[match.end():].lstrip()
                if rest.startswith("%") or rest.startswith(":") and stripped.startswith(("\"", "{")) is False:
                    continue
                before = line[:match.start()]
                if re.search(r"(Text\.t|tr|tr_n|footer)\(\s*$", before):
                    continue
                if prose(unescape(text)):
                    out.setdefault(unescape(text), where)


def gather():
    deny = not_words()
    out = {}
    for name in DATA:
        walk(json.load(open(os.path.join(ROOT, "assets", "data", name + ".json"))), "", deny, "assets/data/%s.json" % name, out)
    for name in MAPS_DATA:
        walk(json.load(open(os.path.join(ROOT, "assets", "maps", name + ".json"))), "", deny, "assets/maps/%s.json" % name, out)
    from_scripts(out)
    for word in SHOWN:
        out.setdefault(word, "tools/i18n.py")
    return out


def quote(text):
    text = text.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n").replace("\t", "\\t")
    return '"%s"' % text


def pot(strings):
    lines = [
        "# Pixelheim's strings, English as the source (PIX-195).",
        "# Generated by godot/tools/i18n.py - do not edit; translate in <lang>.po.",
        'msgid ""',
        'msgstr ""',
        '"Content-Type: text/plain; charset=UTF-8\\n"',
        "",
    ]
    for text, where in sorted(strings.items(), key=lambda kv: (kv[1], kv[0])):
        lines += ["#: " + where, "msgid " + quote(text), 'msgstr ""', ""]
    return "\n".join(lines)


def read_po(path):
    """msgid -> msgstr of a .po file (single-line entries, as written here)."""
    if not os.path.exists(path):
        return {}
    out = {}
    msgid = None
    for line in open(path, encoding="utf-8"):
        if line.startswith("msgid "):
            msgid = json.loads(line[6:])
        elif line.startswith("msgstr ") and msgid is not None:
            out[msgid] = json.loads(line[7:])
            msgid = None
    return out


def handed(text):
    """English -> French of what --fr was given, in the house style (release.py)."""
    from release import french  # it reads this file's .po format
    lines = [line.strip().replace("\\n", "\n") for line in text.splitlines() if line.strip()]
    if len(lines) % 2:
        sys.exit("an English line has no French under it: %d lines" % len(lines))
    return dict(zip(lines[::2], map(french, lines[1::2])))


def write_po(lang, strings, more={}):
    path = os.path.join(LOCALE, lang + ".po")
    known = read_po(path)
    unknown = [text for text in more if text not in strings]
    if unknown:
        sys.exit("no such string in the game: " + unknown[0])
    known.update(more)
    lines = [
        "# Pixelheim in %s (PIX-195). Translate the msgstr lines; tools/i18n.py merges new strings in." % lang,
        'msgid ""',
        'msgstr ""',
        '"Content-Type: text/plain; charset=UTF-8\\n"',
        '"%s"' % HEADER[lang],
        "",
    ]
    for text, where in sorted(strings.items(), key=lambda kv: (kv[1], kv[0])):
        lines += ["#: " + where, "msgid " + quote(text), "msgstr " + quote(set_line(known.get(text, ""))), ""]
    open(path, "w", encoding="utf-8").write("\n".join(lines))
    waiting = [text for text in strings if not known.get(text)]
    print("%s.po: %d of %d translated" % (lang, len(strings) - len(waiting), len(strings)))
    for text in waiting:
        print("  " + text.replace("\n", "\\n"))


def source_po(strings):
    """English's catalogue: each string a line's rules change, set. English is
    its own key, so every other string needs no entry."""
    lines = [
        "# Pixelheim's English as a line sets it (PIX-484): the dash held to the word before it.",
        "# Generated by godot/tools/i18n.py - do not edit.",
        'msgid ""',
        'msgstr ""',
        '"Content-Type: text/plain; charset=UTF-8\\n"',
        '"Language: %s\\n"' % SOURCE,
        "",
    ]
    for text, where in sorted(strings.items(), key=lambda kv: (kv[1], kv[0])):
        if set_line(text) != text:
            lines += ["#: " + where, "msgid " + quote(text), "msgstr " + quote(set_line(text)), ""]
    return "\n".join(lines)


def unset_lines(path):
    """The msgstrs of a catalogue that `set_line` would still change."""
    return [said for said in read_po(path).values() if set_line(said) != said]


## A reference with a line number (`#: scripts/world.gd:120`): never written
## since PIX-273, refused by --check.
LINE_REFERENCE = re.compile(r"^#: .*:\d+$", re.M)


def line_references(path):
    """The `#:` lines of a catalogue that carry a line number."""
    if not os.path.exists(path):
        return []
    with open(path, encoding="utf-8") as file:
        return LINE_REFERENCE.findall(file.read())


def main():
    strings = gather()
    text = pot(strings)
    if "--check" in sys.argv:
        current = open(POT, encoding="utf-8").read() if os.path.exists(POT) else ""
        if current != text:
            sys.exit("locale/messages.pot is stale: run python3 godot/tools/i18n.py")
        for lang in LANGUAGES:
            stale = line_references(os.path.join(LOCALE, lang + ".po"))
            if stale:
                sys.exit("locale/%s.po has %d references with a line (%s): run python3 godot/tools/i18n.py"
                         % (lang, len(stale), stale[0]))
            unset = unset_lines(os.path.join(LOCALE, lang + ".po"))
            if unset:
                sys.exit("locale/%s.po has %d lines with a dash or a last hyphen not held (%s): run python3 godot/tools/i18n.py"
                         % (lang, len(unset), unset[0]))
        source = os.path.join(LOCALE, SOURCE + ".po")
        if (open(source, encoding="utf-8").read() if os.path.exists(source) else "") != source_po(strings):
            sys.exit("locale/%s.po is stale: run python3 godot/tools/i18n.py" % SOURCE)
        print("messages.pot is current (%d strings)" % len(strings))
        return
    french = handed(sys.stdin.read()) if "--fr" in sys.argv else {}
    os.makedirs(LOCALE, exist_ok=True)
    open(POT, "w", encoding="utf-8").write(text)
    print("messages.pot: %d strings" % len(strings))
    for lang in LANGUAGES:
        write_po(lang, strings, french if lang == "fr" else {})
    open(os.path.join(LOCALE, SOURCE + ".po"), "w", encoding="utf-8").write(source_po(strings))


if __name__ == "__main__":
    main()
