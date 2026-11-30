// @spec CRM-163 (docs/BACKLOG.md) — la voie de la passe des pastilles : la même fonction `ai`, servie depuis son propre
//       répertoire, pour que le runtime ne la compte pas avec l'assistant (docs/SPEC-ia.md §16.1, §16.2 ;
//       docs/SPEC-edge-functions.md §4)
//
// `main` n'y envoie que `ai/labels/…`, avec l'environnement et la borne de `ai` (`repertoireDe`). Le nom commence par
// `_` : le routeur le refuse au premier segment, aucune adresse publique n'y mène.

import { creerDependances } from '../ai/dependances.ts'
import { traiterIa } from '../ai/handler.ts'

declare const Deno: {
	serve(handler: (request: Request) => Response | Promise<Response>): void
	env: { get(name: string): string | undefined }
}

const dependances = creerDependances((nom) => Deno.env.get(nom))

Deno.serve((requete) => traiterIa(requete, dependances))
