# gestao_salao_server

The Gestão Salão API: Dart (`shelf`) over Postgres.

| Endpoint | Signed in | Answers |
| --- | --- | --- |
| `GET /health` | no | `{"status":"ok"}` |
| `GET /workspaces` | yes | The workspaces the user is a member of |
| `POST /workspaces` | yes | Creates a workspace from `{"name", "address"}`, with the user as its `owner`: 201 with the workspace, 400 when the name is empty |
| `PATCH /workspaces/<id>` | owner or admin | Renames it from `{"name", "address"}`: 200 with the workspace, 400 when the name is empty, 403 for anyone else |
| `DELETE /workspaces/<id>` | owner | Deletes it with its members: 204, 403 for anyone else, 409 when it issued invoices (fiscal records are kept) |
| `GET /workspaces/<id>/members` | owner or admin | The workspace's members: `userId`, `email`, `role`. 403 for anyone else |
| `POST /workspaces/<id>/members` | owner or admin | Adds `{"email", "role"}` (`admin` or `worker`): 201 with `{"member", "hasCreatedAccount"}`, 400 for an invalid email or role, 403 for anyone else, 409 when already a member |
| `PATCH /workspaces/<id>/members/<userId>` | owner or admin | Changes the role from `{"role"}` (`admin` or `worker`): 200 with the member, 404 when not a member, 409 for the owner |
| `DELETE /workspaces/<id>/members/<userId>` | owner or admin | Removes the member: 204, 404 when not a member, 409 for the owner |
| `GET /workspaces/<id>/legal-entities` | owner or admin | The workspace's legal entities (PJs), each with its address. 403 for anyone else |
| `POST /workspaces/<id>/legal-entities` | owner or admin | Registers `{"cnpj", "legalName", "tradeName", "municipalRegistration", "municipalityCode", "taxRegime", "address": {"postalCode", "street", "number", "complement", "district", "city", "state"}}`: 201 with it, 400 for an invalid CNPJ or a missing field, 403 for anyone else, 409 when the CNPJ is already in the workspace |
| `PATCH /workspaces/<id>/legal-entities/<legalEntityId>` | owner or admin | Replaces its data with the same body: 200, 400, 403, 404 when not in the workspace, 409 for a CNPJ already used |
| `GET /workspaces/<id>/locations` | any member | The workspace's locations: `id`, `name`, `address`, `defaultLegalEntityId` (null when none). 403 for anyone else |
| `POST /workspaces/<id>/locations` | owner or admin | Creates one from `{"name", "address": {…}, "defaultLegalEntityId"}`: 201 with it, 400 for a missing name, an invalid address or a PJ of another workspace, 403 for anyone else |
| `PATCH /workspaces/<id>/locations/<locationId>` | owner or admin | Replaces its data with the same body: 200, 400, 403, 404 when not in the workspace |
| `GET`, `POST /workspaces/<id>/clients` | any member | Lists, or creates from `{"name", "cpf", "email", "phone"}` (CPF optional, checked when given): 201, 400, 403 |
| `PATCH`, `DELETE /workspaces/<id>/clients/<clientId>` | any member | Replaces its data (200) or deletes it (204); 400, 403, 404 when not in the workspace |
| `GET /workspaces/<id>/catalog-items` | any member | Services and products: `id`, `kind` (`service` or `product`), `name`, `description`, `priceCents`, `measure` (`unit`, `milliliter` or `gram`), `contentAmount` (how much of the measure one package holds) |
| `POST /workspaces/<id>/catalog-items`, `PATCH`, `DELETE …/<catalogItemId>` | owner or admin | Creates (201), replaces (200) or deletes (204) from `{"kind", "name", "description", "priceCents", "measure", "contentAmount"}` (the last two default to `unit` and 1); 400 for a missing kind or name, a content amount below 1, or a price that isn't a whole number of cents of 0 or more, 403, 404 |
| `GET /workspaces/<id>/stock-movements` | any member | Every product's movements, newest first, each with its `itemName` |
| `GET /workspaces/<id>/financial-records` | owner or admin | Money in and out, newest first: `id`, `direction` (`incoming` or `outgoing`), `amountCents`, `description`, `occurredAt`, `createdByEmail`, `invoiceId` and `invoiceNumber` (`series-number`, empty without an invoice) |
| `POST /workspaces/<id>/financial-records` | owner or admin | Records money with no invoice (201) from `{"direction", "amountCents", "description"}`; 400 for no direction, an amount that isn't a whole number of cents above 0, or no description; 403 |
| `GET /workspaces/<id>/catalog-items/<catalogItemId>/stock-movements` | any member | A product's movements, newest first: `id`, `catalogItemId`, `direction` (`incoming` or `outgoing`), `quantity`, `reason`, `createdAt`, `createdByEmail`; 404 for an item not in the workspace |
| `POST /workspaces/<id>/catalog-items/<catalogItemId>/stock-movements` | owner or admin | Records one (201) from `{"direction", "quantity", "reason"}`; 400 for a service, no direction or a quantity that isn't a whole number above 0, 403, 404 |
| `POST /workspaces/<id>/file-uploads` | any member | Signs an upload (201) from `{"name", "contentType", "sizeBytes"}`: `fileId`, `uploadUrl`, `uploadMethod`, `uploadHeaders`, `expiresAt`. The app then sends the bytes to the bucket itself; 400 for an empty name, an unreadable type or a size of 0 or over 20 MB |
| `POST /workspaces/<id>/catalog-items/<catalogItemId>/files` | owner or admin | Attaches the uploaded file (201) from `{"fileId", "name", "contentType", "sizeBytes"}`; 404 for an item not in the workspace |
| `GET /workspaces/<id>/catalog-items/<catalogItemId>/files` | any member | The item's files in order: `id`, `name`, `contentType`, `sizeBytes`, `uploadedByEmail`, `createdAt`, `downloadUrl` (signed for 15 minutes) |
| `POST /workspaces/<id>/clients/<clientId>/files` | any member | Attaches to a client, as above |
| `GET /workspaces/<id>/clients/<clientId>/files` | any member | The client's files, as above |
| `DELETE /workspaces/<id>/files/<fileId>` | owner or admin for an item's file, any member for a client's | Removes the record and the bucket's copy (204); 404 |
| `GET /workspaces/<id>/sessions/<sessionId>/files`, `POST` | any member | A session's files, and attaching one, as above |
| `POST /workspaces/<id>/file-uploads` | any member | Signs an upload (201) from `{"name", "contentType", "sizeBytes"}`: `fileId`, `uploadUrl`, `uploadMethod`, `uploadHeaders`, `expiresAt`; 400 for an empty name, a type that isn't `type/subtype`, or a size of 0 or above 20 MB |
| `GET /workspaces/<id>/clients/<clientId>/sessions` | any member | The client's history, newest first: `id`, `clientId`, `clientName`, `state` (`scheduled`, `ongoing`, `cancelled` or `completed`), `observations`, `startedAt`, `finishedAt`, `createdAt`, `createdByEmail`, `items`; 404 for a client not in the workspace |
| `POST /workspaces/<id>/clients/<clientId>/sessions` | any member | Starts one (201) from `{"state", "observations"}`; ongoing and completed set `startedAt`, completed and cancelled set `finishedAt` |
| `GET /workspaces/<id>/sessions/<sessionId>`, `PATCH` | any member | One session, and changing its state and observations (200); 400, 404 |
| `POST /workspaces/<id>/sessions/<sessionId>/items` | any member | Records what was used (201, the whole session) from `{"catalogItemId", "name", "quantityUsed", "isTakenFromStock", "observations"}`: an empty `catalogItemId` is free text named by `name`; `isTakenFromStock` also records an outgoing stock movement of `quantityUsed`, with the client's name as its reason. 400 for free text from stock, stock without an amount, an amount below 1, or a service from stock |
| `DELETE /workspaces/<id>/sessions/<sessionId>/items/<sessionItemId>` | any member | Removes a used item (200, the whole session); its stock movement stays |
| `GET /workspaces/<id>/price-tables` | any member | Price tables, the default first: `id`, `name`, `isDefault` |
| `POST /workspaces/<id>/price-tables`, `PATCH …/price-tables/<priceTableId>` | owner or admin | Creates (201, copying the default table's prices) or renames (200) from `{"name"}`; 400 for an empty name, 403, 404 |
| `GET /workspaces/<id>/price-tables/<priceTableId>/prices` | any member | `catalogItemId`, `priceCents` for each priced item |
| `PUT /workspaces/<id>/price-tables/<priceTableId>/prices/<catalogItemId>` | owner or admin | Sets a price from `{"priceCents"}` (200); 400 for a price that isn't a whole number of cents of 0 or more, 403, 404 |
| `GET /workspaces/<id>/invoices` | owner or admin | Newest first: `id`, `series`, `number`, `status` (`issuing`, `issued`, `rejected`, `failed`), `takerName`, `totalCents`, `createdAt`. 403 for anyone else |
| `POST /workspaces/<id>/invoices` | owner or admin | Issues an NFS-e for `{"legalEntityId", "clientId", "catalogItemId"}` (a service) through the invoice gateway: 201 with the invoice whatever the authority answered (its last event says), 400 for records not in the workspace or a product, 403 |
| `GET /workspaces/<id>/invoices/<invoiceId>` | owner or admin | The invoice with its events, oldest first: `sequence`, `kind`, `createdAt`, `createdByEmail`, `data` (a full copy of the invoice at that step), `requestBody`, `responseBody`. 403, 404 |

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

`INVOICE_GATEWAY_URL` (default `http://127.0.0.1:8090`) and
`INVOICE_GATEWAY_API_KEY` reach `server/invoice-gateway-server`, which issues
the NFS-e; the key is the gateway's `API_KEY`. Without the gateway running, or
with a wrong key, invoices are still created and their history shows why they
weren't issued.

`FILE_BUCKET_URL` (default `http://127.0.0.1:8070`) and
`FILE_BUCKET_SIGNING_KEY` reach `server/file-bucket-server`; the key is the
bucket's `SIGNING_KEY`. The URL is where the **app** reaches the bucket, since
it uploads straight to it: a phone on the network needs this machine's
address. With a wrong key the bucket answers 403 to every upload.

`bin/server.dart` and `bin/migrate.dart` read `.env` from the folder they run
in (`server/gestao-salao-server`); a variable already set in the shell wins over
the file.

## Run

```bash
dart pub get
dart run bin/migrate.dart   # applies the schema to an empty database
dart run bin/server.dart
```

To issue invoices, run the gateway too, with the same key (its fake
authority keeps what it issued only until it stops):

```bash
cd ../invoice-gateway-server && API_KEY=<the INVOICE_GATEWAY_API_KEY> dart run bin/server.dart
```

For files and photos, run the bucket too, with the same signing key:

```bash
cd ../file-bucket-server && cp example.env .env   # set SIGNING_KEY and STORAGE_DIRECTORY
dart run bin/server.dart
```

## Invoices

An invoice is its events, appended only: the database refuses changing or
deleting them. Issuing saves the first event (`issueRequested`, with a full
copy of the legal entity, client and service, and the DPS sent) before calling
the gateway, then a second with what came back: `issued` (with the NFS-e and
its XML), `rejected` (with the authority's errors) or `failed` (no answer: it
may or may not have been issued). Each legal entity numbers its invoices in
series `1`; the national tax code is `060101` for every service for now.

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
dart analyze          # includes architecture_lints
dart test             # needs the Postgres from .env
dart test -x postgres # without Postgres
```

Datasource tests (tag `postgres`) run their SQL against the database in
`.env`, each test file in a schema of its own (`test_<datasource>`), rebuilt
from `migrations/` before every test and dropped afterwards. The `public`
schema is never touched. Their helper is `test/postgres_test_database.dart`.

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
