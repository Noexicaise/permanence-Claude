# Changelog

Pour publier : modifier version.js (APP_VERSION + CHANGELOG) ; les navigateurs se mettent à jour automatiquement.

## 1.13.0 (2026-12-22)
- Teams : message quotidien à 8 h (permanence du jour, couverture, manques des 7 prochains jours) via un flux Workflows, interrupteur et test dans Administration (migration 1.13)
- Écran Affichage utilisable comme onglet Teams (boutons masqués dans un cadre intégré)

## 1.12.0 (2026-12-20)
- Administration : export Excel (.xlsx) de l'année affichée — données, synthèse, jours fériés et une feuille par personne au format de l'import

## 1.11.0 (2026-12-19)
- Administration : import d'un classeur Excel au format Calendar_2027.xlsm (aperçu, correspondance des noms, option d'écrasement)
- Mode affichage : écran « Qui est de permanence » à projeter (bouton Affichage, ou adresse #affichage), plein écran, actualisation automatique

## 1.10.0 (2026-12-18)
- Administration : possibilité de masquer des personnes de la vue Semaine (case « Masquer (Semaine) »), avec option d'affichage pour les administrateurs (migration 1.10)

## 1.9.0 (2026-12-18)
- Vue Semaine : ma ligne et aujourd'hui en surbrillance, filtres (rôle, langue, nom), cartes par jour sur téléphone
- Mon calendrier : synthèse personnelle, prochaines permanences, export Outlook (.ics)
- Aide intégrée FR/NL et visite guidée à la première connexion
- Confidentialité : motifs d'absence (congé, maladie, syndicat) masqués aux non-administrateurs, réglage dans Administration (migration 1.9)

## 1.8.0 (2026-12-18)
- Langue de l'interface : celle du navigateur par défaut (choix manuel mémorisé)
- Connexion : l'adresse e-mail n'est plus sensible à la casse
- Nouveautés visibles uniquement par les administrateurs
- Onglets Synthèse et Alertes réservés aux administrateurs

## 1.7.0 (2026-12-18)
- Palette « Logo » par défaut pour toute l'équipe ; le bouton de thème quitte la barre du haut et le choix de palette passe dans Administration (réservé aux admins)

## 1.6.4 (2026-12-18)
- Couverture AM/PM : affichage du prénom, avec l'initiale du nom (ex. Nicolas M.) quand deux personnes ont le même prénom

## 1.6.3 (2026-12-18)
- Correction : le message « Email link is invalid or has expired » n'apparaît plus à chaque ouverture (les erreurs de lien de l'adresse sont effacées et masquées si la connexion par lien est désactivée)

## 1.6.2 (2026-12-18)
- Mises à jour : détection automatique d'une nouvelle version (vérification toutes les 5 min et au retour sur l'onglet), rechargement sans cache, bouton « Vérifier les mises à jour »

## 1.6.1 (2026-12-18)
- Écran de connexion simplifié : e-mail SFPD + mot de passe (Microsoft, lien et code masqués, réactivables via showAltLogin dans config.js) ; validation avec la touche Entrée

## 1.6.0 (2026-12-18)
- Administration : création automatique des accès (prenom.nom@sfpd.fgov.be, mot de passe par défaut côté serveur, changement obligatoire), réinitialisation du mot de passe, ajout d'un technicien avec compte
- Sécurité : un compte au mot de passe non changé n'a accès à aucune donnée

## 1.5.0 (2026-12-18)
- Connexion avec Microsoft Entra ID
- Droits : seuls les administrateurs modifient la vue Semaine et voient Administration ; chaque technicien modifie uniquement son propre calendrier (Mon calendrier)

## 1.4.0 (2026-12-17)
- Mot de passe provisoire à changer obligatoirement à la première connexion ; bouton « Mot de passe » ; case « Mdp à changer » en Administration

## 1.3.1 (2026-12-17)
- Légende FR/NL expliquant chaque code (onglets Semaine et Mon calendrier)

## 1.3.0 (2026-12-17)
- Interface bilingue FR / NL (bouton FR-NL, langue par défaut selon la fiche du technicien ou le navigateur)

## 1.2.1 (2026-12-17)
- Équité : la moyenne et les écarts ne comptent que les jours écoulés (prévisionnel si la période est entièrement à venir)

## 1.2.0 (2026-12-17)
- Échange de permanences entre collègues (proposition, acceptation, refus) — onglet Mon calendrier

## 1.1.0 (2026-12-16)
- Synthèse : équité de la charge (demi-jours vs moyenne Helpdesk) et export CSV
- Alertes : proposition de planning pour les jours en manque
- Nouvelle « Vue annuelle » : carte de chaleur de la couverture
- Verrouillage de période, historique des modifications, garde-fous week-ends/fériés (base de données)
- Impression de la semaine
- Numéro de version, nouveautés et mise à jour automatique

## 1.0.2 (2026-12-15)
- Thème Logo et modes Auto / Clair / Sombre

## 1.0.1 (2026-12-14)
- Connexion par code ou mot de passe
- Affichage des erreurs de connexion

## 1.0.0 (2026-12-14)
- Version initiale : semaine, calendrier, synthèse, alertes, administration, Supabase
