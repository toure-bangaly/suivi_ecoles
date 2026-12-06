# Progression : reconstruction de Lnclass Intelligent

> Journal de la reconstruction, pour reprendre le travail à chaque session.
> Projet : `suivi_ecoles` (Ruby on Rails 8 + PostgreSQL), sur Ubuntu.

## Où on en est (mis à jour le 2026-12-05, soir)

| Étape | Sujet | État |
|---|---|---|
| 0 | Outils (Ruby, Rails, PostgreSQL, Git, VS Code) | fait |
| 1 | Cadrer le besoin (8 critères) | fait |
| 2 | Merise (dictionnaire, RG, MCD, MLD) | fait |
| 3 | Bases Ruby/Rails + tables membres, ecoles | fait |
| 4 | CRUD école (index, show, new/create, edit/update) | fait |
| 5 | Relations : tables contacts et echanges | fait |
| 6 | Relances datées + validations | fait |
| 7 | Liste "À relancer" et tests | EN COURS |
| 8 | Sécurité (connexion, rôles) | à faire |
| 9 | Appeler une IA depuis le code | à faire |
| 10 | Git, GitHub, mise en ligne | à faire |

Dernier commit : `1da1d98` "Étape 5-6 : contacts, échanges, relances et validations".

## La prochaine action (à faire demain)

Écrire dans `app/models/ecole.rb` les 4 méthodes pour rendre verts les tests de `test/models/ecole_test.rb` :

- `relance_echue?` : existe une relance `etat = "à relancer"` avec `date_prevue < Date.today`.
- `perte_usage?` : dernier échange il y a plus de 30 jours et `etape != "Perdue"`.
- `demo_sans_suite?` : `etape == "Démo faite"` et dernier échange il y a plus de 7 jours.
- `inscrite_sans_demarrage?` : `etape == "Inscrite"` et aucun échange depuis plus de 14 jours.

Astuce : dernier échange = `echanges.maximum(:date)`, puis `(Date.today - dernier) > seuil`.

Commande de vérification : `bin/rails test test/models/ecole_test.rb`
Objectif : `10 runs, 10 assertions, 0 failures, 0 errors`.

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
- Tests écrits (10) dans `test/models/ecole_test.rb` : rouges pour l'instant (méthodes pas encore écrites).

## Notes et pièges rencontrés

- Ruby sensible à la casse : classe `Ecole` (majuscule), méthode d'association `contacts` (minuscule).
- `Contact.create(...)` sans école échoue (ecole_id obligatoire) ; utiliser `e.contacts.create(...)`.
- Pour lire un fichier : `cat db/schema.rb` (ne pas exécuter le fichier).
- `type` est un mot réservé en Rails : la colonne s'appelle `type_echan`.
- Attention aux valeurs d'étape : elles doivent être écrites exactement pareil ("Démo faite", "Inscrite", "Perdue"). Les données actuelles contiennent "prospect" en minuscule, à harmoniser plus tard.
