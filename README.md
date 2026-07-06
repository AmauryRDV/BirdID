# BirdID

Application mobile Android/iOS de reconnaissance ornithologique. Tu prends une photo d'un oiseau, le modèle IA identifie l'espèce, et l'observation est enregistrée dans ton carnet avec la localisation GPS.

## Stack

- **Flutter** (Dart) — interface mobile
- **TensorFlow Lite** — modèle de reconnaissance embarqué (EfficientNet-B3, 52 espèces européennes)
- **Drift** — ORM SQLite, base locale offline-first
- **Provider** — gestion d'état MVVM
- **Dio** — client HTTP, synchronisation avec l'API
- **flutter_map** — carte des observations

## Lancer le projet

Java 17 requis pour le build Android.

```bash
flutter pub get
flutter run
```

Build APK :

```bash
flutter build apk --debug
```

## Tests

```bash
flutter test
```

155 tests : DAOs, ViewModels, services, repositories et widgets.

## Architecture

```
lib/
├── data/
│   ├── services/local/      # DAOs Drift (users, birds, observations, achievements)
│   └── services/remote/     # ObservationSyncService, AuthStorageService
├── ui/
│   ├── auth_page/
│   ├── scan_page/           # Inférence TFLite + création d'observation
│   ├── notebook_page/       # Carnet d'observations
│   ├── map_page/
│   ├── achievement_page/
│   └── profile_page/
└── utils/
```

Chaque page a son ViewModel (`ChangeNotifier`) injecté via Provider. La base SQLite est la source de vérité — la sync avec l'API se fait en arrière-plan.

## Synchronisation

Les observations sont d'abord sauvegardées en local. Un `client_id` UUID est généré avant l'envoi pour éviter les doublons en cas de retry. La sync se déclenche depuis le profil ou automatiquement à la connexion sur un nouvel appareil (pull puis push).

## CI/CD

| Déclencheur | Pipeline |
|---|---|
| PR / push vers `develop` | `dart analyze` + `flutter test` |
| Push vers `main` | CI + build APK + release GitHub |
