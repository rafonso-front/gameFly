import { createHash } from 'node:crypto'
import { createReadStream, createWriteStream } from 'node:fs'
import { mkdir, readFile, rename, rm } from 'node:fs/promises'
import { pipeline } from 'node:stream/promises'
import { join } from 'node:path'

const { godot } = JSON.parse(await readFile(new URL('./config.json', import.meta.url)))
const tag = godot + '-stable'
const dir = join(process.env.RUNNER_TEMP, 'vantaris-download')
await mkdir(dir, {recursive:true})
const headers = {
  Accept: 'application/vnd.github+json',
  'X-GitHub-Api-Version': '2022-11-28',
  'User-Agent': 'Vantaris-iOS-CI'
}
if (process.env.GITHUB_TOKEN) headers.Authorization = 'Bearer '+process.env.GITHUB_TOKEN
const release = await fetch('https://api.github.com/repos/godotengine/godot-builds/releases/tags/'+tag, {headers})
if (!release.ok) {
  const remaining = release.headers.get('x-ratelimit-remaining')
  const reset = release.headers.get('x-ratelimit-reset')
  const retry = release.headers.get('retry-after')
  throw Error('Falha ao consultar a versão do Godot. HTTP '+release.status+
    ' | rate-limit remaining='+remaining+' reset='+reset+' retry-after='+retry+
    ' | '+(await release.text()).slice(0,500))
}
const {assets} = await release.json()
async function valid(file, expected) {
  const hash = createHash('sha256')
  try {
    for await (const chunk of createReadStream(file)) hash.update(chunk)
    return 'sha256:'+hash.digest('hex') === expected
  } catch (e) {
    if (e.code !== 'ENOENT') throw e
    return false
  }
}
for (const suffix of ['macos.universal.zip', 'export_templates.tpz']) {
  const name = 'Godot_v'+tag+'_'+suffix
  const asset = assets.find(a=>a.name===name)
  if (!asset?.digest?.startsWith('sha256:')) throw Error('Sem hash oficial para '+name)
  const path = join(dir,name)
  if (await valid(path,asset.digest)) continue
  console.log('Obtendo',name)
  const res = await fetch(asset.browser_download_url)
  if (!res.ok) throw Error('Falha no download de '+name+' HTTP '+res.status)
  await pipeline(res.body,createWriteStream(path+'.part'))
  if (!await valid(path+'.part',asset.digest)) {
    await rm(path+'.part')
    throw Error('Integridade inválida para '+name)
  }
  await rename(path+'.part',path)
}
