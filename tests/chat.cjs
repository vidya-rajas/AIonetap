'use strict';
const assert = require('node:assert/strict');
const {session,baseURL} = require('../src/chat.cjs');
const endpoint = 'https://sample.example/v1';
for (const bad of ['http://test.example', 'https://a:b@host.example','https://host.example/#foo',
                   'https://host.example/?token=oops','file:///c:/tmp']) assert.throws(()=>baseURL(bad));
async function exercise(inputs, transport) {
  const lines = [];
  await session(endpoint, async (question, hidden) => {
    assert.ok(inputs.length);
    if (question.includes('API Key')) assert.equal(hidden,true);
    return inputs.shift();
  }, msg=>lines.push(msg), transport);
  return lines.join('\n');
}
(async()=>{
  const requests = [];
  const secret = 'fixture-value-only';
  async function fake(url,opts) {
    assert.equal(opts.redirect,'error');
    assert.equal(opts.headers.Authorization, 'Bearer '+secret);
    assert.ok(!url.includes(secret));
    requests.push(url);
    if (url === endpoint+'/models') return Response.json({data:[{id:'abc'},{id:'model-1'}]});
    assert.equal(url,endpoint+'/chat/completions');
    const req = JSON.parse(opts.body);
    assert.equal(req.model,'model-1');
    assert.equal(req.messages.length,1);
    return Response.json({choices:[{message:{content:'ok\x1b[31m '+secret}}]});
  }
  const lines = await exercise(['y',secret,'/model','1','hi','/clear','again','/exit'],fake);
  assert.equal(requests.length,3);
  assert.ok(lines.includes('ok') && !lines.includes(secret) && !lines.includes('\x1b'));
  assert.ok((await exercise(['y',secret],()=>new Response('bad',{status:401}))).includes('401'));
  await exercise(['n'],()=>assert.fail('cancelled'));
  console.log('OK model list, chat, clear, redaction, cancellation, 401');
})().catch(err=>{console.error(err); process.exitCode=1;});
