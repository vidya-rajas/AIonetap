"""Run without network access, installing packages or opening browser tabs."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import urllib.request

root = Path(__file__).resolve().parents[1]
os.chdir(root)
env = dict(os.environ, STARTAI_PREVIEW="1", PORT="0")
catalog = json.loads(Path("catalog.json").read_text(encoding="utf-8"))
for kind in ("npm", "pypi"):
    assert catalog["mirrors"][kind]
ps = [shutil.which(name) for name in ("powershell.exe", "pwsh")]
bash = shutil.which("bash")
if os.name == "nt" and shutil.which("git"):
    gitbash = Path(shutil.which("git")).parents[1] / "bin" / "bash.exe"
    if gitbash.exists():
        bash = str(gitbash)


def run(args, keys, expected):
    p = subprocess.run(args, input=keys.encode(), timeout=18, env=env,
                       stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    # Windows PowerShell may emit OEM text when the parent is a legacy console.
    assert p.returncode == 0 and all(s.encode() in p.stdout for s in expected), (
        args, p.stdout.decode(errors="replace")[-1300:])
    print("OK", Path(args[0]).name, args[1])


keys = "2\nopenrouter\n1\n2\n3\nexample.org/path\n2\n3\nhttp://bad.example\n3\n0\n0\n"
expected = ["https://openrouter.ai/settings/keys", "https://openrouter.ai/models",
            "https://example.org/path", "MirrorZ"]
if bash:
    run([bash, "-n", "site/start.sh"], "", [])
    run([bash, "site/start.sh"], keys, expected)
if os.name == "nt":
    for shell in filter(None, ps):
        run([shell, "-NoProfile", "-File", "site/start.ps1"], "1\n"+keys, expected+["cc-switch-cli-windows-x64.zip", "SHA-256"])
server = subprocess.Popen(["node", "server.mjs"], stdout=subprocess.PIPE, env=env)
try:
    url = server.stdout.readline().decode().strip()
    assert url.startswith("http://127.0.0.1:")
    for path, ua, prefix in [("/", "Mozilla", b"<!doctype"), ("/", "curl/8", b"#!/"),
                             ("/", "WindowsPowerShell/5.1", b"# startAI"),
                             ("/win", "Mozilla", b"# startAI"), ("/sh", "Mozilla", b"#!/")]:
        request = urllib.request.Request(url+path, headers={"User-Agent":ua})
        with urllib.request.urlopen(request, timeout=4) as response:
            assert response.read().startswith(prefix)
            assert response.headers["Vary"] == "User-Agent"
            assert "charset=utf-8" in response.headers["Content-Type"]
    for name in json.loads(Path('site/routes.json').read_text(encoding="utf-8")):
        for mode, marker in [('win', "$startup = '"+name+"'"), ('sh','startup='+name+'\n')]:
            with urllib.request.urlopen(url+'/'+mode+'/'+name, timeout=4) as response:
                assert marker.encode() in response.read()
    exe = root / "site" / "startAIonetap.exe"
    if exe.is_file():
        for method in ["HEAD","GET"]:
            request = urllib.request.Request(url+"/startAIonetap.exe",method=method)
            with urllib.request.urlopen(request,timeout=4) as response:
                assert response.headers["Content-Type"] == "application/octet-stream"
                assert int(response.headers["Content-Length"]) == exe.stat().st_size
                assert response.read() == (exe.read_bytes() if method=="GET" else b"")
        print("OK Windows binary download")
    print("OK HTTP and all direct module routes")
    if os.name == "nt":
        for shell in filter(None, ps):
            run([shell, "-NoProfile", "-Command", "irm "+url+" | iex"], keys, expected)
            run([shell, "-NoProfile", "-Command", "irm "+url+"/local | iex"], "", ["Qwen3", "llama"])
finally:
    server.terminate()
    server.wait(timeout=5)
