# trinks_import

Reads a salon's clients, services and products from the [Trinks API](https://trinks.readme.io)
and saves them into Gestão Salão's Postgres, to develop with real-looking data.
It is a development tool, not a feature: nothing in the app calls it.

- **Read only on Trinks:** it only sends `GET`s.
- **Writes through `gestao-salao-server`'s own repositories** (a path dependency),
  so the same checks, the default price table and the change history (`au_changes`) apply,
  and the import is recorded as done by the user you give.
- **Can be run again:** a client whose name or CPF is already in the workspace, or an
  item whose name is already there for its kind, is skipped.

| Trinks | Gestão Salão |
| --- | --- |
| `GET /v1/clientes` (`IncluirDetalhes=true`): `nome`, `clienteDetalhes.cpf`, `email`, first of `telefones` | A client; an invalid CPF is dropped and the client kept |
| `GET /v1/servicos`: `nome`, `descricao`, `preco` | A service, priced in the default table |
| `GET /v1/produtos`: `nome`, `informacoesComplementares`, `precoVenda`, `estoque.atual` | A product, priced in the default table, with its stock as one movement ("Importado da Trinks") |

Not imported yet: professionals (no server API for them yet), appointments, sales and
anything financial.

## Limits

Trinks allows 60 requests a minute and **5,000 a month** per API key, with no warning
before the monthly 429s. Each page holds 50 records and every request waits about a second,
so a salon with 2,000 clients takes about 40 requests and a minute for them.

## Run

```bash
cp example.env .env      # TRINKS_API_KEY and the database settings
dart pub get
dart run bin/import.dart establishments
dart run bin/import.dart import --establishment=<id> --workspace=<uuid> --user=<email>
```

The workspace id is in the app's address (`/workspaces/<uuid>/...`). The user must have
signed in to Gestão Salão at least once and own or administer the workspace.

## Checks

```bash
dart analyze && dart test
```
