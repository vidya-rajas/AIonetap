"""Build the Windows x64 TUI, notices and landing-page download, from the same manifest."""
import json
from pathlib import Path
import shutil
import subprocess
import sys
from build import ROOT, SITE, build

def cargo(*args):
    return subprocess.check_output(["cargo", *args],cwd=ROOT/"tui")

def notices(packages):
    winapi = next((Path(p["manifest_path"]).parent for p in packages if p["name"]=="winapi"),None)
    texts = {}
    for p in packages:
        if p["name"]=="startaionetap":
            continue
        path=Path(p["manifest_path"]).parent
        if p["name"].startswith("winapi-x86_64-") and winapi:
            path=winapi
        licenses=[f for f in path.iterdir() if f.is_file() and f.name.lower().startswith("license")]
        if not licenses:
            raise ValueError(f"Review license for {p['name']}")
        doc=min(licenses,key=lambda f: ("mit" not in f.name.lower(), len(f.name), f.name))
        text=doc.read_text(encoding="utf-8-sig").strip()
        texts.setdefault(text,[]).append(f"{p['name']} {p['version']} ({p['license']})")
    notice="Windows x64 · Rust dependencies\n\n"+"\n\n".join("\n".join(names)+"\n\n"+text for text,names in texts.items())
    (ROOT/"licenses"/"TUI-Windows.txt").write_text(notice+"\n",encoding="utf8")

def main():
    if sys.platform!="win32":
        raise SystemExit("Build on Windows x64 with a native Rust x64 toolchain")
    host=next(l.split(": ",1)[1] for l in subprocess.check_output(["rustc","-vV"],text=True).splitlines() if l.startswith("host: "))
    if not host.startswith("x86_64-pc-windows-"):
        raise SystemExit("Requires an x86_64-pc-windows toolchain")
    build()
    data=json.loads(cargo("metadata","--format-version","1","--locked","--filter-platform",host))
    notices(data["packages"])
    for action,flags in [("test",[]),("build",["--release"])]:
        subprocess.run(["cargo",action,"--locked","--target",host,*flags],cwd=ROOT/"tui",check=True)
    exe=Path(data["target_directory"])/host/"release"/"startaionetap.exe"
    dest=SITE/"startAIonetap.exe"
    shutil.copyfile(exe,dest)
    print(dest,dest.stat().st_size)

if __name__=="__main__":
    main()
