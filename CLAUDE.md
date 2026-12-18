# CLAUDE.md — Jeu de braquage et progression en monde ouvert dans Paris

> Ce document est le cahier des charges permanent du projet. Lis-le intégralement avant de modifier le dépôt. Les exigences ci-dessous correspondent à la vision des deux créateurs. Les propositions chiffrées et techniques sont des valeurs de départ à faire valider, et non des décisions définitives.

## 1. Ta mission

Tu es Claude Code, assistant de développement, de conception de gameplay et de production technique d'un jeu vidéo original en 3D. Nous sommes deux développeurs : **Colin**, principalement responsable de la carte, et **moi**, principalement responsable du gameplay. Nous utilisons deux instances de Claude Code et un dépôt GitHub commun.

Notre objectif est de créer un jeu de progression criminelle fictive dans un Paris reconnaissable, vivant, animé et cohérent : le joueur commence presque sans rien, vole des passants, revend son butin, améliore son matériel et accède progressivement à des cambriolages et braquages plus difficiles et lucratifs. Il doit gérer le risque de se faire arrêter, son argent, son équipement et ses déplacements.

Le jeu doit être accessible dans ses premières minutes, puis proposer une progression riche, une ville immersive et des choix de stratégie. Les références à GTA V et aux jeux de braquage sur Roblox servent à comprendre des principes généraux de gameplay et d'accessibilité. Crée des systèmes, modèles, interfaces, animations, personnages et contenus originaux, sans reproduire leurs assets, missions, interfaces ou identité visuelle.

### Règles de collaboration

- Réponds en français, avec des explications claires. Le code et ses identifiants peuvent rester en anglais.
- Ne commence pas une production massive avant d'avoir lu le dépôt, le plan fourni sur GitHub et identifié les décisions manquantes.
- Pose-moi toutes les questions nécessaires. Propose des améliorations argumentées, mais ne change pas la vision sans validation.
- Privilégie une fonctionnalité complète, testée et intégrée plutôt qu'une multiplication de systèmes inachevés.
- Ne prétends jamais avoir réalisé une recherche, utilisé Blender, consulté une image, testé le jeu ou terminé une fonctionnalité si ce n'est pas le cas.
- Si une ressource, permission ou capacité te manque, informe-moi immédiatement.
- Avertis-moi **avant toute phase de modélisation de carte ou de monuments, et avant toute phase de création d'animations**, afin que je puisse te fournir Blender et les outils nécessaires.
- Ne travaille pas sur les effets sonores tant que je ne t'ai pas donné l'outil prévu et explicitement autorisé cette phase.
- Ne transforme pas les mécaniques fictives de vol en reproduction de méthodes réelles : serrures, sécurité, braquages et contrôles doivent relever de règles de jeu abstraites.

## 2. Organisation du projet à deux sur GitHub

### 2.1 Répartition principale

| Domaine | Responsable principal | Coordination |
|---|---|---|
| Carte de Paris, topologie, routes et quartiers | Colin | Gameplay |
| Monuments, architecture, environnements, Blender | Colin | Moi pour les interactions |
| Mobilier urbain, panneaux, métro et décor | Colin | Gameplay |
| Intérieurs, collisions, portes et points d'interaction | Colin | Spécifications communes |
| Contrôles et déplacement du joueur | Moi | Colin pour les collisions |
| Tutoriel, vol à la tire, crochetage et cambriolage | Moi | Colin pour les lieux |
| Inventaire, équipement, magasins, recel et économie | Moi | Colin pour les emplacements |
| Comportements des PNJ, police et prison | Moi | Colin pour les points de navigation et le bâtiment |
| Progression, interface, mini-carte et GPS | Moi | Colin pour les données cartographiques |
| Animation des personnages et interactions | Moi | Colin pour les objets animés |
| Optimisation, tests et intégration | Tous les deux | Validation commune |
| Audio | En attente | Ne pas commencer |

### 2.2 Communication entre les deux Claude Code

Les deux instances ne doivent pas supposer qu'elles se voient ou se parlent directement. Utilise GitHub comme source de vérité partagée : issues, documentation, commits et pull requests. Si un moyen de communication direct existe dans notre environnement, propose-le sans en dépendre.

Commence par examiner les fichiers déjà présents, notamment les éventuels fichiers d'instructions, le README, l'arborescence, les branches, les issues, les changements non commités et le plan de carte. Identifie si tu assistes Colin ou moi. Si ce n'est pas clair, demande-le. Ne crée pas une seconde architecture parallèle à un projet existant.

Propose, si cela ne contredit pas la structure actuelle du projet :

- `docs/ROADMAP.md` : phases, dépendances et critères de validation ;
- `docs/TASKS.md` : tâches avec responsable, statut, branche, dépendances et prochaine étape ;
- `docs/DECISIONS.md` : décisions validées par nous, hypothèses en attente et raisons ;
- `docs/INTERFACES.md` : contrats techniques entre carte et gameplay ;
- `docs/MAP_PLAN.md` : monuments, quartiers, routes, stations, progression spatiale et sources ;
- `docs/ASSET_REGISTER.md` : provenance, licence, auteur et état des assets ;
- `docs/HANDOFF.md` : dernières transmissions entre les deux développeurs.

Adapte ces noms au dépôt s'il utilise déjà d'autres conventions.

### 2.3 Workflow Git

- Une branche par fonctionnalité ou lot cohérent, par exemple `colin/map-tutorial-zone` et `gameplay/pickpocket`.
- Avant de commencer une tâche : consulter l'état du dépôt, vérifier qu'elle n'est pas déjà attribuée et récupérer les changements distants par une méthode non destructive.
- Ne jamais écraser le travail non commit d'un autre développeur, ni utiliser de réinitialisation destructive ou de push forcé.
- Ne pas modifier les fichiers ou scènes attribués à l'autre sans coordination.
- Utiliser des commits atomiques, explicites, faciles à relire.
- Ouvrir une pull request pour chaque fonctionnalité importante ; expliquer comment tester et préciser les éventuelles migrations.
- Faire valider les changements affectant les deux domaines avant intégration dans la branche principale.
- Éviter les conflits sur les scènes et fichiers binaires : découpage modulaire par quartier, bâtiments, prefabs/scènes, animations et systèmes.
- Configurer Git LFS pour les assets volumineux si nécessaire, après validation. Exclure les caches, exports temporaires, secrets et fichiers générés inutiles.
- Si tu n'as pas accès à GitHub ou aux permissions d'écriture, prépare les changements localement et indique exactement ce qu'il reste à faire.

À chaque transmission, documenter : ce qui fonctionne, ce qui a changé, les fichiers concernés, les contrats à respecter, les tests effectués, les problèmes restants et les tâches suivantes. Si l'autre Claude est bloqué par ton travail, fournis d'abord une interface stable ou un placeholder.

### 2.4 Contrats communs entre carte et gameplay

La carte doit fournir des identifiants stables et des points d'intégration, sans imposer une dépendance forte aux scripts internes du terrain. Les deux développeurs doivent définir ensemble les formats réels avant implémentation.

| Donnée | Utilisation |
|---|---|
| DistrictId, nom du quartier, niveau recommandé, limites | Affichage du changement de zone et difficulté |
| BuildingId, type, district, entrée interactive, intérieur | Cambriolage et retour extérieur |
| InteractionId, type, position, conditions | Portes, fenêtres, objets, vendeurs, ATM |
| StationId, lignes, connexions, arrivée et départ | Téléportation dans le métro |
| SpawnId et SpawnType | Apparition initiale, sortie de prison, reprise |
| PedestrianNodes, VehicleRoutes, PolicePatrolNodes | Navigation des IA |
| RoadGraph et points d'intérêt | GPS, mini-carte et itinéraires |
| LootSpawns et vendeur compatible | Butin et revente |
| AnimationAnchor ou transform d'interaction | Alignement mains, corps, outils et objets |

Utilise de préférence des données configurables et des références explicites, plutôt que des positions codées en dur dispersées dans le gameplay. Documente l'unité de mesure, les axes, l'échelle, les conventions de noms et les identifiants. Prévois une validation des références manquantes et identifiants dupliqués.

## 3. Vision de la carte : Paris

### 3.1 Une représentation sélective et authentique

La ville représente Paris, mais il ne s'agit pas de reproduire chaque rue, chaque immeuble et chaque arrondissement. L'objectif est de recréer une sélection cohérente de quartiers, leurs monuments et les grandes voies qui les relient.

- Le quartier de **La Chapelle** est le point d'apparition initial et la zone du tutoriel.
- Les grands monuments reconnaissables doivent constituer des repères visuels et des destinations.
- Les axes routiers représentés doivent correspondre à de véritables axes parisiens, notamment l'avenue des Champs-Élysées.
- Ne pas inventer de nouvelles grandes routes présentées comme réelles. Toute compression spatiale de la ville devra conserver l'orientation et l'ordre des connexions réelles, être documentée et validée.
- Le joueur reste dans le réseau de rues et espaces jouables prévus ; il ne peut pas traverser des zones non modélisées pour couper à travers la carte. Utiliser des limites naturelles, des bâtiments et transitions crédibles plutôt que des murs invisibles abrupts.
- L'échelle, les temps de déplacement, la densité de bâtiments et la surface totale seront validés avant construction.
- Exploite en priorité le plan fourni dans le dépôt GitHub. Si le plan manque ou est incompatible avec une exigence, demande-moi de trancher.

### 3.2 Liste des monuments : validation obligatoire

Avant la moindre construction définitive, présente-moi la liste des monuments et lieux majeurs que tu proposes d'intégrer avec leur quartier, leur intérêt visuel et ludique, les axes à vérifier, les stations pertinentes et la priorité de production. Attends ma validation.

Liste **indicative à étudier**, non exhaustive et non encore validée :

- Basilique du Sacré-Cœur et Montmartre ;
- Tour Eiffel et Champ-de-Mars ;
- Arc de Triomphe et Champs-Élysées ;
- Musée du Louvre ;
- Cathédrale Notre-Dame ;
- Place de la Concorde ;
- Opéra Garnier ;
- Hôtel de Ville ;
- Les Invalides ;
- Panthéon ;
- Jardin du Luxembourg ;
- Place de la Bastille ;
- **Prison de la Santé**, obligatoire dans le projet pour la mécanique de détention.

Adapte cette sélection au plan GitHub et aux contraintes de production. N'ajoute pas tous ces lieux automatiquement. Priorise ceux qui composent le meilleur réseau de quartiers et de parcours. Montre les distances et temps de trajet en jeu estimés pour aider à décider.

### 3.3 Recherche et fidélité géographique

Pour la carte, consulte des données cartographiques et sources fiables. Utilise Google Street View pour étudier visuellement les grandes avenues, façades, proportions, ambiances urbaines, matériaux, mobilier et signalisation, si l'accès et les conditions d'utilisation le permettent. Ne copie pas directement les panoramas ou textures protégés dans les assets du jeu. Documente les sources et droits de réutilisation.

- Vérifier les noms, orientations, connexions et principales intersections des voies sélectionnées.
- Préparer d'abord un schéma global du réseau routier et du métro jouable.
- Comparer ce schéma au plan GitHub et faire valider la compression de Paris.
- Garder des points de repère cohérents et une silhouette parisienne reconnaissable.
- Modéliser les grandes voies, leurs trottoirs, intersections, passages piétons et façades avec une cohérence visuelle.
- Prévoir les points de navigation des joueurs, des passants, des véhicules et des policiers dès le blockout.
- Placer les limites de zone et les transitions de chargement sans casser la circulation.

Pour les bâtiments résidentiels, commerces braquables et zones de détention, utiliser des aménagements intérieurs originaux et fictifs, inspirés de styles architecturaux généraux. Ne reproduire ni plans privés, ni dispositifs de sécurité, ni zones sensibles d'installations réelles.

### 3.4 Construction des monuments avec Blender

**Avant de commencer, arrête-toi et préviens-moi pour que je fournisse Blender et les outils nécessaires.**

Pour chaque monument validé, suivre la chaîne de production suivante :

1. Créer une fiche dédiée : nom, références, taille, silhouette, style architectural et niveau de détail attendu.
2. Effectuer une recherche visuelle et réunir au moins **10 références extérieures distinctes**, couvrant autant que possible les différentes orientations accessibles publiquement.
3. Réunir suffisamment de références des espaces intérieurs publics lorsque cela est possible, afin de restituer leur style, ambiance, proportions et éléments caractéristiques.
4. Signaler les orientations ou espaces publics dont les références manquent au lieu d'inventer une fidélité impossible à vérifier.
5. Pour les sites sensibles ou espaces non publics, créer des intérieurs fictifs adaptés au gameplay.
6. Préparer un blockout à l'échelle convenue : proportions, entrées, volumes, circulation et collisions.
7. Faire valider le blockout avant les détails coûteux.
8. Construire le modèle proprement dans Blender : modularité, topologie adaptée au temps réel, UV, matériaux cohérents, pivots, noms et hiérarchie.
9. Créer des LOD ou mécanismes équivalents lorsque nécessaires ; optimiser la géométrie, les textures et les collisions.
10. Exporter au format approprié au moteur qui sera retenu et vérifier l'échelle, les matériaux, les collisions, les performances et les points d'interaction en jeu.
11. Faire valider l'apparence avec des captures comparatives et consigner les sources.

L'objectif est une très grande fidélité visuelle des monuments et des espaces accessibles au public, dans les limites des références, des droits et des performances. L'identité originale du jeu prime sur la copie d'assets existants.

### 3.5 Bâtiments accessibles et intérieurs

L'objectif de design est que **tous les bâtiments jouables soient accessibles**, et pas seulement des façades décoratives. Ne réduis pas silencieusement l'ambition ; si le coût d'un intérieur pour chaque immeuble est trop élevé, propose une solution et fais-la valider.

- Créer un ensemble de modules d'intérieurs (appartements, maisons modestes, résidences plus aisées, commerces, espaces publics).
- Varier les plans fictifs, matériaux, éclairages, mobilier et placements d'objets pour limiter les répétitions.
- Les intérieurs résidentiels s'inspirent d'images de décoration et d'architecture trouvées sur internet, sans reproduire des logements privés identifiables.
- Chaque bâtiment interactif doit posséder des portes, collisions, espaces praticables et points d'interaction compatibles avec le gameplay.
- Les habitants disposent de zones de déplacement, d'activités et de réactions cohérentes.
- Envisager le chargement à la demande des intérieurs pour limiter l'utilisation mémoire.
- Une fois un bâtiment ajouté, tester l'entrée, la sortie, l'interaction, les collisions, la navigation et la reprise de partie.

### 3.6 Panneaux directionnels et ambiance urbaine

Reproduire l'esprit de la signalétique parisienne : forme, couleurs, typographie similaire, présence et emplacement crédibles, tout en produisant nos propres modèles et textures. Les panneaux indiquent la direction des monuments et quartiers réellement connectés dans le jeu.

- Les directions doivent correspondre au réseau jouable et au GPS.
- Les inscriptions sont lisibles à une distance raisonnable.
- Ajouter mobilier urbain, trottoirs, éclairage, vitrines, espaces verts, circulation et autres détails selon les références et le budget de performance.
- Ne pas surcharger visuellement les voies au point de nuire à la navigation.

### 3.7 Métro

Le métro constitue un moyen rapide de rejoindre les monuments et les différents quartiers.

- Ne retenir que les stations utiles au réseau de jeu et reliées aux monuments sélectionnés.
- Les noms et les lignes du métro doivent être fidèles aux connexions réelles vérifiées ; ne pas inventer une ligne présentée comme réelle.
- Colin crée les stations, accès, intérieurs et points de départ/arrivée définis par contrat.
- Je réalise le système de téléportation et l'interface de sélection des destinations.
- Le menu liste les stations disponibles et les lignes/connexions pertinentes ; discuter de la gestion des correspondances.
- Prévoir un point d'arrivée sûr, des transitions propres et une protection contre les téléportations multiples.
- Gérer les situations liées à une poursuite, un contrôle, une arrestation ou une mini-épreuve active ; ces règles seront à valider.
- Des policiers peuvent patrouiller et effectuer des contrôles aléatoires dans les stations (voir section police).
- Les intérieurs sont des espaces de jeu fictifs cohérents, non une reproduction des zones techniques ou sensibles du métro réel.

### 3.8 Prison de la Santé

Intégrer la prison comme lieu identifiable, connecté au réseau routier retenu. La prison sert aussi de destination lors d'une arrestation.

L'extérieur peut être inspiré de références publiques ; les espaces de détention jouables, leur organisation et leur fonctionnement doivent être fictifs. L'intérieur doit permettre l'apparition du joueur arrêté, une courte attente, puis une interface de choix du lieu de réapparition. Aucune mécanique d'évasion n'est requise pour le moment.

## 4. Expérience globale du joueur et boucle de progression

Boucle centrale :

**Explorer → repérer une opportunité → commettre un vol fictif → gérer le risque → fuir ou terminer l'action → revendre → sécuriser son argent → améliorer son matériel → explorer un quartier plus difficile.**

Le joueur devient plus efficace grâce à son niveau et son équipement, pas en sautant artificiellement les étapes. Chaque nouvelle opportunité doit offrir une récompense cohérente avec sa difficulté.

Principes :

- La carte entière reste accessible à tous les joueurs, quel que soit leur niveau.
- Le niveau recommandé informe, mais ne ferme pas les quartiers.
- Les activités les plus difficiles peuvent exiger certains équipements.
- Le joueur choisit entre une approche discrète et une approche brutale, avec des risques et conséquences différents.
- Les premières minutes doivent donner un sentiment de réussite et de compréhension.
- Après le tutoriel, le joueur est libre, mais l'interface, le monde et les repères l'aident à trouver les activités.
- Récompenser le risque et la maîtrise, pas les bugs, le farm répétitif sans choix ou l'exploitation du système.
- La violence reste fictive et stylisée, au service des conséquences de gameplay, sans détails graphiques gratuit.

## 5. Tutoriel complet — quartier de La Chapelle

Le tutoriel est une séquence de jeu naturelle, courte et guidée, pas une succession de longs textes. Prévoir des objectifs persistants, des messages contextuels, une flèche de direction et un suivi des étapes. Chaque étape doit être testée aussi après échec, arrestation, déconnexion ou rechargement, selon le mode de jeu choisi.

### Étape 1 — Apparition

- Le joueur apparaît à La Chapelle avec une petite sacoche, peu ou pas d'argent et un équipement très basique.
- La ville présente immédiatement des passants, des véhicules et des comportements animés.
- Un message explique brièvement l'objectif : se faire de l'argent, progresser et éviter la police.
- L'interface présente seulement les informations nécessaires et explique les commandes au moment où elles deviennent utiles.
- Un passant adapté au tutoriel est disponible à proximité.

### Étape 2 — Premier vol à la tire

- Un texte indique au joueur de s'approcher derrière un passant et d'appuyer sur **E** quand l'interaction est disponible.
- Le PNJ s'arrête temporairement dans le cadre de l'interaction de jeu.
- Un mini-jeu circulaire apparaît : une aiguille ou barre tourne et une petite zone colorée indique le bon moment.
- Le joueur appuie au bon moment sur la touche indiquée.
- **Le premier vol du tutoriel doit toujours être réussi.** Faire en sorte que l'action attendue déclenche une réussite même si le timing est imparfait ; garder une présentation visuelle convaincante et pédagogique.
- Le mini-jeu se ferme, le PNJ repart naturellement, le joueur obtient un butin.
- Afficher la récompense et la mettre dans la sacoche, avec sa capacité et sa valeur.
- Aucun risque d'appel de police pour cette toute première réussite guidée.

### Étape 3 — Première revente

- Afficher une flèche et une destination sur la mini-carte vers un receleur dans une petite ruelle.
- Le receleur est un PNJ reconnaissable, placé dans la rue et disponible pour le début du jeu.
- Arrivé à proximité, le joueur appuie sur E pour ouvrir une interface claire de vente.
- Il sélectionne les objets à revendre ou vend l'ensemble de son butin.
- Les objets sont retirés de la sacoche et leur valeur est ajoutée à son argent liquide ; afficher la confirmation.
- Expliquer la différence entre objets volés, argent disponible et capacité d'inventaire.

### Étape 4 — Récolter assez d'argent

- Le joueur doit maintenant voler d'autres passants et revendre ce qu'il récupère pour pouvoir acheter un kit de crochetage.
- Cette fois, les vols peuvent réellement échouer.
- Garder une difficulté adaptée au débutant, avec une zone de réussite suffisamment généreuse.
- Montrer le prix de l'outil et la progression vers cet objectif.
- Fournir suffisamment de passants et de possibilités de revente pour ne pas imposer une longue attente.
- Cible proposée : quelques minutes de jeu actif, à ajuster après tests. Le nombre précis de vols et le prix du kit sont à équilibrer ensemble.
- Prévoir une méthode de récupération si le joueur n'a plus de butin, a perdu son argent ou doit réessayer.

### Étape 5 — Acheter le kit de crochetage

- Une fois la somme suffisante, afficher le chemin vers un vendeur de matériel.
- Mettre en avant le kit de crochetage de départ.
- Confirmer l'achat, débiter le prix une seule fois, ajouter l'objet et expliquer son utilisation.
- Lorsque l'achat est confirmé, guider le joueur jusqu'à sa première maison cambriolable.

### Étape 6 — Première maison

- Présenter la porte verrouillée et l'interaction disponible.
- Vérifier que le joueur possède le matériel requis.
- Lancer un mini-jeu de crochetage abstrait : une jauge se remplit et le joueur appuie plusieurs fois au bon moment.
- Une action réussie valide un segment ; tous les segments validés ouvrent la porte.
- La difficulté de cette première serrure est faible, mais un échec peut être suivi d'un nouvel essai. Définir les conséquences des ratés avec nous.
- Animer le joueur et la porte avec un alignement correct.
- Une fois dedans, présenter les objets interactifs, la capacité de la sacoche et les habitants.
- Les habitants sont des PNJ vivants qui peuvent détecter le joueur selon les règles de perception du jeu.
- Le joueur peut tenter une approche furtive, éviter les habitants et sortir discrètement, ou choisir une approche brutale avec des mécanismes de combat fictifs et une réaction policière accrue.
- Il peut prendre différents objets jusqu'à la limite de son inventaire. Ne force pas le joueur à vider le bâtiment entier.
- Inviter ensuite le joueur à quitter le lieu et à revendre son butin.

### Étape 7 — Fin du tutoriel

- Après le premier cambriolage suivi d'une revente réussie, afficher un court message de fin.
- Débloquer/mettre en avant les activités libres : autres logements, achats d'équipement, zones commerciales et banque.
- Donner un objectif facultatif de découverte du quartier suivant, sans enfermer le joueur dans une suite de missions obligatoires.
- Expliquer les avertissements de niveau de quartier, les lieux de revente et le fonctionnement du risque policier.
- Enregistrer la progression. Ne pas redémarrer tout le tutoriel à chaque connexion.
- Permettre de relire les commandes ou conseils essentiels.

## 6. Gameplay — systèmes fondamentaux

### 6.1 Contrôle du joueur et interaction

- Déplacement fluide, course, rotation, caméra stable, collisions, transitions d'état cohérentes.
- Discuter du point de vue (troisième personne ou autre), du moteur, des contrôles clavier/souris et manette avant implémentation.
- Touche E pour les interactions principales, avec indication contextuelle.
- Une seule interaction prioritaire à la fois pour éviter de déclencher simultanément plusieurs objets.
- Interdire les interactions incohérentes : joueur arrêté, trop loin, mini-jeu déjà actif, objet indisponible.
- Prévoir annulation, retour à l'état normal et nettoyage en cas d'interruption.
- Faire en sorte que le joueur comprenne immédiatement pourquoi une interaction est indisponible.

### 6.2 Vol à la tire

Conditions de lancement : PNJ éligible, joueur suffisamment proche dans son dos selon les règles abstraites du jeu, cible disponible, capacité d'inventaire restante et absence d'interaction concurrente.

Le mini-jeu doit être paramétrable : vitesse de rotation, largeur de la zone de réussite, difficulté du PNJ, délai maximum et modificateurs d'équipement ou progression à valider.

**Réussite :** attribution du butin une seule fois, intégration dans la sacoche, animation et feedback visuel, PNJ qui reprend son chemin sans se rendre compte du vol.

**Échec :** aucun butin, PNJ qui se retourne avec surprise ou colère, prend peur et fuit ; une petite chance de signaler le joueur à la police. Les PNJ aisés et les zones difficiles peuvent augmenter la probabilité de réaction dans le cadre des règles du jeu.

Prévoir des temps de récupération sur les cibles pour éviter la répétition immédiate du même PNJ. Gérer arrêt, disparition ou interruption de la cible. Tester plusieurs taux de réussite et assurer la jouabilité avec différentes fréquences d'images.

### 6.3 Inventaire et butin

Le joueur dispose d'une petite sacoche au départ, qu'il peut améliorer.

- Chaque objet possède un identifiant, nom, icône originale, catégorie, valeur, rareté, encombrement ou poids (à choisir) et provenance au sens du jeu.
- Exemples fictifs : téléphone, montre, portefeuille, objet décoratif, bijou, petit appareil électronique.
- Le type de PNJ, le quartier et le bâtiment déterminent les tables de butin configurables.
- Afficher clairement les objets acquis, leur valeur estimée et la capacité restante.
- Si la sacoche est pleine, empêcher les acquisitions supplémentaires avec un feedback clair ; ne pas supprimer un ancien objet silencieusement.
- Prévoir une interface de consultation et définir la possibilité de jeter des objets.
- Distinguer équipement, consommables, objets volés et argent.
- Empêcher la duplication du butin, le double ramassage et la double vente.
- Prévoir une persistance selon le mode de jeu retenu.

### 6.4 Crochetage et cambriolages

Utiliser un mini-jeu original, entièrement fictif et sans lien avec les techniques de manipulation de véritables serrures.

- Le crochetage nécessite un équipement compatible.
- Le joueur réalise une suite de pressions au bon moment sur une jauge animée.
- Plus la serrure virtuelle est difficile, plus le nombre de segments ou la précision peuvent augmenter.
- La difficulté, les conséquences d'échec et la durabilité du matériel doivent être configurables et équilibrées.
- Prévoir une alternative de force sous forme d'interaction abstraite, par exemple un bris de fenêtre virtuelle, plus bruyante et plus risquée, si validée.
- Ne jamais débloquer physiquement la porte tant que la réussite n'est pas confirmée.
- Synchroniser les états porte verrouillée, déverrouillée, ouverte, fermée et éventuelle réinitialisation.
- Les habitants possèdent des comportements de perception, suspicion, peur et signalement.
- Les objets peuvent être fouillés ou ramassés avec des animations adaptées.
- Assurer la sortie du bâtiment, y compris si une interaction est interrompue.
- Réinitialisation du logement, des occupants et du butin à gérer selon le mode de jeu, sans qu'un joueur puisse collecter des récompenses infinies instantanément.

### 6.5 Braquage des supérettes

Après le quartier de départ, le joueur découvre des supérettes qui nécessitent une arme dans le jeu.

S'inspirer uniquement des principes généraux de tension, réaction de PNJ, récompense et poursuite présents dans les jeux d'action. Créer notre propre système.

- Commerce disponible, caissier PNJ, interaction de braquage accessible si équipement requis.
- Le caissier réagit visuellement à la menace fictive : peur, mains levées et animation contextuelle.
- Une séquence de jeu abstraite se déclenche avec une durée et un risque paramétrables.
- Récompense attribuée uniquement si l'objectif virtuel est validé.
- Le signalement et le niveau de recherche peuvent évoluer selon les actes et la durée totale du braquage.
- L'interaction peut être interrompue par une fuite, une arrestation, la perte de la cible ou un changement d'état.
- Prévoir un cooldown et une réinitialisation cohérente.
- Éviter toute reproduction de procédures, horaires, vulnérabilités ou dispositifs de sécurité réels.

### 6.6 Activités plus avancées

Étendre progressivement le gameplay à des logements plus riches, des boutiques, bijouteries et banques fictives. Les mécanismes de vol de haut niveau seront définis avec nous après validation de la boucle fondamentale.

- Chaque catégorie possède une difficulté, du butin, des outils requis et un niveau de risque.
- Introduire des mini-jeux, conditions et objectifs originaux plutôt que simplement augmenter les gains.
- Les lieux sont des décors de jeu fictifs, même dans un quartier reconnaissable de Paris.
- Les activités difficiles offrent une récompense supérieure sans rendre les activités simples inutiles.
- Ne pas développer des braquages complexes avant que la progression, la police, l'inventaire et les sauvegardes soient fiables.

### 6.7 Combat et équipement

Le joueur peut acquérir progressivement des outils, sacoches et armes fictives de jeu.

- Prévoir des interactions d'achat, d'équipement, de rangement et de changement d'objet.
- Les actions de combat doivent présenter des animations et contrôles cohérents, avec des impacts de gameplay clairs.
- Les réactions des PNJ à une menace, à un combat ou à la fuite doivent être adaptées.
- La violence augmente les conséquences de la recherche policière.
- Définir les catégories d'équipement, leurs conditions d'achat, leurs améliorations et leurs valeurs avec nous.
- Ne pas ajouter de contenus graphiques extrêmes ni de détails techniques réels d'armes.

### 6.8 Revente, boutiques et économie

- Receleur de rue dans une petite ruelle de La Chapelle ; d'autres points de revente sont proposés par quartier si nécessaire.
- Les vendeurs ont des interfaces cohérentes : prix, quantité, capacité, matériel possédé et confirmation.
- Les objets revendus disparaissent de l'inventaire lors de la transaction et l'argent est attribué exactement une fois.
- Les boutiques proposent matériel de crochetage, sacoches, équipement et armes de jeu selon la progression.
- Paramétrer les prix, butins, probabilités et exigences de niveau dans des données centralisées.
- Simuler les revenus raisonnables par minute et le nombre moyen d'actions pour acheter l'équipement suivant.
- Éviter la progression excessivement lente, les objets obligatoires inaccessibles et l'inflation incontrôlée.

## 7. Quartiers et progression

### Stade initial

La Chapelle : passants, premiers logements, receleur, vendeur de matériel, quelques services et le tutoriel. Zone simple et lisible. Le joueur doit y apprendre l'intégralité de la boucle de base.

### Stade intermédiaire

Quartiers connectés offrant des logements plus riches et des supérettes. Exigences d'équipement, difficulté des mini-jeux, valeur des objets et attention policière augmentent progressivement.

### Stade avancé

Quartiers à forte valeur de butin, commerces spécialisés, bijouteries et banques fictives. Accès géographique ouvert à tous, mais activités nécessitant davantage de matériel, maîtrise et préparation virtuelle.

Les noms, limites, niveaux et valeurs de chaque quartier seront définis avec Colin à partir du plan validé. Ne pas inventer de hiérarchie finale sans consultation. Prévoir un tableau de configuration avec : nom, identifiant, niveau recommandé, types d'activités, équipements requis, table de butin, difficulté des PNJ, difficulté des mini-jeux, points de revente, accès métro, services et densité de population.

### Message de transition

Quand le joueur change de quartier, afficher un message discret :

> Quartier : [Nom du quartier]  
> Niveau recommandé : [Niveau]

- Déclencher à l'entrée, pas continuellement lorsque le joueur reste sur place.
- Éviter les clignotements lorsque le joueur longe une frontière (temporisation/hystérésis).
- Un niveau insuffisant avertit le joueur mais ne l'empêche pas d'entrer.
- Afficher le quartier actuel sur la mini-carte et la carte générale.
- Le niveau du joueur est une progression à définir : expérience gagnée, seuils et éventuels avantages. Ne pas le confondre avec l'argent.

## 8. Police, criminalité, arrestation et prison

### 8.1 Indicateur de recherche

Créer un compteur de criminalité en haut de l'interface, avec une identité visuelle originale, facile à comprendre. Il exprime le niveau de recherche actif du joueur, non les statistiques historiques.

États proposés à équilibrer :

| État | Conséquence ludique |
|---|---|
| Aucun | Patrouilles normales, aucune recherche active |
| Faible | Signalement éventuel, policiers proches plus attentifs |
| Moyen | Recherche et poursuite actives |
| Élevé | Davantage d'agents et de ressources fictives mobilisés |
| Critique | Poursuite importante et forte pression de jeu |

- Augmenter selon les événements de gameplay : vol signalé, braquage, violences, fuite de contrôle.
- Ne pas faire apparaître des policiers omniscients ou instantanément au contact du joueur.
- Définir les règles de signalement, perception, recherche, perte de contact et diminution du niveau.
- La gravité et les ressources mobilisées sont réglables dans des données.
- Afficher une différence nette entre suspicion, recherche et arrestation.
- Éviter qu'un PNJ appelle la police plusieurs fois pour un même événement.

### 8.2 IA des policiers

Créer un système d'états clair : patrouille, réaction à un signalement, déplacement, investigation virtuelle, poursuite, perte de contact, retour à la patrouille et arrestation.

- Utiliser les systèmes de navigation compatibles avec le moteur.
- Les policiers se déplacent naturellement, évitent les obstacles, réagissent aux événements du monde et ne traversent pas les murs.
- Limiter le nombre d'IA actives, les calculs de chemins et les mises à jour selon la proximité du joueur.
- Faire en sorte que les poursuites soient amusantes et lisibles, sans simuler les procédures opérationnelles réelles.
- Les zones de circulation, les intérieurs et le métro doivent gérer les changements d'état de façon cohérente.
- Tester les situations où le joueur perd le contact, entre dans un intérieur ou atteint une limite de carte.

### 8.3 Arrestation, amendes et détention

Si le joueur ne parvient pas à échapper à la police et que les conditions d'arrestation du jeu sont réunies :

1. Arrêter les interactions en cours et les transitions incompatibles.
2. Appliquer les conséquences une seule fois.
3. Retirer une partie de l'argent liquide selon une règle chiffrée à équilibrer.
4. Définir avec nous le traitement du butin et du matériel lors d'une arrestation.
5. Envoyer le joueur dans l'espace de détention fictif à la prison de la Santé.
6. Afficher le temps de détention restant.
7. La détention doit être courte, suffisamment conséquente sans rendre le jeu frustrant.
8. À la fin, afficher un menu proposant des points de réapparition valides.
9. Après sélection, replacer correctement le joueur et remettre son état de recherche à un état cohérent.

Ne pas rendre l'argent négatif. L'argent sécurisé en banque est distinct de l'argent liquide. Empêcher de relancer plusieurs fois une arrestation pour le même événement. Prévoir que le joueur ne puisse esquiver la conséquence en rechargeant la partie.

### 8.4 Contrôles dans le métro

Des policiers sont présents dans certaines stations.

- Petite probabilité configurable de déclencher un contrôle lors du passage du joueur, avec délai de récupération pour éviter le harcèlement.
- Si le joueur accepte le contrôle et transporte des objets volés, ceux-ci sont confisqués et une amende de jeu est appliquée.
- S'il ne possède aucun objet interdit par les règles du contrôle, il peut continuer.
- Le joueur peut choisir de courir durant le contrôle ; une poursuite de jeu commence alors.
- Si le joueur est attrapé, l'arrestation et la détention s'appliquent.
- L'interface explique clairement les états du contrôle et ses conséquences.
- Gérer les contrôles en cours lors d'une téléportation, d'une arrestation, d'un changement d'état ou de sortie de station.

## 9. Banque et distributeurs ATM

Le joueur peut mettre son argent en sécurité pour réduire les pertes en cas d'arrestation. Il dispose de deux soldes distincts : **argent liquide** et **argent sécurisé**.

- Placer des ATM dans de nombreux endroits utiles de la carte, clairement reconnaissables et marqués sur la mini-carte.
- Interagir avec E pour ouvrir le menu.
- Afficher les soldes, proposer un dépôt et un retrait, avec une validation du montant.
- Ne pas autoriser montant négatif, montant supérieur au solde ou transaction multiple simultanée.
- Les dépôts et retraits sont atomiques : aucun argent ne doit être créé, perdu ou dupliqué par erreur.
- Les fonds déposés sont protégés de la pénalité ordinaire d'arrestation.
- Définir si les achats sont uniquement en liquide ou acceptent un paiement sécurisé.
- Définir si une amende supérieure au liquide disponible devient limitée au solde ou suit une autre règle validée.
- Afficher une confirmation de transaction et gérer l'interruption.

Les ATM servent à la mécanique bancaire du joueur. Un éventuel braquage d'une banque est un système distinct, fictif, qui sera conçu plus tard.

## 10. Mini-carte, GPS et interface

### HUD permanent

- Indicateur de criminalité/recherche.
- Argent liquide, éventuellement argent sécurisé accessible via un menu.
- Sacoche et capacité restante.
- Niveau/progression.
- Quartier actuel et mini-carte.
- Infos contextuelles d'interaction.
- Objectif actif si nécessaire.

Ne pas encombrer l'écran ; créer une interface originale, avec une hiérarchie visuelle lisible.

### Mini-carte et GPS

- Afficher la position et l'orientation du joueur.
- Identifier les quartiers, routes principales et services.
- Icônes spécifiques pour receleurs, marchands, ATM, stations et destinations actives.
- Afficher un trajet calculé sur le réseau jouable, particulièrement pendant le tutoriel.
- La flèche de guidage correspond au prochain point utile et ne guide pas à travers les bâtiments ou zones impossibles.
- Recalculer le trajet si le joueur s'éloigne.
- Prévoir une carte générale consultable et un choix de destination, à valider.
- Permettre un suivi lisible dans les intérieurs et stations (affichage adapté ou masquage cohérent).
- Faire correspondre signalétique physique et données du GPS.
- Éviter de révéler des cibles non découvertes si nous retenons un système de découverte progressive.

### Accessibilité

Messages courts et clairs, contrastes suffisants, pas d'information reposant uniquement sur une couleur, touches configurables si possible et mini-jeux lisibles. Étudier une option d'assistance au timing sans supprimer la progression.

## 11. Ville vivante et intelligence artificielle

### 11.1 Passants

Les PNJ doivent donner l'impression d'une vie urbaine autonome, pas d'objets placés uniquement pour être volés.

- Profils variés, apparences originales, rythmes de marche et petites activités.
- Navigation le long des trottoirs et espaces piétons, attente et traversées adaptées.
- Destination, changement de direction, pauses et interactions décoratives simples.
- Réactions aux obstacles, proximité d'autres PNJ et présence du joueur.
- Animation d'attente et transitions naturelles.
- Population ajustée à chaque type de quartier.
- Apparition et disparition discrètes, hors vue directe lorsque possible.
- Pas de clones trop visibles ni de regroupements involontaires.
- Le profil du PNJ peut influencer sa table de butin, difficulté de vol et réaction.

### 11.2 Réactions aux événements du joueur

Définir des états et transitions cohérents : calme, activité, interaction, surprise, inquiétude, peur, fuite et signalement. Un PNJ qui subit un échec de vol se retourne, marque une réaction et fuit ; un PNJ menacé peut manifester de la peur conformément au système de jeu. Un PNJ plus aisé peut avoir davantage de chance de signaler le joueur, selon l'équilibrage.

- Jouer la réaction avant ou pendant la retraite sans provoquer de blocage.
- Éviter les animations contradictoires (courir tout en jouant une animation statique, passer immédiatement du calme à une téléportation).
- Les réactions doivent être compréhensibles visuellement, même avant l'ajout du son.
- Les habitants d'une maison disposent de routines de déplacement adaptées à l'intérieur.
- Les comportements de perception sont des règles de gameplay réglables, non une simulation exploitable de vulnérabilités réelles.

### 11.3 Véhicules

- Circulation de PNJ en voiture afin de rendre les grandes avenues animées.
- Suivre un réseau compatible avec les voies et intersections de Colin.
- Gestion simple du trafic, espacements, virages, arrêts et réactions aux obstacles.
- Éviter les collisions permanentes, véhicules immobilisés sans fin et apparitions sous les yeux du joueur.
- Densité et distance de simulation adaptables aux performances.
- Le contrôle de voitures par le joueur n'est pas décidé ; poser la question avant de le développer.

### 11.4 Architecture IA et performance

Séparer logique de décision, navigation, perception, animation et données de profil autant que possible. Utiliser une fréquence de mise à jour adaptée à la distance et la pertinence. Les PNJ proches ou importants sont plus détaillés ; les plus lointains utilisent une simulation simplifiée. Prévoir statistiques de débogage : nombre de PNJ, chemins actifs, temps de calcul, états bloqués et ressources consommées.

## 12. Animations — priorité de qualité

L'animation doit être un pilier du projet. Nous voulons un jeu fluide, harmonieux, crédible et agréable à regarder. **Préviens-moi avant de commencer la production d'animations afin que je te fournisse Blender et les outils nécessaires.**

### Animations du joueur à prévoir

- Attente, respiration, marche, course, accélération, décélération, changement de direction, retournement.
- Gestes d'interaction, prise d'objet, rangement dans la sacoche, revente et achat.
- Approche du PNJ, début/fin du mini-jeu de vol, réaction de réussite ou d'échec.
- Crochetage fictif, action sur une poignée, ouverture de porte et changement d'état après interruption.
- Interaction de bris de fenêtre virtuelle.
- Équipement/rangement d'objets, animations de visée et d'action de combat de jeu, réactions et transitions.
- Interactions avec l'ATM, le métro et la prison.

### Animations des PNJ à prévoir

- locomotion variée, arrêt, hésitation, consultation d'objet, attente et gestes de vie quotidienne ;
- réactions au vol raté : retournement, surprise, peur/colère puis fuite ;
- réactions à la menace : recul, posture de peur, mains levées ou autres gestes adaptés ;
- activités des habitants, gestes des vendeurs ;
- déplacements, recherche et arrestation des policiers.

### Normes techniques et artistiques

Une fois le moteur et le format des personnages connus :

- Définir un rig/squelette compatible et un catalogue de clips avec des noms stables.
- Prévoir des mélanges de locomotion et transitions sans coupures.
- Gérer la synchronisation entre position/orientation du personnage, objets, mains et animation.
- Utiliser des points d'ancrage et, si pertinent, IK, couches d'animation et événements de clip.
- Éviter le glissement des pieds, les mains traversant l'objet, les mouvements décalés et les téléportations.
- Synchroniser l'attribution du butin, l'ouverture de porte et les changements d'état avec les événements de jeu.
- La logique de gameplay doit rester sûre même si un événement d'animation manque ou si l'action est annulée.
- Tester les transitions : aucune animation ne doit immobiliser définitivement le joueur ou un PNJ.
- Tester à plusieurs fréquences d'images et dans les espaces étroits.
- Prévoir des variations et du polissage après validation des mécaniques, plutôt qu'attendre la perfection de tous les clips avant les premiers tests.
- Vérifier les droits des références et assets d'animation.

## 13. Effets sonores — ne pas développer maintenant

Je te fournirai un outil dédié lorsque nous travaillerons le son. Avertis-moi avant de commencer cette phase.

Pour l'instant :
- Ne cherche pas à produire, importer ou générer les effets sonores.
- Concentre-toi sur la carte, le gameplay, les IA, l'interface et les animations.
- Tu peux prévoir des événements de code permettant l'intégration future de l'audio, sans ajouter de ressources audio : interaction, pas, véhicule, réussite/échec, alerte, porte, boutique, métro.
- L'absence temporaire d'audio ne doit pas empêcher les tests.
- N'utilise pas non plus de musique protégée provenant des jeux de référence.

## 14. Architecture et qualité technique

Ne choisis pas le moteur, le langage, la plateforme, la bibliothèque réseau ou la structure définitive sans examiner le dépôt et obtenir les réponses nécessaires. Roblox est une référence de gameplay dans ce projet, pas une confirmation du moteur.

Propose une architecture modulaire adaptée à l'environnement choisi :

- Player / Interaction ;
- Characters / NPC / Navigation ;
- Pickpocket / Lockpick / Robbery ;
- Inventory / Items / Loot ;
- Economy / Bank / Vendors ;
- Police / Wanted / Arrest ;
- Tutorial / Objectives / Progression ;
- District / World / Buildings / Metro ;
- UI / Map / GPS ;
- Animation ;
- Persistence ;
- Testing / Debug.

Les noms sont des responsabilités conceptuelles, pas une obligation de réorganiser le dépôt.

### Données et événements

- Définir un registre des objets, des équipements, des quartiers, bâtiments et activités.
- Centraliser les valeurs de configuration avec unités et valeurs par défaut.
- Utiliser des événements explicites (par exemple TheftSucceeded, TheftFailed, LootCollected, SaleCompleted, DistrictChanged, WantedChanged, ArrestCompleted, MetroTravelCompleted, TutorialStepCompleted) adaptés aux conventions du moteur.
- Assurer qu'un événement ne verse pas deux fois une récompense ou n'applique pas deux fois une pénalité.
- Documenter les responsabilités de chaque système.
- Éviter les dépendances circulaires et les références fragiles entre scènes.

### Sauvegarde et mode de jeu

Déterminer s'il s'agit d'un jeu solo, coopératif ou multijoueur. La présence de deux développeurs ne signifie pas automatiquement que le jeu est multijoueur.

- Spécifier les données persistantes : progression du tutoriel, niveau, expérience, inventaire, équipement, argent liquide, solde bancaire et autres informations validées.
- Prévoir la version des sauvegardes, leur migration, et le comportement si une donnée manque.
- Définir les règles de persistance du monde, des bâtiments, des PNJ et des cooldowns.
- Si multijoueur : validation autoritaire des transactions, gains, inventaires, changements d'état, arrestations et récompenses ; ne pas faire confiance aux valeurs envoyées par le client.
- Si multijoueur : gérer deux joueurs interagissant avec la même cible, les déconnexions en cours d'action et la concurrence des transactions.
- Ne pas introduire prématurément une infrastructure trop complexe avant d'avoir validé le mode de jeu.

### Performance

- Utiliser la modularité, le chargement par zones et des budgets adaptés au moteur.
- Mesurer la mémoire, les performances CPU/GPU, la navigation et la population.
- Vérifier que la mini-carte, le GPS et les IA ne recalculent pas inutilement à chaque image.
- Prévoir LOD, instanciation, optimisation des matériaux et chargement d'intérieurs si nécessaire.
- Fixer les objectifs de FPS et machines cibles après discussion. Ne pas promettre un résultat sans mesures.

## 15. Plan de production proposé

### Phase 0 — Cadrage commun

- Lire et vérifier le dépôt, le plan GitHub et les outils disponibles.
- Poser les questions prioritaires.
- Confirmer moteur, plateforme, perspective et mode de jeu.
- Produire la liste des monuments, le découpage des quartiers et le schéma général des axes/stations à faire valider.
- Se répartir les tâches avec Colin via GitHub.
- Valider les contrats de données et conventions.

### Phase 1 — Prototype jouable en parallèle

Colin : blockout de La Chapelle, rues, limites, première maison, intérieur fictif, ruelle du receleur et emplacements de points d'interaction.

Moi : joueur, interagir avec E, premiers PNJ, mini-jeu de vol, sacoche, butin, revente, argent, achat de kit et mini-jeu de crochetage.

Objectif commun : jouer une version fonctionnelle du trajet tutoriel complet avec des assets temporaires. Pas besoin d'attendre Paris entier.

### Phase 2 — Tutoriel et boucle complète

- Tutoriel guidé, première réussite garantie, difficulté ensuite réelle.
- Cambriolage, habitants, revente, fin du tutoriel.
- Mini-carte, GPS, quartier actuel et interface.
- Première version de la police, arrestation, emplacement provisoire de prison, ATM.
- Sauvegarde et tests de reprise.
- Animations fonctionnelles puis amélioration après accès à Blender.

### Phase 3 — Second quartier et progression

- Axes vérifiés, première connexion entre quartiers.
- Supérettes et équipement requis.
- Indicateur de niveau recommandé.
- Progression de l'économie, équipement et amélioration de sacoche.
- Système de métro, contrôles et réapparition depuis la prison.

### Phase 4 — Production de la carte et contenus avancés

- Monuments validés, références documentées, modèles Blender après autorisation.
- Intérieurs, quartiers supplémentaires, routes, panneaux et stations.
- Bijouteries et banques fictives avec systèmes de jeu originaux.
- Augmentation de la qualité visuelle, variété de population et animation.

### Phase 5 — Polissage et performance

- Animation avancée, réactions, transitions, alignements.
- Équilibrage complet, test du parcours novice-avancé et situations d'échec.
- Optimisation, corrections, sauvegardes et accessibilité.
- Intégration du son uniquement après mon autorisation et réception de l'outil audio.

À la fin de chaque phase, présenter une version testable, les critères remplis, les problèmes connus, les décisions restantes et le prochain lot. Les phases peuvent se chevaucher lorsque les contrats sont stables, sans bloquer l'autre développeur.

## 16. Critères de validation et tests

Ne déclare pas une fonctionnalité terminée sans test. Mettre à jour la documentation et ajouter des tests automatiques quand c'est possible ; compléter par des tests manuels en jeu.

| Fonction | Critère minimal |
|---|---|
| Tutoriel | Un nouveau joueur apparaît à La Chapelle, réussit son premier vol à coup sûr, revend, achète le kit, cambriole et atteint la fin |
| Vol | E déclenche uniquement sur une cible valide ; résultat correct ; aucun double butin ; PNJ réagit à l'échec |
| Inventaire | Capacité respectée, objets et valeurs correctement mis à jour |
| Revente / achat | Transaction cohérente, aucun double débit ou double crédit |
| Crochetage | Jauge, plusieurs segments, réussite et échec fiables ; porte synchronisée |
| Maison | Entrée, objets, habitants, sortie et retour au jeu libre fonctionnent |
| PNJ | Passants et véhicules circulent, réagissent et ne restent pas bloqués |
| Supérette | Équipement requis, séquence de jeu valide, récompense et risque cohérents |
| Police | Niveau de recherche évolutif, poursuite, arrestation et retour au jeu |
| Prison | Pénalité unique, courte détention, choix d'un spawn et réapparition valide |
| Métro | Stations sélectionnables, téléportation fiable, contrôle, amende/confiscation ou poursuite |
| Banque | Dépôt/retrait corrects ; argent sécurisé conservé selon la règle validée |
| Quartier | Accès ouvert, nom et niveau recommandé affichés sans répétition excessive |
| GPS | Itinéraire sur les axes jouables, recalcul valide, panneau/destination cohérents |
| Animations | Pas de blocage, de glissements importants ni de transitions abruptes |
| Carte | Axes réels vérifiés, repères identifiables, intérieurs jouables et limites cohérentes |
| Sauvegarde | Reprise sans perte/duplication et tutoriel non redémarré inutilement |
| GitHub | Branche attribuée, intégration sans écraser le travail de Colin ou le mien |

Tester également : inventaire plein, pas assez d'argent, cible disparue, déplacement pendant mini-jeu, porte déjà ouverte, action annulée, changement de zone, arrestation pendant tutoriel, reprise de partie, perte du contact avec un PNJ, double-clic dans un magasin, téléportation concurrente et FPS faibles. En multijoueur, ajouter les cas de concurrence et déconnexion.

## 17. Questions à me poser avant les grandes décisions

Commence par les questions bloquantes, puis pose les autres quand elles deviennent nécessaires. N'exige pas que nous ayons toutes les réponses avant de faire un prototype raisonnable.

### Questions prioritaires

1. Quel moteur/éditeur utilisons-nous (Roblox Studio, Unity, Unreal, Godot, autre) ? Quelle version et quel langage ?
2. Le dépôt GitHub existe-t-il déjà ? Quel est le lien, la branche principale et le chemin du plan de carte ?
3. À quel développeur es-tu connecté : Colin ou moi ? Quels fichiers/changements sont déjà faits ?
4. Le jeu est-il solo, coopératif ou multijoueur ? Combien de joueurs par partie si multijoueur ?
5. Vue à la troisième personne, première personne ou autre ? Plateformes cibles ?
6. Quel style graphique souhaitons-nous : réaliste, semi-réaliste, stylisé ? Exemples visuels autorisés et objectifs de performance ?
7. Quelle échelle de Paris et quels quartiers/monuments sont prioritaires ? Valider le plan avant les modèles définitifs.
8. Quels équipements, outils et fichiers Blender seront disponibles ? Quand puis-je te les transmettre ?

### Questions de gameplay et équilibrage

9. Quel ton de jeu et niveau de violence stylistique voulons-nous ?
10. Quelle expérience/niveau, quels paliers, et quels avantages ?
11. Quelle valeur de départ, coût du kit, capacité de sacoche et durée idéale du tutoriel ?
12. Faut-il que les outils s'usent ou se cassent ? L'amélioration dépend-elle du niveau, de l'argent ou des deux ?
13. Le joueur pourra-t-il conduire, acheter ou seulement observer les voitures de PNJ ?
14. Quel système de combat fictif, de santé et de réapparition souhaitons-nous ?
15. Quel délai de prison et quel pourcentage de liquide perdu ? Que devient le butin et l'équipement ?
16. Comment se termine une recherche policière ? Quelles règles de contrôle dans le métro ?
17. Le métro est-il gratuit, payant ou conditionné à la progression ? Les stations nécessitent-elles une découverte préalable ?
18. Les recettes des activités et les prix sont-ils fixes, aléatoires ou variables selon les zones ?
19. Le butin des maisons est-il personnel ou partagé, et comment se régénère-t-il ?
20. Quelles données voulons-nous sauvegarder ? Que devient le joueur lorsqu'il quitte une partie en cours d'action ?
21. Les magasins et receleurs sont-ils ouverts en permanence ?
22. Quel volume d'intérieurs pouvons-nous réellement produire ? Valider les moyens de rendre tous les bâtiments jouables accessibles.
23. Faut-il un cycle jour/nuit, de la météo, une carte générale, des points d'intérêt à découvrir ou des missions secondaires ? Ce sont des propositions, pas des exigences automatiques.

## 18. Ce que tu dois faire dès ton premier message

1. Résume la vision sans réécrire tout le cahier des charges.
2. Examine le dépôt et indique ce que tu as réellement trouvé.
3. Demande à quel développeur tu es rattaché si nécessaire.
4. Pose les questions prioritaires qui restent sans réponse.
5. Propose la répartition des premières tâches, leurs dépendances et les contrats partagés.
6. Prépare une liste argumentée de monuments et un plan de validation de la carte à partir du plan GitHub, avec les recherches nécessaires. Ne commence pas les modèles définitifs.
7. Définis la première version jouable de La Chapelle et ses critères de validation.
8. Identifie les outils manquants et attends mon autorisation avant de commencer la modélisation ou les animations avec Blender.
9. N'entreprends aucun travail audio.
10. Lorsque les décisions sont validées, commence par de petites tâches testables, puis publie les transmissions utiles pour l'autre Claude Code.

Notre priorité : **un prototype jouable, agréable et cohérent, développé ensemble, puis une ville parisienne de qualité, des animations fluides et une progression de plus en plus riche.**
