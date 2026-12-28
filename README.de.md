# GradePredictor

🇬🇧 [English](README.md) · 🇵🇱 [Polski](README.pl.md) · 🇩🇪 Deutsch

[![CI](https://github.com/TechniKsawery/grade-predictor/actions/workflows/ci.yml/badge.svg)](https://github.com/TechniKsawery/grade-predictor/actions/workflows/ci.yml)

> ▶️ **[Live-Demo öffnen](https://techniksawery.github.io/grade-predictor/)**
>
> Wähle DE und öffne das Demokonto. Es ist derselbe Code wie in der App, nur mit Beispielnoten. Änderungen bleiben in deinem Browser.

![Demo](docs/demo.png)

Eine Flutter-App für Schüler: Sie sammelt Noten und Prüfungen, berechnet gewichtete Durchschnitte und zeigt, was zur Wunschnote fehlt.

## Funktionen

- **Noten und Durchschnitte:** normale Noten und Punktnoten mit Gewichtung, für jedes Fach
- **Prognose:** eine geplante Note eintragen und sofort den neuen Durchschnitt sehen
- **Import aus Librus**, dem polnischen elektronischen Klassenbuch: Noten, Unterrichtsthemen, Hausaufgaben und Prüfungen, auch automatisch bei geöffneter App
- **Statistik:** Balkendiagramm der Durchschnitte, bestes Fach, Fächer mit Verbesserungsbedarf und PDF-Export
- **Terminplan:** Klassenarbeiten, Tests und Hausaufgaben nach Datum, übertragbar in Google Calendar
- **Gemini AI** deutet ungewöhnliche Einträge wie „12/15“; ohne Schlüssel arbeitet ein lokaler Parser
- **Drei Sprachen** (Polnisch, Englisch, Deutsch), helles und dunkles Design

Das Klassenbuch Vulcan wird noch nicht unterstützt; die Synchronisierung endet mit einer Fehlermeldung.

## Technologien

Flutter und Dart (SDK `^3.11.4`), Riverpod, Supabase (Datenbank, Anmeldung, Edge Functions), Gemini API, fl_chart, GitHub Actions.

## Struktur

| Ordner in `lib/` | Inhalt |
|---|---|
| `screens/` | Startseite, Fach, Statistik, Terminplan, Klassenbuch-Synchronisierung, Einstellungen, Anmeldung |
| `providers/` | Riverpod-Zustand: Noten, Konten, Profil, Sprache, Design, Einstellungen |
| `services/` | Supabase, Librus-Import, automatische Synchronisierung, Gemini, Google Calendar, sicherer Passwortspeicher |
| `models/` | Fach, Note, Prüfung, Profil |
| `utils/` `widgets/` | Notenumrechnung, Einlesen von Zahlen und Daten, Prognosedialog |
| `l10n/` | Übersetzungen: Polnisch, Englisch, Deutsch |
| `demo/` | Ersatz für Supabase in Demo und Tests |

## Starten

1. Ein Supabase-Projekt anlegen und [`supabase_setup.sql`](supabase_setup.sql) im SQL-Editor ausführen. Das Skript erstellt die Tabellen und RLS-Richtlinien.
2. `.env.example` nach `.env` kopieren und `SUPABASE_URL` sowie `SUPABASE_ANON_KEY` setzen. Diese Datei nicht committen.
3. Die App starten:

```bash
flutter pub get
flutter run
```

Gemini ist optional. Der Schlüssel gehört auf den Server, in eine Supabase-Funktion:

```bash
supabase secrets set GEMINI_API_KEY=dein-schluessel
supabase functions deploy parse-grades
```

`GEMINI_API_KEY` in `.env` ist nur für die Entwicklung gedacht, weil diese Datei in die App gepackt wird.

## Tests und Demo

```bash
flutter test                                    # Tests
flutter run -d chrome --dart-define=DEMO=true   # Demo ohne Supabase
```

Die Tests prüfen Durchschnitte, Klassenbuch-Import, sicheren Passwortspeicher und die Anmeldung auf den echten Ansichten. Die CI baut außerdem die Web- und die Android-Version.

## Sicherheit

- Die Zugangsdaten zum Klassenbuch liegen im Schlüsselspeicher des Systems (z. B. Android Keystore) und dienen nur der Verbindung mit dem Klassenbuch.
- Row Level Security beschränkt jeden Benutzer auf seine eigenen Daten.
- Der Gemini-Schlüssel bleibt in einer Supabase-Funktion, die nur angemeldete Benutzer aufrufen können.

## Lizenz

[MIT](LICENSE)

## Autor

Ksawery Bloch, [@TechniKsawery](https://github.com/TechniKsawery)
