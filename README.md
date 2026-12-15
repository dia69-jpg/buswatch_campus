# BusWatch Campus

Application mobile collaborative de suivi des bus universitaires, réalisée avec Flutter et Dart dans le cadre du module Développement Mobile — ILCS, Semestre 3.

## Fonctionnalités

- Consultation de 4 lignes de bus et recherche par ligne ou arrêt.
- Affichage des derniers signalements : passage, bus complet, retard ou panne.
- Indication de l’affluence : faible, moyenne ou élevée.
- Estimation des heures d’arrivée aux prochains arrêts à partir des durées inter-arrêts.
- Formulaire de signalement avec protection anti-spam de 2 minutes.
- Stockage local avec SQLite.

> L’application n’utilise pas le GPS. Les ETA sont indicatives et dépendent des signalements et des durées enregistrées. Les données sont stockées localement.

## Lancer le projet

```bash
flutter pub get
flutter run
