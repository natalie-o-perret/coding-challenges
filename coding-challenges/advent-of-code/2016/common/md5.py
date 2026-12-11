"""The shared native MD5 primitive for the year's hash searches."""

from hashlib import md5


def hex_md5(text: str) -> str:
    return md5(text.encode("utf-8"), usedforsecurity=False).hexdigest()
