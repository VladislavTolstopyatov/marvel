// Достаёт даты рождения (Wikidata P569) для людей без дат в БД и печатает SQL.
// Запуск: node scripts/fetch-wikidata-dates.mjs
import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const API = 'http://127.0.0.1:8080/api'
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')
const UA = { 'User-Agent': 'MarvelCatalogSeed/1.0 (contact: local script)' }

// slug -> EN статья в Википедии
const EN_TITLES = {
  'son-lux': 'Son Lux', 'alan-taylor': 'Alan Taylor (director)', 'anna-boden': 'Anna Boden',
  'benedict-wong': 'Benedict Wong', 'brian-tyree-henry': 'Brian Tyree Henry',
  'henry-jackman': 'Henry Jackman', 'destin-daniel-cretton': 'Destin Daniel Cretton',
  'jake-schreier': 'Jake Schreier', 'joseph-quinn': 'Joseph Quinn',
  'john-murphy': 'John Murphy (composer)', 'joel-p-west': 'Joel P. West',
  'julius-onah': 'Julius Onah', 'dominique-thorne': 'Dominique Thorne',
  'david-harbour': 'David Harbour', 'danny-ramirez': 'Danny Ramirez',
  'zawe-ashton': 'Zawe Ashton', 'iman-vellani': 'Iman Vellani',
  'kate-shortland': 'Cate Shortland', 'craig-armstrong': 'Craig Armstrong (composer)',
  'christophe-beck': 'Christophe Beck', 'kathryn-newton': 'Kathryn Newton',
  'lashana-lynch': 'Lashana Lynch', 'laura-karpman': 'Laura Karpman',
  'lorne-balfe': 'Lorne Balfe', 'lewis-pullman': 'Lewis Pullman',
  'matt-shakman': 'Matt Shakman', 'nia-dacosta': 'Nia DaCosta',
  'patrick-doyle': 'Patrick Doyle', 'pinar-toprak': 'Pinar Toprak',
  'ryan-fleck': 'Ryan Fleck', 'ralph-ineson': 'Ralph Ineson',
  'xochitl-gomez': 'Xochitl Gomez', 'tyler-bates': 'Tyler Bates (composer)',
  'teyonah-parris': 'Teyonah Parris', 'tenoch-huerta': 'Tenoch Huerta',
  'hannah-john-kamen': 'Hannah John-Kamen', 'shawn-levy': 'Shawn Levy',
  'ebon-moss-bachrach': 'Ebon Moss-Bachrach', 'emma-corrin': 'Emma Corrin',
}

function parseWikidataTime(t) {
  // "+1965-04-04T00:00:00Z" -> "1965-04-04" (учитываем неточность года)
  if (!t) return null
  const m = String(t).match(/^\+(-?\d{4,})-(\d{2})-(\d{2})/)
  if (!m) return null
  return `${m[1]}-${m[2]}-${m[3]}`
}

async function main() {
  const people = await fetch(API + '/people').then(r => r.json())
  const targets = people.filter(p => !p.birthDate)
  console.log('людей без даты рождения: ' + targets.length)

  const titles = targets.map(p => EN_TITLES[p.slug]).filter(Boolean)
  const results = []
  for (let i = 0; i < titles.length; i += 40) {
    const chunk = titles.slice(i, i + 40)
    const url = 'https://www.wikidata.org/w/api.php?action=wbgetentities&format=json'
      + '&sites=enwiki&props=claims|labels&languages=en'
      + '&titles=' + encodeURIComponent(chunk.join('|'))
    try {
      const r = await fetch(url, { headers: UA })
      const j = await r.json()
      for (const e of Object.values(j?.entities || {})) {
        const birth = parseWikidataTime(e.claims?.P569?.[0]?.mainsnak?.datavalue?.value?.time)
        const death = parseWikidataTime(e.claims?.P570?.[0]?.mainsnak?.datavalue?.value?.time)
        // P18 — изображение из Commons
        const p18 = e.claims?.P18?.[0]?.mainsnak?.datavalue?.value
        const imageUrl = p18
          ? 'https://commons.wikimedia.org/wiki/Special:FilePath/' + encodeURIComponent(p18) + '?width=800'
          : null
        if (birth || death || imageUrl) results.push({ label: e.labels?.en?.value, birth, death, imageUrl })
      }
    } catch (e) {
      console.log('ERR: ' + e.message)
    }
    await new Promise(res => setTimeout(res, 300))
  }

  // сопоставляем результат со slug по EN имени
  const L = []
  L.push(`-- даты рождения из Wikidata (P569/P570)`)
  for (const p of targets) {
    const en = EN_TITLES[p.slug]
    // ищем по первому слову имени (фамилии) в label
    const key = en.split(' ').pop().toLowerCase()
    const match = results.find(r => (r.birth || r.death) && (r.label || '').toLowerCase().includes(key))
    if (match) {
      const birth = match.birth ? q(match.birth) : 'null'
      const death = match.death ? q(match.death) : 'null'
      L.push(`update people set birth_date = ${birth}, death_date = ${death} where slug = ${q(p.slug)} and birth_date is null;`)
      console.log(`${p.slug}: ${match.birth || '-'} / ${match.death || '-'}`)
    } else {
      console.log(`${p.slug}: НЕ НАЙДЕНО`)
    }
  }

  function q(s) { return "'" + String(s).replace(/'/g, "''") + "'" }
  fs.writeFileSync(path.join(root, 'scripts/v11-birthdates.sql'), L.join('\n') + '\n', 'utf8')
  console.log('SQL: scripts/v11-birthdates.sql')
}

main().catch(e => { console.error(e); process.exit(1) })
