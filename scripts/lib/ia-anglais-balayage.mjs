// @spec INC-286 lot 4 (docs/BACKLOG.md, « Lot J ») ; docs/SPEC-ia.md §18.6 — le balayage TypeScript de la garde de clôture : REPORTE, par l'arbre syntaxique, chaque ancien nom
// de contrat d'un fichier .ts/.tsx (jamais un nom de variable du code français). usage : node ia-anglais-balayage.mjs noms.txt fichier…   (sortie : une ligne par occurrence)
import { readFileSync } from 'node:fs'
import { analyser, lireNoms } from './ia-anglais-ts.mjs'

const args = process.argv.slice(2)
const specifiques = args[0] === '--specifiques'
const [noms, ...fichiers] = specifiques ? args.slice(1) : args
const table = lireNoms(noms)
if (specifiques) table.G = new Map()   // hors du domaine : seuls les noms SPÉCIFIQUES (et les messages) sont des contrats
let total = 0
for (const f of fichiers) {
  const texte = readFileSync(f, 'utf8')
  const lignes = texte.split('\n')
  const { edits } = analyser(f, texte, table)
  for (const e of edits) {
    if (e.commentaire) continue                                   // l'historique en prose n'est pas un contrat
    if (lignes[e.ligne - 1]?.includes('ia-anglais: ancien nom')) continue
    total += 1
    console.log(`${f}\t${e.ligne}\t${e.ancien}\t${e.nouveau}\t${(lignes[e.ligne - 1] ?? '').trim().slice(0, 110)}`)
  }
}
process.exit(0)
