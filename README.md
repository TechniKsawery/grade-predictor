# GradePredictor

🇬🇧 English · 🇵🇱 [Polski](README.pl.md) · 🇩🇪 [Deutsch](README.de.md)

[![CI](https://github.com/TechniKsawery/grade-predictor/actions/workflows/ci.yml/badge.svg)](https://github.com/TechniKsawery/grade-predictor/actions/workflows/ci.yml)

> ▶️ **[Open the live demo](https://techniksawery.github.io/grade-predictor/)**
>
> Choose EN, then "Open the demo account". It is the same code as the app, with sample grades. Changes stay in your browser.

![Demo](docs/demo.png)

A Flutter app for students: it collects grades and exams, calculates weighted averages and shows what is needed for a target grade.

## Features

- **Grades and averages:** traditional and point-based grades with weights, for every subject
- **Forecasting:** add a planned grade and see the new average at once
- **Import from Librus**, the Polish school e-journal: grades, lesson topics, homework and exams, also automatically while the app is open
- **Statistics:** a bar chart of averages, the best subject, subjects to improve and PDF export
- **Schedule:** exams, quizzes and homework by date, which can be added to Google Calendar
- **Gemini AI** interprets unusual journal entries, such as "12/15"; without a key a local parser is used
- **Three languages** (Polish, English, German), a light and a dark theme

The Vulcan e-journal is not supported yet; syncing it ends with an error message.

## Stack

Flutter and Dart (SDK `^3.11.4`), Riverpod, Supabase (database, sign-in, Edge Functions), Gemini API, fl_chart, GitHub Actions.

## Structure

| Folder in `lib/` | Contents |
|---|---|
| `screens/` | home, subject, statistics, schedule, e-journal sync, settings, login |
| `providers/` | Riverpod state: grades, accounts, profile, language, theme, settings |
| `services/` | Supabase, Librus import, automatic sync, Gemini, Google Calendar, secure storage |
| `models/` | subject, grade, exam, profile |
| `utils/` `widgets/` | grade conversion, number and date parsing, forecast dialog |
| `l10n/` | Polish, English and German translations |
| `demo/` | stand-in for Supabase used by the demo and the tests |

## Running

1. Create a Supabase project and run [`supabase_setup.sql`](supabase_setup.sql) in its SQL editor. It creates the tables and the RLS policies.
2. Copy `.env.example` to `.env` and set `SUPABASE_URL` and `SUPABASE_ANON_KEY`. Do not commit this file.
3. Run the app:

```bash
flutter pub get
flutter run
```

Gemini is optional. Keep its key on the server, in a Supabase function:

```bash
supabase secrets set GEMINI_API_KEY=your-key
supabase functions deploy parse-grades
```

`GEMINI_API_KEY` in `.env` is only for development, because that file is packed into the app.

## Tests and demo

```bash
flutter test                                    # tests
flutter run -d chrome --dart-define=DEMO=true   # demo without Supabase
```

The tests cover averages, the journal import, secure storage and signing in on the real screens. CI also builds the web and Android versions.

## Security

- E-journal credentials are kept in the system key store (e.g. Android Keystore) and are used only to connect to the journal.
- Row Level Security limits every user to their own data.
- The Gemini key stays in a Supabase function available only to signed-in users.

## Licence

[MIT](LICENSE)

## Author

Ksawery Bloch, [@TechniKsawery](https://github.com/TechniKsawery)
