"""Scarica dal pacchetto ufficiale dei template di export di Godot solo i file
che servono per l'export web senza thread, leggendo lo zip remoto a pezzi
(richieste HTTP Range): pochi MB invece dell'intero pacchetto da oltre 1 GB.

Uso: python get_web_templates.py <versione> <cartella di destinazione> [web|android|windows]
     es. python get_web_templates.py 4.7.2 ~/.local/share/godot/export_templates/4.7.2.stable
Il terzo argomento sceglie la piattaforma (predefinita: web).
"""
import io
import os
import sys
import urllib.request
import zipfile

TEMPLATES = {
    "web": ("web_nothreads_release.zip", "web_nothreads_debug.zip", "version.txt"),
    "android": ("android_release.apk", "android_debug.apk", "version.txt"),
    "windows": ("windows_release_x86_64.exe", "windows_debug_x86_64.exe", "version.txt"),
}


class RemoteFile(io.RawIOBase):
    """File remoto leggibile "a salti", come un file locale."""

    def __init__(self, url):
        req = urllib.request.Request(url, method="HEAD")
        with urllib.request.urlopen(req) as r:
            self.url = r.geturl()  # dopo il redirect di GitHub
            self.size = int(r.headers["Content-Length"])
        self.pos = 0

    def seekable(self):
        return True

    def readable(self):
        return True

    def tell(self):
        return self.pos

    def seek(self, off, whence=0):
        self.pos = off if whence == 0 else (self.pos + off if whence == 1 else self.size + off)
        return self.pos

    def read(self, n=-1):
        if n is None or n < 0:
            n = self.size - self.pos
        if n == 0 or self.pos >= self.size:
            return b""
        end = min(self.pos + n, self.size) - 1
        req = urllib.request.Request(self.url, headers={"Range": f"bytes={self.pos}-{end}"})
        with urllib.request.urlopen(req) as r:
            data = r.read()
        self.pos += len(data)
        return data

    def readinto(self, b):
        data = self.read(len(b))
        b[:len(data)] = data
        return len(data)


def main():
    version, dest = sys.argv[1], os.path.expanduser(sys.argv[2])
    WANTED = TEMPLATES[sys.argv[3] if len(sys.argv) > 3 else "web"]
    url = (f"https://github.com/godotengine/godot/releases/download/{version}-stable/"
           f"Godot_v{version}-stable_export_templates.tpz")
    z = zipfile.ZipFile(io.BufferedReader(RemoteFile(url), buffer_size=1 << 20))
    os.makedirs(dest, exist_ok=True)
    names = [n for n in z.namelist() if os.path.basename(n) in WANTED]
    missing = set(WANTED) - {os.path.basename(n) for n in names}
    if missing:
        sys.exit(f"Template mancanti nel pacchetto: {', '.join(sorted(missing))}")
    for n in names:
        target = os.path.join(dest, os.path.basename(n))
        with z.open(n) as src, open(target, "wb") as dst:
            while chunk := src.read(1 << 22):
                dst.write(chunk)
        print(f"{os.path.basename(n)}  {os.path.getsize(target) / 1e6:.1f} MB", flush=True)


if __name__ == "__main__":
    main()
