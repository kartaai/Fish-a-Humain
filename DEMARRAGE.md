# Mission unique pour Claude Code · Fish a Human! · P0

L’équipe te confie la mise en place technique du projet Roblox. Exécute cette mission maintenant dans le dépôt et la session Studio qui te sont accessibles. Cette consigne remplace le premier prompt qui demandait déjà une plage, un poisson et cinq humains. Termine après P0. l’équipe décidera quand lancer P1.

## 1. Résultat attendu
À la fin, un autre développeur doit pouvoir trouver en une minute le dépôt, la place concernée, la branche, les chemins utiles, les outils disponibles, la méthode de travail et les limites constatées. Une nouvelle session doit pouvoir répondre à « où se règle la tension ? » ou « quand avons-nous choisi les terrariums ? » sans analyser tout le projet. Si la tension est uniquement en conception, répondre F04 et préciser qu’aucun script correspondant n’a encore été identifié.

GitHub et la place appelée Place1 sont annoncés connectés par l’équipe. Contrôle les deux indépendamment. Le nom Place1 peut être générique. Ne déduis aucun identifiant, droit d’écriture ou lien de synchronisation d’un simple nom. Prends des initiatives pour les opérations locales réversibles nécessaires à P0. Ne t’arrête pas à une proposition de plan.

## 2. Vision à conserver
Le joueur incarne un poisson. Il observe les passants depuis l’eau, vise la terre et déplace son appât pour attirer le bon métier. Une fois l’objet saisi, le joueur alterne traction et relâchement. L’humain rejoint une cloche d’air et participe à une petite ville autonome. Un agriculteur et un cuisinier ouvrent un restaurant. Cette coopération suggère la prochaine pêche. Les humains finissent par inventer des sous-marins, puis une canne pour pêcher leur pêcheur.

Le cœur du projet est la boucle observation → appât → tension → capture → installation → coopération → nouveau besoin. La collection, les mutations, les évolutions, les événements et les échanges viendront plus tard. Univers cartoon, drôle, lisible sur téléphone. N’implémente aucune partie de cette vision pendant P0.

## 3. Installer le dossier de référence
Les neuf fichiers Markdown sont déjà regroupés à la racine de la branche docs/fah-p0 du dépôt kartaai/Fish-a-Humain. Lis CLAUDE.md et ETAT.md. Si tu as déjà commencé P0, reprends uniquement les étapes manquantes. Conserve les neuf fichiers à la racine, sans les dupliquer.

Identifie la racine du dépôt cible avant d’écrire. Le répertoire du kit peut être extérieur au dépôt. Lis les instructions locales applicables. Examine les noms des fichiers déjà présents. Installe CLAUDE.md à la racine et les fiches à la racine du dépôt. Si un guide existe déjà, préserve ses consignes utiles, fusionne uniquement les éléments compatibles dans une section Fish a Human délimitée. Si les fiches sont identiques, ne les duplique pas. Si elles ont évolué, conserve la version locale plus récente et intègre uniquement les repères manquants. N’écrase jamais un historique, un état vérifié ou un fichier homonyme sans rapport. En cas de conflit, garde la proposition distincte et signale le point exact.

Si tu n’as que cette mission, crée le guide compact et les sept fiches à partir des exigences ci-dessous. Ne fais aucune recherche en ligne sur le concept. Le prompt est un document d’installation à usage unique, à laisser hors des lectures automatiques. Ne configure aucun import récursif de documentation.

## 4. Audit Git et GitHub
1. Localise le dépôt avec git rev-parse --show-toplevel puis relève git status --short --branch, la branche actuelle, la révision courte si elle existe, les noms des remotes et le suivi de branche. Un dépôt sans premier commit peut être normal. Distingue les fichiers du kit des modifications antérieures.
2. Identifie le propriétaire et le nom du dépôt sans afficher d’URL contenant un secret. Avec le connecteur GitHub disponible ou gh repo view, vérifie en lecture seule le dépôt distant, la branche par défaut et la visibilité de la révision utile. Au besoin, git ls-remote sur le nom du remote permet une vérification ciblée. Ne copie aucun jeton, variable d’environnement, cookie ou fichier de secrets.
3. Si seule une connexion distante existe, utilise une copie locale du dépôt clairement identifié dans un dossier vide dédié si les outils le permettent. Ne crée aucun nouveau dépôt distant. Si plusieurs cibles sont plausibles, évite toute écriture dans une cible incertaine et prépare les documents dans le kit en attendant l’identification.
4. Regarde d’abord les noms des fichiers à la racine, les instructions, manifestes, configurations de projet, tests et workflows. Recherche ensuite uniquement les dossiers de code nécessaires. Identifie Luau, Rojo, gestionnaires de paquets, formateur et analyseur éventuels. Ne lis pas intégralement les scripts de jeu.
5. Conserve la branche en cours et les changements de l’équipe. Ne fais ni reset, ni nettoyage forcé, ni stash, ni pull, ni ajout à l’index, ni commit, ni push, ni PR. L’objectif est une préparation locale vérifiable. Aucun déclenchement de déploiement.

## 5. Audit Roblox Studio par MCP
1. Liste les outils effectivement accessibles et utilise ceux disponibles pour identifier les sessions. Contrôle le nom de la place, son mode d’édition, PlaceId et GameId lorsque disponibles. Si les identifiants sont nuls ou absents, note cette limite. Une session locale non publiée peut être valide.
2. Si plusieurs sessions existent, sélectionne uniquement celle que les preuves rattachent à Place1. Ne ferme aucune session. Ne stoppe aucun test lancé par l’équipe. En cas de doute, poursuis la partie Git et documentation.
3. Inspecte en lecture seule le premier niveau de Workspace, ReplicatedStorage, ServerScriptService, ServerStorage, StarterPlayer, StarterGui et les autres services pertinents. Relève les dossiers, scripts d’entrée, interfaces et éléments existants par noms et quantités. Développe seulement les branches qui expliquent la structure. N’exporte pas la place entière.
4. Compare quelques chemins représentatifs du dépôt et de Studio. Une connexion MCP permet d’interroger Studio. Elle ne prouve pas qu’un fichier Git est synchronisé. Vérifie séparément le mapping, le processus local et la connexion de synchronisation si les outils les exposent. Indique les divergences au lieu d’en choisir arbitrairement une version.
5. Pendant P0, ne modifie aucune instance de la place ouverte. Aucun script temporaire dans la scène, changement de terrain ou d’éclairage, publication, lancement de partie, import d’asset ou accès à des données de production. Une écriture non testée doit apparaître comme telle.

## 6. Mettre l’infrastructure locale en service
Adapte-toi aux constats. Utilise les conventions et les outils déjà adoptés. Ne remplace pas un flux qui fonctionne.
- Projet existant avec mapping. Vérifie les chemins, les collisions, les dossiers gérés et les commandes de démarrage. Exécute les contrôles locaux sans effet externe après inspection de leur définition. Si Rojo est présent, tente une compilation vers un dossier temporaire extérieur au dépôt avec la configuration pertinente. Préserve les fichiers de place existants.
- Dépôt vierge et place vierge clairement identifiés. Prépare une structure minimale versionnable pour serveur, client, partagé et tests. Crée un mapping Rojo local si adapté, limité à des sous-dossiers dédiés FishAHuman. Ne prends pas possession de services entiers. Préserve les instances inconnues. Utilise des fichiers de repère neutres si nécessaires et vérifie leur traitement dans le build. N’ajoute aucun script exécuté au démarrage.
- Place existante sans mapping vérifié. Documente la propriété des éléments, crée seulement les dossiers locaux non conflictuels, prépare une configuration isolée de prévisualisation si utile. N’applique pas une arborescence vide à une place déjà construite. Conserve les objets Studio comme référence tant que leur correspondance n’est pas établie.
- Si un serveur de développement local est prévu, vérifié et sans risque de synchronisation automatique destructive, réutilise le processus existant ou démarre-le sur l’interface locale, vérifie sa réponse et note comment le relancer et l’arrêter. N’ouvre aucun port public. Si la session ne garde pas les processus en vie, précise-le. Ne force pas la connexion du plugin à Place1.
- Utilise les outils locaux disponibles et les dépendances épinglées du projet après contrôle. Pas d’installation globale, d’abonnement, de plugin tiers, de modification de compte ou de changement de configuration utilisateur. Si un outil manque, consigne le prérequis précis et continue les contrôles indépendants.
- Si nécessaire, complète les exclusions locales du projet pour les artefacts générés. Ne masque pas les places ou modèles qui constituent les sources. Ajoute une procédure reproductible de vérification des chemins, du mapping et des guides. Ne crée pas une usine à scripts pour de simples contrôles.

## 7. Organisation des connaissances
Maintiens un seul emplacement de référence par information.
- CLAUDE.md — guide court et table de routage. Objectif de 500 mots pour la partie propre au jeu.
- ETAT.md — phase, dernière vérification datée, blocages, modification en cours et prochaine action. Quinze lignes suffisent.
- INFRA.md — dépôt, branche, révision, place, mapping réel, commandes testées, démarrage, arrêt, écarts et preuves.
- JOURNAL.md — décisions datées avec repère, motivation et preuve. Ajouter une entrée factuelle pour P0. Ne pas inventer de date de développement.
- JEU.md — V01 vision, V02 premières minutes, P0 à P4.
- PECHE.md — F01 observation, F02 appâts, F03 comportement, F04 tension, F05 capture.
- VILLE.md — C01 installation, C02 métiers, C03 économie, C04 révolte, C05 coopération.
- TECH.md — T01 responsabilités, T02 validation serveur, T03 données, T04 tests futurs.

Pour chaque module réellement trouvé, ajoute son chemin exact et son rôle dans INFRA.md. Les identifiants de conception restent stables. Si le dépôt possède déjà un README, ajoute seulement un lien utile vers le guide quand pertinent. Évite les copies du même texte.

## 8. Économiser le contexte aux prochaines sessions
Commence par le guide, puis le résumé si nécessaire. Pour une question sur les appâts, cherche F02 dans PECHE.md. Pour une question sur les revenus, cherche C03 et le chemin réel dans INFRA.md. Pour une date, interroge JOURNAL.md puis l’historique Git ciblé si pertinent. Une estimation de calendrier ne constitue jamais une date de livraison.
Utilise des recherches ciblées avec numéro de ligne. Lis juste la fonction concernée et ses appels directs. Limite la sortie des erreurs au premier diagnostic utile. Élargis seulement si la première piste ne suffit pas. Ne parcours pas les dépendances ni les assets binaires. Ne relis pas ce grand prompt à chaque reprise. Mets à jour seulement les rubriques modifiées. Ne génère pas un rapport séparé pour chaque session.

## 9. Conditions de fin
Vérifie les chemins du guide, l’absence de doublons et de références cassées. Vérifie que le jeu est resté inchangé. Compare le statut Git initial et final, inspecte les nouveaux fichiers et lance git diff --check si disponible. Contrôle aussi les nouveaux contenus non suivis que cette commande ne couvre pas. Aucun secret, fichier privé ou artefact de build dans les livrables.
Teste le routage avec trois questions. Où se trouve la tension ? Quand P0 a-t-il été demandé ? Quelle preuve avons-nous de la liaison entre le dépôt et Place1 ? Une réponse inconnue documentée est préférable à une supposition.
Si une permission ou une connexion manque, tente une autre méthode de lecture disponible, termine le reste puis formule une seule demande précise à l’équipe si nécessaire. Ne marque jamais un contrôle réussi sans preuve.

## 10. Réponse attendue en français
Rends un bilan concis, idéalement sous 250 mots, avec un tableau de statut pour Git local, GitHub distant, Studio MCP, identité de Place1, mapping, build, processus local et documentation. Utilise « vérifié », « préparé », « non testé », « bloqué » ou « sans objet » avec une preuve courte par ligne. Ajoute les fichiers créés ou modifiés, les éventuels écarts, puis la prochaine action possible. Indique explicitement si la place a été modifiée et si un changement a été envoyé à GitHub. Arrête-toi là. Aucun gameplay, même si tous les voyants sont au vert.
