"""Check download policy locally, including redirects and bad mirror files."""
from pathlib import Path
import os, sys, shutil, subprocess, tempfile, json
from unittest.mock import patch
from urllib.parse import urlsplit
root=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(root))
import build,offline

with patch.dict(os.environ,{},clear=True):
    assets=build.load_tools()
    for a in assets:
        urls=offline.plan(a)
        assert urls and not any(build.blocked_host(urlsplit(u).hostname) for u in urls)
    assert offline.plan(assets[-1])[0].startswith("https://modelscope.cn/")
    assert not build.valid_base("https://github.com/name/files")
    assert not build.valid_base("https://user@github.com/foo")
    assert not build.valid_base("https://gitee.com/name/files?token=key")
    with patch.object(subprocess,"run",return_value=subprocess.CompletedProcess([],0,"302 https://objects.githubusercontent.com/private")) as run:
        assert not offline.save_source("https://gitee.com/download","unused")
        assert run.call_count==1
    os.environ.update(STARTAI_MIRROR="https://gitee.com/example/test/releases/download/v1",STARTAI_MIRROR_ONLY="1")
    assert offline.plan(assets[0])==[os.environ["STARTAI_MIRROR"]+"/"+assets[0]["url"].split("/")[-1]]
print("OK mirror plan and redirect policy")

with tempfile.TemporaryDirectory() as td:
    env={k:v for k,v in os.environ.items() if not k.startswith("STARTAI_")}
    def exercise(cmd,suffix,prelude,test):
        file=Path(td)/("test."+suffix)
        file.write_bytes((prelude+test).encode("utf-8-sig" if suffix=="ps1" else "utf8"))
        subprocess.run(cmd+[str(file)],cwd=td,env=env,check=True,timeout=25)
    if os.name=="nt":
        code=(root/"site/start.ps1").read_text(encoding="utf-8-sig").split("$startup = ")[0]
        exercise(["powershell.exe","-NoProfile","-File"],"ps1",code,r'''
foreach ($u in "https://github.com/name","https://API.GITHUB.com/name","https://githubusercontent.com/asset","https://gitee.com@github.com/file") {
    if (Test-PackageUrl $u) { throw "Allowed $u" }
}
if (!(Test-PackageUrl 'https://gitee.com/o/r/releases/download/v1/file')) { throw "Gitee denied" }
$env:STARTAI_MIRROR='https://gitee.com/o/r/releases/download/v1'
$b=Get-Bundle 'codex'
if (@(Get-Sources $b)[0] -ne "$env:STARTAI_MIRROR/$($b.Archive)") { throw "Priority" }
$script:calls=0
function Save-FromSource($Url,$Dest) {
    $script:calls++
    [IO.File]::WriteAllText($Dest,@("bad","good")[$script:calls-1])
}
$dest=Join-Path $PWD 'asset'
[IO.File]::WriteAllText($dest,"good")
$b.Hash=Get-ArchiveDigest $dest SHA256
Receive-Archive $b $dest
if ($script:calls -ne 2) { throw "Did not retry on bad hash" }
$env:STARTAI_OFFLINE="1"
try { Receive-Archive $b $dest; throw "network" } catch { if ($_.Exception.Message -notlike '*离线目录*') { throw } }
if ($script:calls -ne 2) { throw "Offline attempted network" }
Write-Host 'OK PowerShell download policy'
}
''')
    bash=shutil.which('bash')
    if os.name=='nt' and shutil.which('git'):
        bash=str(Path(shutil.which('git')).parents[1]/'bin/bash.exe')
    if bash:
        code=(root/'site/start.sh').read_text(encoding="utf8").split('startup=$STARTAI_RUN')[0]
        exercise([bash],"sh",code,r'''
set -e
for u in https://github.com/a https://api.GITHUB.com/a https://release-assets.githubusercontent.com/file https://user@github.com/file; do
    if valid_package_url "$u"; then exit 2; fi
done
valid_package_url https://gitee.com/o/r/releases/download/v1/file
STARTAI_MIRROR=https://gitee.com/o/r/releases/download/v1
archive_name=file
alternate=https://example.org/file
package_sources
[[ "${urls[0]}" == "$STARTAI_MIRROR/file" ]]
curl() { echo called >> requests; printf '302 https://api.github.com/foo'; }
if save_source https://gitee.com/file asset; then exit 2; fi
[[ $(wc -l < requests) -eq 1 ]]
calls=0
save_source() {
    calls=$((calls+1))
    if [[ "$calls" == 1 ]]; then printf bad > "$2"; else printf good > "$2"; fi
}
digest=770e607624d689265ca6c44884d0807d9b054d23c473c106c72be9de08b7376c
fetch_archive asset
[[ "$calls" == 2 ]]
STARTAI_OFFLINE=1
if fetch_archive asset; then exit 2; fi
[[ "$calls" == 2 ]]
echo 'OK Bash download policy'
)
''')
