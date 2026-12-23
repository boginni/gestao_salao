# invoice_gateway_server

Issues NFS-e (service invoices) for the programs that call it, over REST and
JSON. Its design follows the national NFS-e API (Sefin Nacional): the same
steps, the same data and the same answers, with English names and JSON in
place of signed XML. Which authority answers is chosen at startup
(`NFSE_AUTHORITY`); only `fake` exists so far.

It knows no users and no workspaces. The caller (Gestão Salão's server) decides
who may issue for which CNPJ and keeps the audit trail; the gateway gives back
everything that trail needs.

Meant to be shared between projects; nothing in it knows about Gestão Salão.

## Packages

| Package | Holds | Depends on |
| --- | --- | --- |
| `invoice_gateway_core` | Entities, the `NfseRepository` and `DanfseFactory` contracts, the official DPS Id. No I/O | — |
| `invoice_gateway_fake` | A fake national authority in memory, answering like the official API | core |
| `invoice_gateway_danfse` | The DANFSe PDF, marked NOT VALID outside production | core |
| this server | `api/` (shelf), settings, and the choice of implementation in `bin/server.dart` | all of the above |

A new authority (the national API, a provider) is a new package implementing
`NfseRepository`, plus one line in `bin/server.dart` and one value in
`NfseAuthorityEnum`.

## API

Every call but `/health` needs the header `x-api-key: <API_KEY>`; without it
the answer is 401.

| Endpoint | Answers |
| --- | --- |
| `GET /health` | `{"status":"ok"}` |
| `POST /nfse` | Issues an NFS-e from a DPS: 201 when issued, 422 when the authority rejected the DPS, 400 when the body isn't JSON or a date or `simplesNacionalStatus` can't be read |

### `POST /nfse`

Business to consumer only, for now: the taker is a person (CPF) or `null`.

```json
{
  "series": "1",
  "number": 1,
  "issuedAt": "2026-12-21T14:00:00Z",
  "competenceDate": "2026-12-21",
  "issuingMunicipalityCode": "3550308",
  "provider": {
    "cnpj": "11222333000181",
    "municipalRegistration": "12345",
    "simplesNacionalStatus": "microOrSmallBusiness"
  },
  "taker": { "cpf": "12345678909", "name": "Maria Souza", "email": "" },
  "service": {
    "municipalityCode": "3550308",
    "nationalTaxCode": "060101",
    "description": "Corte de cabelo"
  },
  "serviceAmountCents": 8550
}
```

- `series` and `number` are the caller's own sequence. The same CNPJ, series
  and number never issue twice: sending them again is rejected, so retrying
  after a timeout is safe.
- `simplesNacionalStatus`: `notOptedIn`, `mei` or `microOrSmallBusiness`.
- Municipality codes are IBGE's seven digits; `nationalTaxCode` the six digits
  of the national service list.

**201**, issued:

```json
{
  "status": "issued",
  "dpsId": "DPS355030821122233300018100001000000000000001",
  "nfse": {
    "accessKey": "50 characters",
    "number": 1,
    "processedAt": "2026-12-21T14:00:01.000Z",
    "xml": "<?xml ...><NFSe ...>",
    "danfsePdfBase64": "JVBERi0..."
  },
  "exchange": { "request": "...", "response": "..." }
}
```

`xml` is the legal document: keep it. `danfsePdfBase64` is its printable copy.

**422**, rejected:

```json
{
  "status": "rejected",
  "dpsId": "DPS...",
  "errors": [{ "code": "FAKE-100", "description": "DPS já recebida...", "complement": "" }],
  "exchange": { "request": "...", "response": "..." }
}
```

`exchange` is exactly what went to the authority and what came back, in both
answers: save it with the invoice event.

## The fake authority

Answers like the official `POST /nfse`, from memory (everything is lost on
restart): the DPS goes with the official tags, the answer has the official
fields, the NFS-e comes as gzipped, base64 XML. It rejects a DPS already
issued and a few malformed fields, and numbers NFS-e per CNPJ. Its XML and
DANFSe say NOT VALID, TEST ONLY.

Not yet like the official one: its error codes are its own (`FAKE-…`), the
access key's check digit is always 0, and its XML carries only part of the
official NFS-e fields and no signature.

## Run

```bash
dart pub get
cp example.env .env    # then set API_KEY
dart run bin/server.dart
dart analyze
dart test && (cd packages/invoice_gateway_core && dart test) && (cd packages/invoice_gateway_fake && dart test) && (cd packages/invoice_gateway_danfse && dart test)
```
