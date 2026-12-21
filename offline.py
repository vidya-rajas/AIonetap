"""Build a relocatable local-chat kit with verified upstream archives."""
from pathlib import Path
import argparse
import os
from urllib.parse import urlsplit
import hashlib
import json
import shutil
import subprocess
import tempfile
import zipfile
from build import ROOT, SITE, build, load_tools, source_config, source_urls, valid_base, blocked_host


def plan(asset, prefer_hf=False):
    base = os.environ.get("STARTAI_MIRROR") or source_config()["mirror"]
    urls = []
    if base:
        if not valid_base(base):
            raise ValueError("Expected HTTPS mirror directory")
        urls.append(base.rstrip("/")+"/"+asset["url"].rsplit("/",1)[1])
    if os.environ.get("STARTAI_MIRROR_ONLY")=="1":
        return urls
    defaults = source_urls(asset["tool"],asset["version"],asset["url"])
    if prefer_hf and asset["tool"]=="qwen":
        defaults.sort(key=lambda url: not url.startswith("https://hf-mirror.com/"))
    return urls+defaults


def save_source(url, path):
    for _ in range(7):
        try:
            parsed = urlsplit(url)
            if (parsed.scheme!="https" or not parsed.hostname or blocked_host(parsed.hostname)
                  or parsed.username is not None or parsed.password is not None or "\\" in url
                  or not parsed.hostname.isascii() or parsed.port is not None):
                return False
        except ValueError:
            return False
        res = subprocess.run(["curl","-q","-fS","--progress-bar","--proto","=https",
                              "--connect-timeout","12","--max-time","1800","--speed-limit","2048",
                              "--speed-time","60","-A","startAIonetap/2.6","-w","%{http_code} %{redirect_url}",
                              "-o",str(path),url],stdout=subprocess.PIPE,text=True)
        if res.returncode:
            return False
        code,_,url=res.stdout.partition(" ")
        if code=="200":
            return True
        if code not in ("301","302","303","307","308"):
            return False
    return False


def download(asset, folder, mirror, cache_only):
    url = asset["url"]
    dest = folder / url.split("/")[-1]
    def check(p):
        algo = hashlib.sha256() if len(asset["digest"]) == 64 else hashlib.sha512()
        with p.open("rb") as stream:
            for chunk in iter(lambda: stream.read(1024 * 1024), b""):
                algo.update(chunk)
        return algo.hexdigest() == asset["digest"]
    if dest.exists():
        if not check(dest):
            raise ValueError(f"Invalid digest, please review {dest}")
        return dest
    if cache_only or os.environ.get("STARTAI_OFFLINE")=="1":
        raise FileNotFoundError(dest)
    sources = plan(asset,mirror or os.environ.get("STARTAI_MODEL_MIRROR")=="1")
    with tempfile.TemporaryDirectory(dir=folder) as temp:
        path = Path(temp)/"download"
        for source in sources:
            print("Downloading",dest.name,"from",urlsplit(source).hostname,flush=True)
            if save_source(source,path) and check(path):
                path.rename(dest)
                return dest
    raise RuntimeError(f"No verified download for {dest.name}")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("platform", choices=["win-x64","win-arm64","linux-x64","linux-arm64","darwin-arm64"])
    parser.add_argument("--cache", type=Path, default=Path("cache"))
    parser.add_argument("--output", type=Path)
    parser.add_argument("--cache-only", action="store_true")
    parser.add_argument("--model-mirror", action="store_true", help="try hf-mirror.com before huggingface.co")
    parser.add_argument("--tui",type=Path,help="include the compiled Windows x64 launcher")
    parser.add_argument("--include-switch",action="store_true",help="also cache the pinned CC Switch CLI")
    parser.add_argument("--cli-kit",action="store_true",help="Windows x64 launcher, Scoop core and CC Switch CLI only")
    parser.add_argument("--portable",action="store_true",help="Windows starter pack with CC Switch CLI, Scoop and llama.cpp, without the model")
    args = parser.parse_args()
    if args.portable and args.cli_kit:
        parser.error("Select either --portable or --cli-kit")
    if args.portable or args.cli_kit:
        args.include_switch=True
        if not args.tui:
            args.tui=SITE/"startAIonetap.exe"
    if args.tui and args.platform != "win-x64":
        parser.error("--tui requires win-x64")
    args.cache.mkdir(parents=True, exist_ok=True)
    build()
    output = args.output or Path("startAIonetap-"+("cli-" if args.cli_kit else "portable-" if args.portable else "local-")+args.platform+".zip")
    if output.exists():
        raise FileExistsError(output)
    wanted = ("llama",) if args.portable else ("llama","qwen")
    if args.cli_kit:
        wanted = ()
    if args.include_switch:
        wanted += ("switch",)
        if args.platform.startswith("win"):
            wanted += ("scoopcore",)
    picked = [a for a in load_tools() if a["tool"] in wanted and a["platform"] in (args.platform, "all")]
    missing = set(wanted) - {a["tool"] for a in picked}
    if missing:
        parser.error("Unavailable for "+args.platform+": "+", ".join(sorted(missing)))
    files = [download(a, args.cache, args.model_mirror, args.cache_only) for a in picked]
    win = args.platform.startswith("win")
    script = "start.ps1" if win else "start.sh"
    wrapper = "chat.cmd" if win else "chat.sh"
    with tempfile.TemporaryDirectory(dir=output.parent) as temp:
        path = Path(temp)/"local.zip"
        with zipfile.ZipFile(path, "w", compression=zipfile.ZIP_STORED) as z:
            for f in files:
                z.write(f, "cache/"+f.name)
            if args.tui:
                z.write(args.tui, "startAIonetap.exe")
            z.write(ROOT/"CC-Switch-LICENSE.txt","licenses/CC-Switch-LICENSE.txt")
            z.write(ROOT/"LICENSE","LICENSE")
            if args.cli_kit:
                z.write(ROOT/"launch"/"CLI.md","README.md")
            elif args.portable:
                z.write(ROOT/"launch"/"PORTABLE.md","README.md")
            else:
                z.write(SITE/script, "site/"+script)
                z.write(ROOT/"launch"/wrapper, wrapper)
                z.write(ROOT/"launch"/"OFFLINE.md", "OFFLINE.md")
            for f in (ROOT/"licenses").glob("*.txt"):
                if not args.cli_kit or f.name in ("TUI-Windows.txt","CC-Switch-CLI-MIT.txt","Scoop.txt"):
                    z.write(f,"licenses/"+f.name)
        with zipfile.ZipFile(path) as z:
            if z.testzip() is not None:
                raise ValueError("ZIP check failed")
        shutil.move(str(path), str(output))
    print("OK", output, output.stat().st_size)


if __name__ == "__main__":
    main()
