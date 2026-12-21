"""Build-time validation, including a sample module added to a temporary clone."""
import sys
import shutil
import tempfile
import json
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
import build
root=build.ROOT
with tempfile.TemporaryDirectory() as work:
    build.ROOT=Path(work)/'project'
    shutil.copytree(root,build.ROOT,ignore=shutil.ignore_patterns('cache','target','.git','__pycache__','*.zip'))
    build.SITE=build.ROOT/'site'
    conf=build.ROOT/'modules.json'
    mods=build.load_modules()
    mods.append(dict(id='demo',title='演示模块',requires=[]))
    conf.write_text(json.dumps(mods),encoding='utf-8')
    path=build.ROOT/'src/modules'
    (path/'demo.ps1').write_text("function Invoke-ModuleDemo { Write-Host 'ok' }\n")
    (path/'demo.sh').write_text("module_demo() { echo ok; }\n")
    build.build()
    for ext in ['sh','ps1']:
        program=(build.SITE/('start.'+ext)).read_text(encoding="utf-8-sig")
        assert f"{len(mods)}  演示模块" in program and '@@' not in program
    cycle=mods+[dict(id="a",title="A",requires=["b"]),dict(id="b",title="B",requires=["a"])]
    duplicate=mods+[dict(id="extra",title="E",guide=dict(rank=10,label="重复"))]
    bad_key=mods+[dict(id="key",title="key",shortcut="T")]
    for invalid in [bad_key,cycle,duplicate,mods+mods,mods+[dict(id='bad',title='X',requires=['missing'])]]:
        conf.write_text(json.dumps(invalid),encoding="utf-8")
        try: build.load_modules()
        except ValueError: pass
        else: raise AssertionError('Expected invalid module')
    examples=build.ROOT/"starters.json"
    rows=json.loads(examples.read_text(encoding="utf8"))
    for wrong in [rows+rows, [dict(rows[0],prompt="bad|prompt")], [dict(rows[0],title="bad\\ntext")]]:
        examples.write_text(json.dumps(wrong),encoding="utf8")
        try: build.starters()
        except ValueError: pass
        else: raise AssertionError("Invalid starter")
print('OK registration, dependencies, cycles, guide positions and starter validation')
