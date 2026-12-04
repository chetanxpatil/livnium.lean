// Replay the mail UI's compose helpers on synthetic messages, without network access.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const { webcrypto } = require('node:crypto');

const source = fs.readFileSync(path.join(process.argv[2], 'lets_clean_it/livnium/apps/mail/app.js'), 'utf8');
function segment(first, after) {
  const start = source.indexOf(first);
  const end = source.indexOf(after, start + first.length);
  assert(start >= 0 && end > start);
  return source.slice(start, end);
}
const api = { btoa, atob, TextEncoder, TextDecoder, Uint8Array, crypto: webcrypto,
              state: {}, formatFullDate: () => 'fixture date' };
api.openCompose = options => { api.draft = options; };
vm.createContext(api);
vm.runInContext(segment('  function bytesToBase64(', '  async function sendMessage(') +
                segment('  function replyToSelected()', '  function selectLabel('), api);

(async () => {
  const reply = { fromEmail: 'person@example.invalid', fromName: 'Ana',
                  body: 'one\ntwo', subject: 'Meeting', date: 0 };
  let previous;
  for (const threadId of ['thread-A', 'thread-B']) {
    api.state.selectedMessage = { ...reply, threadId };
    api.replyToSelected();
    assert.equal(api.draft.subject, 'Re: Meeting');
    assert.equal(api.draft.body, '\n\nOn fixture date, Ana wrote:\n> one\n> two');
    const mime = await api.buildMimeMessage({ ...api.draft, from:'team@example.invalid', files:[] });
    assert(!/^(?:In-Reply-To|References):/im.test(mime));
    if (previous !== undefined) assert.equal(mime, previous);
    previous = mime;
  }
  api.state.selectedMessage = { ...reply, subject:'rE: Meeting' };
  api.replyToSelected();
  assert.equal(api.draft.subject, 'rE: Meeting');
  const bytes = new Uint8Array(256).map((_,i) => i);
  const file = { name: 'sample.bin', type: 'application/octet-stream', arrayBuffer: async () => bytes.buffer };
  const mime = await api.buildMimeMessage({ ...api.draft, from:'team@example.invalid', files:[file] });
  const part = mime.match(/filename="sample.bin"\r\n\r\n([\s\S]*?)\r\n--/)[1];
  assert.deepEqual(Buffer.from(part, 'base64'), Buffer.from(bytes));
  assert.equal(Buffer.from(api.mimeToBase64Url(mime),'base64url').toString('utf8'), mime);
  const requestBody = segment('const mime = await buildMimeMessage(message);', 'closeCompose();');
  assert(/body:\s*JSON\.stringify\(\{ raw: mimeToBase64Url\(mime\) \}\)/.test(requestBody));
  console.log('Mail: equal synthetic content on thread-A/thread-B produced byte-identical plain MIME, existing rE: preserved, 256 attachment bytes plus MIME envelope round-tripped.');
})().catch(error => { console.error(error); process.exitCode = 1; });
