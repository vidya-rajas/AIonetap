"""Browser regression test. Requires Playwright and Chrome on Windows."""
import os
import shutil
import subprocess
import tempfile
from pathlib import Path
from playwright.sync_api import sync_playwright

project = Path(__file__).resolve().parents[1]
if os.name != "nt":
    raise SystemExit("Windows-only launch test")
cwd = Path(os.environ["SystemRoot"]) / "System32"
with tempfile.TemporaryDirectory() as temp, sync_playwright() as engine:
    browser = engine.chromium.launch(channel="chrome", headless=True)
    page = browser.new_page(viewport={"width":370, "height":810})
    page.add_init_script("""Object.defineProperty(navigator, 'clipboard', {
        value: {writeText: async text => {window.copied=text;}}
    });""")
    fixture = Path(temp) / "AI 测试 & O'Neil"
    shutil.copytree(project / "site", fixture / "site")
    shutil.copy(project / "start.cmd", fixture / "start.cmd")
    for folder in (project, fixture):
        page.goto((folder / "site" / "index.html").as_uri())
        assert page.evaluate("document.documentElement.scrollWidth <= innerWidth")
        download = page.locator("a.button")
        assert download.get_attribute("download") == "startAIonetap.exe"
        assert page.get_by_text("点下载好的文件").count() == 1
        assert page.get_by_text("先装 Python", exact=False).count() == 1
        details = page.locator("details")
        details.locator("summary").click()
        for route in ("", "local", "code", "cloud"):
            page.locator('[data-route="' + ("/"+route if route else "") + '"]').click()
            page.locator("#win").click()
            page.locator("#copy").click()
            cmd = page.evaluate("window.copied")
            assert cmd == page.locator("#command").text_content()
            assert "file://" not in cmd and "start.cmd" in cmd
            assert page.locator("#source").get_attribute("href") == "./start.ps1"
            if folder == project or not route:
                result = subprocess.run(["powershell.exe","-NoProfile","-Command",cmd],
                                        cwd=cwd, input=b"0\n", capture_output=True,
                                        env=dict(os.environ, STARTAI_PREVIEW="1"), timeout=15)
                expected = {"": b"startAIonetap", "local": b"Qwen3", "code": b"Codex CLI", "cloud": b"Chat Completions"}
                assert result.returncode == 0 and expected[route] in result.stdout, result
            page.locator("#sh").click()
            shell = page.locator("#command").text_content()
            assert "file://" not in shell and "start.sh" in shell and "bash " in shell
    browser.close()
print("OK local file, System32, paths with spaces and quotes, menu and direct routes")
