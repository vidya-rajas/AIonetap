"""Windows offline regression. No browser, account, model download or real project needed."""
import json, os, subprocess, tempfile
from pathlib import Path
root = Path(__file__).resolve().parents[1]
exe = root / "site/startAIonetap.exe"
with tempfile.TemporaryDirectory(prefix="startAI test ") as temp:
    home = Path(temp)
    system = Path(os.environ["SystemRoot"]) / "System32"
    env = {k:v for k,v in os.environ.items() if not k.startswith("STARTAI_")}
    env.update(HOME=temp, USERPROFILE=temp, APPDATA=temp, LOCALAPPDATA=temp,
               STARTAI_CACHE=temp, STARTAI_OFFLINE="1", PATH=os.pathsep.join(map(str,(
                   home,system,system/"WindowsPowerShell/v1.0"))))
    def run(job, keys="", preview=False, ok=True, **kwargs):
        p=subprocess.run([str(exe)]+(["--preview"] if preview else [])+["--run",job],
                         env={**env,**kwargs},cwd=system,input=keys.encode(),capture_output=True,timeout=20)
        text=(p.stdout+p.stderr).decode("utf8",errors="replace")
        assert (p.returncode==0)==ok and "正在下载" not in text,text[-800:]
        return text
    for i,s in enumerate(json.loads((root/"starters.json").read_text(encoding="utf8")),1):
        text=run("ideas",str(i)+"\n",True)
        assert s["prompt"] in text and s["followup"] in text
    assert "帮我问第一句" in run("quick","1\n",True)
    text=run("ideas","1\n",ok=False)
    assert "离线目录缺少" in text and "Qwen3" in text and "[y/N]" not in text,text
    assert not (home/"startAIonetap").exists()
    for name in ["llama-b13559-bin-win-cpu-x64.zip","Qwen3-0.6B-Q8_0.gguf"]:
        (home/name).write_text("fixture")
    text=run("local","n\n")
    assert "还需下载约 0 MB" in text and not (home/"startAIonetap").exists()
    text=run("local","y\n",ok=False)
    assert "校验失败" in text and not list((home/"startAIonetap/tools").iterdir())
    # Mock an already installed assistant and record only its working directory.
    (home/"codex.cmd").write_text('@echo off\nif "%1"=="--version" exit /b 0\ncd > "%LOCALAPPDATA%\\project.txt"\n')
    picked=home/"project.txt"
    run("code","1\n3\ny\n",ok=False)
    assert not picked.exists()
    run("code","1\n1\nn\n")
    assert not (home/"startAIonetap/projects").exists()
    run("code","1\n1\ny\n")
    assert Path(picked.read_text().strip()).parent==home/"startAIonetap/projects"
    folder=home/"Existing project"
    folder.mkdir()
    run("code",'1\n2\n"'+str(folder)+'"\ny\n')
    assert Path(picked.read_text().strip())==folder
print("PASS starter prompts, missing cache, cancellation, hash failure, System32 rejection, practice and existing project")
