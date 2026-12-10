"""Build the de-identified survey files in Data/raw/ from the Dataverse originals.

Reads the two version 1 survey CSVs from Harvard Dataverse (doi:10.7910/DVN/YAGQ6P),
saved under Data/raw/dataverse_v1/ with their deposited names (not shipped).
Writes Data/raw/enterprise_survey_deidentified.csv and village_survey_deidentified.csv.
Not run by run_all.R: the two output files ship with the archive.

--download fetches the two originals (original format, version 1.0) and checks their md5.
--check writes the rebuilt files to a temporary folder and compares them byte for byte
with the shipped files; it exits 1 on any difference.

Drops columns the analysis never reads that name or locate people and places
(interviewer and supervisor names and ids, village, block, hamlet and market
names, free-text "other" answers), and replaces the village code, which the
analysis uses only as a join and grouping key, with a pseudonymous code.
The pseudonymous codes keep the sort order of the original codes, so every
join, grouping and row order in the analysis is unchanged.

Files are read and written as latin-1 (the source files are not UTF-8),
so every kept cell is written back byte for byte.

Usage, from the archive root (Python 3, standard library only):
  python3 -I Code/checks/deidentify_survey_files.py --download --check
"""
import argparse
import csv
import filecmp
import hashlib
import tempfile
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ENT = ROOT / "Data/raw/dataverse_v1/Ent data CLEAN FULL - with wattage and consumption.csv"
VIL = ROOT / "Data/raw/dataverse_v1/Village data CLEAN FULL 18July.csv"
OUT = {
    "Ent data CLEAN FULL - with wattage and consumption.csv": ROOT / "Data/raw/enterprise_survey_deidentified.csv",
    "Village data CLEAN FULL 18July.csv": ROOT / "Data/raw/village_survey_deidentified.csv",
}

DROP_ENT = [
    # names and ids of survey staff
    "q000_interviewer_id", "q001_interviewer", "q002_supervisor",
    # place names below district
    "q010_block", "q012_village", "q013_hamlet",
    # free-text answers
    "q205_religion_other", "q208_shop_type_other", "q301_b_no_grid_reason_others",
    "q305_grid_bill_freq_other", "q328_battery_charge_mode_others",
    "q334_a_mgrid_heard_source_other", "q335_c_mgrid_reason_no_use_other",
    "q402_kero_purpose_other", "q417_light_othersources_other",
    "q420_light_primary_source_other", "q421_a_light_unsatisfied_reason_other",
    "q505_p_other_", "q507_appl_want_others", "q606_a_mgrid_norecommend_reason",
    "q607_mgrid_use_others", "q609_a_mgrid_notwanted_reason_others",
]
DROP_VIL = [
    "village_id", "q000_interviewer_id", "q001_interviewer", "q002_supervisor",
    "q010_block", "q012_village", "q301_revenue_village", "q302_village_panchayat",
    "q404_hamlet_name", "q410a_hamlet_1", "q410a_hamlet_2", "q410a_hamlet_3",
    "q410a_hamlet_4", "q410a_hamlet_5", "q410a_hamlet_6", "q502_main_market",
    "q603b_no_grid_reason_other", "q604a_grid_manager_reason",
    "q607b_no_mgrid_reason_other", "q612b_mgrid_purpose_other",
    "q613b_panchayat_mgrid_support_other",
]
KEY = "q011_village_code"

# Dataverse file ids and md5 of the original-format files, dataset version 1.0
SOURCES = {
    ENT: (4901476, "34e9581a206f5a0ca108d980892950e1"),
    VIL: (4901475, "f93fcac1177bb4eca4551b5b5c01fe6a"),
}
API = "https://dataverse.harvard.edu/api/access/datafile/{}?format=original"


def md5(path):
    return hashlib.md5(path.read_bytes()).hexdigest()


def download():
    for path, (file_id, want) in SOURCES.items():
        if not (path.exists() and md5(path) == want):
            path.parent.mkdir(parents=True, exist_ok=True)
            # Dataverse refuses urllib's default User-Agent with HTTP 403
            req = urllib.request.Request(API.format(file_id), headers={"User-Agent": "replication-archive"})
            with urllib.request.urlopen(req) as r:
                path.write_bytes(r.read())
        got = md5(path)
        assert got == want, f"{path.name}: md5 {got}, expected {want}"
        print(f"{path.name}: md5 ok")


def read(path):
    with open(path, newline="", encoding="latin-1") as f:
        rows = list(csv.reader(f))
    return rows[0], rows[1:]


def write(path, header, rows):
    path.parent.mkdir(parents=True, exist_ok=True)
    with open(path, "w", newline="", encoding="latin-1") as f:
        csv.writer(f, lineterminator="\r\n").writerows([header] + rows)


def build(out_paths):
    files = {ENT: DROP_ENT, VIL: DROP_VIL}
    data = {p: read(p) for p in files}
    codes = set()
    for header, rows in data.values():
        i = header.index(KEY)
        codes.update(r[i] for r in rows if r[i] not in ("", "NA"))
    pseudo = {c: str(900000 + n) for n, c in enumerate(sorted(codes, key=float), start=1)}
    for path, drop in files.items():
        header, rows = data[path]
        missing = [c for c in drop if c not in header]
        assert not missing, f"{path.name}: columns not found {missing}"
        keep = [i for i, c in enumerate(header) if c not in drop]
        k = header.index(KEY)
        out = []
        for r in rows:
            r = list(r)
            r[k] = pseudo.get(r[k], r[k])
            out.append([r[i] for i in keep])
        write(out_paths[path.name], [header[i] for i in keep], out)
        print(f"{path.name}: {len(header)} -> {len(keep)} columns, {len(rows)} rows")
    print(f"{len(pseudo)} village codes replaced")


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--download", action="store_true", help="fetch the Dataverse originals")
    ap.add_argument("--check", action="store_true", help="compare a rebuild with the shipped files")
    args = ap.parse_args()
    if args.download:
        download()
    if not args.check:
        build(OUT)
        return
    with tempfile.TemporaryDirectory() as tmp:
        rebuilt = {name: Path(tmp) / out.name for name, out in OUT.items()}
        build(rebuilt)
        diff = [out.name for name, out in OUT.items() if not filecmp.cmp(rebuilt[name], out, shallow=False)]
    if diff:
        raise SystemExit(f"rebuild differs from the shipped files: {diff}")
    print("rebuild identical to the shipped files")


if __name__ == "__main__":
    main()
