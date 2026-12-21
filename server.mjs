/** Bind only to loopback. Put behind an HTTPS reverse proxy for public use. */
import { createServer } from 'node:http';
import { existsSync, readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { resolve } from 'node:path';

const read = file => readFileSync(new URL('./site/' + file, import.meta.url), 'utf8').replace(/^\uFEFF/, '');
const binary = new URL('./site/startAIonetap.exe', import.meta.url);
const desktop = existsSync(binary) ? readFileSync(binary) : null;
const win = read('start.ps1');
const sh = read('start.sh');
const home = read('index.html');
const routes = new Set(JSON.parse(read('routes.json')));
function moduleScript(id, windows) {
  return windows
    ? win.replace('$startup = $env:STARTAI_RUN # route by id', "$startup = '" + id + "'")
    : sh.replace('startup=$STARTAI_RUN # route by id', 'startup=' + id);
}

export const server = createServer((req, res) => {
  const agent = req.headers['user-agent'] || '';
  const route = req.url.split('?')[0];
  const headers = {
    'Content-Type': 'text/plain; charset=utf-8',
    'Cache-Control': 'no-store',
    'X-Content-Type-Options': 'nosniff',
    'Vary': 'User-Agent'
  };
  if (!['GET', 'HEAD'].includes(req.method)) {
    res.writeHead(405, { ...headers, Allow: 'GET, HEAD' }).end();
    return;
  }
  let body;
  switch (route) {
    case '/startAIonetap.exe':
      if (!desktop) { res.writeHead(404, headers).end(); return; }
      headers['Content-Type'] = 'application/octet-stream';
      headers['Content-Length'] = desktop.length;
      headers['Content-Disposition'] = 'attachment; filename="startAIonetap.exe"';
      body = desktop;
      break;
    case '/':
      if (/powershell/i.test(agent)) body = win;
      else if (/^(curl|wget)\//i.test(agent)) body = sh;
      else {
        headers['Content-Type'] = 'text/html; charset=utf-8';
        body = home;
      }
      break;
    case '/win': case '/start.ps1': body = win; break;
    case '/sh': case '/start.sh': body = sh; break;
    default: {
      const match = route.match(/^\/(?:((?:win|sh))\/)?([a-z][a-z0-9]*)$/);
      if (!match || !routes.has(match[2])) {
        res.writeHead(404, headers).end('Not found\n'); return;
      }
      const windows = match[1] ? match[1] === 'win' : /powershell/i.test(agent);
      body = moduleScript(match[2], windows);
    }
  }
  res.writeHead(200, headers).end(body);
});

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  server.listen(Number(process.env.PORT ?? 8787), '127.0.0.1', () => {
    console.log('http://127.0.0.1:' + server.address().port);
  });
}
