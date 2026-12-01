// @spec INC-401 (docs/BACKLOG.md) — les types de la garde du port de prévisualisation (docs/SPEC-test-harness.md §3.31)
export type Ecouteur = { readonly pid: number | null }
export type Detenteur = { readonly pid: number; readonly ligne: string; readonly parent: number; readonly ageSecondes: number }
export type Verdict =
	| { readonly libre: true; readonly avertissement?: string }
	| { readonly libre: false; readonly message: string }
export function analyserEcouteurs(sortie: string, port: number): Ecouteur[]
export function decrire(port: number, detenteur: Detenteur): string
export function verifierLePortReel(port: number): Verdict
export function verifierLePort(
	port: number,
	lectures: {
		readonly executer: () => string
		readonly ligne: (pid: number) => string
		readonly parent: (pid: number) => number
		readonly age: (pid: number) => number
	},
): Verdict
