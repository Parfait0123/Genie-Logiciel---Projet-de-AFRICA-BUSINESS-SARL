# AFRICA BUSINESS SARL — Dossier de conception et de réalisation

Ce dossier regroupe le rapport LaTeX, les diagrammes vectoriels TikZ, une copie multipage Draw.io, les scripts SQL MySQL et les scripts de sauvegarde/restauration. Les figures du rapport restent compilables localement ; les liens ci-dessous ouvrent les diagrammes effectivement présents dans l'espace Lucidchart.

## 1. Contenu du dossier

- `main.tex`, `preambule.tex`, `pages/` et `chapitres/` : sources du rapport en français.
- `main.pdf` : version PDF compilée du rapport.
- `figures/tikz/` : sources vectorielles des 17 planches intégrées au rapport.
- `figures/lucidchart/AFRICA_BUSINESS_SARL.drawio` : copie locale de sauvegarde, réunissant 17 pages Draw.io.
- `sql/` : scripts MySQL pour la création du schéma, les déclencheurs, procédures, données de démonstration, requêtes, opérations CRUD, gestion des comptes et vérifications.
- `scripts/` : sauvegarde et restauration sous Linux/macOS, plus les commandes de référence pour Windows.
- `Makefile` : commande de compilation.

L'espace Lucidchart contient **19 documents** : les modèles MLD et MPD transactionnels y sont séparés en volets Ventes et Achats. Le rapport conserve 17 planches TikZ, tandis que les liens des figures MLD/MPD transactionnelles renvoient vers les deux documents Lucid correspondants.

## 2. Liens directs vers les diagrammes Lucidchart

Les URL suivantes ont été relevées dans l'espace Lucidchart du projet. Elles ouvrent les vues des documents existants. Leur consultation reste soumise aux droits d'accès configurés dans Lucidchart ; aucune autorisation de partage n'a été modifiée.

| Nº | Diagramme | Lien Lucidchart |
|---:|---|---|
| 01 | Cas d'utilisation | [Ouvrir](https://lucid.app/lucidchart/8e893226-f5af-4a2e-a0e5-9bfc8eaa0b69/view?referringApp=chatgpt) |
| 02 | Classes — Référentiel et catalogue | [Ouvrir](https://lucid.app/lucidchart/e2a1c61d-96e7-49ae-bef4-541b2623e946/view?referringApp=chatgpt) |
| 03 | Classes — Ventes et facturation | [Ouvrir](https://lucid.app/lucidchart/7384c6c4-bac3-4ae2-b2a4-9b0f5483412b/view?referringApp=chatgpt) |
| 04 | Classes — Achats et réceptions | [Ouvrir](https://lucid.app/lucidchart/3b4b8288-1919-4a7d-8e7c-1041f9b5129a/view?referringApp=chatgpt) |
| 05 | Séquence de vente | [Ouvrir](https://lucid.app/lucidchart/71b8ab4d-841f-47fc-9b57-82dad1b3ebdf/view?referringApp=chatgpt) |
| 06 | Activité — Approvisionnement | [Ouvrir](https://lucid.app/lucidchart/af2637e9-5efd-45ec-9f26-394a5147f7d2/view?referringApp=chatgpt) |
| 07 | Activité — Paiement | [Ouvrir](https://lucid.app/lucidchart/70034dd9-c4d8-45fe-b42a-478e451a764a/view?referringApp=chatgpt) |
| 08 | Activité — Commande fournisseur | [Ouvrir](https://lucid.app/lucidchart/b8275afb-c471-44b7-bbd5-13adbfd41a8e/view?referringApp=chatgpt) |
| 09 | Diagramme de composants | [Ouvrir](https://lucid.app/lucidchart/1e5c0a4c-0e68-4b55-be80-641714f160dc/view?referringApp=chatgpt) |
| 10 | Diagramme de déploiement | [Ouvrir](https://lucid.app/lucidchart/6b3b7ae6-4083-40e4-9341-cd339ed4fbe3/view?referringApp=chatgpt) |
| 11 | MCD — Référentiel et catalogue | [Ouvrir](https://lucid.app/lucidchart/ffc5c280-802a-4823-a262-8ad391811554/view?referringApp=chatgpt) |
| 12 | MCD — Ventes et facturation | [Ouvrir](https://lucid.app/lucidchart/63741b0c-c336-4c5c-9f33-86bdb19d567c/view?referringApp=chatgpt) |
| 13 | MCD — Achats et réceptions | [Ouvrir](https://lucid.app/lucidchart/f657146c-d9bd-4de7-8162-88204eb111b2/view?referringApp=chatgpt) |
| 14 | MLD — Référentiel et catalogue | [Ouvrir](https://lucid.app/lucidchart/7be13174-061f-44d9-8539-e1014e71f69f/view?referringApp=chatgpt) |
| 15 | MLD — Ventes et facturation | [Ouvrir](https://lucid.app/lucidchart/8fb1c068-5938-4667-8263-d19b7b234dbd/view?referringApp=chatgpt) |
| 16 | MLD — Achats et réceptions | [Ouvrir](https://lucid.app/lucidchart/4020de09-6852-4123-b0cd-abfe3fa9bfbe/view?referringApp=chatgpt) |
| 17 | MPD — Référentiel et catalogue | [Ouvrir](https://lucid.app/lucidchart/f4f2b6de-8279-45cb-9ffe-1fda2a93142a/view?referringApp=chatgpt) |
| 18 | MPD — Ventes et facturation | [Ouvrir](https://lucid.app/lucidchart/a31a2c1b-0ea2-43bb-b92c-9119604f7fe5/view?referringApp=chatgpt) |
| 19 | MPD — Achats et réceptions | [Ouvrir](https://lucid.app/lucidchart/ab91b4d0-3e13-47d4-9a0f-0767eb6c2bb3/view?referringApp=chatgpt) |

## 3. Compiler le rapport

Le projet utilise LaTeX avec `mathpazo` (Palatino), TikZ et les paquets indiqués dans `preambule.tex`. Depuis le dossier racine :

```bash
latexmk -pdf -interaction=nonstopmode -halt-on-error main.tex
```

Sans `latexmk`, compiler deux fois avec `pdflatex` :

```bash
pdflatex -interaction=nonstopmode -halt-on-error main.tex
pdflatex -interaction=nonstopmode -halt-on-error main.tex
```

La page de garde reprend la composition bleu nuit et or du modèle fourni et intègre les logos officiels de l’UNSTIM et de l’ENSGMM dans `figures/logos/`. Le travail est présenté par un seul auteur : **BOTCHI Parfait**. L’enseignant indiqué est **Dr CAPOCHICHI Gilbert Médart** et l’année universitaire est **2026–2027**.

## 4. Initialiser la base MySQL

Version recommandée : MySQL 8.0.16 ou ultérieure. Exécuter les scripts suivants dans cet ordre depuis le répertoire du projet :

```bash
mysql -u root -p < sql/00_creation_base.sql
mysql -u root -p < sql/01_schema.sql
mysql -u root -p < sql/02_triggers.sql
mysql -u root -p < sql/03_procedures.sql
mysql -u root -p < sql/04_donnees_demo.sql
```

Pour consulter les états, les exemples CRUD et effectuer les vérifications :

```bash
mysql -u root -p < sql/05_requetes_gestion.sql
mysql -u root -p < sql/06_exemples_crud.sql
mysql -u root -p < sql/08_verifications.sql
```

Le script `sql/07_administration_utilisateurs.sql` est à exécuter par un administrateur après remplacement obligatoire des mots de passe `A_REMPLACER_...` et adaptation des hôtes autorisés. Ne jamais publier ces mots de passe dans un dépôt partagé.

## 5. Sauvegarder et restaurer

Sous Linux/macOS :

```bash
MYSQL_HOST=localhost MYSQL_USER=root ./scripts/sauvegarde.sh ./sauvegardes
MYSQL_HOST=localhost MYSQL_USER=root ./scripts/restauration_test.sh ./sauvegardes/africa_business_YYYYMMDD_HHMMSS.sql
```

Le mot de passe MySQL est demandé de manière interactive. Sous Windows, consulter `scripts/commandes_windows.txt`.

## 6. Hypothèses à valider

Les données de démonstration sont fictives et les montants sont pédagogiques. Avant toute mise en production, faire valider notamment la devise, la fiscalité, les règles de remise, de retour et d'avoir, la numérotation officielle des documents, les droits des utilisateurs, l'hébergement, les sauvegardes et la durée de conservation.

## 7. Arborescence livrée

```text
AFRICA_BUSINESS_SARL/
├── main.tex
├── main.pdf
├── preambule.tex
├── pages/
├── chapitres/
├── figures/
│   ├── logos/
│   │   ├── logo_unstim.png
│   │   └── logo_ensgmm.png
│   ├── tikz/
│   └── lucidchart/
│       └── AFRICA_BUSINESS_SARL.drawio
├── sql/
├── scripts/
├── README.md
└── Makefile
```
