"""Regenerate, test and export from this development checkout."""
import argparse
import os
from pathlib import Path
from subprocess import run
import sys
import zipfile

root = Path(__file__).resolve().parents[2]
os.chdir(root)
parser = argparse.ArgumentParser()
parser.add_argument("--art", action="store_true")
parser.add_argument("--test", action="store_true")
options = parser.parse_args()
editor = ".dev/engine/Godot_v4.8-stable_win64_console.exe"
signer = ".dev/sdk/build-tools/36.1.0/lib/apksigner.jar"
store = ".dev/engine/editor_data/keystores/debug.keystore"
apk = "build/LocalPakad-arm64.apk"

def command(*args):
    run(args, check=True)

if options.art:
    command("C:/Program Files/Blender Foundation/Blender 5.3/blender.exe",
            "--background", "--factory-startup", "--python-exit-code", "1",
            "--python", "tools/blender/build.py")
    command(sys.executable, "tools/asset_pipeline/sound.py")

Path("build").mkdir(exist_ok=True)
Path("build/.gdignore").touch()
command(editor, "--headless", "--import")
if options.test:
    for script in ["rules", "assets"]:
        command(editor, "--headless", "-s", f"tests/{script}.gd")
    command(editor, "--resolution", "540x960", "-s", "tests/look.gd")
    command(editor, "--resolution", "720x1280", "-s", "tests/playthrough.gd", "--", "--test")
command(editor, "--headless", "--export-release", "Windows Desktop", "build/LocalPakad.exe")
command(editor, "--headless", "--export-release", "Android", ".dev/LocalPakad-unsigned.apk")
command("java", "-jar", signer, "sign", "--ks", store, "--ks-pass", "pass:android",
        "--ks-key-alias", "androiddebugkey", "--v4-signing-enabled", "false",
        "--out", apk, ".dev/LocalPakad-unsigned.apk")
command("java", "-jar", signer, "verify", "--verbose", apk)
command(editor, "--main-pack", "build/LocalPakad.pck", "--quit-after", "80", "--", "--test")
with zipfile.ZipFile("build/LocalPakad-Windows.zip", "w", zipfile.ZIP_DEFLATED, compresslevel=4) as archive:
    for path in ["Play Local Pakad.cmd", ".dev/engine/Godot_v4.8-stable_win64.exe",
                 "build/LocalPakad.pck", "docs/GODOT_NOTICES.txt",
                 "assets/ui/fonts/Lilita-OFL.txt", "assets/ui/fonts/Baloo2-OFL.txt"]:
        archive.write(path)
    archive.writestr("How to play.txt", "Extract everything and double-click Play Local Pakad.cmd.\n"
                      "Press Enter to start. Use arrows for lanes, jumps and slides. Hold Shift to sprint.\n"
                      "Press P to pause. Finish in the right lane for Platform 2.\n")
