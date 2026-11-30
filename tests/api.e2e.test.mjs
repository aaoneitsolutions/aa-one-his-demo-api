import test from 'node:test';
import assert from 'node:assert/strict';
import { randomUUID } from 'node:crypto';

const required=['API_E2E_BASE_URL','API_E2E_FACILITY_CODE','API_E2E_FACILITY_ID','API_E2E_USERNAME','API_E2E_PASSWORD'];
const enabled=process.env.RUN_API_E2E==='1'&&required.every(name=>process.env[name]);
const e2e=enabled?test:test.skip;
const base=(process.env.API_E2E_BASE_URL??'').replace(/\/$/,'');

e2e('unauthenticated and cross-facility API requests are denied',async()=>{
  const facility=process.env.API_E2E_FACILITY_ID;
  const unauthenticated=await fetch(`${base}/facilities/${facility}`);
  assert.ok([401,403].includes(unauthenticated.status));
  const login=await fetch(`${base}/auth/login`,{method:'POST',headers:{'content-type':'application/json','x-correlation-id':randomUUID()},body:JSON.stringify({facilityCode:process.env.API_E2E_FACILITY_CODE,username:process.env.API_E2E_USERNAME,password:process.env.API_E2E_PASSWORD})});
  assert.ok([200,201].includes(login.status));const session=await login.json();assert.ok(session.accessToken);
  const headers={authorization:`Bearer ${session.accessToken}`};
  const own=await fetch(`${base}/facilities/${facility}`,{headers});assert.equal(own.status,200);
  const cross=await fetch(`${base}/facilities/${randomUUID()}`,{headers});assert.ok([400,403,404].includes(cross.status));
  const logout=await fetch(`${base}/auth/logout`,{method:'POST',headers:{...headers,'x-correlation-id':randomUUID()}});assert.ok([200,201].includes(logout.status));
  const revoked=await fetch(`${base}/facilities/${facility}`,{headers});assert.ok([401,403].includes(revoked.status));
});

e2e('patient registration replays the same idempotent response',async()=>{
  const login=await fetch(`${base}/auth/login`,{method:'POST',headers:{'content-type':'application/json'},body:JSON.stringify({facilityCode:process.env.API_E2E_FACILITY_CODE,username:process.env.API_E2E_USERNAME,password:process.env.API_E2E_PASSWORD})});
  assert.ok([200,201].includes(login.status));const session=await login.json();const key=randomUUID();
  const headers={'content-type':'application/json',authorization:`Bearer ${session.accessToken}`,'idempotency-key':key};
  const body=JSON.stringify({familyName:'Synthetic E2E',givenName:`Patient ${key.slice(0,8)}`});
  const first=await fetch(`${base}/facilities/${process.env.API_E2E_FACILITY_ID}/patients`,{method:'POST',headers,body});assert.ok([200,201].includes(first.status));const original=await first.json();
  const replay=await fetch(`${base}/facilities/${process.env.API_E2E_FACILITY_ID}/patients`,{method:'POST',headers,body});assert.ok([200,201].includes(replay.status));const repeated=await replay.json();assert.equal(repeated.id,original.id);
  await fetch(`${base}/auth/logout`,{method:'POST',headers:{authorization:`Bearer ${session.accessToken}`}});
});
