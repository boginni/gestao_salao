# Roadmap

Where each part of Gestão Salão stands. Updated in the same change that moves a part forward.

Status: **Done** (works end to end, basic version) · **Started** (some of it works) · **Planned** (agreed, nothing built) · **Waiting** (needs a decision first)

## Foundation

| Part | Status | What works | Next step | Open question |
| --- | --- | --- | --- | --- |
| Every platform, no `dart:io` in the app | Done | Web, Android, iOS, Linux, Windows, macOS from one code base; `flutter build web` checked on each change | — | — |
| Architecture and lints | Done | Clean Architecture layers, `architecture_lints` in the app and the server, rules in `CLAUDE.md` | A backend lints package, from the server's experience | — |
| Design system and theme | Done | Material colour scheme in light and dark, contrast tested (4.5:1 text, 3:1 control edges) | — | — |
| Five screen sizes | Done | Phone, tablet, desktop, wide, ultra wide in every page built so far | — | — |
| Languages | Done | English, Portuguese, Spanish, French | — | — |
| Test data for forms (debug builds only) | Done | A fill button on the create workspace, edit workspace, add member and legal entity forms; valid CNPJ, CPF, CEP, phone and `example.com` emails | A button on each new form | — |
| Animations, with an option to turn them off | Planned | — | Motion tokens in the theme, a system / on / reduced setting | — |

## Accounts and access

| Part | Status | What works | Next step | Open question |
| --- | --- | --- | --- | --- |
| Sign in (own email) | Done | Firebase email and password, verification, recovery, remember me | — | — |
| Accounts given by an admin | Done | Adding someone without an account creates it; Firebase sends the invite email | Reword the email template as an invitation (Firebase console) | — |
| Several accounts on one device | Done | Switching accounts, each with its own session | — | — |
| Account settings | Done | Change name and password | — | — |
| Offline sign-in (`USES_SANDBOX_AUTH`) | Waiting | Signs in, but the server rejects it | Remove it, or keep it for the auth pages only | Keep or remove? |

## Workspaces

| Part | Status | What works | Next step | Open question |
| --- | --- | --- | --- | --- |
| Workspaces | Done | Create, rename, delete; one person in several workspaces | Update `CLAUDE.md`: a workspace is the business, not one address | — |
| Members and roles | Done | One owner, admins, workers; add, change role, remove | — | — |
| Legal entities (PJs) | Done | Register and edit CNPJ (letters included), tax regime, address; owners and admins only | Default PJ per location | — |
| Locations | Started | Server: `locations` table and list, create, edit endpoints, any member lists them, owners and admins change them | App: locations grid as the workspace home, then the location's own navigation | — |
| Workers' own PJs (salão-parceiro) | Planned | — | After locations | Do sales split between the salon's and the worker's PJ? |

## Modules

| Part | Status | What works | Next step | Open question |
| --- | --- | --- | --- | --- |
| Admin | Done | Workspace, fiscal data and members sections | Locations section | — |
| Schedule | Waiting | Placeholder | — | Staff only, or clients book online too? One or several services per booking? |
| Clients | Waiting | Placeholder | — | What is kept about a client? Shared by all locations (assumed yes) |
| Services | Waiting | Placeholder | — | Price and duration per service or per worker? Commission here? |
| Products | Waiting | Placeholder | — | Selling only, or stock too? Products used in services? |
| Workers | Waiting | Placeholder | — | Commission or partner split, working hours, which services each does? |
| Financial | Waiting | Placeholder | Define the sale: what joins schedule, payment and invoices | Only invoices, or payments, cash register and worker shares too? |
| Invoices (most important) | Planned | Rules agreed: every step is an event with a full copy of the data, appended only, changed only on the server | After the sale is defined | Issued by hand or when a sale is paid? One sale, several invoices? |
| Tax system integration (NFS-e, NF-e) | Waiting | — | — | Not possible yet; design for it |
| Dashboard | Waiting | Placeholder | Propose a few numbers that lead to an action | Which numbers? |

## Server and data

| Part | Status | What works | Next step | Open question |
| --- | --- | --- | --- | --- |
| Server (`server/gestao-salao-server`) | Done | Token check with the service account; workspaces, members, legal entities endpoints; reads its own `.env` | `migrate.dart` should need only the database settings | — |
| Postgres | Done | Installed locally, migrations applied; wiped on every schema change for now | — | — |
| Firestore read copy | Waiting | Database created (São Paulo), locked | — | Which reads to copy? Suggested: the schedule |
| Hosting and deploy | Started | Install scripts and EC2 Manager actions in `server/gestao-salao-server/deploy/`; bundle builds and passes the actions check | Save the service in EC2 Manager, pick a domain, first deploy | Where will the app's web build be hosted? |

## Landing page (`../gestao_salao_landing`)

| Part | Status | What works | Next step | Open question |
| --- | --- | --- | --- | --- |
| Landing | Started | Built and tested, four languages, app icon | A git repo and a Firebase Hosting site | Version `0.1.0` and footer link `https://bfranca.dev`: right? |
