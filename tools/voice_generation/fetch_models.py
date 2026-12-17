"""Optional developer-only model download. Verify pinned files before use."""
import hashlib
import json
from pathlib import Path
from urllib.request import urlopen
from concurrent.futures import ThreadPoolExecutor
from time import sleep

here = Path(__file__).resolve().parent
dest = here.parents[1] / ".dev/tts"
manifest = json.loads((here/"models.lock.json").read_text("utf8"))


def get(job):
    pack, name, digest = job
    directory = dest / pack
    target = directory / name
    if not target.resolve().is_relative_to(dest.resolve()):
        raise ValueError("Unexpected output path")
    if target.exists() and hashlib.sha256(target.read_bytes()).hexdigest() == digest:
        return
    url = manifest[pack]["url"] + name
    for attempt in range(3):
        try:
            with urlopen(url, timeout=120) as response:
                blob = response.read()
            if hashlib.sha256(blob).hexdigest() != digest:
                raise ValueError("Hash mismatch in " + name)
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(blob)
            return
        except (OSError, ValueError):
            if attempt == 2:
                raise
            sleep(2**attempt)


if __name__ == "__main__":
    jobs = [(pack, name, digest) for pack, entry in manifest.items()
            for name, digest in entry["files"].items()]
    with ThreadPoolExecutor(max_workers=4) as pool:
        list(pool.map(get, jobs))
    print("Verified", len(jobs), "files in", dest)
