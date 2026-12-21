"""Isolated test with real Scoop config, Git repos, mock connectivity."""
from pathlib import Path
import sys, os, tempfile, zipfile, subprocess, hashlib
root=Path(__file__).resolve().parents[1]
core=Path(sys.argv[1]).resolve()/"scoop-v0.6.0.zip"
assert hashlib.sha256(core.read_bytes()).hexdigest()=="77fa70f3133c70a7b17698235130767c3301d072c7ba2deaa2c939014e380875"
with tempfile.TemporaryDirectory(prefix="mirror test ") as td:
    folder=Path(td)
    with zipfile.ZipFile(core) as z:z.extractall(folder)
    scoop=folder/"local"
    (scoop/'apps/scoop').mkdir(parents=True)
    (folder/'Scoop-0.6.0').rename(scoop/'apps/scoop/current')
    (scoop/'shims').mkdir()
    shim=scoop/'shims/scoop.cmd'
    shim.write_text('@exit /b 99\n')
    env={k:v for k,v in os.environ.items() if not k.startswith(('SCOOP','STARTAI_'))}
    env.update(USERPROFILE=td,LOCALAPPDATA=td,HOME=td,APPDATA=td,SCOOP=str(scoop),XDG_CONFIG_HOME=td,PATH=str(shim.parent)+';'+env['PATH'])
    def git(bucket,*args):
        path=scoop/'buckets'/bucket
        path.mkdir(parents=True,exist_ok=True)
        return subprocess.check_output(['git','-C',str(path),*args],env=env).decode().strip()
    urls=dict(main='https://github.com/ScoopInstaller/Main',extras='https://github.com/ScoopInstaller/Extras.git',java='https://private.example.org/Java')
    for k,v in urls.items():
        git(k,'init','-q')
        git(k,'remote','add','origin',v)
    src=(root/'site/start.ps1').read_text(encoding='utf-8-sig').split('$startup = ')[0]
    test=folder/'test.ps1'
    source='https://mirror.nju.edu.cn/git/scoop/'
    def run(action,mode='',answer='y'):
        inject=r'''
$env:STARTAI_MANAGER='scoop'
$env:STARTAI_SOURCE='SOURCE_VALUE'
function Read-Choice($Prompt) { return 'ANSWER_VALUE' }
function Test-ScoopRemote($Url) { if ($Url -notlike 'https://mirror.nju.edu.cn/git/scoop/*.git') { throw 'bad target' } }
INJECT
Invoke-ModuleMirrors
}
'''.replace('SOURCE_VALUE',action).replace('ANSWER_VALUE',answer).replace('INJECT',mode)
        test.write_text(src+inject,encoding='utf-8-sig')
        p=subprocess.run(['powershell.exe','-NoProfile','-File',str(test)],cwd=folder,capture_output=True,env=env,timeout=35)
        text=(p.stdout+p.stderr).decode('utf8',errors='replace')
        if mode:assert p.returncode!=0,text[-800:]
        else:assert p.returncode==0,text[-800:]
    backup=folder/'startAIonetap/scoop-remotes.json'
    def check_original():
        for k,v in urls.items():assert git(k,'remote','get-url','origin')==v
    run(source,answer='n')
    assert not backup.exists()
    run(source,"function Test-ScoopRemote { throw 'unavailable' }")
    check_original()
    assert not backup.exists()
    run(source,r'''$oldSet = (Get-Command Set-ScoopRemote).ScriptBlock
function Set-ScoopRemote($Key,$Url) {
    if ($Key -eq 'extras' -and $Url -like '*nju.edu.cn*') {throw 'simulated failure'}
    & $oldSet $Key $Url
}''')
    check_original()
    run(source)
    assert backup.exists()
    assert git('main','remote','get-url','origin')==source+'main.git'
    assert git('extras','remote','get-url','origin')==source+'extras.git'
    assert git('java','remote','get-url','origin')==urls['java']
    config=folder/'scoop/config.json'
    assert source+'scoop.git' in config.read_text(encoding='utf-8-sig')
    run('restore')
    check_original()
    assert not backup.exists()
    assert source not in config.read_text(encoding='utf-8-sig')
    print("PASS Scoop mirror preview, failure, rollback, switch, custom bucket preservation, restore")
