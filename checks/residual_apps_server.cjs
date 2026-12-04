// Temporary, loopback-only harness for the archived Express application.
const assert = require('node:assert/strict');
const { randomBytes } = require('node:crypto');
const path = require('node:path');
const [archive, sqlitePath, mode] = process.argv.slice(2);
process.env.SQLITE_PATH = sqlitePath;
process.env.JWT_SECRET = process.env.AUDIT_SESSION_KEY;
const source = path.join(archive, 'cult', 'cult_server');
const from = file => require(path.join(source, file));
const app = from('src/app.js');
const db = from('db/database.js');
if (mode === 'prepare') {
  const users = from('db/repositories/users.js');
  const issuer = users.register({
    email: 'issuer@example.invalid', password: randomBytes(24).toString('hex'),
    firstName: 'Fixture', lastName: 'Issuer'
  });
  assert.ok(issuer.id);
  from('db/repositories/invites.js').createInvite({
    code: 'fixture-invite', cellId: 'core', createdBy: issuer.id
  });
}
const server = app.listen(0, '127.0.0.1', () => console.log(server.address().port));
process.on('SIGTERM', () => server.close(() => { db.close(); process.exit(0); }));
