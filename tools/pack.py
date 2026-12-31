# makes the mod.zip of a release from minimalists/, with init.lua at its root: python tools/pack.py out.zip
import pathlib, sys, zipfile

root = pathlib.Path(__file__).resolve().parent.parent
if (root / "mod.json").read_text() != (root / "minimalists/mod.json").read_text():
    sys.exit("mod.json isn't the same as minimalists/mod.json")
with zipfile.ZipFile(sys.argv[1], "w", zipfile.ZIP_DEFLATED) as z:
    for f in sorted((root / "minimalists").rglob("*")):
        if f.is_file():
            z.write(f, f.relative_to(root / "minimalists").as_posix())
    print("\n".join(z.namelist()))
