"""Build the two self-contained menu scripts. Needs Python 3.9+ at build time only."""
from pathlib import Path
import argparse
import json
import re
import urllib.request

ROOT = Path(__file__).resolve().parent
SITE = ROOT / "site"
def source_config():
    config = json.loads((ROOT / "sources.json").read_text(encoding="utf-8"))
    if config["mirror"] and not valid_base(config["mirror"]):
        raise ValueError("Invalid mirror base in sources.json")
    return config


def valid_base(value):
    return bool(re.fullmatch(r"https://[A-Za-z0-9.-]+\.[A-Za-z]{2,}(?:/[-A-Za-z0-9._~]+)*/?", value)
                and ".." not in value and not blocked_host(value.split("/")[2]))


def blocked_host(host):
    host = host.lower().rstrip(".")
    return any(host == d or host.endswith("." + d) for d in
               ("github.com", "githubusercontent.com", "githubassets.com", "github.io", "githubapp.com"))


def source_urls(tool, version, url):
    config = source_config()
    urls = []
    for template in config.get(tool, [url]):
        src = template.format(version=version, name=url.rsplit("/", 1)[-1],
                              path=url.split("/", 3)[-1])
        if (not re.fullmatch(r"https://[a-z0-9.-]+\.[a-z]{2,}/[-a-zA-Z0-9@_./:]+",src)
                or ".." in src or blocked_host(src.split("/")[2])):
            raise ValueError("Invalid package source " + src)
        urls.append(src)
    if not urls:
        raise ValueError("No sources for " + tool)
    return urls


def refresh(release):
    """Read a reviewed copy of SaladDay/cc-switch-cli release metadata, offline."""
    tag = release["tag_name"]
    if release.get("prerelease") or release.get("draft") or not re.fullmatch(r"v\d+\.\d+\.\d+", tag):
        raise ValueError("Expected a stable CLI release")
    rows = [r for r in load_tools() if r["tool"] != "switch"]
    for target in ["win-x64","linux-x64","linux-arm64","darwin-x64","darwin-arm64"]:
        suffix = target.replace("win-","windows-",1) if target=="win-x64" else target
        if target.startswith("linux"):
            suffix += "-musl"
        name = "cc-switch-cli-" + suffix + (".zip" if target=="win-x64" else ".tar.gz")
        url = f"https://github.com/SaladDay/cc-switch-cli/releases/download/{tag}/{name}"
        asset, = [a for a in release["assets"] if a["browser_download_url"] == url]
        if not re.fullmatch("sha256:[0-9a-f]{64}",asset["digest"]):
            raise ValueError(name)
        rows.insert(0,dict(tool="switch",platform=target,version=tag,url=url,
                           digest=asset["digest"][7:],mb=(asset["size"]+999999)//1000000))
    (ROOT/"tools.lock.json").write_text(json.dumps(rows,indent=2)+"\n",encoding="utf-8")


def compile_catalog(config):
    lines = []
    for p in config["providers"]:
        if p["category"] not in ("third_party", "aggregator"):
            raise ValueError(p["category"])
        if not re.fullmatch(r"[a-zA-Z0-9._:/-]*", p["example"]):
            raise ValueError(p["name"])
        if not p["entry"]:
            raise ValueError(p["name"])
        lines.append([p["category"], p["name"], p["entry"], p["models"],
                      p["claude"], p["codex"], p["example"]])
    for kind in ("npm", "pypi", "scoop"):
        for name, url in config["mirrors"][kind]:
            if not url:
                raise ValueError(name)
            lines.append([kind, name, url])
    for kind, name, *urls in lines:
        if not re.fullmatch(r"[\w .()·-]{1,50}", name):
            raise ValueError(f"Invalid display name {name!r}")
        if kind in ("third_party", "aggregator"):
            urls.pop()
        for url in filter(None, urls):
            if not re.fullmatch(r"https://[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}(:[0-9]{1,5})?(/[\w./~-]*)?", url):
                raise ValueError("Expected public HTTPS URL for " + name)
    return "\n".join("|".join(row) for row in lines)


def check_mirrors():
    config = json.loads((ROOT / "catalog.json").read_text(encoding="utf-8-sig"))
    with urllib.request.urlopen("https://mirrorz.org/static/json/legacy-pack.json", timeout=20) as res:
        sites = json.load(res)
    for kind, choices in config["mirrors"].items():
        roots = set()
        for site in sites:
            for mirror in site["mirrors"]:
                if mirror.get("cname") != kind or mirror.get("disable"):
                    continue
                addr = mirror["url"]
                if addr.startswith("/"):
                    addr = site["site"]["url"].rstrip("/") + addr
                roots.add(addr.rstrip("/") + "/")
        for name, url in choices:
            if not any(url.startswith(prefix) for prefix in roots):
                raise ValueError(f"{name} {url} missing in MirrorZ")
            print("MirrorZ OK", kind, url)


def load_tools():
    rows = json.loads((ROOT / "tools.lock.json").read_text(encoding="utf-8"))
    seen = set()
    for a in rows:
        key = (a["tool"], a["platform"])
        if key in seen or not re.fullmatch(r"[a-z0-9]+", a["tool"]):
            raise ValueError(key)
        seen.add(key)
        if not re.fullmatch(r"(?:win|darwin|linux)-(?:x64|arm64)|all", a["platform"]):
            raise ValueError(key)
        if not re.fullmatch(r"[a-zA-Z0-9][a-zA-Z0-9._-]*", a["version"]):
            raise ValueError(key)
        if not re.fullmatch(r"[a-f0-9]{64}(?:[a-f0-9]{64})?", a["digest"]):
            raise ValueError(key)
        if "previous_digest" in a and not re.fullmatch("[a-f0-9]{64}",a["previous_digest"]):
            raise ValueError(key)
        if type(a["mb"]) is not int or a["mb"] < 1:
            raise ValueError(key)
        for url in (a["url"], a.get("fallback", a["url"])):
            if not re.fullmatch(r"https://[a-z0-9.-]+/[-a-zA-Z0-9@_./]+", url) or ".." in url:
                raise ValueError(key)
    return rows


def load_modules():
    items = json.loads((ROOT / "modules.json").read_text(encoding="utf-8"))
    names = {m["id"] for m in items}
    if not items or len(names) != len(items) or len(items) > 99 or names & {"win", "sh"}:
        raise ValueError("Check module IDs")
    for m in items:
        if not re.fullmatch("[a-z][a-z0-9]*", m["id"]) or not re.fullmatch(r"[\w .·/()（）-]{1,60}", m["title"]):
            raise ValueError(m)
        if set(m.get("requires", [])) - names:
            raise ValueError("Missing dependency for " + m["id"])
    pending = {m["id"]: set(m.get("requires", [])) for m in items}
    while pending:
        ready = {name for name, deps in pending.items() if not deps}
        if not ready:
            raise ValueError("Module dependency cycle: " + ", ".join(sorted(pending)))
        pending = {name: deps - ready for name, deps in pending.items() if name not in ready}
    ranks, keys = set(), set("QJKM")
    for m in items:
        if "shortcut" in m:
            key = m["shortcut"]
            if not re.fullmatch("[A-Z]", key) or key in keys:
                raise ValueError("Invalid shortcut " + m["id"])
            keys.add(key)
        if "guide" in m:
            guide = m["guide"]
            rank = guide.get("rank")
            if (type(rank) is not int or rank in ranks or not 1 <= rank <= 999 or m["id"]=="quick"
                    or not re.fullmatch(r"[\w .·/()（）-]{1,25}",guide.get("label",""))):
                raise ValueError("Invalid guide " + m["id"])
            ranks.add(rank)
    return items


def starters():
    rows = json.loads((ROOT/"starters.json").read_text(encoding="utf8"))
    if not rows or len(rows)>99 or rows[0]["id"]!="hello":
        raise ValueError("Expected hello as the first example")
    seen, lines = set(), []
    for row in rows:
        name = row["id"]
        if name in seen or not re.fullmatch("[a-z][a-z0-9]{0,23}", name):
            raise ValueError("Invalid starter ID")
        seen.add(name)
        values = [row[k] for k in ("title", "prompt", "followup")]
        if any(not v.strip() or len(v)>200 or any(c in v for c in "|\\\"") or
               any(not c.isprintable() for c in v) for v in values):
            raise ValueError("Invalid starter text " + name)
        lines.append("|".join([name]+values))
    return "\n".join(lines)


def assemble(ext, items, assets):
    def read(base):
        return (ROOT / "src" / (base+"."+ext)).read_text(encoding="utf-8").strip()
    ps = ext == "ps1"
    parts = [read("core"), read("runtime")]
    if ps and any(m["id"]=="mirrors" for m in items):
        parts.append(read("scoop_mirror"))
    labels, routes, direct = [], [], []
    default = "1"
    for i, mod in enumerate(items, start=1):
        name = mod["id"]
        entry = "Invoke-Module" + name.capitalize() if ps else "module_" + name
        source = read("modules/" + name)
        if (("function " + entry + " ") if ps else (entry + "()")) not in source:
            raise ValueError("Missing entry " + entry)
        if name == "quick":
            default = str(i)
        labels.append(f'  {i}  {mod["title"]}')
        routes.append(f"            '{i}' {{ {entry} }}" if ps else f"        {i}) {entry} ;;")
        direct.append(f"        '{name}' {{ {entry} }}" if ps else f"        {name}) {entry} ;;")
        parts.append(source)
    parts.append(read("menu").replace("@@DIRECT@@", "\n".join(direct))
                 .replace("@@MENU@@", "\n".join(labels))
                 .replace("@@ROUTES@@", "\n".join(routes)).replace("@@DEFAULT@@", default))
    rows = ["|".join([a["tool"], a["platform"], a["version"], str(a["mb"]), a["url"],
                      a["digest"], ",".join(source_urls(a["tool"],a["version"],a["url"])),a.get("previous_digest","")]) for a in assets
            if (a["platform"].startswith("win-") == ps or a["platform"] == "all")]
    source = "\n\n".join(parts) + "\n"
    if "@@STARTERS@@" in source:
        source = source.replace("@@STARTERS@@", starters())
    if "@@ASSISTANTS@@" in source:
        agents = json.loads((ROOT / "assistants.json").read_text(encoding="utf8"))
        lines = ["|".join(a[k] for k in ("cmd","title","tag","summary","note")) for a in agents]
        if any(line.count("|")!=4 or "\r" in line or "\n" in line for line in lines):
            raise ValueError("Invalid assistant description")
        source = source.replace("@@ASSISTANTS@@","\n".join(lines))
    if "@@CLIENT@@" in source:
        client = (ROOT / "src" / "chat.cjs").read_text(encoding="utf-8").strip()
        if "\n'@" in client or "\nENDCLIENT" in client:
            raise ValueError("Unsafe heredoc marker")
        source = source.replace("@@CLIENT@@", client)
    return source.replace("@@ASSETS@@", "\n".join(rows)).replace("@@MIRROR@@",source_config()["mirror"].rstrip("/"))


def build():
    catalog = compile_catalog(json.loads((ROOT / "catalog.json").read_text(encoding="utf-8-sig")))
    SITE.mkdir(exist_ok=True)
    (SITE / "routes.json").write_text(json.dumps([m["id"] for m in load_modules()]) + "\n", encoding="utf-8")
    for ext in ("ps1", "sh"):
        source = assemble(ext, load_modules(), load_tools())
        if source.count("@@CATALOG@@") != 1:
            raise ValueError("Missing catalog slot")
        script = source.replace("@@CATALOG@@", catalog)
        notice = (ROOT / "CC-Switch-LICENSE.txt").read_text(encoding="utf-8")
        credits = "# Provider data from farion1231/cc-switch v4.0.59\n" + "".join(
            "# " + line + "\n" for line in notice.splitlines())
        script = script.replace("\n", "\n" + credits, 1)
        (SITE / ("start." + ext)).write_bytes(script.encode("utf-8-sig" if ext == "ps1" else "utf-8"))


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--refresh", type=Path, help="local CC Switch CLI release JSON file")
    parser.add_argument("--check-mirrors", action="store_true", help="verify configured mirrors against MirrorZ")
    args = parser.parse_args()
    if args.check_mirrors:
        check_mirrors()
    if args.refresh:
        refresh(json.loads(args.refresh.read_text(encoding="utf8")))
    build()
