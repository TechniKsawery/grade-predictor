# GradePredictor ✨

[![CI](https://github.com/TechniKsawery/grade-predictor/actions/workflows/ci.yml/badge.svg)](https://github.com/TechniKsawery/grade-predictor/actions/workflows/ci.yml)

> ▶️ **[Otwórz demo w przeglądarce / Open the live demo](https://techniksawery.github.io/grade-predictor/)**
>
> **PL:** Kliknij „Wejdź na konto demo”. To ten sam kod co w aplikacji, tylko z przykładowymi ocenami. Zmiany zostają w Twojej przeglądarce.
>
> **EN:** Choose EN, then “Open the demo account”. The same code as the app, with sample grades. Changes stay in your browser.

![Demo](docs/demo.png)

## 🇵🇱 Wersja polska

> Aplikacja mobilna Flutter stworzona z myślą o uczniach, ułatwiająca zarządzanie ocenami, śledzenie sprawdzianów i prognozowanie średnich ocen przy pomocy zaawansowanej analizy oraz sztucznej inteligencji.

### 🌟 Kluczowe funkcje

* **Pulpit (Home Screen):**
  * Podgląd bieżących ocen i średnich ze wszystkich przedmiotów.
  * Szybkie dodawanie/edycja przedmiotów, ocen (tradycyjnych oraz punktowych) i zaplanowanych sprawdzianów.
  * Inteligentny system prognozowania średniej na podstawie dodawanych ocen „symulowanych”.
* **Wizualne statystyki (Stats Screen):**
  * Wykres słupkowy średnich ważonych ze wszystkich przedmiotów (`fl_chart`).
  * Najlepszy przedmiot i przedmioty do poprawy.
  * Eksport zestawienia do PDF.
* **Terminarz i kalendarz (Calendar Screen):**
  * Lista zaplanowanych sprawdzianów, kartkówek i zadań domowych, ułożona według dat.
  * Dodawanie terminów do **Google Calendar**.
* **Synchronizacja z dziennikami szkolnymi (School Sync):**
  * Bezpośrednie pobieranie danych (ocen, tematów lekcji, zadań domowych, sprawdzianów) z systemów **Librus** i **Vulcan**.
  * Możliwość konfiguracji automatycznej synchronizacji w tle.
  * **Status integracji:**
    - ✅ **Librus** – połączenie przetestowane i **działa poprawnie**.
    - 🔄 **Vulcan** – integracja nie była jeszcze testowana. Będzie zaimplementowana i przetestowana w przyszłości.
* **Inteligentne parsowanie ocen (Gemini AI):**
  * Wykorzystanie modelu **Gemini AI** (domyślnie `gemini-3.5-flash-lite`) do analizy niestandardowych wpisów w dziennikach (np. klasyfikacja ocen punktowych „12/15”, interpretacja komentarzy nauczycieli itp.).
  * Wsparcie dla wywołań bezpośrednich (Client-Side) oraz za pośrednictwem bezpiecznych **Supabase Edge Functions**.
* **Personalizacja (Settings):**
  * Obsługa motywu jasnego oraz ciemnego (dopasowanego do preferencji systemowych).
  * Pełna lokalizacja językowa (języki: **polski**, **angielski**, **niemiecki**).

### 🛠️ Stos technologiczny

* **Framework:** [Flutter](https://flutter.dev/) (SDK: `^3.11.4`)
* **Zarządzanie stanem:** [Flutter Riverpod](https://pub.dev/packages/flutter_riverpod)
* **Baza danych i autoryzacja:** [Supabase](https://supabase.com/) (`supabase_flutter`)
* **Sztuczna inteligencja:** [Gemini API](https://ai.google.dev/) (model `gemini-3.5-flash-lite`)
* **Wykresy:** [fl_chart](https://pub.dev/packages/fl_chart)
* **Lokalizacja:** `flutter_localizations` oraz generator klas tłumaczeń z plików `.arb`
* **Przechowywanie danych lokalnych:** `shared_preferences`, a hasła w `flutter_secure_storage`

### 🧩 Architektura projektu

Struktura katalogów wewnątrz `lib/`:

* [`lib/main.dart`](lib/main.dart) – punkt wejściowy aplikacji, inicjalizacja Supabase oraz ładowanie konfiguracji środowiskowej.
* [`lib/models/`](lib/models/) – definicje modeli danych:
  * [`exam.dart`](lib/models/exam.dart) – model sprawdzianów/zadań.
  * [`grade.dart`](lib/models/grade.dart) – model pojedynczej oceny (wartość, waga, punkty).
  * [`subject.dart`](lib/models/subject.dart) – model przedmiotu i konfiguracji skali oceniania.
  * [`profile.dart`](lib/models/profile.dart) – informacje o koncie użytkownika.
* [`lib/providers/`](lib/providers/) – zarządzanie stanem Riverpod:
  * [`accounts_provider.dart`](lib/providers/accounts_provider.dart) – przełączanie między zapisanymi kontami aplikacji.
  * [`grade_provider.dart`](lib/providers/grade_provider.dart) – stan ocen, sprawdzianów i przedmiotów.
  * [`locale_provider.dart`](lib/providers/locale_provider.dart) – obsługa lokalizacji i języka aplikacji.
  * [`profile_provider.dart`](lib/providers/profile_provider.dart) – informacje o profilu zalogowanego użytkownika.
  * [`settings_provider.dart`](lib/providers/settings_provider.dart) – zarządzanie ustawieniami aplikacji.
  * [`theme_provider.dart`](lib/providers/theme_provider.dart) – zarządzanie motywem graficznym (jasny/ciemny).
* [`lib/services/`](lib/services/) – warstwa integracji i usług:
  * [`supabase_service.dart`](lib/services/supabase_service.dart) – operacje CRUD na bazie Supabase.
  * [`school_integration_service.dart`](lib/services/school_integration_service.dart) – klient integracji z dziennikiem Librus/Vulcan.
  * [`auto_sync_service.dart`](lib/services/auto_sync_service.dart) – automatyczna synchronizacja ocen i sprawdzianów w tle.
  * [`school_extraction_service.dart`](lib/services/school_extraction_service.dart) – lokalna ekstrakcja szczegółów ocen (punktacja, wagi).
  * [`gemini_parser_service.dart`](lib/services/gemini_parser_service.dart) – integracja z Gemini API do inteligentnej analizy ocen.
  * [`google_calendar_service.dart`](lib/services/google_calendar_service.dart) – dodawanie sprawdzianów do Kalendarza Google.
* [`lib/screens/`](lib/screens/) – ekrany aplikacji:
  * [`home_screen.dart`](lib/screens/home_screen.dart) – panel główny z ocenami, średnimi i opcją symulacji.
  * [`stats_screen.dart`](lib/screens/stats_screen.dart) – wizualizacja rozkładu ocen i trendów za pomocą wykresów.
  * [`calendar_screen.dart`](lib/screens/calendar_screen.dart) – widok kalendarza ze sprawdzianami i zadaniami.
  * [`school_sync_screen.dart`](lib/screens/school_sync_screen.dart) – konfiguracja i logowanie do e-dziennika Librus/Vulcan.
  * [`subject_detail_screen.dart`](lib/screens/subject_detail_screen.dart) – detale przedmiotu, edycja i dodawanie ocen.
  * [`settings_screen.dart`](lib/screens/settings_screen.dart) – konfiguracja motywu, języka oraz konta.
  * [`login_screen.dart`](lib/screens/login_screen.dart) – logowanie i rejestracja do konta GradePredictor (Supabase).
* [`lib/widgets/`](lib/widgets/) – reużywalne komponenty interfejsu:
  * [`prediction_dialog.dart`](lib/widgets/prediction_dialog.dart) – dialog symulacji ocen i prognozowania średniej.
  * [`translated_text.dart`](lib/widgets/translated_text.dart) – komponent obsługujący automatyczne lub predefiniowane tłumaczenia.
* [`lib/utils/`](lib/utils/) – klasy pomocnicze:
  * [`date_formatter.dart`](lib/utils/date_formatter.dart) – pomocnicze funkcje formatowania dat.
  * [`grade_converter.dart`](lib/utils/grade_converter.dart) – konwersja i normalizacja ocen szkolnych.
  * [`subject_translator.dart`](lib/utils/subject_translator.dart) – słowniki tłumaczenia i ujednolicania nazw przedmiotów.
* [`lib/l10n/`](lib/l10n/) – pliki lokalizacyjne dla systemu wielojęzyczności (`app_pl.arb`, `app_en.arb`, `app_de.arb`).

### 🚀 Przygotowanie do uruchomienia

#### 1. Klonowanie i instalacja zależności

Pobierz pakiety Flutter:
```bash
flutter pub get
```

#### 2. Konfiguracja środowiska (zmienne wrażliwe)

Aplikacja wymaga poprawnej konfiguracji usług zewnętrznych. Wszystkie klucze API są przechowywane w pliku `.env`, który **nigdy nie powinien trafić do systemu kontroli wersji (Git)**.

1. Skopiuj plik szablonu:
   ```bash
   cp .env.example .env
   ```
2. Otwórz plik `.env` i uzupełnij go o własne dane uwierzytelniające:
   ```env
   SUPABASE_URL=https://twoja-instancja.supabase.co
   SUPABASE_ANON_KEY=twoj-publiczny-klucz-anon-supabase
   GEMINI_API_KEY=
   ```
3. Analiza ocen przez Gemini jest opcjonalna; bez niej działa parser lokalny. Klucz trzymaj na serwerze, w funkcji Supabase:
   ```bash
   supabase secrets set GEMINI_API_KEY=twoj-klucz
   supabase functions deploy parse-grades
   ```
   `GEMINI_API_KEY` w `.env` służy tylko do pracy nad aplikacją, bo ten plik jest do niej pakowany.

#### 3. Konfiguracja bazy danych Supabase

Zaimplementuj strukturę tabel, kluczy obcych i polityk bezpieczeństwa (RLS) w swojej bazie Supabase za pomocą edytora SQL w panelu Supabase, uruchamiając zawartość pliku:

* [`supabase_setup.sql`](supabase_setup.sql)

#### 4. Uruchomienie projektu

Uruchom aplikację na podłączonym urządzeniu lub emulatorze:
```bash
flutter run
```

#### 5. Testy i wersja demo

```bash
flutter test                                    # testy
flutter run -d chrome --dart-define=DEMO=true   # demo bez Supabase
```

Testy sprawdzają liczenie średnich, import z dziennika i logowanie na prawdziwych ekranach. W demo i w testach zapytania do Supabase obsługuje [`demo_backend.dart`](lib/demo/demo_backend.dart). CI buduje też wersję webową i Android.

### 🔒 Bezpieczeństwo i dane wrażliwe

* **Przechowywanie danych:** Dane logowania do systemów Librus/Vulcan są przechowywane w magazynie kluczy systemu (np. Android Keystore) i używane wyłącznie w celu nawiązania bezpiecznego połączenia SSL z serwerami dziennika.
* **Klucze API:** Publiczny klucz Supabase (`anon`) pochodzi z pliku `.env`, a dostęp do danych ogranicza RLS. Klucz Gemini zostaje na serwerze, w funkcji Supabase dostępnej tylko dla zalogowanych.
* **Bezpieczeństwo w chmurze:** Tabele Supabase są zabezpieczone politykami Row Level Security (RLS), co gwarantuje, że zalogowani użytkownicy mają dostęp wyłącznie do własnych przedmiotów i danych.

### 📝 Licencja

Projekt jest udostępniony na licencji [MIT](LICENSE).

### 👨‍💻 Autor

**Ksawery Bloch** — [@TechniKsawery](https://github.com/TechniKsawery)

Jeśli masz pytania lub uwagi, zapraszam do kontaktu!

---

## 🇬🇧 English version

> A mobile Flutter application designed for students, helping manage grades, track exams, and predict average grades using advanced analysis and artificial intelligence.

### 🌟 Key Features

* **Home Screen:**
  * View current grades and averages across all subjects.
  * Quickly add/edit subjects, grades (traditional and point-based), and planned exams.
  * Intelligent average prediction system based on adding “simulated” grades.
* **Visual Statistics (Stats Screen):**
  * Bar chart of weighted averages for all subjects (`fl_chart`).
  * The best subject and subjects to improve.
  * PDF export.
* **Calendar and Schedule (Calendar Screen):**
  * A list of planned exams, quizzes, and homework tasks, ordered by date.
  * Adding deadlines to **Google Calendar**.
* **School Journal Synchronization (School Sync):**
  * Direct fetching of data (grades, lesson topics, homework, exams) from **Librus** and **Vulcan** systems.
  * Option to configure automatic background synchronization.
  * **Integration status:**
    - ✅ **Librus** – Connection tested and **working correctly**.
    - 🔄 **Vulcan** – Integration has not been tested yet. It will be implemented and tested in the future.
* **Smart Grade Parsing (Gemini AI):**
  * Uses **Gemini AI** (`gemini-3.5-flash-lite` by default) to analyze custom journal entries (e.g. point grades like “12/15”, interpreting teacher comments, etc.).
  * Supports both direct client-side calls and secure **Supabase Edge Functions**.
* **Customization (Settings):**
  * Light and dark theme support (matching system preferences).
  * Full language localization (languages: **Polish**, **English**, **German**).

### 🛠️ Technology Stack

* **Framework:** [Flutter](https://flutter.dev/) (SDK: `^3.11.4`)
* **State Management:** [Flutter Riverpod](https://pub.dev/packages/flutter_riverpod)
* **Database & Authentication:** [Supabase](https://supabase.com/) (`supabase_flutter`)
* **Artificial Intelligence:** [Gemini API](https://ai.google.dev/) (model `gemini-3.5-flash-lite`)
* **Charts:** [fl_chart](https://pub.dev/packages/fl_chart)
* **Localization:** `flutter_localizations` and translation class generator from `.arb` files
* **Local Data Storage:** `shared_preferences`, passwords in `flutter_secure_storage`

### 🧩 Project Architecture

Directory structure inside `lib/`:

* [`lib/main.dart`](lib/main.dart) – entry point of the app, initialization of Supabase and environment config loading.
* [`lib/models/`](lib/models/) – data model definitions:
  * [`exam.dart`](lib/models/exam.dart) – exam/task model.
  * [`grade.dart`](lib/models/grade.dart) – single grade model (value, weight, points).
  * [`subject.dart`](lib/models/subject.dart) – subject model and grading scale configuration.
  * [`profile.dart`](lib/models/profile.dart) – user account information.
* [`lib/providers/`](lib/providers/) – Riverpod state management:
  * [`accounts_provider.dart`](lib/providers/accounts_provider.dart) – switching between saved app accounts.
  * [`grade_provider.dart`](lib/providers/grade_provider.dart) – state of grades, exams, and subjects.
  * [`locale_provider.dart`](lib/providers/locale_provider.dart) – app localization and language handling.
  * [`profile_provider.dart`](lib/providers/profile_provider.dart) – logged-in user profile information.
  * [`settings_provider.dart`](lib/providers/settings_provider.dart) – app settings management.
  * [`theme_provider.dart`](lib/providers/theme_provider.dart) – theme management (light/dark).
* [`lib/services/`](lib/services/) – integration and service layer:
  * [`supabase_service.dart`](lib/services/supabase_service.dart) – CRUD operations on the Supabase database.
  * [`school_integration_service.dart`](lib/services/school_integration_service.dart) – Librus/Vulcan journal integration client.
  * [`auto_sync_service.dart`](lib/services/auto_sync_service.dart) – automatic background synchronization of grades and exams.
  * [`school_extraction_service.dart`](lib/services/school_extraction_service.dart) – local extraction of grade details (points, weights).
  * [`gemini_parser_service.dart`](lib/services/gemini_parser_service.dart) – Gemini API integration for intelligent grade analysis.
  * [`google_calendar_service.dart`](lib/services/google_calendar_service.dart) – adding exams to Google Calendar.
* [`lib/screens/`](lib/screens/) – application screens:
  * [`home_screen.dart`](lib/screens/home_screen.dart) – main dashboard with grades, averages, and simulation option.
  * [`stats_screen.dart`](lib/screens/stats_screen.dart) – visualization of grade distribution and trends using charts.
  * [`calendar_screen.dart`](lib/screens/calendar_screen.dart) – calendar view with exams and tasks.
  * [`school_sync_screen.dart`](lib/screens/school_sync_screen.dart) – configuration and login to the Librus/Vulcan e-journal.
  * [`subject_detail_screen.dart`](lib/screens/subject_detail_screen.dart) – subject details, editing, and grade adding.
  * [`settings_screen.dart`](lib/screens/settings_screen.dart) – theme, language, and account configuration.
  * [`login_screen.dart`](lib/screens/login_screen.dart) – login and registration for a GradePredictor account (Supabase).
* [`lib/widgets/`](lib/widgets/) – reusable UI components:
  * [`prediction_dialog.dart`](lib/widgets/prediction_dialog.dart) – grade simulation and average prediction dialog.
  * [`translated_text.dart`](lib/widgets/translated_text.dart) – component for automatic or predefined translations.
* [`lib/utils/`](lib/utils/) – helper classes:
  * [`date_formatter.dart`](lib/utils/date_formatter.dart) – date formatting helper functions.
  * [`grade_converter.dart`](lib/utils/grade_converter.dart) – conversion and normalization of school grades.
  * [`subject_translator.dart`](lib/utils/subject_translator.dart) – dictionaries for translating and standardizing subject names.
* [`lib/l10n/`](lib/l10n/) – localization files for the multilingual system (`app_pl.arb`, `app_en.arb`, `app_de.arb`).

### 🚀 Getting Started

#### 1. Clone and install dependencies

Fetch Flutter packages:
```bash
flutter pub get
```

#### 2. Environment configuration (sensitive variables)

The application requires proper configuration of external services. All API keys are stored in a `.env` file, which **must never be committed to version control (Git)**.

1. Copy the template file:
   ```bash
   cp .env.example .env
   ```
2. Open the `.env` file and fill in your own credentials:
   ```env
   SUPABASE_URL=https://your.supabase.instance.co
   SUPABASE_ANON_KEY=your-public-supabase-anon-key
   GEMINI_API_KEY=
   ```
3. Gemini analysis is optional; without it the local parser is used. Keep the key on the server, in the Supabase function:
   ```bash
   supabase secrets set GEMINI_API_KEY=your-key
   supabase functions deploy parse-grades
   ```
   `GEMINI_API_KEY` in `.env` is only for development, because that file is packed into the app.

#### 3. Configure the Supabase database

Implement the table structure, foreign keys, and security policies (RLS) in your Supabase database using the SQL editor in the Supabase panel by running the contents of:

* [`supabase_setup.sql`](supabase_setup.sql)

#### 4. Run the project

Run the application on a connected device or emulator:
```bash
flutter run
```

#### 5. Tests and the demo

```bash
flutter test                                    # tests
flutter run -d chrome --dart-define=DEMO=true   # demo without Supabase
```

The tests cover averages, the journal import and signing in on the real screens. In the demo and in tests, Supabase requests are answered by [`demo_backend.dart`](lib/demo/demo_backend.dart). CI also builds the web and Android versions.

### 🔒 Security and Sensitive Data

* **Data storage:** Login data for Librus/Vulcan systems is kept in the system keystore (e.g. Android Keystore) and used only to establish a secure SSL connection to journal servers.
* **API keys:** The public Supabase key (`anon`) comes from the `.env` file and data access is limited by RLS. The Gemini key stays on the server, in a Supabase function available only to signed-in users.
* **Cloud security:** Supabase tables are protected with Row Level Security (RLS) policies, ensuring that logged-in users only have access to their own subjects and data.

### 📝 License

This project is licensed under the [MIT License](LICENSE).

### 👨‍💻 Author

**Ksawery Bloch** — [@TechniKsawery](https://github.com/TechniKsawery)

If you have any questions or feedback, feel free to contact me!
