# Permanences – planning du service desk

Application web statique (HTML + JS, sans build) inspirée de `Calendar_2027.xlsm`.

- **Semaine** : grille techniciens × lundi–vendredi, couverture AM/PM (minimum 2/1 configurable) et contrôle, comme l'onglet General.
- **Mon calendrier** : année par technicien ; choisir un code puis cliquer/glisser ; « S » remplit la semaine.
- **Synthèse** : compteurs par code (mois ou année), remplace l'onglet Summary.
- **Alertes** : jours sous le minimum. **Administration** : minimums, équipe, jours fériés (génération belge).

## Essai immédiat
Ouvrir `index.html` : mode démo, données locales fictives.

## Mise en ligne avec Supabase
1. Créer un projet Supabase, exécuter `supabase/schema.sql`, puis `supabase/seed.sql` (vos données réelles).
2. Dans `seed.sql`, décommenter la dernière ligne avec votre e-mail (premier responsable).
3. Remplir `config.js` (URL + clé anon). Authentication → URL Configuration : ajouter l'URL du site.
4. Publier sur GitHub Pages (Settings → Pages). **Dépôt privé** conseillé ; ne committez jamais `seed.sql` dans un dépôt public.

Droits : chacun modifie ses propres jours ; les responsables modifient tout. L'accès est limité aux e-mails présents dans la table `technicians` (renseignés dans Administration).

## Import et affichage
- **Import Excel** (Administration) : charge un classeur au format Calendar_2027.xlsm (une feuille par personne). Aperçu avant import ; les week-ends et jours fériés sont ignorés.
- **Affichage** : bouton « Affichage » (ou adresse `…/#affichage`) pour projeter qui est de permanence aujourd'hui. Utilisez pour l'écran un compte non administrateur dédié.
- **Export Excel** (Administration) : classeur .xlsx de l'année affichée (données, synthèse, jours fériés, une feuille par personne). Les feuilles par personne peuvent être réimportées.
