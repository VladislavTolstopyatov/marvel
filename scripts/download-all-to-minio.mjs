// Скачивает все external-изображения из Wikipedia и загружает их в MinIO.
// После запуска сайт полностью автономен — все картинки в MinIO.
//   node scripts/download-all-to-minio.mjs
import dns from 'node:dns'
dns.setDefaultResultOrder('ipv4first')

const API = 'http://127.0.0.1:8080/api'
const UA = { 'User-Agent': 'MarvelCatalogSeed/1.0 (contact: local script)' }
const sleep = (ms) => new Promise(res => setTimeout(res, ms))

async function main() {
  // логин
  const login = await fetch(API + '/auth/login', {
    method: 'POST', headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ login: 'admin', password: 'admin' })
  }).then(x => x.json())
  const auth = { Authorization: 'Bearer ' + login.token }

  // все external media
  const allMedia = await fetch(API + '/media', { headers: auth }).then(r => r.json())
  const external = allMedia.filter(m => m.bucket === 'external')
  console.log(`внешних изображений для конверсии: ${external.length}`)

  let ok = 0, fail = 0
  for (const media of external) {
    try {
      const r = await fetch(media.objectKey, { headers: UA })
      if (!r.ok) throw new Error('HTTP ' + r.status)
      const buf = Buffer.from(await r.arrayBuffer())
      if (buf.length < 500) throw new Error('too small: ' + buf.length)

      // загружаем в MinIO через API upload
      const form = new FormData()
      const ext = media.objectKey.split('?')[0].match(/\.(jpe?g|png|gif|webp|svg|ogg|oga|wav|mpeg)$/i)?.[1] || 'jpg'
      form.append('file', new Blob([buf], { type: media.mimeType }), 'img-' + media.id + '.' + ext)
      const up = await fetch(API + '/media/upload', {
        method: 'POST', headers: { ...auth, body: undefined, ...{ body: form } },
      })
      // FormData автоматически устанавливает Content-Type
      if (!up.ok) throw new Error('upload HTTP ' + up.status)
      const newMedia = await up.json()

      // обновляем ссылки: заменяем старый external media на новый MinIO media
      const updateRefs = await fetch(API + '/media/' + media.id + '/replace', {
        method: 'POST', headers: { ...auth, 'Content-Type': 'application/json' },
        body: JSON.stringify({ newMediaId: newMedia.id })
      }).catch(() => null)

      // удаляем старую external запись
      await fetch(API + '/media/' + media.id, { method: 'DELETE', headers: auth })

      ok++
      if (ok % 20 === 0) console.log(`  прогресс: ${ok}/${external.length}`)
    } catch (e) {
      fail++
      console.log(`  [-] media ${media.id}: ${e.message}`)
      if (fail > 20) { console.log('слишком много ошибок — прерываем'); break }
    }
    await sleep(300)
  }
  console.log(`\nИТОГ: конвертировано ${ok}, ошибок ${fail}`)
}

main().catch(e => { console.error(e); process.exit(1) })
