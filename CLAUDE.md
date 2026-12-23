# CLAUDE.md

Rules for changing code in this repository. Architecture and setup: `README.md`.

## Project

**Gestão Salão** manages beauty salons: schedule, clients, services, products, workers, admin, an account area and a **financial module with invoices, the most important feature**. A person can handle several salons, such as one company with two addresses; each salon is a **workspace** with its own pages.

Two parts:
- **App** (repo root): Flutter for web, desktop and mobile, Clean Architecture (`domain` / `external` / `ui`) plus a Dart workspace in `packages/`.
- **Server** (`server/gestao-salao-server/`): Dart (`shelf`) over Postgres, the source of truth. It checks Firebase ID tokens and holds the important endpoints. Firestore, when it comes, is a read copy the server writes for fast reads; the app never writes to it.

Work is **incremental**: each step adds the basic version of one thing, expecting major refactors later. Prefer the smallest piece that works end to end over complete features.

Domain vocabulary is **English**. Name new identifiers in the language of their neighbours.

| Term | Meaning |
| --- | --- |
| Workspace | One salon, at one address. A user is a member of one or more; the UI calls it "workspace" |
| Company | Not used: a workspace stands alone, and its legal entities are the businesses behind it |
| Member | A user's access to a workspace, with a role: `owner`, `admin`, `worker`, and a person of that workspace (`ac_workspace_n_users.person_id`) |
| Person | Anyone or any company a workspace deals with (`br_persons`), natural or legal. A person's roles (client, later professional) are tables of their own on its id. A workspace owns its persons; its legal entities and clients are shared by its locations, never with another workspace |
| Professional | Who does the services: many are hired as PJ, so not employees. From Lei 13.352/2016 (*profissional-parceiro*). The UI and the module say professional; the member role's code is still `worker` |
| Legal entity | A PJ (CNPJ, legal name, tax regime, address): a legal person of a workspace that can issue its invoices. A workspace has one or more; CNPJs may contain letters (IN RFB 2.229/2024), so they are text |
| Module | A section of a workspace: dashboard, schedule, clients, services, products, price tables, professionals, money in and out, invoices, stock movements, admin (`WorkspaceModuleEnum`). The Menu Drawer gathers some under an expandable group (`WorkspaceModuleGroupEnum`: Catalog, Financial) |
| Invoice | A fiscal document for a sale: NFS-e for services, NF-e/NFC-e for products. Not integrated with any tax system yet |
| Invoice event | One step of an invoice's life, with a copy of the data at that moment (see Domain-specific rules) |

## Existing code is the standard, read with context

The hand-written base (`ui/app`, `ui/workspaces`, `ui/workspace_shell`, `ui/settings`, `ui/splash`, `domain`, `external`, `packages/` and `server/gestao-salao-server/`) is the reference. `ui/auth` and `ui/settings` are copied from `../feature_lib`'s app; keep them close to it.
- Known gaps are the analyzer findings listed under Commands. Fix them when asked.
- `ui/workspace_shell` is go_router's `StatefulShellRoute` (`WorkspaceShellRoutes`), used directly because `custom_go_router` has no shell route yet: the frame (bar and navigation) stays while modules change inside it, and each module is a branch that keeps its page. `WorkspaceShellRoute` is one module's content. Its navigation also holds Account and Settings; outside a workspace, settings open in a dialog (`SettingsDialogView`).
- When a pattern conflicts with these rules or doesn't fit the need, point it out instead of quietly repeating or diverging from it.
- **Making later refactoring easy is the goal.** When it's unclear how something will scale, build it to come apart easily: small pieces, constructor-injected dependencies, nothing tangled with other features.
- Don't start unrequested refactors. Suggest them and let the user decide.

## Commands

```bash
flutter pub get
dart analyze                      # also runs architecture_lints; known infos: avoid_widget_methods on ThemeRegistryWidget.of, avoid_one_letter_names on AppDependencies' `GetIt i`, data_store_holds_state on AuthSessionStoragesStore, and name_what_it_is on every setter's `value` (a lint bug, see lint_implementation.md)
flutter test
(cd packages/app_design_system && flutter test)   # theme contrast and responsive layout
flutter test --update-goldens
flutter run --dart-define-from-file=.env
cd packages/app_l10n && flutter gen-l10n
cd packages/app_assets && dart run scripts/generate_sources.dart
```

Server (`server/gestao-salao-server/`, its own package, outside the Flutter workspace; setup in `server/gestao-salao-server/README.md`):

```bash
cd server/gestao-salao-server && dart pub get && dart analyze && dart test   # -x postgres to skip the database tests
cd server/gestao-salao-server && dart run bin/migrate.dart     # applies the schema to an empty database
cd server/gestao-salao-server && dart run bin/server.dart
```

Verify with `dart analyze` (`flutter analyze` leaves out `architecture_lints`) and the tests; say when a change isn't exercised by tests.

## Layer rules (non-negotiable)

- `ui` imports only `domain` and workspace packages, never `external/`. Sole exception: `ui/app/app_dependencies.dart` (composition root).
- `domain` never imports `external/` or `ui/`.
- `external` implements domain contracts and is the only layer touching SDKs and I/O (Dio, file system, platform channels, clipboard…). Static/singleton SDK calls go behind a class.
- Constructor parameters are interface types, never `*Impl`.

## Platform

Web, Android, iOS, Linux, Windows and macOS, from one code base. Nothing may tie the app to one platform.
- `dart:io` and platform-specific code are allowed **only inside `external/` datasources**; platform checks and `dart:io` types never leak into `domain` or `ui`. `flutter build web` must keep compiling.
- Firebase Auth comes through `feature_auth_firebase`: FlutterFire where it runs, Firebase's REST API on Linux. `firebase_options.dart` (`external/firebase/`, generated by `flutterfire configure`) is read only by `AppDependencies`.
- **Every page works in five sizes**: phone, tablet, desktop, wide and ultra wide (`DisplaySizeEnum`). Use `ResponsiveLayoutWidget` from `app_design_system`: it picks a builder by the width the widget is given, and a missing size falls back to the next smaller one. Give a size its own builder only when it really differs; the breakpoints are constructor defaults in `DisplaySizeBreakpointsSettings`.

## Theme and contrast

- Colors come only from the Material `ColorScheme` built by `AppThemeSettings` (`app_design_system`), in light and dark. No hex colors or `Colors.*` in widgets.
- Pair colors the way the scheme intends: `onX` text on `X`, `onSurfaceVariant` for secondary text, `outline` (not `outlineVariant`) for the edge of anything the user acts on. `outlineVariant` is for dividers only. No opacity on text, except Flutter's own disabled styles.
- `app_theme_settings_test.dart` checks 4.5:1 for text and 3:1 for control edges in both themes. Add a pair there when a new combination appears. Accessibility is not the goal yet but is coming, so don't add debt to it.

## Workspace packages (`packages/`)

Each package is built to be **exported to another project as is**.

| Package | Holds | Depends on |
| --- | --- | --- |
| `app_l10n` | Strings (`.arb`) and `context.l10n` | — |
| `app_assets` | Images, fonts and other assets | — |
| `app_design_system` | Theme (`AppThemeSettings`), responsive layout, design-system widgets | `app_assets` |

`error_handler_with_result` (`Result<T>`, the `Failure` hierarchy, also used by the server) and `custom_go_router` (typed routes over `go_router`) come from `../feature_support_lib/packages/`, by path, shared with other projects. Auth and settings come from `../feature_lib/packages/` (`feature_auth`, `feature_auth_settings`, `feature_auth_firebase`, `feature_auth_sandbox`, `feature_settings`, `feature_settings_components`). Don't change any of them from here: both repositories have their own `CLAUDE.md`. Code meant to be shared between projects grows there; suggest it instead of building a copy here.

- A package never imports the app (`package:gestao_salao/...`, renamed per project) or another package's `lib/src`. Edges only along the table; keep the graph shallow and acyclic and justify new edges.
- Each package is complete: own `pubspec.yaml` (`resolution: workspace`), `README.md`, `CHANGELOG.md`, barrel file `lib/<package>.dart`, and code generation run from inside it. None has a `CHANGELOG.md` so far; add one when touching them.
- Reusable-outside-the-app things (strings, assets, generic widgets, infrastructure) belong in packages; app business logic stays in `lib/`.
- Use the packages: UI text goes in **all four** `.arb` files in `packages/app_l10n/lib/src/l10n/` (`intl_en`, `intl_pt`, `intl_es`, `intl_fr`) via `context.l10n.<key>`; `untranslated.txt` must stay empty (no hard-coded strings); assets go in `app_assets`, not the app `pubspec.yaml`; prefer design-system components and theme values over inline ones.
- **Strings (l10n):**
  - Name each key after its English text, written out literally in snake_case (`url_cannot_be_empty`, `sent_url_is_invalid`). "Could not load saved items" → `could_not_load_saved_items`, not `library_load_error`. Prefixed keys (`home_*`, `*_label`, `delete_item_title`) are legacy style; never copy them.
  - Use `x`, `y`, `z`, `w` for variables, in that order, both in the key and in the placeholder: "Page {x}" → `page_x`; "{x} of {y} items" → `x_of_y_items`.
  - For long texts, keep the key literal but shorten it: keep the words that identify the text and drop filler. Add a suffix such as `_title` or `_message` only when the same text needs two keys.
  - **Automate it:** the agent may move any hard-coded UI string in its own diff into the four `.arb` files and run `flutter gen-l10n` without asking.
- Don't extract new packages unasked. Suggest it when it clearly fits.

## Required patterns

### Repository chain
```
domain/repositories/x_repository.dart       abstract interface class XRepository { Future<Result<T>> ... }
external/datasources/x_datasource.dart      class XDatasource { Future<T> ... }   // throws
external/repositories/x_repository_impl.dart  try { return Result.success(await datasource.m()); } catch (e, s) { return Result.failureFromCatch(e, s); }
```
- Entities and params live in `domain/dto/entities` and `domain/dto/params`; JSON parsing lives in `external/dto/models` (`XModel` → `XEntity`).
- **Datasources are the backend:** all I/O (HTTP, files, local storage, SDKs) happens there and nowhere else.
- There is no offline backend: datasources are plain classes calling the server (`WorkspaceDatasource`). Tests mock them.
- **Repositories own business logic and composition** and may combine many datasources into one object.
- When a controller combines several repositories to build one thing, weigh (case by case) a single repository returning the finished object.
- New failures extend `Failure` and set `isFatal`: domain ones in `domain/`, HTTP ones in `external/architecture/` (`data_failures.dart`).

### UI feature
Layout per feature: `ui/<feature>/<feature>_route.dart`, `controllers/`, `pages/`, `components/` (reference: `ui/workspaces`, `ui/workspace_shell`).
- `XStore extends ChangeNotifier implements ValueListenable<XStoreState>`, with a **sealed** `XStoreState` and a factory constructor per state (`WorkspacesStore`).
- **A state is a screen, not a variant** (the Cubit pattern, without the package). Each state is one distinct thing the page shows, paired with its own component (`workspaces_<state>_component.dart`): `initial`, `loading`, `empty`, `success`, `failure`. A route opened without a valid id is a `failure` (`InvalidRouteParamsFailure`), and what a page shows in several ways once loaded is a nested sealed class under `success`. Data lives only in the state where it exists (`success(List<X> items)`), so nothing is `late` or nullable waiting for a load: "items is null" can't happen. Never split one screen into several states that build the same component with small changes (`successSaving`, `editing`, `loadingMore`): that difference is data inside the state (`isSaving`, a mode enum) or a nested store. Two states that build the same component are one state.
- **A store with states always starts in `initial`** (`XStoreState _state = XStoreState.initial();`), the page before the controller has acted: an empty form, or a blank frame on a page that loads on open. Only the controller moves it on (`init()` → `loading` → `success` / `empty` / `failure`).
- **Plain fields sit next to the states** (MobX-style observable fields with `notifyListeners`, without the package) for what exists whatever the state is: the selected tab, a filter, form controllers. A value that only exists once loaded goes in its state instead. A page with a single screen has fields only, no sealed state: don't invent `initial` / `success` just to have a pair; add the sealed state when a second screen appears.
- **Constructors run no logic**, in any class (stores, controllers, routes, repositories, datasources, widgets): they only assign fields and create the objects the class owns in field initializers (a store's `TextEditingController`). No loading, I/O, subscriptions, listeners, `init()` calls, computation or branching; that starts in an explicit method (`controller.init()`, called by the page after the first frame).
- **The store holds all state** that affects what the user sees or submits: data, form values, tabs, filters, toggles, expanded items, and any controller (`TextEditingController`, `ScrollController`, `AnimationController`, `FocusNode`, form keys…) needed to restore the widget as the user left it (a form's store holds its `TextEditingController`s and form key). The store creates and disposes those controllers; pages and components keep no variables of their own.
- **A small widget may keep a controller that only animates what the store already says.** A button's expand `AnimationController` can live in the button, as long as `isExpanded` is in the store.
- **Per-item state goes in nested stores.** A `ProductPageStore` (or its success state) holds a list of `ProductItemStore`s, each with its own `isExpanded`, and its controller too when that matters.
- When unsure, ask.
- **Controllers are `const`, stateless plain classes** (`WorkspacesController`): only `final` injected dependencies (repositories positional, stores as `required` named, child controllers). No mutable fields, `late`, caches, flags, timers or subscriptions. They set `store.state` and nothing else UI-related.
- On failure: `store.state = XStoreState.failure(result.failure); result.failure.throwError();`. Never swallow errors; the global handler reports them.
- `XPage` is a `StatefulWidget` that calls `controller.init()` in a post-frame callback, then switches exhaustively over the state (`ValueListenableBuilder` / `ListenableBuilder`): one component per state, one state per component.
- Widgets for one feature go in its `components/`; design-system ones in `packages/app_design_system`.
- Naming: `XComponent` is a page section owned by that page (`WorkspaceShellPhoneComponent`); `XWidget` is a small reusable piece. Role suffixes `_dialog`, `_tile`, `_modal`, `_builder` stay.

### Routing
Every screen must open from a URL alone, like a web app.
- Inputs are primitives in path/query params. Never feed a screen objects via `extra`, constructors or globals. Detail screens take an **id** and load in their controller.
- `getRouteFromParams` rebuilds the full route from params only. Params are nullable and parsed leniently (`int.tryParse(params['id'] ?? '')`).
- **Expect missing or invalid params.** `hasValidParams` is never called by the router, so every screen that takes params must cope: the controller sets a failure state with `InvalidRouteParamsFailure`, and the page gives it its own text.
- Each feature has `XRouteConfig extends AppRouteConfig` (static `basePath`, `hasValidParams`, `getRouteFromParams`) and `XRoute extends AppRoute` (`toPath`, `toScreen`), registered in `ui/app/app_routes.dart`. The route builds the stores and controllers (`WorkspacesRoute`, `WorkspaceShellRoute`).
- Navigate with typed routes (`context.goToRoute(XRoute(...))`, `context.pushRoute(...)`), never raw paths.

### Dependency injection
- Register datasources and repositories in `AppDependencies._registerAll` as `registerFactory<Interface>(() => Impl(i.get(), ...))`. Never controllers or stores; routes build those, and `main.dart` the app-wide ones.
- Debug/mock variants are chosen at registration by an `EnvironmentSettings` flag, never `if (mock)` inside production classes.
- **Scoped containers:** a route group can own a `GetIt.asNewInstance()` container for things shared only within it. New contexts with shared state get `<context>_dependencies.dart` next to their routes file.
- **Stores are kept, never disposed by pages:** routes get them from `AppDependencies.stores.keep(XStore.new, workspaceId: ...)` (`app_stores_dependencies.dart`), one per workspace where it matters, so a page opened again shows what the user left. Switching accounts drops them all. A controller's `init` copes with a store that already has a state: lists load again without replacing what is shown with `loading`, and a finished form starts empty. The auth pages, from `feature_auth`, still make their own.
- **Locator-resolved dependencies are positional, interface-typed params** in every layer: `WorkspaceRepositoryImpl(i.get())`, `WorkspaceShellController(AppDependencies.get(), store: store, workspaceId: workspaceId, ...)`. Everything the caller builds or chooses (stores, child controllers, `appController`, route params) is `required` named.
- **Only routes use a service locator.** Exceptions: the containers' own registration and bootstrap in `main.dart`. Deeper dependencies are passed through constructors from the route.
- **Defaults come through the constructor, not from statics.** A value a class uses that could ever vary (a timeout, a page size, a delay) is a constructor parameter with a default (`this.pageSize = 20`), not a `static const` read inside the class, so callers and tests can change it.

### Settings
- Saved settings (theme, language and the app's own) go through `feature_settings` (`../feature_lib/packages/`, see its `README.md`): typed values, defaults, saving and changes as streams. Don't write a settings store, repository or storage by hand.
- The app declares its own in one `SettingsPlugin` in `domain/settings/` (`<App>Settings`, added to the `plugins` in `AppDependencies`; the template has none of its own yet). To add one, declare it there and list it in `settings`; read it with `settings.get(...)`, change it with `settings.set(...)`, and react to it with `settings.watch(...)`.
- There is one `Settings`, a singleton in `AppDependencies`, loaded in `main.dart` before the first frame. `AppWidget` saves what waits before the app closes.
- The page is the app's own (`ui/settings`), built from `feature_settings_components`: rows, groups and layouts that take values and callbacks and know nothing about `feature_settings`. Use its rows before writing one; when one is missing, suggest adding it there.

### Configuration
- Compile-time only, via `EnvironmentSettings` (`lib/src/domain/environment_settings.dart`, `String/bool.fromEnvironment`) fed by `--dart-define-from-file=.env`. New keys go in `.env` and `example.env`.
- Keys: `BASE_URL` (the server), `FIREBASE_API_KEY` (Linux only), `AUTH_EMULATOR_HOST`, `USES_SANDBOX_AUTH` (offline sign-in; the server rejects its sessions, so only the auth pages work with it), `INITIAL_PATH`, `IS_PRODUCTION`.
- The server reads its own from the process environment (`server/gestao-salao-server/example.env`).

### Authentication
- Firebase Auth through `feature_auth`, with email and password; an admin can also create the account. No guest access: `AppDependencies` removes it from the adapter.
- Protected routes get `redirect: redirectSignedOutToSignIn` in `AppRoutes` (signed out → sign-in, unverified email → verification). `AppWidget` re-runs it when the session changes. This only decides navigation: the server checks the token on every request.
- Several accounts on one device: `AuthAccountsRepository` (`feature_auth`) saves them and which is active. `AppDependencies.init` creates the auth for the active account (its own Firebase app and session storage keys), and switching runs `startApp` in `main.dart` again, so nothing built for one account reaches another. `AppController.updateActiveAccount` remembers who signs in and removes an account signed out of.
- `AuthTokenInterceptor` sends the ID token as `Authorization: Bearer`. The server verifies it against Google's certificates and saves the user (Firebase uid, email, last seen); it never stores tokens.

### Tests
- Mirror `lib/` under `test/src/` (in the app, each package and the server). Name tests `given ... when ... then ...`.
- Widget tests inject fake repositories and stores (`mocktail`); no real backend.
- Server datasources are tested against real Postgres (tag `postgres`, `PostgresTestDatabase`, one schema per test file), since mocks can't catch SQL mistakes. A new or changed datasource query gets such a test; repositories keep mocking datasources.
- Visual checks may render scratch goldens outside the repo; don't commit new goldens unasked.

## Readability

The most important rules in this file: code is read far more often than it is written.

- **Names say what the thing is or does.** Variables, functions, classes, files, l10n keys: a reader should know the purpose from the name alone, without opening it. Never ambiguous, never abbreviated to save space; a long, exact name beats a short, vague one (`isLocationInAcceptedRange`, not `ok` or `geoFlag`). If a name needs a comment to explain it, rename it.
- **Simple logic over clever logic.** Don't compress conditions into one dense expression that needs careful reading. Give each condition a named variable, then combine the names:
  ```dart
  // ✗
  if (!(f && !(t < s || t > e)) != g) ...

  // ✓
  final isFormFilled = ...;
  final isWithinAllowedHours = ...;
  final isLocationInAcceptedRange = ...;
  final canCheckout = isFormFilled && isWithinAllowedHours && isLocationInAcceptedRange;

  if (canCheckout) {
    checkout();
    return;
  }
  ```
- **Keep files short; delegate.** When a file grows, split it: page sections into `components/`, behaviour into controllers, I/O into datasources, per-item state into nested stores. Small single-purpose classes; split rather than grow. The folder tree should explain the feature before any file is opened.

## Code style

- Follow `analysis_options.yaml` (relative imports, single quotes, trailing commas, `prefer_final_locals`, `unawaited_futures`, no `print`).
- **No comments**, except `// BUG:`, `// TODO:` and `// REFACTOR:`, and `///` before a declaration for something truly non-obvious (a quirk, a measured threshold, a workaround).
- `dart analyze` also runs `architecture_lints` (`../feature_support_lib`, its README lists every rule): new code follows them.
- Enum types end with `Enum` and live in a file named after them: `ColorModeEnum` in `color_mode_enum.dart` (values stay plain: `ColorModeEnum.dark`). Generated code is exempt.
- Prefer `const` constructors and immutable state.

## Coupling and duplication

A guide, not a rule: don't duplicate or extract by reflex. Validated code (a page, a datasource, a feature folder) should be liftable and copyable with little untangling.
- **Duplicate rather than tie together.** When two segments need the same few lines, copying is often better than a shared helper both now depend on.
- **Extract only with a real purpose:** a meaningful named operation, hidden complexity, or a true single point of change.
- **No webs of calls:** no features reaching into each other's controllers, stores or components. Dependencies flow one way, through constructors. Copy, or point out that it belongs in a shared place.
- **Share what must have one source of truth** (domain contracts, `Result`/`Failure`, routing, design system, API formats) in a domain contract or a package, never via a helper borrowed from another feature.

## Server (`server/gestao-salao-server/`)

- Same layers, with `api/` in place of `ui/`: `api/controllers` (const classes whose methods are shelf handlers), `api/formats` (JSON out), `server_routes.dart` (routing and middleware). `bin/server.dart` is the composition root; no service locator.
- Repositories return `Result`; an expected failure (`InvalidTokenFailure`) becomes a 4xx response, anything else is thrown so shelf logs it and answers 500. Never swallow it.
- Postgres is the source of truth. SQL lives in datasources, with named parameters only (`Sql.named`), never string interpolation.
- **Table names** start with their area, two letters when possible and at most four: `ac_` access (users, members), `ws_` workspaces and locations, `br_` basic registry (persons, clients, legal entities), `ctl_` catalog and stock, `fn_` financial, `au_` audit, `sys_` system (alerts, settings, files; none yet). Base tables are plural (`br_persons`, `fn_invoices`). A junction (n:n) table is `<first singular>_n_<last plural>` with its own `id`: `ac_workspace_n_users`, `br_person_n_contacts`; the `_n_` marks it as one.
- **Important records keep a history** in `au_changes`: each create, edit and delete appends who, when and a full JSON copy of the record after it (the last copy, for a deletion), in the same transaction as the save, through `PostgresChangeDatasource.append`. It is appended only (a trigger refuses the rest) and keeps no foreign key to its record, so it outlives it; only deleting the whole workspace removes it. Clients, legal entities and catalog items have it; a new important record gets it too.
- **Types are tables, not text.** Each set of kinds (roles, person types, contact types, tax regimes, item types, invoice event types) is a type table (`ac_member_roles`, `br_contact_types`…) of `id smallint` and `code`, seeded in the schema; other tables keep the id (`role_id`). Ids never change once given. Queries turn codes into ids with a scalar subquery inside `values (...)`, so an unknown code fails on `not null` instead of inserting nothing; the API sends the code, and the app maps it to its enum, icon and text.
- A person's details live in the table of its kind, keyed by the person's id (`br_natural_persons.person_id`, `br_legal_entities.person_id`); role tables do the same (`br_clients`). Composite foreign keys keep a row's workspace and kind equal to its person's.
- **No migrations yet.** The schema is one file, `server/gestao-salao-server/migrations/0001_schema.sql`, applied by `bin/migrate.dart`. A schema change rewrites that file and the database is wiped (`drop schema public cascade`); never add a second file. Numbered, append-only migrations start only once real data exists, and the user decides when.
- `architecture_lints` doesn't know `api/` yet, so check its layer rules by hand: `domain` imports neither `external` nor `api`, and `api` doesn't import `external`.

## Domain-specific rules

- **Invoices must be clear and auditable.** Every step of an invoice (draft, edit, issue request, response, rejection, cancellation…) is an **invoice event**: appended, never updated or deleted, with who, when, what happened, and a **full copy of the invoice data at that moment** (not a diff), plus the raw request and response when a tax system is involved. The current invoice is derived from its events. The UI shows this history step by step.
- Invoice state changes only on the server, in one transaction with its event.
- Money is an integer number of cents (`int`), never `double`.
- Everything a workspace owns carries its `workspace_id`, and every server query filters by the signed-in user's membership.
- The dashboard starts small: only numbers that lead to an action. Ask before adding a metric.

## Don't touch without asking

- `.env`, `server/gestao-salao-server/.env` and any secrets or signing files (`key.properties`, `*.jks`, Firebase service account JSON).
- Version in `pubspec.yaml`.

## Git

- No branch strategy yet: ask before creating branches.
- **Commit only when the current request asks for it.**
