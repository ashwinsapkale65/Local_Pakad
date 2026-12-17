"""Archive only the editable Godot project, build scripts, tests and documentation."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED

root = Path(__file__).resolve().parents[2]
target = root / "build/LocalPakad-Source.zip"
target.parent.mkdir(exist_ok=True)
items = [*root.glob("*.md"), root / ".gitignore", root / "project.godot",
         root / "export_presets.cfg"]
for folder in ("assets", "docs", "tools", "tests", "scripts", "scenes", "resources"):
    items.extend((root / folder).rglob("*"))
with ZipFile(target, "w", ZIP_DEFLATED, compresslevel=6) as output:
    for item in sorted(items):
        path = item.relative_to(root)
        if not item.is_file() or "__pycache__" in path.parts or item.is_symlink():
            continue
        if item.suffix in (".keystore", ".jks", ".p12", ".key", ".pyc"):
            continue
        output.write(item, path)
with ZipFile(target) as archive:
    if archive.testzip() is not None:
        raise ValueError("Source archive read-back failed")
    print(target, len(archive.namelist()), "files")
