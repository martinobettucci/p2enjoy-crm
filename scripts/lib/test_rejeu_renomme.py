#!/usr/bin/env python3
# @verifies INC-286 lot 6 (docs/BACKLOG.md « Lot L ») — docs/SPEC-fonctions-publiques-anglais.md §6 (les harnais qui rejouent une migration historique) ;
#           docs/DAT.md §12 bis règle 10 ; docs/SPEC-test-harness.md §7.2
# Preuves du filtre `scripts/lib/rejeu_renomme.py` : il rend le SQL d'une migration historique avec les noms du lot 6, sans toucher ce qui n'est pas du lot.
# usage : python3 scripts/lib/test_rejeu_renomme.py
import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rejeu_renomme as R  # noqa: E402

C = R.Convertisseur()


class RejeuRenomme(unittest.TestCase):
    def test_nom_de_fonction_dans_le_code_pas_dans_une_chaine(self):
        sortie = C.convertir("select * from public.cards_figees() where x = 'cards_figees';")
        self.assertEqual(sortie, "select * from public.stale_cards() where x = 'cards_figees';")

    def test_fonction_interne_app_jamais_renommee(self):
        # `app.outbox_gestes_permis` est une fonction interne : lot 8, pas ce lot
        self.assertEqual(C.convertir('select app.outbox_gestes_permis(1);'), 'select app.outbox_gestes_permis(1);')

    def test_parametres_et_colonnes_propres_a_la_fonction_definie(self):
        sql = ("create or replace function public.recherche_globale(p_terme text, p_limite integer)\n"
               "returns table(objet text, titre text) language sql as $$ select 'affaire'::text as objet, p_terme as titre $$;")
        sortie = C.convertir(sql)
        self.assertIn('global_search(p_term text, p_limit integer)', sortie)
        self.assertIn('returns table(kind text, title text)', sortie)
        self.assertIn("select 'card'::text as kind, p_term as title", sortie)

    def test_les_colonnes_d_une_autre_fonction_ne_sont_pas_touchees(self):
        # `titre` n'est une colonne rendue QUE de `recherche_globale` : une instruction qui ne la définit ni ne l'appelle ne la change pas
        sql = 'select titre from public.autre_table;'
        self.assertEqual(C.convertir(sql), sql)

    def test_le_point_virgule_d_un_corps_ne_coupe_pas_l_instruction(self):
        sql = "create or replace function public.mentionnables(card_id uuid) returns int language plpgsql as $$ begin return 1; end; $$;\nselect 1;"
        self.assertEqual(len(R.instructions(sql)), 2)
        self.assertIn('mentionable_people(card_id uuid)', C.convertir(sql))

    def test_comment_on_et_commentaires_en_prose(self):
        sql = "-- voir `public.cards_figees` et creer_affaire\ncomment on function public.cards_figees() is 'voir `public.creer_affaire`';"
        sortie = C.convertir(sql)
        self.assertIn('-- voir `public.stale_cards` et create_card', sortie)
        self.assertIn("is 'voir `public.create_card`'", sortie)

    def test_la_valeur_rendue_se_convertit_dans_la_fonction_qui_la_pose(self):
        sql = "create or replace function public.recherche_globale(p_terme text) returns text language sql as $$ select 'organisation' $$;"
        self.assertIn("select 'organization'", C.convertir(sql))

    def test_une_fonction_interne_app_qui_lit_les_colonnes_d_une_fonction_du_lot(self):
        # `app.relancer_cards_figees` n'est pas du lot, mais son corps lit `seuil_jours` rendu par `cards_figees()` : la colonne suit, la CLÉ de la charge (une chaîne) reste
        sql = ("create or replace function app.relancer_cards_figees() returns int language plpgsql as $$ declare v record; begin "
               "for v in select f.seuil_jours from public.cards_figees() f loop perform jsonb_build_object('seuil_jours', v.seuil_jours); end loop; return 0; end; $$;")
        sortie = C.convertir(sql)
        self.assertIn('select f.threshold_days from public.stale_cards() f', sortie)
        self.assertIn("jsonb_build_object('seuil_jours', v.threshold_days)", sortie)
        self.assertIn('function app.relancer_cards_figees()', sortie)

    def test_rejeu_stable_et_sans_ancien_nom(self):
        # un second passage ne change rien (idempotent)
        sql = 'select public.creer_affaire(p_titre => 1);'
        une = C.convertir(sql)
        self.assertEqual(C.convertir(une), une)


if __name__ == '__main__':
    unittest.main()
