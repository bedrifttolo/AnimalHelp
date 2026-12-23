// Private beta only. Production and developer keys are refused before any network service starts.
import fs from 'node:fs';
import { randomBytes } from 'node:crypto';
import { spawnSync, spawn } from 'node:child_process';
import { gate } from './ad-gate.mjs';
const env=process.env;
if (env.MODE !== 'sandbox') throw Error('This image only supports MODE=sandbox');
for (const name of ['GAME_SERVER_KEY','SESSION_KEY','SESSION_REFRESH_KEY','OFFICE_KEY','CONSOLE_PASSWORD']) {
  if (!env[name] || env[name].length<32 || /default|localonly|changeme/i.test(env[name])) throw Error(`Set a private random ${name} of at least 32 characters`);
}
if (new Set(['SESSION_KEY','SESSION_REFRESH_KEY','OFFICE_KEY','CONSOLE_PASSWORD'].map(k=>env[k])).size!==4) throw Error('Server secrets must be different');
const database=new URL(env.DATABASE_URL || '');
if (!['postgres:','postgresql:'].includes(database.protocol) || !database.password || !database.hostname.endsWith('.neon.tech')) throw Error('A Neon DATABASE_URL is required');
database.hostname=database.hostname.replace('-pooler.','.');
database.searchParams.set('sslmode','verify-full');
database.searchParams.delete('channel_binding');
const port=Number(env.PORT || 7350);
if (!Number.isInteger(port) || port<1024 || port>65535) throw Error('Invalid PORT');
// The game server sits behind the gate that hears from Google about films, on a port nobody outside can reach.
const inner=7360;
const config={
 name:'paw-beta', data_dir:'/nakama/data',
 database:{address:[database.toString().replace(/^postgres(?:ql)?:\/\//,'')],max_open_conns:4,max_idle_conns:1},
 socket:{port:inner,address:'127.0.0.1',server_key:env.GAME_SERVER_KEY,max_request_size_bytes:262144},
 session:{encryption_key:env.SESSION_KEY,refresh_encryption_key:env.SESSION_REFRESH_KEY,token_expiry_sec:3600},
 console:{address:'127.0.0.1',username:'operator',password:env.CONSOLE_PASSWORD,signing_key:randomBytes(32).toString('hex')},
 runtime:{js_entrypoint:'main.js',http_key:env.OFFICE_KEY,env:['MODE=sandbox']},
 social:{apple:{bundle_id:'no.potehavn.harbor'}},
 logger:{level:'WARN'},
};
// Google's key has several lines; hosts and .env files keep it on one, with \n between.
for(const name of ['APPLE_IAP_SECRET','GOOGLE_CLIENT_IDS','GOOGLE_IAP_EMAIL','GOOGLE_IAP_KEY']) if(env[name])config.runtime.env.push(`${name}=${env[name].replace(/\\n/g,'\n')}`);
if(env.APPLE_IAP_SECRET)config.iap={apple:{shared_password:env.APPLE_IAP_SECRET}};
const file='/tmp/paw-sandbox.yml';
fs.writeFileSync(file,JSON.stringify(config),{mode:0o600});
const migrated=spawnSync('nakama',['migrate','up','--config',file],{stdio:'inherit'});
if(migrated.status!==0)process.exit(migrated.status||1);
const server=spawn('nakama',['--config',file],{stdio:'inherit'});
gate({port,inner,office:env.OFFICE_KEY,units:(env.ADMOB_UNITS||'').split(',').filter(Boolean)});
for(const signal of ['SIGTERM','SIGINT'])process.on(signal,()=>server.kill(signal));
server.on('exit',code=>process.exit(code||0));
