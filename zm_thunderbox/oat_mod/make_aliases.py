"""Merges the TranZit Survival, TranZit Classic and Nuketown sound aliases into zmb_thunderbox.all.

Reads the soundbank dumps OpenAssetTools' Unlinker made of those maps (with common_zm, code_post_gfx_zm and
patch_zm loaded, so the shared zombies audio is dumped too) and writes:
    soundbank/zmb_thunderbox.all.aliases.csv
    soundbank/zmb_thunderbox.all.reverbs.csv  (every map's reverb presets: socotra_* and zmb_nuked_*)

An alias found in more than one map keeps the first map's version, in the order of BANKS. An alias the game's
shared banks already give (patch_zm, code_post_gfx_zm) is left to them: Nuketown's bank, for one, holds an empty
mus_zombie_game_over that would silence patch_zm's game over music.
"""
import csv
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
DUMPS = os.environ.get("THUNDERBOX_SOUND_DUMPS", r"E:\CoD\Projects\T6\dev-resources\oat_sound_dumps")
BANK = "zmb_thunderbox.all"
BANKS = [
    ("so_zsurvival_zm_transit", "zmb_survival_transit.all"),
    ("so_zclassic_zm_transit", "zmb_classic_transit.all"),
    ("zm_nuked", "zmb_nuked_real.all"),
]
SHARED = [
    ("patch_zm", "zmb_patch.all"),
    ("code_post_gfx_zm", "zmb_code_post_gfx.all"),
    ("code_post_gfx_zm", "cmn_root.all"),
]


def strip_prefix(path):
    path = path.replace("\\", "/")
    for prefix in ("raw/sound/", "devraw/sound/", "sound/"):
        if path.lower().startswith(prefix):
            return path[len(prefix):]
    return path


def find_audio(zone, source):
    """The dumped file for an alias's source, as a path relative to the zone's dump folder."""
    relative = strip_prefix(source)
    for extension in ("", ".wav", ".flac"):
        candidate = "sound/" + relative + extension
        if os.path.isfile(os.path.join(DUMPS, zone, candidate)):
            return candidate
    return None


def read_csv(path):
    with open(path, encoding="utf-8", newline="") as handle:
        reader = csv.reader(handle)
        header = next(reader)
        return header, [row for row in reader if row]


def main():
    if not os.path.isdir(DUMPS):
        sys.exit(f"Sound dumps not found: {DUMPS}")

    shared = set()
    for zone, bank in SHARED:
        path = os.path.join(DUMPS, zone, "soundbank", bank + ".aliases.csv")
        if os.path.exists(path):
            header, rows = read_csv(path)
            shared |= {row[header.index("Name")] for row in rows}

    owner, header, rows, missing, left_to_shared = {}, None, [], 0, set()
    for zone, bank in BANKS:
        bank_header, bank_rows = read_csv(os.path.join(DUMPS, zone, "soundbank", bank + ".aliases.csv"))
        if header is None:
            header = bank_header
        elif bank_header != header:
            sys.exit(f"{bank} has different columns from the first bank")

        name_column, source_column = header.index("Name"), header.index("FileSource")
        for row in bank_rows:
            name = row[name_column]
            if name in shared:
                left_to_shared.add(name)
                continue
            if owner.setdefault(name, bank) != bank:
                continue
            if row[source_column]:
                audio = find_audio(zone, row[source_column])
                if audio is None:
                    missing += 1
                    continue
                row[source_column] = audio
            rows.append(row)

    out_dir = os.path.join(HERE, "soundbank")
    os.makedirs(out_dir, exist_ok=True)
    with open(os.path.join(out_dir, BANK + ".aliases.csv"), "w", encoding="utf-8", newline="") as handle:
        writer = csv.writer(handle)
        writer.writerow(header)
        writer.writerows(rows)

    reverb_header, reverbs = None, {}
    for zone, bank in BANKS:
        bank_header, bank_rows = read_csv(os.path.join(DUMPS, zone, "soundbank", bank + ".reverbs.csv"))
        reverb_header = reverb_header or bank_header
        if bank_header == reverb_header:
            for row in bank_rows:
                reverbs.setdefault(row[0], row)
    with open(os.path.join(out_dir, BANK + ".reverbs.csv"), "w", encoding="utf-8", newline="") as handle:
        writer = csv.writer(handle)
        writer.writerow(reverb_header)
        writer.writerows(reverbs.values())

    print(f"Wrote {len(rows)} rows for {len(owner)} aliases and {len(reverbs)} reverbs to {BANK}; "
          f"{len(left_to_shared)} aliases left to the shared banks ({', '.join(sorted(left_to_shared))}); "
          f"{missing} rows skipped for missing audio.")


if __name__ == "__main__":
    main()
