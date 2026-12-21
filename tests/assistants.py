"""Windows x64 offline test. Supply an archive directory and optional tool IDs."""
from pathlib import Path
import os, sys, tempfile, subprocess, json
root=Path(__file__).resolve().parents[1]
exe=root/'site/startAIonetap.exe'
cache=Path(sys.argv[1]).resolve()
agents=json.loads((root/'assistants.json').read_text(encoding='utf8'))
rows=json.loads((root/'tools.lock.json').read_text(encoding='utf8'))
with tempfile.TemporaryDirectory(prefix='assistant 测试 ') as temp:
    home=Path(temp)
    env={k:v for k,v in os.environ.items() if not k.startswith(('STARTAI_','SCOOP','DSH_','OMP_','PI_'))}
    env.update(STARTAI_OFFLINE='1',STARTAI_CACHE=str(cache),USERPROFILE=temp,HOME=temp,
        LOCALAPPDATA=temp,APPDATA=temp,XDG_CONFIG_HOME=temp,PATH=r'C:\Windows\System32;C:\Windows\System32\WindowsPowerShell\v1.0;C:\Windows',
        PSModulePath=r'C:\Windows\System32\WindowsPowerShell\v1.0\Modules')
    def run(job,keys,preview=False):
        p=subprocess.run([str(exe)]+(['--preview'] if preview else [])+['--run',job],
                         input=keys.encode(),env=env,cwd=home,timeout=90,capture_output=True)
        out=(p.stdout+p.stderr).decode('utf8',errors='replace')
        assert not p.returncode and '正在下载' not in out,out[-800:]
        return out
    for index,a in enumerate(agents,1):
        cmd=a['cmd']
        out=run('code',str(index)+'\n',True)
        assert a['title'] in out and a['summary'] in out and a['note'] in out,out[-400:]
    assert not (home/'startAIonetap').exists()
    for cmd in sys.argv[2:] or ['pi','omp','dsh']:
        row=next(a for a in rows if a['tool']==cmd and a['platform']=='win-x64')
        version=row['version'].lstrip('v').replace('rc','-rc.')
        idx=next(i for i,a in enumerate(agents,1) if a['cmd']==cmd)
        choose=str(idx)+'\n'
        scoop_choice=str(idx+2)+'\n'
        out=run('code',choose+'y\nn\n')
        assert '已校验并安装' in out and version in out and '工作目录' in out,out[-780:]
        assert '复用' in run('code',choose+'n\n')
        assert '组件已移除' in run('manage','1\nREMOVE\n')
        out=run('scoop',scoop_choice+'y\n')
        assert '已就绪' in out,out[-800:]
        out=run('code',choose+'n\n')
        assert '复用' in out and 'startai-'+cmd in out and version in out,out[-700:]
        assert '包已移除' in run('scoop',scoop_choice+'REMOVE\n')
        print('PASS',cmd,version,'standalone and Scoop install, version, reuse and uninstall',flush=True)
