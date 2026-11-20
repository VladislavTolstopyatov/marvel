// Конвертация external изображений в MinIO:
// скачивание через curl subprocess (IPv4, надёжно), загрузка через API (FormData).
//   node scripts/convert-all.mjs
import { execSync } from 'node:child_process'
import fs from 'node:fs'
import path from 'node:path'
import os from 'node:os'

const API = 'http://127.0.0.1:8080/api'
const UA = 'Mozilla/5.0 (compatible; MarvelCatalogBot)'
const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'marvel-conv-'))
const sleep = (ms) => new Promise(res => setTimeout(res, ms))

function curlDownload(url, file) {
  try {
    execSync(`curl -sL --max-time 30 -A "MarvelCatalogBot" -o "${file}" "${url}"`, { encoding: 'utf8', timeout: 35000 })
    const stat = fs.statSync(file)
    if (stat.size < 500) throw new Error('too small')
    return stat.size
  } catch (e) {
    throw new Error(`curl download failed: ${e.message?.slice(0, 60) || 'file missing'}`)
  }
}

function q(s) { return "'" + String(s).replace(/'/g, "''") + "'" }

async function main() {
  const login = await fetch(API + '/auth/login', {
    method: 'POST', headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ login: 'admin', password: 'admin' })
  }).then(x => x.json())
  const auth = { Authorization: `Bearer ${login.token}` }
  console.log('logged in as', login.login, login.role)

  const all = await fetch(API + '/media', { headers: auth }).then(r => r.json())
  const external = all.filter(m => m.bucket === 'external')
  console.log(`external для конверсии: ${external.length}`)

  let ok = 0, fail = 0
  for (const media of external) {
    const tmpFile = path.join(tmp, `media-${media.id}`)
    try {
      // скачать через curl (IPv4, надёжно)
      curlDownload(media.objectKey, tmpFile)

      // загрузить в MinIO через API upload
      const form = new FormData()
      const mime = media.mimeType || 'image/jpeg'
      form.append('file', new Blob([fs.readFileSync(tmpFile)], { type: mime }), `img-${media.id}${path.extname(media.objectKey.split('?')[0]) || '.jpg'}`)
      const up = await fetch(API + '/media/upload', { method: 'POST', headers: auth, body: form })
      if (!up.ok) throw new Error(`upload HTTP ${up.status}`)
      const newMedia = await up.json()

      // обновить ссылки через psql
      const tables = ['movie_images', 'character_images', 'person_images', 'soundtracks', 'tracks']
      const cols = ['media_object_id', 'media_object_id', 'media_object_id', 'cover_media_id', 'audio_media_id']
      for (let i = 0; i < tables.length; i++) {
        try {
          execSync(`docker exec marvel-db-1 psql -U marvel -d marvel -c "update ${tables[i]} set ${cols[i]} = ${newMedia.id} where ${cols[i]} = ${media.id}"`, { encoding: 'utf8', timeout: 5000 })
        } catch { /* таблица может не существовать */ }
      }
      execSync(`docker exec marvel-db-1 psql -U marvel -d marvel -c "delete from media_objects where id = ${media.id}"`, { encoding: 'utf8', timeout: 5000 })

      fs.unlinkSync(tmpFile)
      ok++
      if (ok % 15 === 0) console.log(`  прогресс: ${ok}/${external.length}`)
    } catch (e) {
      fail++
      console.log(`  [-] media ${media.id}: ${e.message}`)
      try { fs.unlinkSync(tmpFile) } catch {}
      if (fail > 30) { console.log('прерываем'); break }
    }
    await sleep(300)
  }
  console.log(`\nИТОГ: конвертировано ${ok}, ошибок ${fail}`)
  try { fs.rmSync(tmp, { recursive: true }) } catch {}
}

main().catch(e => { console.error(e); process.exit(1) })
