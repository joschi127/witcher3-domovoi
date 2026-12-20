"""Encode and decode The Witcher 3 .w3strings files.

Format notes follow the MIT-licensed codec of Witcher3StringEditor
(https://github.com/0xra0/Witcher3StringEditor, rust/w3codec/src/port.rs). Only the parts needed
for small mod string tables are implemented: versions 162 (UTF-16LE) and 164 (UTF-8).

Usage:
    python -I tools/w3strings.py decode <file.w3strings>
    python -I tools/w3strings.py encode <file.csv> <out.w3strings> [--language en] [--version 164]

CSV format (pipe separated, '#' starts a comment line):
    <id>|<key>|<text>
"""

import sys

LANGUAGES = {
    # code: (key, magic)
    "cz": (0x24987354, 0x21793217),
    "de": (0x75886138, 0x42791159),
    "en": (0x43975139, 0x79321793),
    "es": (0x18796651, 0x42387566),
    "fr": (0x23863176, 0x75921975),
    "hu": (0x42378932, 0x67823218),
    "it": (0x45931894, 0x12375973),
    "jp": (0x54834893, 0x59825646),
    "pl": (0x83496237, 0x73946816),
    "ru": (0x63481486, 0x42386347),
    "zh": (0x18632176, 0x16875467),
    # Languages added after release share key 0 and magic 0.
    "ar": (0, 0), "br": (0, 0), "cn": (0, 0), "esmx": (0, 0), "kr": (0, 0), "tr": (0, 0), "ua": (0, 0),
}

MAGIC = b"RTSW"


def key_hash(key):
    """hash * 31 + UTF-16 unit over the lowercased key."""
    value = 0
    raw = key.lower().encode("utf-16-le")
    for i in range(0, len(raw), 2):
        unit = int.from_bytes(raw[i:i + 2], "little")
        value = (value * 31 + unit) & 0xFFFFFFFF
    return value


def count_bytes(value):
    if value == 0:
        return bytes([0x80])
    length = 1
    remaining = value >> 6
    while remaining:
        length += 1
        remaining >>= 7
    out = bytearray(length)
    out[0] = value & 0x3F
    if length > 1:
        out[0] |= 0x40
    remaining = value >> 6
    for i in range(1, length - 1):
        out[i] = (remaining & 0x7F) | 0x80
        remaining >>= 7
    if length > 1:
        out[length - 1] = remaining
    return bytes(out)


def read_count(data, pos):
    first = data[pos]
    pos += 1
    value = first & 0x3F
    if not first & 0x40:
        return value, pos
    shift = 6
    while True:
        nxt = data[pos]
        pos += 1
        value |= (nxt & 0x7F) << shift
        shift += 7
        if not nxt & 0x80:
            return value, pos


def unit_size(version):
    return 1 if version >= 164 else 2


def obfuscate(raw, length, magic, unit):
    out = bytearray(raw)
    key = (magic >> 8) & 0xFFFF
    for i in range(length):
        char_key = ((length + 1) * key) & 0xFFFFFFFF
        if unit == 2:
            out[i * 2] ^= char_key & 0xFF
            out[i * 2 + 1] ^= (char_key >> 8) & 0xFF
        else:
            out[i] ^= char_key & 0xFF
        key = ((key << 1) | (key >> 15)) & 0xFFFF
    return bytes(out)


def encode_text(text, unit):
    return text.encode("utf-8") if unit == 1 else text.encode("utf-16-le")


def decode(data):
    if data[:4] != MAGIC:
        raise ValueError("not a w3strings file")
    version = int.from_bytes(data[4:8], "little")
    key = (int.from_bytes(data[8:10], "little") << 16) | int.from_bytes(data[-2:], "little")
    magic = next((m for k, m in LANGUAGES.values() if k == key), 0)
    language = next((c for c, (k, _) in LANGUAGES.items() if k == key and k != 0), "?")
    pos = 10
    count, pos = read_count(data, pos)
    entries = []
    for _ in range(count):
        sid = int.from_bytes(data[pos:pos + 4], "little") ^ magic
        offset = int.from_bytes(data[pos + 4:pos + 8], "little")
        length = int.from_bytes(data[pos + 8:pos + 12], "little")
        entries.append((sid, offset, length))
        pos += 12
    count, pos = read_count(data, pos)
    keys = {}
    for _ in range(count):
        khash = int.from_bytes(data[pos:pos + 4], "little")
        sid = int.from_bytes(data[pos + 4:pos + 8], "little") ^ magic
        keys[sid] = khash
        pos += 8
    units, pos = read_count(data, pos)
    unit = unit_size(version)
    if version < 164 and pos + units * 1 == len(data) - 2:
        unit = 1
    rows = []
    for sid, offset, length in entries:
        start = pos + offset * unit
        raw = obfuscate(data[start:start + length * unit], length, magic, unit)
        text = raw.decode("utf-8") if unit == 1 else raw.decode("utf-16-le")
        rows.append((sid, keys.get(sid), text))
    return version, language, rows


def encode(rows, language="en", version=164):
    """rows: list of (id, key name or None, text)."""
    key, magic = LANGUAGES[language]
    unit = unit_size(version)
    out = bytearray(MAGIC)
    out += version.to_bytes(4, "little")
    out += ((key >> 16) & 0xFFFF).to_bytes(2, "little")

    entries = []
    offset = 0
    for sid, _, text in rows:
        length = len(encode_text(text, unit)) // unit
        entries.append((sid, offset, length, text))
        offset += length + 1

    out += count_bytes(len(entries))
    for sid, off, length, _ in sorted(entries, key=lambda e: e[0] ^ magic):
        out += (sid ^ magic).to_bytes(4, "little")
        out += off.to_bytes(4, "little")
        out += length.to_bytes(4, "little")

    keyed = sorted((key_hash(name), sid) for sid, name, _ in rows if name)
    out += count_bytes(len(keyed))
    for khash, sid in keyed:
        out += khash.to_bytes(4, "little")
        out += (sid ^ magic).to_bytes(4, "little")

    out += count_bytes(offset)
    for _, _, length, text in entries:
        out += obfuscate(encode_text(text, unit), length, magic, unit)
        out += bytes(unit)
    out += (key & 0xFFFF).to_bytes(2, "little")
    return bytes(out)


def read_csv(path):
    rows = []
    with open(path, encoding="utf-8") as handle:
        for line in handle:
            line = line.rstrip("\r\n")
            if not line or line.startswith("#"):
                continue
            sid, key, text = line.split("|", 2)
            rows.append((int(sid), key or None, text))
    return rows


def main(argv):
    if len(argv) >= 2 and argv[0] == "decode":
        with open(argv[1], "rb") as handle:
            version, language, rows = decode(handle.read())
        print(f"# version {version}, language {language}")
        for sid, khash, text in rows:
            khex = f"{khash:08x}" if khash is not None else ""
            print(f"{sid}|{khex}|{text}")
        return 0
    if len(argv) >= 3 and argv[0] == "encode":
        language = "en"
        version = 164
        if "--language" in argv:
            language = argv[argv.index("--language") + 1]
        if "--version" in argv:
            version = int(argv[argv.index("--version") + 1])
        data = encode(read_csv(argv[1]), language, version)
        with open(argv[2], "wb") as handle:
            handle.write(data)
        return 0
    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
