"""Fetch single files of the English Delphi 1.0 disc, checked against a pinned hash."""
import hashlib
from pathlib import Path
from urllib.request import urlopen

URL = (
    "https://raw.githubusercontent.com/archaic-toolchains/delphi10-cd/"
    "efc0562303e8dce348a4e818295567b15e18b929/cdrom/RUNIMAGE/DELPHI/"
)


def disc_file(cache: Path, member: str, sha256: str) -> bytes:
    """Return MEMBER from CACHE, downloading it there first when it is missing."""
    if cache.is_symlink():
        raise ValueError(f"{cache.name} cache must be a regular file")
    if cache.exists():
        data = cache.read_bytes()
    else:
        with urlopen(URL + member, timeout=60) as response:
            data = response.read(100_000)
    if hashlib.sha256(data).hexdigest() != sha256:
        raise ValueError(f"{cache.name} checksum mismatch; existing cache was left untouched")
    if not cache.exists():
        cache.parent.mkdir(parents=True, exist_ok=True)
        with cache.open("xb") as output:
            output.write(data)
    return data
