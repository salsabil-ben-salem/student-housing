# 🏠 Student Housing

Application mobile de **logement étudiant en Tunisie** : les propriétaires publient des annonces, les étudiants cherchent, mettent en favoris et contactent les propriétaires par messagerie.

![Flutter](https://img.shields.io/badge/Flutter-Material%203-02569B)
![Dart Frog](https://img.shields.io/badge/Backend-Dart%20Frog-0175C2)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-database-336791)
![Auth](https://img.shields.io/badge/Auth-JWT%20%2B%20bcrypt-green)

---

## 📑 Sommaire

- [Fonctionnalités](#-fonctionnalités)
- [Architecture](#-architecture)
- [Technologies](#-technologies)
- [Prérequis](#-prérequis)
- [Installation et lancement](#-installation-et-lancement)
- [Configuration](#-configuration)
- [API REST](#-api-rest)
- [Base de données](#-base-de-données)
- [Structure du projet](#-structure-du-projet)

---

## ✨ Fonctionnalités

**Étudiant**
- Inscription, connexion et récupération de mot de passe
- Recherche d'annonces avec filtres : ville, université, mot-clé, prix min/max, nombre de pièces
- Détail d'une annonce avec photos et position sur la **carte**
- **Favoris**
- **Messagerie** avec le propriétaire (conversations et chat)

**Propriétaire**
- Publication, modification et suppression d'annonces
- Ajout de **photos** et de coordonnées GPS
- Équipements : meublé, wifi, climatisation, chauffage
- Page « Mes annonces »

**Commun**
- Profil, changement de mot de passe (avec le mot de passe actuel)
- **Mode sombre**
- Interface Material Design 3 (écrans : splash, connexion, inscription, accueil, recherche, détail, carte, favoris, messages, chat, ajout d'annonce, profil, paramètres)

## 🏗️ Architecture

```mermaid
flowchart LR
    APP["Application Flutter<br/>(Android)"] -- "HTTP / JSON<br/>+ JWT" --> API["API REST<br/>Dart Frog :8080"]
    API --> DB[("PostgreSQL<br/>student_housing")]
    API --> FILES["Dossier uploads<br/>(photos)"]
```

## 🧰 Technologies

| Couche | Technologies |
|---|---|
| Frontend | Flutter, Dart, Material Design 3, `dio`, `flutter_map`, `latlong2`, `image_picker`, `shared_preferences` |
| Backend | Dart Frog, `postgres`, `dart_jsonwebtoken`, `bcrypt` |
| Base de données | PostgreSQL |

## 🧱 Prérequis

- **Flutter SDK** (Dart 3+)
- **Dart Frog CLI** : `dart pub global activate dart_frog_cli`
- **PostgreSQL**
- Un téléphone Android (ou un émulateur)

## 🚀 Installation et lancement

### 1. Base de données (une seule fois)

```bash
psql -U postgres -c "CREATE DATABASE student_housing;"
psql -U postgres -d student_housing -f database/schema.sql
psql -U postgres -d student_housing -f database/migrations/002_photos_coords.sql
```

### 2. Backend (terminal 1, laisser ouvert)

```powershell
cd backend
dart pub get
$env:DB_PASSWORD="TON_MOT_DE_PASSE"      # PowerShell
dart_frog dev                            # http://localhost:8080
```

### 3. Application sur téléphone (terminal 2)

Le téléphone et le PC doivent être sur le **même wifi**.

```bash
cd frontend
flutter pub get
flutter run -d <id_telephone> --dart-define=API_HOST=<IP_DU_PC>
```

Liste des appareils : `flutter devices`.

### 4. APK à installer sans câble

```bash
cd frontend
flutter build apk --release --dart-define=API_HOST=<IP_DU_PC>
```

Fichier généré : `frontend/build/app/outputs/flutter-apk/app-release.apk`

> L'APK communique avec le backend sur `<IP_DU_PC>` : le backend doit tourner et le téléphone être sur le même wifi.

## ⚙️ Configuration

### Backend (variables d'environnement)

| Variable | Défaut | Rôle |
|---|---|---|
| `DB_HOST` | `localhost` | hôte PostgreSQL |
| `DB_PORT` | `5432` | port PostgreSQL |
| `DB_NAME` | `student_housing` | nom de la base |
| `DB_USER` | `postgres` | utilisateur |
| `DB_PASSWORD` | `postgres` | mot de passe |
| `JWT_SECRET` | `dev-secret-change-me` | clé de signature des jetons (à changer en production) |

### Frontend (adresse de l'API)

| Environnement | Adresse utilisée |
|---|---|
| Chrome (web) | `http://localhost:8080` |
| Émulateur Android | `http://10.0.2.2:8080` |
| Téléphone réel | `--dart-define=API_HOST=<IP_DU_PC>` |

## 📡 API REST

Authentification par jeton : `Authorization: Bearer <token>` (validité 7 jours). Réponses en JSON ; les erreurs ont la forme `{"error": "message"}`.

| Route | Rôle |
|---|---|
| `/auth/register` | création de compte (rôle `STUDENT` ou `OWNER`) |
| `/auth/login` | connexion, renvoie le jeton |
| `/auth/reset-password` | réinitialisation du mot de passe |
| `/users/me` | profil de l'utilisateur connecté |
| `/properties` | liste filtrable (`city`, `university`, `q`, prix, `rooms`) ; création réservée aux propriétaires |
| `/properties/{id}` | détail, modification, suppression d'une annonce |
| `/properties/{id}/images` | photos d'une annonce |
| `/favorites` · `/favorites/{propertyId}` | favoris de l'étudiant |
| `/conversations` · `/messages` | messagerie |
| `/uploads/{name}` | accès aux photos envoyées |

## 🗄️ Base de données

Tables : `users`, `properties`, `property_images`, `favorites`, `conversations`, `messages`.

- Rôles utilisateurs : `STUDENT`, `OWNER`, `ADMIN`
- Mots de passe hachés avec **bcrypt**
- Scripts dans `database/` : `schema.sql` et `migrations/` (`001_init.sql`, `002_photos_coords.sql` pour les photos et les coordonnées GPS)

## 📁 Structure du projet

```
student_housing/
├── backend/               API Dart Frog
│   ├── lib/               connexion base de données, JWT
│   └── routes/            endpoints (auth, properties, favorites, messages, ...)
├── frontend/              application Flutter
│   └── lib/
│       ├── screens/       écrans
│       ├── services/      client API
│       ├── theme/         thème Material 3 (clair / sombre)
│       └── widgets/       composants communs
└── database/              schema.sql et migrations
```
