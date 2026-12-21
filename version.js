self.APP_VERSION = '1.12.0';
self.CHANGELOG = [
 {v:'1.12.0', d:'2026-12-20', n:['Administration : export Excel (.xlsx) de l\'année affichée — données, synthèse, jours fériés et une feuille par personne au format de l\'import']},
 {v:'1.11.0', d:'2026-12-19', n:['Administration : import d\'un classeur Excel au format Calendar_2027.xlsm (aperçu, correspondance des noms, option d\'écrasement)','Mode affichage : écran « Qui est de permanence » à projeter (bouton Affichage, ou adresse #affichage), plein écran, actualisation automatique']},
 {v:'1.10.0', d:'2026-12-18', n:['Administration : possibilité de masquer des personnes de la vue Semaine (case « Masquer (Semaine) »), avec option d\'affichage pour les administrateurs (migration 1.10)']},
 {v:'1.9.0', d:'2026-12-18', n:['Vue Semaine : ma ligne et aujourd\'hui en surbrillance, filtres (rôle, langue, nom), cartes par jour sur téléphone','Mon calendrier : synthèse personnelle, prochaines permanences, export Outlook (.ics)','Aide intégrée FR/NL et visite guidée à la première connexion','Confidentialité : motifs d\'absence (congé, maladie, syndicat) masqués aux non-administrateurs, réglage dans Administration (migration 1.9)']},
 {v:'1.8.0', d:'2026-12-18', n:['Langue de l\'interface : celle du navigateur par défaut (choix manuel mémorisé)','Connexion : l\'adresse e-mail n\'est plus sensible à la casse','Nouveautés visibles uniquement par les administrateurs','Onglets Synthèse et Alertes réservés aux administrateurs']},
 {v:'1.7.0', d:'2026-12-18', n:['Palette « Logo » par défaut pour toute l\'équipe ; le bouton de thème quitte la barre du haut et le choix de palette passe dans Administration (réservé aux admins)']},
 {v:'1.6.4', d:'2026-12-18', n:['Couverture AM/PM : affichage du prénom, avec l\'initiale du nom (ex. Nicolas M.) quand deux personnes ont le même prénom']},
 {v:'1.6.3', d:'2026-12-18', n:['Correction : le message « Email link is invalid or has expired » n\'apparaît plus à chaque ouverture (les erreurs de lien de l\'adresse sont effacées et masquées si la connexion par lien est désactivée)']},
 {v:'1.6.2', d:'2026-12-18', n:['Mises à jour : détection automatique d\'une nouvelle version (vérification toutes les 5 min et au retour sur l\'onglet), rechargement sans cache, bouton « Vérifier les mises à jour »']},
 {v:'1.6.1', d:'2026-12-18', n:['Écran de connexion simplifié : e-mail SFPD + mot de passe (Microsoft, lien et code masqués, réactivables via showAltLogin dans config.js) ; validation avec la touche Entrée']},
 {v:'1.6.0', d:'2026-12-18', n:['Administration : création automatique des accès (prenom.nom@sfpd.fgov.be, mot de passe par défaut côté serveur, changement obligatoire), réinitialisation du mot de passe, ajout d\'un technicien avec compte','Sécurité : un compte au mot de passe non changé n\'a accès à aucune donnée']},
 {v:'1.5.0', d:'2026-12-18', n:['Connexion avec Microsoft Entra ID','Droits : seuls les administrateurs modifient la vue Semaine et voient Administration ; chaque technicien modifie uniquement son propre calendrier (Mon calendrier)']},
 {v:'1.4.0', d:'2026-12-17', n:['Mot de passe provisoire à changer obligatoirement à la première connexion ; bouton « Mot de passe » ; case « Mdp à changer » en Administration']},
 {v:'1.3.1', d:'2026-12-17', n:['Légende FR/NL expliquant chaque code (onglets Semaine et Mon calendrier)']},
 {v:'1.3.0', d:'2026-12-17', n:['Interface bilingue FR / NL (bouton FR-NL, langue par défaut selon la fiche du technicien ou le navigateur)']},
 {v:'1.2.1', d:'2026-12-17', n:['Équité : la moyenne et les écarts ne comptent que les jours écoulés (prévisionnel si la période est entièrement à venir)']},
 {v:'1.2.0', d:'2026-12-17', n:['Échange de permanences entre collègues (proposition, acceptation, refus) — onglet Mon calendrier']},
 {v:'1.1.0', d:'2026-12-16', n:['Synthèse : équité de la charge (demi-jours vs moyenne Helpdesk) et export CSV','Alertes : proposition de planning pour les jours en manque','Nouvelle « Vue annuelle » : carte de chaleur de la couverture','Verrouillage de période, historique des modifications, garde-fous week-ends/fériés (base de données)','Impression de la semaine','Numéro de version, nouveautés et mise à jour automatique']},
 {v:'1.0.2', d:'2026-12-15', n:['Thème Logo et modes Auto / Clair / Sombre']},
 {v:'1.0.1', d:'2026-12-14', n:['Connexion par code ou mot de passe','Affichage des erreurs de connexion']},
 {v:'1.0.0', d:'2026-12-14', n:['Version initiale : semaine, calendrier, synthèse, alertes, administration, Supabase']}
];
