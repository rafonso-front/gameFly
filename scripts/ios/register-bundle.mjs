import { sign } from 'node:crypto'
import { readFileSync } from 'node:fs'

const { bundle, target } = JSON.parse(readFileSync(new URL('./config.json', import.meta.url)))
const { ASC_KEY_ID: kid, ASC_ISSUER_ID: iss, ASC_PRIVATE_KEY: key } = process.env
delete process.env.ASC_PRIVATE_KEY
if (!kid || !iss || !key) throw Error('Verifique os três secrets ASC.')
const encode = value => Buffer.from(JSON.stringify(value)).toString('base64url')
const iat = Math.floor(Date.now()/1000)
const header = encode({ kid, alg:'ES256', typ:'JWT' })
const claims = encode({ iss, iat, exp:iat+300, aud:'appstoreconnect-v1' })
const message = header+'.'+claims
let signature
try {
  signature = sign('sha256', Buffer.from(message), {
    key, dsaEncoding:'ieee-p1363'
  }).toString('base64url')
} catch {
  throw Error('Chave .p8 inválida. Confira cabeçalho, linhas e rodapé.')
}

async function request(path, data) {
  const res = await fetch('https://api.appstoreconnect.apple.com/v1/bundleIds'+path, {
    method: data ? 'POST' : 'GET', signal: AbortSignal.timeout(30000), redirect: 'error',
    headers: { Authorization:'Bearer '+message+'.'+signature, 'Content-Type':'application/json' },
    body: data && JSON.stringify({ data })
  })
  if (!res.ok && !(data && res.status === 409))
    throw Error('App Store Connect HTTP '+res.status+'. Confira a chave de equipe e o acesso a Identifiers.')
  return res.ok ? (await res.json()).data : null
}

async function lookup() {
  const items = await request('?'+new URLSearchParams({'filter[identifier]':bundle}))
  const existing = items.find(item => item.attributes.identifier === bundle)
  if (existing?.attributes.platform === 'MAC_OS') throw Error('Bundle ID exclusivo para macOS.')
  return existing
}

if (await lookup()) {
  console.log('Já registrado para iOS:', bundle)
} else {
  const created = await request('', { type:'bundleIds', attributes:{
    name:target, platform:'IOS', identifier:bundle
  } })
  if (!created && !await lookup()) throw Error('Bundle ID indisponível. Confira a equipe da Apple.')
  console.log('Identificador confirmado:',bundle)
}
