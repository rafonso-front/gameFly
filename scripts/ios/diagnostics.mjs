import { createInterface } from 'node:readline'

// Consumir o fluxo inteiro, mesmo após atingir o limite de mensagens.
// A chave privada já foi retirada do ambiente antes da chamada ao Xcode.
const ids = ['ASC_KEY_ID', 'ASC_ISSUER_ID', 'APPLE_TEAM_ID']
  .map(name => process.env[name]).filter(Boolean)
const messages = new Set()
const issue = /\b(?:error\b|failed\b|failure\b|unable to|could not|no profiles|no signing certificate|requires a provisioning profile|conflicting provisioning|provisioning profile|authentication failed|permission denied|ITMS-\d+|errSec\w+|undefined symbols|duplicate symbol|invalid bundle)/i
const sensitive = /(?:-authenticationKey|PRIVATE KEY|\.p8\b|authorization\s*[:=]|bearer\s|password\s*[:=]|token\s*[:=]|ASC_PRIVATE_KEY)/i

for await (const line of createInterface({ input: process.stdin, crlfDelay: Infinity })) {
  if (messages.size >= 24 || !issue.test(line) || sensitive.test(line)) continue
  let text = line.replace(/\x1b\[[0-9;]*m/g, '').replace(/[\x00-\x1f\x7f]/g, ' ').trim()
  for (const id of ids) text = text.replaceAll(id, '[oculto]')
  text = text
    .replace(/https?:\/\/\S+/gi, '[URL]')
    .replace(/[\w.+-]+@[\w.-]+/g, '[email]')
    .replace(/\b[\da-f]{8}-(?:[\da-f]{4}-){3}[\da-f]{12}\b/gi, '[UUID]')
    .replace(/[A-Za-z0-9_+/=-]{40,}/g, '[oculto]')
    .replace(/::/g, ': ')
    .slice(0, 800)
  messages.add(text)
}

for (const message of messages) console.log('[Xcode]', message)
