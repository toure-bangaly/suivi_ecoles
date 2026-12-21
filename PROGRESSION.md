# Progression : reconstruction de Lnclass Intelligent

> Journal de la reconstruction, pour reprendre le travail à chaque session.
> Projet : `suivi_ecoles` (Ruby on Rails 8 + PostgreSQL), sur Ubuntu.

## Où on en est (mis à jour le 2026-12-21)

| Étape | Sujet | État |
|---|---|---|
| 0 | Outils (Ruby, Rails, PostgreSQL, Git, VS Code) | fait |
| 1 | Cadrer le besoin (8 critères) | fait |
| 2 | Merise (dictionnaire, RG, MCD, MLD) | fait |
| 3 | Bases Ruby/Rails + tables membres, ecoles | fait |
| 4 | CRUD école (index, show, new/create, edit/update) | fait |
| 5 | Relations : tables contacts et echanges | fait |
| 6 | Relances datées + validations | fait |
| 7 | Liste "À relancer" et tests | fait (4 méthodes OK, route/contrôleur/vue, tests 12/12) |
| 7b | Harmoniser les étapes (valeurs + validation + select) | fait (validation + select, tests verts) |
| 7c | Gérer les relances (create/update + liste sur show) | fait (2 tests contrôleur) |
| 7d | `motif_perte` (validation + champ conditionnel + show) | fait |
| 8a | Authentification (téléphone + code 4 chiffres) | fait (20 tests verts) |
| 8b | Rôles et autorisations (terrain / admin) | fait (filtre par rôle, responsable auto/choisi, 22 tests verts) |
| 8c | Gestion membres (admin crée terrain) | fait (routes/contrôleur/vues, rôle forcé terrain, accès admin) |
| 8d | Artefacts Merise : GDF, GOE, MCT | fait (GOE sans règles d'émission, MCT branché comme GOE, GDF en schéma) |
| 8e | MOT (organisation des traitements) | fait (tableau 11 PF, schémas MCT reliés, acteurs/lieux/ressources) |
| 8f | MPD (Modèle Physique de Données) | fait (5 tables Merise vérifiées, 2026-12-14) |
| 8g | Refonte étape + nouveaux champs école | fait (Abonnée, statut/type_ecole/cycle/drena/nombres, tests 22/22) |
| 9 | Appeler une IA depuis le code (OpenRouter) | fait (2026-12-21, clé valide, 4 boutons testés, dictée Chrome) |
| 10 | Git, GitHub, mise en ligne | fait (app live sur Render, 1er admin prod créé, connexion OK) |
| 11 | Mise en forme professionnelle (thème clair bleu) | fait (2026-12-19, layout + vues + CSS, tests verts) |

Dernier commit de code : `fd5907d` "Étape 9 : OpenRouter, PRG des boutons IA et dictée Chrome" (après `6de9f8f` "Étape 9 : appels IA, dictée et refonte interface"); ce journal est commité à part juste après. Remote : `origin` https://github.com/toure-bangaly/suivi_ecoles.git (main). URL : https://suivi-ecoles.onrender.com . Déploiement Render vérifié le 2026-12-21 (route `POST /ecoles/:id/transcrire` active en prod).

## La prochaine action

Étape 9 terminée : 9a service OpenRouter (`deepseek/deepseek-chat`), 9b résumer, 9c suggérer une relance, 9d préparer un appel, 9e dictée Web Speech (Chrome/Edge), 9f rapport pédagogique. Les 4 boutons IA utilisent le pattern PRG (flash + redirect) pour éviter l'erreur au refresh. Prochaine action : MOpT. Reste en attente : dictée Firefox (Web Speech non supporté ; transcription OpenRouter possible si solde >= 0,50 $ pour l'audio, erreur 402 sinon).

Décisions MPD :
- Format Merise : cartouche (Table, Support, Organisation, Longueur + Clé primaire) puis 5 colonnes (Variable, Description, Type, Taille, Remarque).
- 5 tables écrites par Bangaly puis vérifiées : contacts (109), ecoles (208), echanges (366), relances (94), membres (121).
- Clés écrites AN 8 en logique Merise avec remarque "physique bigint id" : Rails génère des bigint auto-incrémentés.
- `created_at` / `updated_at` exclus volontairement (longueurs calculées sans eux).
- `ecoles.membre_id` reste nullable (décision de Bangaly) ; les FK de contacts/echanges/relances sont NOT NULL et indexées.
- `password_digest` ajouté à `membres` : AN 60, hash BCrypt du code à 4 chiffres.
- Longueur = somme des tailles ; erreurs corrigées : echanges 356 -> 366, membres 61 -> 121.

Décisions MOT (validées le 2026-12-13) :
- Format : tableau de 11 PF, avec `Déroulement`, `Enchaînement des PF` (schéma MCT), `Nature`, `Poste de travail` (`Responsable`, `Lieu`, `Ressource`).
- Déroulement : tous les jours sans heure fixe ; calculs automatiques en quotidien différé.
- Synchronisations : PF1 vide, PF7 `OU`, PF9 `ET` (Relance planifiée + Date prévue atteinte), PF10 `ET` (Signal À relancer + Relance effectuée).
- Événements reliés comme le MCT : PF1 -> PF2/PF3/PF4 ; PF2 et PF3 -> PF4 ; PF6 -> PF7/PF8 ; PF7 -> PF10 ; PF8 -> PF9 ; PF9 -> PF10 ; PF10 -> PF11.
- Fichiers : `tmp/mot_11_pf.png` et `tmp/mot_11_pf.pdf`.

Décisions :
- `demo_sans_suite?` se base uniquement sur le dernier échange de type `démo` (confirmé).
- Étapes officielles (2026-12-07) : `Prospect`, `Démo faite`, `Inscrite`, `Actif`, `Perdue`. "voyage" n'est pas une étape valide (absent en base).
- Fait : `Membre.first` remplacé par `current_membre` (auth terminée).
- `motif_perte` : validation `presence` seulement si `etape == "Perdue"` ; champ visible seulement dans ce cas (Stimulus).
- Règles métier (2026-12-07) : l'admin désigne le terrain responsable d'une école ; le terrain gère les écoles dont il est responsable ; l'admin peut tout faire (il a les droits du terrain en plus).
- Téléphone : exactement 10 chiffres (`/\A\d{10}\z/`).

## Étapes (harmonisées)

- Canonique : `Prospect`, `Démo faite`, `Inscrite`, `Actif`, `Perdue` (constante `Ecole::ETAPES` + validation d'inclusion).
- Données normalisées en base (2026-12-07) ; `voyage` absent. `Ecole.pluck(:etape).tally` => `{"Inscrite"=>2, "Prospect"=>1, "Démo faite"=>1}`.
- Formulaires new/edit : `select` sur `Ecole::ETAPES`.

## MCT (traitements, validé)

Acteurs : membre/admin (interne), direction (externe). Champ : suivi des écoles.

| Événement | Opération | Résultat |
|---|---|---|
| Échange saisi | Enregistrer l’échange (type, date, interlocuteur, note, résultat, prochaine étape) | Échange enregistré, rattaché à l’école et au membre |
| Relance planifiée | Enregistrer la relance (date prévue, raison) | Relance enregistrée, état “à relancer”, rattachée à l’école et au membre |
| Relance marquée faite | Marquer la relance comme faite | État passe à “faite”, `date_faite` renseignée |
| Date de relance atteinte | Détecter la relance échue (calcul, sans écriture) | Signal “Relance échue”, école listée dans “À relancer” ; état reste “à relancer” |

### Liste canonique des événements (2026-12-13)

Décisions : ajouter Connexion/Compte/Affectation au GOE et au MCT ; ajouter `Relance faite` au GOE ; retirer `Mise à jour du suivi`.

| Catégorie | Événements |
|---|---|
| Externes | École à suivre identifiée ; Connexion demandée ; Compte membre demandé ; Affectation demandée ; Besoin de rappel manuel ; Relance effectuée |
| Internes ou réflexifs | Date prévue atteinte ; Délai Démo 7j ; Délai Inscrite 14j ; Délai 30j ; Relance échue (calcul) ; Signal “À relancer” |
| Résultats | École enregistrée (Prospect/Démo faite/Inscrite/Actif/Perdue) ou non enregistrée ; Contact enregistré ou non ; Échange enregistré ou non ; Relance planifiée ou non ; Relance faite ; Suivi de l’école actualisé ; Accès autorisé ou refusé ; Compte créé ou refusé ; Affectation faite ou refusée |

Règles GDF : direction d’école = source d’information externe, saisie par le membre ; pas de flux direct Admin/Terrain ; authentification incluse ; les événements réflexifs produisent des flux Domaine -> Acteur.

## MOT (validé le 2026-12-13)

Déroulement : tous les jours sans heure fixe. PF7 et PF9 : quotidien, temps différé.

| PF | Nature | Responsable | Lieu | Ressource |
|---|---|---|---|---|
| PF1 Authentifier | Automatique temps réel | Système | Salle serveur | Serveur Rails, formulaire de connexion, session |
| PF2 Créer compte | Manuel | Admin | Bureau administration | Formulaire de création, base PostgreSQL |
| PF3 Affecter responsable | Manuel | Admin | Bureau administration | Formulaire d'affectation, liste des membres, base PostgreSQL |
| PF4 Enregistrer école | Manuel | Membre terrain ou Admin | Service commercial / Poste terrain ou Bureau administration | Fiche école, smartphone ou ordinateur, base PostgreSQL |
| PF5 Enregistrer contact | Manuel | Membre terrain ou Admin | Service commercial / Poste terrain ou Bureau administration | Fiche contact, smartphone ou ordinateur, base PostgreSQL |
| PF6 Enregistrer échange | Manuel | Membre terrain ou Admin | Service commercial / Poste terrain ou Bureau administration | Formulaire d'échange, smartphone ou ordinateur, base PostgreSQL |
| PF7 Calculer les signaux | Automatique différé | Système | Salle serveur | Serveur Rails, base PostgreSQL, méthodes `a_relancer` et `motifs_relance` |
| PF8 Planifier relance | Manuel | Membre terrain ou Admin | Service commercial / Poste terrain ou Bureau administration | Formulaire de relance, champ date prévue, base PostgreSQL |
| PF9 Détecter échéance | Automatique différé | Système | Salle serveur | Serveur Rails, base PostgreSQL, date prévue |
| PF10 Marquer relance faite | Manuel | Membre terrain ou Admin | Service commercial / Poste terrain ou Bureau administration | Bouton `Marquer faite`, smartphone ou ordinateur, base PostgreSQL |
| PF11 Actualiser le suivi | Manuel | Membre terrain ou Admin | Service commercial / Poste terrain ou Bureau administration | Liste À relancer, vue école, base PostgreSQL |

## Les 4 signaux de "À relancer" (décisions prises)

| Signal | Condition | Seuil |
|---|---|---|
| Relance échue | relance "à relancer" dont la date prévue est passée | aucun |
| Perte d'usage | dernier échange dépassé, pas "Perdue" | 30 jours |
| Démo sans suite | étape "Démo faite", rien depuis | 7 jours |
| Inscrite sans démarrage | étape "Inscrite", aucun échange | 14 jours |

## Ce qui a été construit

- Table `contacts` : nom, prenom, tel, fonction, ecole_id, membre_id (clés obligatoires).
- Table `echanges` : type_echan, note (text), nom_interlocuteur, resultat, date, prochaine_etape, ecole_id, membre_id.
- Table `relances` : date_prevue, raison, etat, date_faite, ecole_id, membre_id.
- Associations : Ecole has_many contacts/echanges/relances ; Membre idem ; chaque enfant belongs_to ecole et membre.
- Validations sur Relance : date_prevue et raison obligatoires, etat dans ["à relancer", "faite"], date_faite obligatoire si faite et vide sinon.
- 4 méthodes de signal dans `app/models/ecole.rb` : `relance_echue?`, `perte_usage?`, `demo_sans_suite?`, `inscrite_sans_demarrage?`.
- Méthode `motifs_relance` qui renvoie la liste des signaux vrais (affichée sur la page "À relancer").
- Route `a_relancer_ecoles_path`, action `EcolesController#a_relancer`, vue `app/views/ecoles/a_relancer.html.erb`.
- Callback `before_save :renseigner_date_inscription` : remplit `inscrite_le` quand l'étape passe à "Inscrite".
- `inscrite_sans_demarrage?` : référence = dernier échange, sinon `inscrite_le`, sinon `created_at`.
- 12 tests dans `test/models/ecole_test.rb` : tous verts (12 runs, 12 assertions, 0 failures).
- Routes imbriquées `resources :relances, only: [:create, :update]` sous `ecoles` (`ecole_relances_path`, `ecole_relance_path`).
- `RelancesController` : `create` (relance liée à l'école, `etat` "à relancer", `membre = Membre.first` temporaire) et `update` (passe `etat` à "faite" + `date_faite` à aujourd'hui).
- `ecoles/show` : liste des relances, bouton "Marquer faite" (seulement si `etat == "à relancer"`), formulaire d'ajout `form_with model: [@ecole, Relance.new]`.
- 2 tests d'intégration dans `test/controllers/relances_controller_test.rb` (create/update) ; suite complète 16 runs, 27 assertions, 0 failure.
- Validation `validates :motif_perte, presence: true, if: -> { etape == "Perdue" }` dans `Ecole`.
- Champ `motif_perte` dans new/edit, affiché seulement si étape = "Perdue" via un contrôleur Stimulus `app/javascript/controllers/motif_perte_controller.js` (targets `etape` et `champ`, action `change->motif-perte#toggle`).
- `:motif_perte` ajouté à `ecole_params` (strong parameters), sinon le champ est ignoré à l'enregistrement.
- 14 tests modèle (`ecole_test.rb`) dont 2 sur `motif_perte`.
- Auth : `bcrypt` activé, migration `password_digest` + index unique sur `num`.
- `Membre` : `has_secure_password`, `ROLES = ["terrain", "admin"]`, validations `num` (présence/unicité), `role` (inclusion), `password` 4 chiffres, méthode `admin?`, `has_many :ecoles`.
- `SessionsController` : `new`, `create` (`Membre.find_by(num:)&.authenticate(password)` + `session[:membre_id]`), `destroy` (`reset_session`). Routes `login_path` (GET/POST), `logout_path` (DELETE).
- `ApplicationController` : `before_action :require_login`, `current_membre` via `session[:membre_id]`, `helper_method :current_membre`. `SessionsController` fait `skip_before_action :require_login`.
- Vue `sessions/new` (téléphone + code 4 chiffres), lien de déconnexion dans le layout quand connecté.
- `RelancesController#create` utilise `current_membre` au lieu de `Membre.first`.
- Tests : `test/controllers/sessions_controller_test.rb` (4 tests), `relances_controller_test.rb` connecte un membre en `setup`. Suite complète 20 runs, 45 assertions, 0 failure.
- Membre existant en dev : `num 0102030405`, code `1234`. Fixtures : `0100000001` (terrain) et `0100000002` (admin), code `1234`.
- Validation téléphone 10 chiffres : `validates :num, presence: true, uniqueness: true` puis `validates :num, format: { with: /\A\d{10}\z/, message: "doit contenir 10 chiffres" }`. Le numéro de test est passé à `0102030499`.
- Suite complète après 8b.1 : 20 runs, 45 assertions, 0 failure.
- 8b : les 4 écoles sans `membre_id` rattachées au membre terrain #1 (console). `EcolesController` filtre via `ecoles_autorisees` (admin tout, terrain `current_membre.ecoles`), utilisé dans index/show/edit/update/a_relancer.
- À la création : `@ecole.membre = current_membre` forcé pour le terrain ; `membre_id` autorisé dans les params seulement pour admin + select "Responsable" dans new/edit.
- Tests d'autorisation : `test/controllers/ecoles_controller_test.rb` (terrain -> 404 sur école d'un autre, admin peut modifier). Suite complète 22 runs, 47 assertions, 0 failure.
- Contacts direction : route imbriquée `contacts#create` sous `ecoles`, `ContactsController#create` (contact lié à l'école + `current_membre`), section liste + formulaire sur `ecoles/show`.
- Échanges : route imbriquée `echanges#create` sous `ecoles`, `EchangesController#create` (échange lié à l'école + `current_membre`), section liste + formulaire sur `ecoles/show`.

## Décisions 8g (2026-12-17)

- Étapes officielles (4) : `Prospect`, `Démo faite`, `Abonnée`, `Perdue`. Ancien `Inscrite` renommé en `Abonnée`, `Actif` supprimé ; méthode `abonnee_sans_demarrage?` (sans accent) et `inscrite_le` conservé.
- Nouveaux champs `ecoles` (migration) : `statut` (active/inactive/brouillon), `type_ecole` (privé/public/mixte), `cycle` (1er cycle/2nd cycle/1er et 2nd cycle), `drena` (string), `nombre_classes` et `nombre_enseignants` (integer).
- Constantes `STATUTS`, `TYPES`, `CYCLES` dans `Ecole`, validations `inclusion` avec `allow_blank: true` et `numericality` >= 0 pour les nombres ; champs ajoutés dans `ecole_params`, `new` et `edit`.
- Données existantes migrées : 3 `Inscrite` -> `Abonnée`. Suite verte : 22 runs, 47 assertions, 0 failure.
- Piège : `"Abonnée"` est sensible à la casse et à l’accent. `"abonnee"`, `"abonnée"`, `"Abonnee"` sont refusés par la validation `inclusion`. Copier depuis `ETAPES` plutôt que retaper.
- Piège : `self.inscrite_le = Date.today` (setter) mais `update!(inscrite_le: ...)` (clé de hash, sans `self.`). La ligne `inscrite_le = Date.today` sans `self.` ne servait à rien et a été supprimée.

## Décisions design (2026-12-19)

- Thème clair, couleur principale `#1f4b6e` validée par Bangaly, fond `#f6f8fb`, surface blanche.
- Aucun framework CSS ajouté : uniquement `app/assets/stylesheets/application.css` avec Propshaft.
- Layout : topbar bleue, navigation Écoles / À relancer / Nouveau membre (admin), flash `notice`/`alert`, container max 1100px.
- Composants : `.card`, `.table-responsive`, `.btn`, `.btn-secondary`, `.btn-sm`, badges colorés par étape/statut, `.ai-result`, `.field`, `.radio-group`, `.details-form`, `.auth-card`, `.summary-grid`, `.empty-state`.
- Pages relookées : `ecoles/index`, `ecoles/show`, `ecoles/a_relancer`, `ecoles/new`, `ecoles/edit`, `sessions/new`, `membres/new`.
- Nettoyages : doublon “2000 caractères” supprimé sur `show`, `flash.now[:alert]` local supprimé dans `sessions/new` (le layout affiche déjà `alert`), champ mot de passe en `password_field`.
- Vérifications : `bin/rails test` 22 runs, 47 assertions, 0 failure ; `bin/rails zeitwerk:check` OK ; toutes les vues compilent via `ApplicationController.render`.
- Blocage ancien levé : la clé DeepSeek invalide (401) a été remplacée par une clé OpenRouter valide dans les credentials chiffrés.
- Les 4 boutons IA passent par `flash[...]` puis `redirect_to` (PRG) ; `data: { turbo: false }` sur les `button_to`.
- Dictée revenue à la Web Speech API (Chrome/Edge) : Firefox affiche “Dictée non supportée par ce navigateur”. Le code `transcrire` (OpenRouter STT) est conservé côté serveur mais non branché au navigateur ; OpenRouter exige >= 0,50 $ de solde pour l'audio (402).

## Notes et pièges rencontrés

- Ruby sensible à la casse : classe `Ecole` (majuscule), méthode d'association `contacts` (minuscule).
- `Contact.create(...)` sans école échoue (ecole_id obligatoire) ; utiliser `e.contacts.create(...)`.
- Pour lire un fichier : `cat db/schema.rb` (ne pas exécuter le fichier).
- `type` est un mot réservé en Rails : la colonne s'appelle `type_echan`.
- Attention aux valeurs d'étape : elles doivent être écrites exactement pareil ("Prospect", "Démo faite", "Inscrite", "Actif", "Perdue"). Harmonisation faite le 2026-12-07 (constante `Ecole::ETAPES` + validation).
- Décision : `demo_sans_suite?` regarde uniquement les échanges `type_echan: "démo"` (pas tout type).
- Chaque `def` doit avoir son `end`, et la classe un `end` final en plus (oubli = syntax error "unexpected end-of-input").
- Ne pas confondre `motif_perte` (colonne de `ecoles` : pourquoi l'école est perdue) et `motifs_relance` (méthode calculée : pourquoi relancer). Ce sont deux notions différentes.
- `relance_echue?` ne dépend que de la table `relances` : elle ne "change" que si on marque la relance "faite". Depuis l'étape 7c, le bouton "Marquer faite" sur `ecoles/show` déclenche ce `update`.
- Test d'intégration : `relance.reload 2` (le `2` en trop) provoque `TypeError: no implicit conversion of Symbol into Integer` car `reload` reçoit un argument inattendu. Écrire `relance.reload`.
- Les fixtures `ecoles.yml` / `relances.yml` contiennent des valeurs bidon (`MyString`) : elles ne passent pas les validations mais sont chargées directement en test, donc sans impact tant qu'on ne les valide pas.
- Piège routes : ne pas ajouter un second bloc `resources :ecoles` pour imbriquer `relances`. `resources :relances` va à l'intérieur du bloc `resources :ecoles`, au même niveau que `collection`. Un `end` en trop ou un `resources` dans `collection` provoque une SyntaxError au chargement des routes.
- Strong parameters : un champ absent de `ecole_params` est silencieusement ignoré, donc la validation `presence` échoue même si l'utilisateur a rempli le champ. Ajouter `:motif_perte` a corrigé le "refus d'enregistrer".
- Stimulus : le nom de fichier `motif_perte_controller.js` donne l'identifiant `motif-perte` (underscore devient tiret). Il faut 3 morceaux : `data-controller` sur un parent, `data-...-target` sur les éléments, `data-action` sur l'élément déclencheur.
- Les attributs `data-...` sans fichier contrôleur Stimulus ne font rien (page qui semble inerte).
- Piège de chemin : un contrôleur Stimulus doit être dans `app/javascript/controllers/` (pas `app/javascipt/contollers/`). Un dossier mal orthographié n'est jamais chargé par importmap, sans message d'erreur. Symptôme : le champ reste caché (`hidden`) même si le HTML est correct.
- Sur `show`, `@ecole.motif_perte if @ecole.motif_perte.present?` n'a aucun effet sur la validation : afficher une valeur ne modifie pas les règles du modèle.
- `has_secure_password` stocke le code haché dans `password_digest` (jamais en clair). Il exige `bcrypt` dans le Gemfile.
- Un index unique sur `num` casse les fixtures si deux membres ont le même `num` (c'était le cas avec `MyString`) : donner des numéros distincts.
- Dans les fixtures, on peut écrire du Ruby : `password_digest: <%= BCrypt::Password.create("1234") %>`.
- Un code à 4 chiffres = 10 000 combinaisons : à terme, limiter les tentatives de connexion (rate limiting) et éventuellement ajouter un second facteur.
- `flash.now[:alert]` ne survit pas à une redirection (affiché dans la même requête) ; `flash[:alert]` survit à la redirection.
- Piège validateur : `validates :num, format: { with: ... }, message: "..."` provoque `ArgumentError: Unknown validator: 'MessageValidator'`. `message:` doit être DANS le hash du validateur : `format: { with: ..., message: "..." }`.
- Responsabilité d'une école = `ecoles.membre_id` (déjà en base). `ecole.membre = terrain` côté Rails. `Ecole.where(membre_id: nil).update_all(membre_id: terrain.id)` pour les données existantes.
- VS Code affichait des fichiers vides ou périmés : vérifier `pwd` avant `code <chemin>`, et faire `Ctrl+Shift+P` > `Revert File` pour recharger depuis le disque.
- Render gratuit : pas de Shell. Créer le 1er admin prod depuis son PC avec `RAILS_ENV=production DATABASE_URL="URL_EXTERNE" bin/rails runner '...'` (URL **External**, pas Internal). `rails runner` n'affiche rien en cas de succès ; l'avertissement libvips est non bloquant ici.
