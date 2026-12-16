# BusWatch Campus
 
Application mobile collaborative de suivi des bus universitaires, développée avec **Flutter** et **Dart**.
 
Projet du module **Développement Mobile** — Filière Ingénierie Logicielle et Cybersécurité (ILCS), Semestre 3
École Supérieure de Technologie de Nador (ESTN) — Université Mohammed Premier, Oujda
Année universitaire 2026/2027
 
## Description
 
Sur de nombreuses lignes universitaires, il n'existe pas de suivi GPS en temps réel accessible aux étudiants. BusWatch Campus permet aux étudiants de **signaler la position et l'état d'un bus**, puis d'**estimer l'heure d'arrivée (ETA)** aux arrêts suivants.
 
L'application **n'utilise pas de GPS** : toutes les informations viennent des signalements des étudiants. Les données sont stockées dans une base **SQLite locale**, l'application fonctionne donc hors ligne.
 
## Fonctionnalités
 
- Liste des lignes de bus (code, nom, couleur).
- Recherche par code de ligne, nom de ligne ou nom d'arrêt.
- Derniers signalements sur l'écran d'accueil.
- Détail d'une ligne : arrêts dans l'ordre (timeline), dernier signalement, état, affluence et ETA des arrêts suivants.
- Signalement rapide : ligne, arrêt, état (`PASSAGE`, `COMPLET`, `RETARD`, `PANNE`) et affluence de 1 à 3.
- Anti-spam : un nouveau signalement sur la même ligne est bloqué pendant 2 minutes.
- Base SQLite locale avec jeu de données initial (4 lignes, 5 à 6 arrêts par ligne).
 
Le groupe compte 3 étudiantes : seul le **socle de base** du cahier des charges est réalisé (pas de Firebase, d'authentification, de votes ni de statistiques).
 
## Calcul de l'ETA
 
Chaque arrêt possède une valeur `mins_from_prev` : la durée de trajet depuis l'arrêt précédent.
 
1. On récupère le dernier signalement de la ligne (arrêt vu et horodatage `created_at`).
2. Les arrêts sont triés par `stop_order`.
3. Les arrêts avant l'arrêt signalé sont marqués « déjà passé ».
4. L'arrêt signalé garde l'heure du signalement.
5. Pour chaque arrêt suivant, on ajoute `mins_from_prev` à l'heure de l'arrêt précédent avec `DateTime.add(Duration(minutes: ...))`.
6. L'heure est affichée au format `HH:mm`.
 
Exemple : signalement à 08:10 à l'arrêt 2, puis +6 min = 08:16, +8 min = 08:24, +4 min = 08:28.
 
Cas particuliers : aucun signalement (ETA indisponible), bus en `PANNE` (pas d'ETA), signalement de plus d'une heure (avertissement affiché).
 
## Architecture
 
L'application est organisée en trois couches : **Interface (UI)**, **Services** et **Données**. Les écrans communiquent avec les données uniquement par l'interface `BusRepository`, implémentée par `SqliteBusRepository`.
 
```
lib/
  main.dart
  models/      bus_line, bus_stop, report, report_details
  data/        bus_repository, db_helper, demo_seeder,
               sqlite_bus_repository, sample_bus_repository
  services/    eta_calculator, spam_guard
  screens/     home_screen, line_detail_screen, add_report_screen
  utils/       formatters
  widgets/     bus_line_card, report_card, bus_stop_timeline,
               search_bar_widget, status_chip, crowd_indicator, empty_state
```
 
`sample_bus_repository.dart` contient des données en mémoire utilisées pendant le développement des écrans, avant l'intégration de SQLite.
 
### Modèle de données
 
| Table | Colonnes |
|---|---|
| `bus_lines` | `id`, `code`, `name`, `color_hex` |
| `bus_stops` | `id`, `line_id`, `name`, `stop_order`, `mins_from_prev` |
| `reports` | `id`, `line_id`, `stop_id`, `status`, `crowd_level` (1 à 3), `created_at` (ISO-8601) |
 
## Packages utilisés
 
| Package / composant | Utilisation |
|---|---|
| `sqflite` | Base de données SQLite locale |
| `path` | Construction du chemin du fichier de base de données |
| `material_ui` | Composants Material 3 (fourni avec le projet Flutter utilisé) |
| `DateTime`, `Duration` | Calcul de l'ETA et formatage `HH:mm` (sans `intl`) |
 
## Lancer l'application
 
Prérequis : Flutter 3.50.2 (Dart 3.14.2) et un téléphone Android ou un émulateur.
 
```bash
git clone https://github.com/dia69-jpg/buswatch_campus.git
cd buswatch_campus
flutter pub get
flutter run
```
 
Au premier lancement, la base SQLite est créée et remplie automatiquement avec les données de démonstration.
 
### Générer l'APK
 
```bash
flutter build apk --release
```
 
Le fichier est généré dans `build/app/outputs/flutter-apk/app-release.apk`.
 
### Remarque pour la démonstration
 
Les trois signalements de démonstration sont horodatés au premier lancement. Pour repartir de données récentes, effacer les données de l'application (Paramètres, Applications, buswatch_campus, Stockage, Effacer les données) ou publier un nouveau signalement.
 
## Équipe et répartition du travail
 
| Étudiante | Rôle | Fichiers principaux |
|---|---|---|
| **Aya DIOUANI** | Interface utilisateur et intégration | `models/*`, `data/bus_repository.dart`, `screens/home_screen.dart`, `screens/line_detail_screen.dart`, `widgets/*`, `utils/formatters.dart`, `main.dart` |
| **Wissal EL MIRI** | Base de données SQLite | `data/db_helper.dart`, `data/demo_seeder.dart`, `data/sqlite_bus_repository.dart` |
| **Hanane EL ASRAOUI** | Signalement, anti-spam et calcul d'ETA | `screens/add_report_screen.dart`, `services/spam_guard.dart`, `services/eta_calculator.dart`, `test/services_test.dart` |
 
## Organisation Git
 
Travail par branches de fonctionnalité, fusionnées par Pull Request vers `main` :
 
- `feat/database` : base de données SQLite
- `feat/report-eta-spam` : formulaire de signalement, anti-spam et calcul d'ETA
- `feat/home-detail` : écran d'accueil, détail de ligne et intégration finale
 
