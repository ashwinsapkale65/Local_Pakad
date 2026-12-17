"""Finish the local ARM64 test APK after Godot exports it."""
from pathlib import Path
from subprocess import run
from zipfile import ZipFile, ZIP_DEFLATED


def package_android():
    root = Path(__file__).resolve().parents[2]
    build_tools = root / ".dev/sdk/build-tools/36.1.0"
    store = root / ".dev/engine/editor_data/keystores/debug.keystore"
    unsigned = root / ".dev/LocalPakad-unsigned.apk"
    signed = root / "build/LocalPakad-arm64.apk"
    signer = ["java", "-jar", build_tools / "lib/apksigner.jar"]

    # With a monochrome icon Godot puts the themed XML under icon.xml.
    # The template's resource table still lists the old name as well.
    themed = "res/mipmap-anydpi-v26/themed_icon.xml"
    with ZipFile(unsigned, "a") as package:
        if themed not in package.namelist():
            with ZipFile(root / ".dev/templates/android_release.apk") as template:
                if themed in template.namelist():
                    package.writestr(themed, template.read(themed), ZIP_DEFLATED)
    run([*signer, "sign", "--ks", store, "--ks-pass", "pass:android",
         "--ks-key-alias", "androiddebugkey", "--v4-signing-enabled", "false",
         "--out", signed, unsigned], check=True)
    run([*signer, "verify", "--verbose", signed], check=True)
    run([build_tools / "zipalign.exe", "-c", "-P", "16", "4", signed], check=True)
    metadata = run([build_tools / "aapt2.exe", "dump", "badging", signed],
                   stdout=-1, check=True).stdout
    if b"arm64-v8a" not in metadata or b"in.localpakad.officerush" not in metadata:
        raise ValueError("Unexpected APK package or architecture")
    with ZipFile(signed) as apk:
        for path in (root / "resources").glob("*.json"):
            if apk.read("assets/resources/" + path.name) != path.read_bytes():
                raise ValueError(f"Stale APK data in {path.name}")


if __name__ == "__main__":
    package_android()
