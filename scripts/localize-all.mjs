// Локализует все external-изображения: скачивает их и сохраняет в MinIO.
//   node scripts/localize-all.mjs
const API = 'http://127.0.0.1:8080/api'

async function main() {
  const login = await fetch(API + '/auth/login', {
    method: 'POST', headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ login: 'admin', password: 'admin' })
  }).then(x => x.json())
  const auth = { Authorization: 'Bearer ' + login.token }

  const all = await fetch(API + '/media', { headers: auth }).then(r => r.json())
  const external = all.filter(m => m.bucket === 'external')
  console.log(`external для локализации: ${external.length}`)

  let ok = 0, fail = 0
  for (const m of external) {
    try {
      const r = await fetch(`${API}/media/${m.id}/localize`, {
        method: 'POST', headers: auth
      })
      if (!r.ok) throw new Error('HTTP ' + r.status + ' ' + (await r.text()).slice(0, 80))
      ok++
      if (ok % 20 === 0) console.log(`  ${ok}/${external.length}`)
    } catch (e) {
      fail++
      console.log(`  [-] media ${m.id} (${m.objectKey?.slice(0, 60)}): ${e.message}`)
      if (fail > 30) { console.log('прерываем'); break }
    }
    await new Promise(res => setTimeout(res, 200))
  }
  console.log(`\nИТОГ: локализовано ${ok}, ошибок ${fail}`)
}

main().catch(e => { console.error(e); process.exit(1) })
