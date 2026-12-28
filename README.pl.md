# GradePredictor

🇬🇧 [English](README.md) · 🇵🇱 Polski · 🇩🇪 [Deutsch](README.de.md)

[![CI](https://github.com/TechniKsawery/grade-predictor/actions/workflows/ci.yml/badge.svg)](https://github.com/TechniKsawery/grade-predictor/actions/workflows/ci.yml)

> ▶️ **[Otwórz demo w przeglądarce](https://techniksawery.github.io/grade-predictor/)**
>
> Kliknij „Wejdź na konto demo”. To ten sam kod co w aplikacji, tylko z przykładowymi ocenami. Zmiany zostają w Twojej przeglądarce.

![Demo](docs/demo.png)

Aplikacja we Flutterze dla uczniów: zbiera oceny i sprawdziany, liczy średnie ważone i pokazuje, czego brakuje do wymarzonej oceny.

## Funkcje

- **Oceny i średnie:** zwykłe i punktowe, z wagami, dla każdego przedmiotu
- **Prognozowanie:** dodaj planowaną ocenę i od razu zobacz nową średnią
- **Import z Librusa:** oceny, tematy lekcji, zadania domowe i sprawdziany, także automatycznie, gdy aplikacja jest otwarta
- **Statystyki:** wykres słupkowy średnich, najlepszy przedmiot, przedmioty do poprawy i eksport do PDF
- **Terminarz:** sprawdziany, kartkówki i zadania według dat, z dodawaniem do Google Calendar
- **Gemini AI** odczytuje nietypowe wpisy z dziennika, np. „12/15”; bez klucza działa parser lokalny
- **Trzy języki** (polski, angielski, niemiecki), jasny i ciemny motyw

Dziennik Vulcan nie jest jeszcze obsługiwany; próba synchronizacji kończy się komunikatem o błędzie.

## Technologie

Flutter i Dart (SDK `^3.11.4`), Riverpod, Supabase (baza, logowanie, Edge Functions), Gemini API, fl_chart, GitHub Actions.

## Struktura

| Folder w `lib/` | Zawartość |
|---|---|
| `screens/` | pulpit, przedmiot, statystyki, terminarz, synchronizacja z dziennikiem, ustawienia, logowanie |
| `providers/` | stan Riverpod: oceny, konta, profil, język, motyw, ustawienia |
| `services/` | Supabase, import z Librusa, automatyczna synchronizacja, Gemini, Google Calendar, bezpieczny magazyn haseł |
| `models/` | przedmiot, ocena, sprawdzian, profil |
| `utils/` `widgets/` | przeliczanie ocen, odczyt liczb i dat, okno prognozy |
| `l10n/` | tłumaczenia: polski, angielski, niemiecki |
| `demo/` | zamiennik Supabase dla wersji demo i testów |

## Uruchomienie

1. Załóż projekt w Supabase i uruchom [`supabase_setup.sql`](supabase_setup.sql) w edytorze SQL. Skrypt tworzy tabele i polityki RLS.
2. Skopiuj `.env.example` jako `.env` i ustaw `SUPABASE_URL` oraz `SUPABASE_ANON_KEY`. Nie dodawaj tego pliku do repozytorium.
3. Uruchom aplikację:

```bash
flutter pub get
flutter run
```

Gemini jest opcjonalne. Klucz trzymaj na serwerze, w funkcji Supabase:

```bash
supabase secrets set GEMINI_API_KEY=twoj-klucz
supabase functions deploy parse-grades
```

`GEMINI_API_KEY` w `.env` służy tylko do pracy nad aplikacją, bo ten plik jest do niej pakowany.

## Testy i demo

```bash
flutter test                                    # testy
flutter run -d chrome --dart-define=DEMO=true   # demo bez Supabase
```

Testy sprawdzają liczenie średnich, import z dziennika, bezpieczny magazyn haseł i logowanie na prawdziwych ekranach. CI buduje też wersję webową i Android.

## Bezpieczeństwo

- Dane logowania do dziennika są w magazynie kluczy systemu (np. Android Keystore) i służą tylko do połączenia z dziennikiem.
- Row Level Security ogranicza każdego użytkownika do jego własnych danych.
- Klucz Gemini zostaje w funkcji Supabase dostępnej tylko dla zalogowanych.

## Licencja

[MIT](LICENSE)

## Autor

Ksawery Bloch, [@TechniKsawery](https://github.com/TechniKsawery)
