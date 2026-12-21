'use strict';
const readline = require('node:readline');
const {Writable} = require('node:stream');
const clean = s => String(s).replace(/[\x00-\x09\x0b-\x1f\x7f-\x9f\u202a-\u202e\u2066-\u2069]/g, '');
function baseURL(value) {
  if (!/^https:\/\/[a-z0-9.-]+\.[a-z]{2,63}(:[0-9]{1,5})?(\/[a-z0-9._~/-]*)?$/i.test(value)) throw Error();
  const u = new URL(value);
  if (u.port === '0' || u.username || u.password) throw Error();
  return u.href.replace(/\/+$/, '');
}

function connection(base, key, transport = fetch) {
  const url = baseURL(base);
  return async (path, body) => {
    try {
      const res = await transport(url + path, {
        method: body ? 'POST' : 'GET', redirect: 'error',
        headers: {'Authorization': 'Bearer ' + key, 'Content-Type': 'application/json'},
        body: body ? JSON.stringify(body) : undefined,
        signal: AbortSignal.timeout(body ? 90000 : 15000)
      });
      if (!res.ok) {
        const hint = {401:'请核对密钥',402:'请检查余额',403:'请检查授权',404:'请核对接口路径或模型',429:'请求过于频繁或配额不足'};
        throw new Error('HTTP ' + res.status + ' · ' + (hint[res.status] || '服务商未接受请求'));
      }
      let size = 0;
      const chunks = [];
      for await (const chunk of res.body) {
        size += chunk.length;
        if (size > 4194304) throw Error();
        chunks.push(chunk);
      }
      return JSON.parse(Buffer.concat(chunks).toString('utf8'));
    } catch (err) {
      throw Error(/^HTTP \d{3} · /.test(err.message) ? err.message : '连接失败、超时、发生重定向或返回格式异常。');
    }
  };
}

async function session(base, ask, write, transport) {
  const endpoint = baseURL(base);
  write('服务商将收到密钥和对话内容，发送消息可能产生费用。');
  write('请核对 API 地址  ' + endpoint);
  if ((await ask('信任此地址并连接？[y/N] ')).trim().toLowerCase() !== 'y') return;
  const key = (await ask('API Key（输入隐藏，仅本次使用） ', true)).trim();
  if (!key || !/^[!-~]+$/.test(key)) return;
  const request = connection(endpoint, key, transport);
  const display = value => write(clean(value).split(key).join('[已隐藏]'));
  let ids = [];
  try {
    const result = await request('/models');
    ids = [...new Set(result.data.map(m => m.id).filter(id =>
      typeof id === 'string' && /^[a-z0-9._:/+-]{1,200}$/i.test(id)))].sort();
    display('已连接，接口返回 ' + ids.length + ' 个模型。可用权限以实际请求为准。');
  } catch (e) {
    display(e.message.startsWith('HTTP ') ? e.message : '无法读取模型列表。');
    if (/^HTTP (401|403) /.test(e.message)) return;
    display('若服务商未提供模型目录，可直接输入模型 ID。');
  }
  let selected = '', pool = ids;
  while (!selected) {
    pool.slice(0,12).forEach((id,i) => display('  '+ (i+1) +'  '+id));
    const choice = (await ask('选编号、输入完整模型 ID 或 /查找词，回车退出 > ')).trim();
    if (!choice) return;
    if (choice.startsWith('/')) {
      pool = ids.filter(id => id.toLowerCase().includes(choice.slice(1).toLowerCase()));
    } else if (/^\d+$/.test(choice)) selected = pool[Number(choice)-1] || '';
    else if (/^[a-z0-9._:/+-]{1,200}$/i.test(choice)) selected = choice;
  }
  display('使用 ' + selected + ' · /clear 清除上下文 · /exit 返回菜单');
  let history = [];
  for (;;) {
    const prompt = (await ask('你 > ')).trim();
    if (!prompt || prompt === '/exit') return;
    if (prompt === '/clear') { history = []; continue; }
    if (prompt.includes(key)) { write('消息含本次密钥，已取消发送。'); continue; }
    const messages = [...history.slice(-12), {role:'user',content:prompt}];
    try {
      const data = await request('/chat/completions', {model:selected, messages, stream:false});
      const answer = data.choices?.[0]?.message?.content;
      if (typeof answer !== 'string' || !answer.trim()) { write('未收到文本回复，请确认接口兼容性。'); continue; }
      const safe = clean(answer).split(key).join('[已隐藏]');
      display('AI > ' + safe);
      history = [...messages,{role:'assistant',content:safe}];
    } catch (e) { display(e.message); }
  }
}

async function main() {
  const {stdin, stdout} = process;
  if (!stdin.isTTY || !stdout.isTTY) { console.error('请在交互终端中使用云端对话。'); return; }
  let secret = false;
  const output = new Writable({write(data, _, done) {
    if (!secret) stdout.write(data);
    done();
  }});
  const rl = readline.createInterface({input:stdin, output, terminal:true, historySize:0});
  rl.once('SIGINT', () => { rl.close(); process.exit(0); });
  const ask = (q, hide=false) => new Promise(resolve => {
    secret = hide;
    if (hide) stdout.write(q);
    rl.question(hide ? '' : q, s => {
      if (hide) stdout.write('\n');
      secret = false;
      resolve(s);
    });
  });
  try { await session(process.argv[2],ask,s=>console.log(s)); }
  finally { rl.close(); }
}
if (require.main === module) main().catch(() => { console.error('连接中止，请检查地址或终端。'); process.exitCode=1; });
module.exports = {baseURL,session};
