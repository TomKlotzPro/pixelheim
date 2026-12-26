"""The game's data (assets/data/*.json) in one form, whoever wrote it: two spaces, a value on one line while it fits in 160
columns, else a line a member. Change a file by hand or by a script (json.load, json.dump), then run this; a test refuses
what isn't in the form. The changelog is release.py's own.

    python3 tools/data_form.py
"""
import glob
import json
import os

DATA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "data")
WIDE = 160


def form(value, deep=0, lead=0):
    """`value` as JSON, `deep` levels in, `lead` columns after its line's indent."""
    flat = json.dumps(value, ensure_ascii=False)
    if not isinstance(value, (dict, list)) or not value or 2 * deep + lead + len(flat) < WIDE:
        return flat
    pad = "  " * (deep + 1)
    if isinstance(value, dict):
        keys = [json.dumps(key, ensure_ascii=False) + ": " for key in value]
        rows = [key + form(one, deep + 1, len(key)) for key, one in zip(keys, value.values())]
    else:
        rows = [form(one, deep + 1) for one in value]
    ends = "{}" if isinstance(value, dict) else "[]"
    return ends[0] + "\n" + ",\n".join(pad + row for row in rows) + "\n" + "  " * deep + ends[1]


def files():
    return [path for path in sorted(glob.glob(os.path.join(DATA, "*.json"))) if os.path.basename(path) != "changelog.json"]


def formed(path):
    """The file as it is, and as it should be."""
    with open(path, encoding="utf-8") as file:
        text = file.read()
    return text, form(json.loads(text)) + "\n"


if __name__ == "__main__":
    for path in files():
        text, right = formed(path)
        if text != right:
            with open(path, "w", encoding="utf-8") as out:
                out.write(right)
            print(os.path.basename(path))
