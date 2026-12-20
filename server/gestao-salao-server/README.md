# gestao_salao_server

The Gestão Salão API: Dart (`shelf`) over Postgres.

| Endpoint | Signed in | Answers |
| --- | --- | --- |
| `GET /health` | no | `{"status":"ok"}` |
| `GET /workspaces` | yes | The workspaces the user is a member of |
| `POST /workspaces` | yes | Creates a workspace from `{"name", "address"}`, with the user as its `owner`: 201 with the workspace, 400 when the name is empty |
| `PATCH /workspaces/<id>` | owner or admin | Renames it from `{"name", "address"}`: 200 with the workspace, 400 when the name is empty, 403 for anyone else |
| `DELETE /workspaces/<id>` | owner | Deletes it with its members: 204, 403 for anyone else |
| `GET /workspaces/<id>/members` | owner or admin | The workspace's members: `userId`, `email`, `role`. 403 for anyone else |
| `POST /workspaces/<id>/members` | owner or admin | Adds `{"email", "role"}` (`admin` or `worker`): 201 with `{"member", "hasCreatedAccount"}`, 400 for an invalid email or role, 403 for anyone else, 409 when already a member |
| `PATCH /workspaces/<id>/members/<userId>` | owner or admin | Changes the role from `{"role"}` (`admin` or `worker`): 200 with the member, 404 when not a member, 409 for the owner |
| `DELETE /workspaces/<id>/members/<userId>` | owner or admin | Removes the member: 204, 404 when not a member, 409 for the owner |
| `GET /workspaces/<id>/legal-entities` | owner or admin | The workspace's legal entities (PJs), each with its address. 403 for anyone else |
| `POST /workspaces/<id>/legal-entities` | owner or admin | Registers `{"cnpj", "legalName", "tradeName", "municipalRegistration", "taxRegime", "address": {"postalCode", "street", "number", "complement", "district", "city", "state"}}`: 201 with it, 400 for an invalid CNPJ or a missing field, 403 for anyone else, 409 when the CNPJ is already in the workspace |
| `PATCH /workspaces/<id>/legal-entities/<legalEntityId>` | owner or admin | Replaces its data with the same body: 200, 400, 403, 404 when not in the workspace, 409 for a CNPJ already used |
| `GET /workspaces/<id>/locations` | any member | The workspace's locations: `id`, `name`, `address`, `defaultLegalEntityId` (null when none). 403 for anyone else |
| `POST /workspaces/<id>/locations` | owner or admin | Creates one from `{"name", "address": {…}, "defaultLegalEntityId"}`: 201 with it, 400 for a missing name, an invalid address or a PJ of another workspace, 403 for anyone else |
| `PATCH /workspaces/<id>/locations/<locationId>` | owner or admin | Replaces its data with the same body: 200, 400, 403, 404 when not in the workspace |

Adding someone by email: if they signed in here before, they're added. If they
have a Firebase account but never signed in here, the server saves them and adds
them. If they have no account, the server creates one (email counted as
verified) and Firebase emails them a link to set their password; that is the
"password reset" email from the console's Templates, so word it as an invite
there.

Every signed-in request carries `Authorization: Bearer <Firebase ID token>`.
The server checks the token's signature against Google's published
certificates, its audience and issuer (your Firebase project) and its expiry,
then saves the user (Firebase uid, email, last seen). Checking a token doesn't
need a service account. The token itself is never stored: it expires within an
hour and anyone holding it could act as the user.

## Install (once)

Neither Postgres nor Docker was found on the development machine, so install
one of them.

**Postgres on Ubuntu/Debian:**

```bash
sudo apt install postgresql
sudo -u postgres createuser --pwprompt gestao_salao
sudo -u postgres createdb --owner gestao_salao gestao_salao
```

**Or with Docker:**

```bash
docker run -d --name gestao_salao_db -p 5432:5432 \
  -e POSTGRES_USER=gestao_salao -e POSTGRES_PASSWORD=<password> \
  -e POSTGRES_DB=gestao_salao postgres:17
```

Postgres 13 or newer is needed (`gen_random_uuid()`).

## Configure

Copy `example.env` to `.env` and fill it in. `FIREBASE_PROJECT_ID` is the
project id in the Firebase console (Project settings). `ALLOWED_ORIGIN`
(optional, default `*`) is the web app's origin for CORS.
`FIREBASE_SERVICE_ACCOUNT_FILE` is the path to a service account key: Firebase
console → Project settings → Service accounts → Generate new private key. Keep
it outside the repository and never commit it; it can create and change any
account in the project.

`bin/server.dart` and `bin/migrate.dart` read `.env` from the folder they run
in (`server/gestao-salao-server`); a variable already set in the shell wins over
the file.

## Run

```bash
dart pub get
dart run bin/migrate.dart   # applies the schema to an empty database
dart run bin/server.dart
```

There are no migrations while there is no real data: the schema is one file,
`migrations/0001_schema.sql`, rewritten in place. After changing it, wipe the
database and apply it again:

```bash
PGPASSWORD="$DATABASE_PASSWORD" psql -h "$DATABASE_HOST" -U "$DATABASE_USER" "$DATABASE_NAME" \
  -c 'drop schema public cascade; create schema public;'
```

Create workspaces from the app, or, to skip that, sign in once (the server
creates your user) and give yourself two:

```bash
psql -h localhost -U gestao_salao -d gestao_salao -v email=you@example.com -f scripts/dev_seed.sql
```

## Code

Same layers as the app, with `api/` in place of `ui/`:

```
lib/src/
  domain/     entities, repository contracts, failures, ServerSettings
  external/   datasources (Postgres, Firebase certificates), models, repositories, stores
  api/        controllers (shelf handlers), JSON formats, routes and middleware
bin/          server.dart (composition root), migrate.dart
migrations/   0001_schema.sql, the whole schema, rewritten in place (no migrations yet)
```

## Checks

```bash
dart analyze   # includes architecture_lints
dart test
```

## Not yet

- Firestore. The server will write read copies to Firestore with the same
  service account once a screen needs fast or live reads.
- Firebase Auth emulator tokens, which are unsigned, are rejected.

## Deploy (EC2)

`deploy/` holds what EC2 Manager runs, from its `actions.json` buttons:

- `bundle.sh` (on this computer) compiles `bin/server.dart` and `bin/migrate.dart`
  for x64 and arm64 Linux into `dist/gestao-salao-server.tar.gz`, with the
  migrations. The server needs no Dart installed.
- `setup.sh` (on the server, as root, on every deploy) creates the
  `gestao-salao-server` user, its own Postgres role and `gestao_salao` database
  (password generated on the server once and kept only in
  `/etc/gestao-salao-server/env`, which EC2 Manager's PostgreSQL tab can change),
  writes the rest of the settings there, installs to `/opt/gestao-salao-server`,
  applies the migrations and restarts the `gestao-salao-server` systemd service on
  `127.0.0.1:<port>`. Caddy, managed by EC2 Manager, serves the domain.
- `production.env` holds the settings that aren't secret. The service account
  key is copied over by the Deploy button from the service's files folder in
  EC2 Manager's library (`~/.local/share/com.example.ec2_manager/services/gest-o-sal-o-server/`).

The schema is applied once per database, by file name: after changing it, wipe
the server's database too before deploying.
