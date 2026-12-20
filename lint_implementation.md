# architecture_lints: new rules in gestao_salao

Session of 2026-12-20. Applied to the app (`analysis_options.yaml`) and the
server (`server/gestao-salao-server/analysis_options.yaml`). Nothing committed.

## Enabled

All 14 new rules are listed in both files:

| Rule | App | Server |
| --- | --- | --- |
| `repository_takes_no_functions`, `repository_methods_return_future`, `factory_without_io`, `avoid_map_entry_pattern`, `avoid_if_wrapping_if`, `assets_in_assets_package` | on, nothing to fix | on, nothing to fix |
| `avoid_negated_if`, `max_two_plain_checks` | on, fixed | on, fixed |
| `avoid_nested_ternary`, `plain_collection_elements`, `blank_line_around_collection_for` | on, fixed | on, nothing to fix |
| `data_store_holds_state` | on, 1 finding left (below) | on, nothing to fix |
| `avoid_dart_io` | on, nothing to fix | **off** (below) |
| `doc_comment_shape` | **off** (below) | **off** (below) |

Results: `dart analyze` on the server reports no issues. On the app it reports
29 infos: 26 are the `name_what_it_is` setter bug and 3 are known. `flutter test`
(77 tests), the `app_design_system` tests (42) and the server's `dart test` (48)
all pass. The `known infos` line in `CLAUDE.md` is updated: the 5
`class_says_what` infos are gone now that `Interceptor` and `Builder` are
accepted.

## What changed in the code

- **Negated ifs.** I named each check for what is true, choosing per case:
  - The "show loading only when nothing is on screen yet" checks became
    `isNothingShown = store.state is! …SuccessState`.
  - The form guards became
    `isSaveBlocked = !isFormValid || store.isSaving`.
  - Missing route params became `isMissingParams` / `isMissingWorkspaceId`.
    The legal entity form uses `isCreating` instead of `!isEditing`.
  - The failure components use `canTryAgain`.
  - `DebugFillButton` uses `kReleaseMode || kProfileMode`.
  - Where a positive name couldn't change (permission and existence checks
    from a datasource, such as `canManageWorkspace` or `doesLocationExist`),
    I used `x == false`, as the rule's README allows.
- **Server `role` promotion.** `isRoleAllowed == false` loses Dart's type
  promotion of `role`, so that guard became
  `isRoleRefused = role == null || !role.canBeGivenToNewMembers`. That shows
  where `== false` can't be used.
- **Nested ternary** in `InverseBrightnessBuilder`: the inner one is now named
  `oppositeTheme`.
- **Collection `if` inside a `for`** (`WorkspaceMembersController`): the list
  is filtered first into `remainingMembers`.
- **Bool names.** `RandomFieldValuesSynthesizer.cnpj(allowsLetters:)` became
  `canHoldLetters`, and its local `usesLetter` became `isLetter`.
- **Blank lines** around two multi-line collection `for`s.

## Lint bugs and gaps found

1. **`name_what_it_is` flags every setter's `value`** (26 infos here). The
   README says an empty noun is "fine as a setter's value".
   `NamedVariableVisitor` works out `isOfSetter` and passes it to
   `checkParameter`, but `NameWhatItIs.checkParameter` never reads it. The fix
   belongs in `feature_support_lib`, so I left the setters alone. The
   `@override get value` of `ValueListenable` isn't flagged, which is right.
2. **`are` is not in `questionWords`**, but `were` is. `areParamsValid` and
   `areMembersShown` were reported as names without a noun. I renamed them
   here anyway, but `are` probably belongs in the list.
3. **`avoid_one_letter_names` now flags `GetIt i`** in
   `AppDependencies._registerAll`. `CLAUDE.md` documents `i.get()` as the
   registration pattern
   (`registerFactory<Interface>(() => Impl(i.get(), ...))`). Renaming it to
   `locator` touches every registration line and the docs, so I left it.
   Either allow it in `app_dependencies.dart`, as `max_lines` and
   `avoid_static_classes` already do, or decide on the rename.
4. **`data_store_holds_state` on `AuthSessionStoragesStore`**
   (`external/stores/`). The rule says to move the change into a repository or
   datasource. But only the composition root uses this store, as a static
   cache that has to outlive `AppDependencies.restart`, and no repository sits
   in between. With a public map, `AppDependencies` would do the
   `putIfAbsent`, which is no better. I left it. It may need a different name
   (it isn't really a "store" in the rule's sense) or an exception.
5. **`doc_comment_shape` doesn't pass on its own package.**
   `DocCommentShape`'s `QUIRK:` doc is several sentences in its summary, and
   `DocCommentText`'s doc has no anchor, so both would be reported. The rule
   looks like it is still settling.

## Why `doc_comment_shape` is off

It reports **87 docs in the app and 61 on the server**: almost every `///` in
the project. Most of them are the "reads like a comment" message. These docs
are the kind `CLAUDE.md` allows ("something truly non-obvious"), and many hold
domain knowledge, for example:

- `/// The inscrição municipal, which NFS-e needs; may be empty for now.`
- `/// Each character counts as its code minus 48 (IN RFB 2.229/2024).`

Meeting the rule means rewriting each of them by hand: a summary of at most 12
words starting with a verb, `Whether` or `A`/`The`, with a `[reference]` or a
`QUIRK:` tag, and every other paragraph anchored. For some, it means deciding
whether to delete them. That is a large diff for someone who reviews every
line, and 148 infos would bury every other finding. I turned it off in both
files so `dart analyze` stays useful. Turn it on again once the rule settles or
when you want that pass done.

An example of what the rewrite would look like:

```dart
// now
/// Fails with `LegalEntityNotFoundFailure` when it isn't in the workspace.

// shaped
/// Returns the [LegalEntityEntity] of [legalEntityId] in [workspaceId].
///
/// Fails with [LegalEntityNotFoundFailure] when it isn't in the workspace.
```

One thing to decide before that pass: the rule wants `[LegalEntityNotFoundFailure]`
references, which `comment_references` (on in this project) then checks. So a
doc may need an import just to mention a type.

## Why `avoid_dart_io` is off on the server

The server is a native Dart process, never compiled for the web, so the rule's
reason for being doesn't apply. It flags `EnvFileReader` and
`MigrationDatasource`. Moving them to `platform_io` would add a dependency and
change `MigrationDatasource`'s `Directory` parameter, `bin/migrate.dart` and
the tests, with no gain. It stays on in the app, which has no findings.
