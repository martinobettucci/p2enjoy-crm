// @spec INC-286 lot 4 (docs/BACKLOG.md, « Lot J ») ; docs/SPEC-ia.md §18.6 — l'ANALYSE par arbre syntaxique des noms de contrat de l'assistant IA dans un fichier
// TypeScript/TSX : propriétés (accès, signatures, littéraux d'objet, motifs de déstructuration), littéraux de chaîne entiers, gabarits, clés citées entre « » dans
// une consigne, chemins de route. Les variables, paramètres, fonctions et types du code français (règle 9) ne sont JAMAIS des noms de contrat.
// Partagé par la garde de clôture (`scripts/verify-ia-anglais.sh`, qui REPORTE) et par l'outil de conversion du lot (qui APPLIQUE).
import { createRequire } from 'node:module'
import { readFileSync } from 'node:fs'

const require = createRequire(new URL('../../package.json', import.meta.url))
const ts = require('typescript')

export function lireNoms(chemin) {
  const rows = readFileSync(chemin, 'utf8').split('\n').filter((l) => l.trim() && !l.startsWith('#')).map((l) => l.split('\t'))
  const S = new Map(), G = new Map(), M = new Map()
  for (const [c, a, b] of rows) (c === 'S' ? S : c === 'G' ? G : M).set(a, b)
  return { S, G, M }
}

const ROUTES = [['etat', 'status'], ['revue', 'review'], ['pastilles', 'labels'], ['evaluer', 'evaluate']]
const MODES = { valide: 'valid', incoherente: 'inconsistent', invalide: 'invalid', panne: 'outage', pastilles_lentes: 'labels_slow', catalogue: 'catalog', champ_commun: 'common_field', inbox_lent: 'inbox_slow', inbox_invalide: 'inbox_invalid', pastilles: 'labels', cle_refusee: 'key_rejected', delai_depasse: 'timeout', reponse_invalide: 'invalid_response', serveur_injoignable: 'server_unreachable' }

export function analyser(chemin, texte, { S, G, M }, options = {}) {
  const proprietes = options.proprietes !== false      // faux : seules les CHAÎNES sont lues (les propriétés suivent le compilateur)
  const litterauxG = options.litterauxG !== false      // faux : un littéral entier de classe G n'est PAS converti (son type le dit : le compilateur)
  const nomDeContrat = (n) => (proprietes ? S.get(n) ?? G.get(n) : S.get(n))   // sans le mode « propriétés » : seuls les noms SPÉCIFIQUES se renomment en propriété
  const edits = []
  const comptes = new Map()
  const compter = (k) => comptes.set(k, (comptes.get(k) ?? 0) + 1)
  const sf = ts.createSourceFile(chemin, texte, ts.ScriptTarget.Latest, true, chemin.endsWith('x') ? ts.ScriptKind.TSX : ts.ScriptKind.TS)
  const poser = (debut, fin, nouveau, ancien) => { if (texte.slice(debut, fin) !== nouveau) edits.push({ debut, fin, nouveau, ancien, ligne: sf.getLineAndCharacterOfPosition(debut).line + 1 }) }

  function dansTexte(t) {
    if (/^(ia|inbox)\.[a-z0-9_.]+$/.test(t)) return t   // une clé i18n (`ia.annonce.acceptee`) est du code : elle ne change pas
    let r = t
    const nom = (mot) => G.get(mot) ?? S.get(mot) ?? mot
    // une liste de colonnes PostgREST : 'id, portee, demande' (chaque élément est UN identifiant ; une phrase n'en est pas une)
    if (/^\s*[a-z0-9_.*:!()]+(\s*,\s*[a-z0-9_.*:!()]+)+\s*$/.test(r)) {
      r = r.replace(/[a-z0-9_]+/g, (mot) => { const v = G.get(mot) ?? S.get(mot); if (v) { compter(mot); return v } return mot })
    }
    // une requête PostgREST : ?select=id,statut&statut=eq.x&order=numero.desc
    r = r.replace(/(?<=[?&])([a-z_]+)(?==)/g, (m, mot) => { const v = G.get(mot) ?? S.get(mot); if (v) { compter(mot); return v } return m })
    // un filtre PostgREST qui OUVRE la chaîne (`demande=like.${…}`) : rien ne le précède, ni `?` ni `&`
    r = r.replace(/^([a-z_]+)(?==(?:eq|neq|like|ilike|in|is|not|gt|gte|lt|lte|cs|cd)\.)/, (m, mot) => { const v = G.get(mot) ?? S.get(mot); if (v) { compter(mot); return v } return m })
    r = r.replace(/(?<=select=)([^&\s'"`]+)/g, (m) => m.replace(/[a-z0-9_]+/g, (mot) => { const v = G.get(mot) ?? S.get(mot); if (v) { compter(mot); return v } return mot }))
    r = r.replace(/(?<=order=)([^&\s'"`]+)/g, (m) => m.replace(/[a-z0-9_]+/g, (mot) => { const v = G.get(mot) ?? S.get(mot); if (v) { compter(mot); return v } return mot }))
    // un CHEMIN de défaut dans une proposition (`champs[2]`, `noeuds[0].libelle`, ou la tête d'un gabarit `champs[${n}]`) : la racine, puis chaque segment après `]` ou `.`
    r = r.replace(/(?<![\w.-])(noeuds|etapes|champs|regles|exigences|exigences_communes|remappages)(?=\[)/g, (m, mot) => { const v = G.get(mot) ?? S.get(mot); if (v) { compter(mot); return v } return m })
    r = r.replace(/(?<=[a-z_]\[[^\]]*\]\.)([a-z_]+)/g, (m, mot) => { const v = G.get(mot) ?? S.get(mot); if (v) { compter(mot); return v } return m })
    for (const [a, b] of S) {
      const re = new RegExp(`(?<![\\w-])${a.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}(?![\\w-])`, 'g')
      r = r.replace(re, () => { compter(a); return b })
    }
    r = r.replace(/\/ia\//g, () => { compter('/ia/'); return '/ai/' })
    r = r.replace(/(?<=\/functions\/v1)\/ia(?![-\w])/g, () => { compter('/functions/v1/ia'); return '/ai' })   // la route SANS barre finale : `${URL_API}/functions/v1/ia`
    for (const [a, b] of ROUTES) r = r.replace(new RegExp(`(?<=/)${a}(?=['"\`/?]|$)`, 'g'), () => { compter('/' + a); return b })
    for (const [a2, b2] of G) r = r.replace(new RegExp(`(\\\\?")${a2}(\\\\?")`, 'g'), (m, q1, q2) => { compter(a2); return q1 + b2 + q2 })
    r = r.replace(/«\s*([a-z0-9_]+)\s*»/g, (m, mot) => { const v = G.get(mot) ?? S.get(mot); if (v) { compter(mot); return '« ' + v + ' »' } return m })
    r = r.replace(/(?<![\w-])simule-(\w+)/g, (m, sc) => { compter('simule-'); return 'simulated-' + (MODES[sc] ?? sc) })
    r = r.replace(/(?<![\w-])simule-/g, () => { compter('simule-'); return 'simulated-' })
    return r
  }

  const visiter = (n) => {
    const parent = n.parent
    if (ts.isPropertyAccessExpression(n) && ts.isIdentifier(n.name)) {
      const nouveau = nomDeContrat(n.name.text)
      if (nouveau) { compter(n.name.text); poser(n.name.getStart(), n.name.getEnd(), nouveau, n.name.text) }
    } else if ((ts.isPropertyAssignment(n) || ts.isPropertySignature(n) || ts.isPropertyDeclaration(n) || ts.isMethodSignature(n) || ts.isMethodDeclaration(n)) && n.name && ts.isIdentifier(n.name)) {
      const nouveau = nomDeContrat(n.name.text)
      if (nouveau) { compter(n.name.text); poser(n.name.getStart(), n.name.getEnd(), nouveau, n.name.text) }
    } else if (ts.isShorthandPropertyAssignment(n)) {
      const nouveau = nomDeContrat(n.name.text)
      if (nouveau) { compter(n.name.text); poser(n.name.getStart(), n.name.getEnd(), `${nouveau}: ${n.name.text}`, n.name.text) }
    } else if (ts.isBindingElement(n) && ts.isObjectBindingPattern(parent)) {
      if (n.propertyName && ts.isIdentifier(n.propertyName)) {
        const nouveau = nomDeContrat(n.propertyName.text)
        if (nouveau) { compter(n.propertyName.text); poser(n.propertyName.getStart(), n.propertyName.getEnd(), nouveau, n.propertyName.text) }
      } else if (!n.propertyName && ts.isIdentifier(n.name) && !n.dotDotDotToken) {
        const nouveau = nomDeContrat(n.name.text)
        if (nouveau) { compter(n.name.text); poser(n.name.getStart(), n.name.getEnd(), `${nouveau}: ${n.name.text}`, n.name.text) }
      }
    } else if (ts.isJsxAttribute(n) && ts.isIdentifier(n.name)) {
      const nouveau = nomDeContrat(n.name.text)
      if (nouveau) { compter(n.name.text); poser(n.name.getStart(), n.name.getEnd(), nouveau, n.name.text) }
    } else if ((ts.isStringLiteral(n) || ts.isNoSubstitutionTemplateLiteral(n)) && !(ts.isImportDeclaration(parent) || ts.isExportDeclaration(parent) || ts.isExternalModuleReference(parent))) {
      const brut = n.text                                              // la valeur (échappements interprétés)
      const brutSource = texte.slice(n.getStart() + 1, n.getEnd() - 1)  // le texte tel qu'écrit : seul lui est réécrit
      let nouveau
      const exact = brutSource === brut ? (M.get(brut) ?? (litterauxG ? G.get(brut) : undefined) ?? S.get(brut)) : undefined
      if (exact !== undefined) { compter(brut); nouveau = exact } else nouveau = dansTexte(brutSource)
      if (nouveau !== brutSource) poser(n.getStart() + 1, n.getEnd() - 1, nouveau, brut)
    } else if (ts.isTemplateHead(n) || ts.isTemplateMiddle(n) || ts.isTemplateTail(n)) {
      const brutSource = texte.slice(n.getStart() + 1, n.getEnd() - (ts.isTemplateTail(n) ? 1 : 2))
      const nouveau = dansTexte(brutSource)
      if (nouveau !== brutSource) poser(n.getStart() + 1, n.getEnd() - (ts.isTemplateTail(n) ? 1 : 2), nouveau, brutSource)
    }
    ts.forEachChild(n, visiter)
  }
  visiter(sf)

  // commentaires : seulement les noms entre accents graves (une référence de contrat) ; une ligne qui porte le marqueur est ignorée
  const vus = new Set()
  const plages = (pos) => {
    for (const r of [...(ts.getLeadingCommentRanges(texte, pos) ?? []), ...(ts.getTrailingCommentRanges(texte, pos) ?? [])]) {
      if (vus.has(r.pos)) continue
      vus.add(r.pos)
      const corps = texte.slice(r.pos, r.end)
      if (corps.includes('ia-anglais: ancien nom')) continue
      const nouveau = corps.replace(/`([a-z0-9_ '-]+)`/g, (m, mot) => { const v = S.get(mot) ?? G.get(mot) ?? M.get(mot); if (v) { compter(mot); return '`' + v + '`' } return m })
      if (nouveau !== corps) edits.push({ debut: r.pos, fin: r.end, nouveau, ancien: '(commentaire)', ligne: sf.getLineAndCharacterOfPosition(r.pos).line + 1, commentaire: true })
    }
  }
  plages(0)
  const parcourir = (n) => { plages(n.getFullStart()); plages(n.getEnd()); ts.forEachChild(n, parcourir) }
  parcourir(sf)
  return { edits, comptes, sf }
}

export function appliquer(texte, edits) {
  const tries = [...edits].sort((a, b) => b.debut - a.debut)
  let sortie = texte
  let dernier = Infinity
  for (const e of tries) { if (e.fin > dernier) continue; sortie = sortie.slice(0, e.debut) + e.nouveau + sortie.slice(e.fin); dernier = e.debut }
  return sortie
}
