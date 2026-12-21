"""Windows x64 integration test. Requires a local CLI kit cache, no network or preinstalled Scoop."""
from pathlib import Path
import os, sys, subprocess, tempfile, shutil, json
root = Path(__file__).resolve().parents[1]
cache = Path(sys.argv[1]).resolve()
assert (cache/'cc-switch-cli-windows-x64.zip').is_file()
assert (cache/'scoop-v0.6.0.zip').is_file()
exe = root/'site/startAIonetap.exe'
with tempfile.TemporaryDirectory(prefix='scoop 测试 ') as temp:
    home = Path(temp)
    empty = home/'empty'
    empty.mkdir()
    env = {k:v for k,v in os.environ.items() if not k.startswith(('STARTAI_', 'SCOOP'))}
    env.update(STARTAI_OFFLINE='1', STARTAI_CACHE=str(cache), USERPROFILE=temp,
               HOME=temp, APPDATA=temp, LOCALAPPDATA=temp, XDG_CONFIG_HOME=temp,
               SCOOP=str(empty), SCOOP_CACHE=str(empty), SCOOP_GLOBAL=str(empty),
               PATH=r'C:\Windows\System32;C:\Windows\System32\WindowsPowerShell\v1.0;C:\Windows',
               PSModulePath=r'C:\Windows\System32\WindowsPowerShell\v1.0\Modules')
    def run(job, keys='', preview=False, bad=False):
        cmd=[str(exe)]+(['--preview'] if preview else [])+['--run',job]
        res=subprocess.run(cmd,input=keys.encode(),capture_output=True,cwd=home,env=env,timeout=90)
        text=(res.stdout+res.stderr).decode('utf8',errors='replace')
        assert (res.returncode!=0)==bad,text[-800:]
        assert '正在下载' not in text and 'github.com' not in text.lower(),text[-800:]
        return text
    base=home/'startAIonetap'
    assert 'CC Switch CLI' in run('scoop',preview=True)
    run('scoop','1\nn\n')
    assert not base.exists()
    badcache=home/'bad'
    badcache.mkdir()
    (badcache/'cc-switch-cli-windows-x64.zip').write_bytes(b'corrupt')
    env['STARTAI_CACHE']=str(badcache)
    assert '校验失败' in run('switch','y\n',bad=True)
    env['STARTAI_CACHE']=str(cache)
    assert '已就绪' in run('scoop','1\ny\n')
    app=base/'scoop/apps/startai-switch'
    cli,=app.rglob('cc-switch.exe')
    manifest=json.loads((cli.parent/'scoop-manifest.json').read_text(encoding='utf-8-sig'))
    assert manifest['url'].startswith('file:///') and manifest['hash']
    version=subprocess.check_output([str(cli),'--version'],env=env,cwd=home).decode()
    assert manifest['version'].lstrip('v') in version
    assert '复用' in run('switch','n\n')
    run('scoop','1\nn\n')
    assert cli.exists()
    assert '包已移除' in run('scoop','1\nREMOVE\n')
    assert not cli.exists()
    assert '已校验并安装' in run('switch','y\nn\n')
    assert '复用' in run('switch','n\n')
    assert not list(empty.iterdir())
    print('PASS isolated Scoop install, reuse, cancel, remove, standalone CLI, corrupt archive',version.strip())
