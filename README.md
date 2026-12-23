# Gestão Salão

Salon management for web, desktop and mobile: schedule, clients, services,
products, workers, admin, account, and a financial module with invoices. Each
salon is a workspace; one person can have several, and each workspace has its
members.

Built in small increments. What works today:

- Sign in with Firebase (email and password, verification, recovery).
- The workspaces the account is a member of, and creating one (its creator
  becomes its owner).
- The admin module, for owners and admins:
  - the workspace: edit its name and address; only the owner deletes it;
  - its members: add people by email as admin or worker, change their role, or
    remove them. The owner can't be changed or removed. Without an account, the
    server creates one and Firebase emails a link to set the password.
- Several accounts on one device (Account): add one, switch between
  them. Signing out removes that account and opens the next.
- Your own account: change your name, and your password with the current one.
- Account and Settings sit in the workspace's navigation, under the modules.
  Outside a workspace, the settings icon opens them in a dialog.
- A workspace shell with every module in its navigation, laid out for phone,
  tablet, desktop, wide and ultra wide screens. Every module but admin is a
  placeholder.
- English, Portuguese, Spanish and French; light and dark themes.
- `server/gestao-salao-server/`: a Dart API that verifies Firebase ID tokens, saves who signed in
  and manages their workspaces and members in Postgres.

Rules for changing the code are in [`CLAUDE.md`](CLAUDE.md).

## Project structure

```
lib/
  main.dart
  src/
    domain/      # entities, repository contracts, failures, EnvironmentSettings
    external/    # datasources (HTTP), models, repository implementations, interceptors
    ui/          # app, auth, splash, workspaces, workspace_shell, settings
packages/
  app_assets/          # images and other assets + generated accessors
  app_design_system/   # theme (AppThemeSettings), ResponsiveLayoutWidget, widgets
  app_l10n/            # ARB files (en, pt, es, fr) + generated localizations
server/
  gestao-salao-server/ # Dart API over Postgres (see its README.md)
  invoice-gateway-server/ # issues NFS-e (a fake national authority for now)
  file-bucket-server/  # self-hosted file bucket with signed URLs
  trinks-import/       # read-only import from Trinks into the database
test/                  # tests mirroring lib/src
```

It depends on two sibling repositories, cloned next to this folder:
`../feature_support_lib` (`Result`/`Failure`, typed routes, architecture lints)
and `../feature_lib` (auth and settings).

## Running the app

Against Firebase (project `gestao-salao-d8c2a`): copy `example.env` to `.env`
and set `FIREBASE_API_KEY` (Firebase console → Project settings → Web API key).
Set `BASE_URL` and start the server (`server/gestao-salao-server/README.md`): all
workspace data comes from it. Then:

```bash
flutter run --dart-define-from-file=.env
```

In the Firebase console, enable Authentication → Sign-in method → Email/Password.

Sign-in uses FlutterFire (`firebase_auth`) on Android, iOS, macOS, web and
Windows, configured in `lib/src/external/firebase/firebase_options.dart`, and
Firebase's REST API with `FIREBASE_API_KEY` on Linux. After adding a platform or
changing a bundle id, regenerate it:

```bash
flutterfire configure --project=gestao-salao-d8c2a --out=lib/src/external/firebase/firebase_options.dart
```

## Checks

```bash
dart analyze                                  # includes architecture_lints
flutter test
(cd packages/app_design_system && flutter test)   # contrast and layout
(cd server/gestao-salao-server && dart analyze && dart test)
```

## Localization

Edit the four ARB files in `packages/app_l10n/lib/src/l10n/`, then:

```bash
cd packages/app_l10n && flutter gen-l10n
```

`untranslated.txt` should stay `{}`.
