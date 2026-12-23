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
| Members and roles | Done | One owner, admins, workers; add, change role, remove; each membership has a person in the workspace, named on the invite (optional, the email otherwise) | The member fills in their own details | — |
| Legal entities (PJs) | Done | Register and edit CNPJ (letters included), tax regime, address; owners and admins only | Default PJ per location | — |
| Locations | Started | Server: `ws_locations` table and list, create, edit endpoints, any member lists them, owners and admins change them ; schema only: which locations offer an item (`ws_location_n_items`) and serve a client (`ws_location_n_clients`), and a location on financial records and stock movements | Choose locations on items and clients (the locations grid was dropped) | Does an item or client with no location belong to every location? |
| Persons | Started | `br_persons` under clients and legal entities, one id each; tables named by area (`ac_`, `ws_`, `br_`, `ctl_`, `fn_`); contacts (`br_contacts`) and addresses (`br_addresses`) 1:n on a person, though a client still shows one email and one phone and a PJ one address; members have a person per workspace | Show and edit a member's person | — |
| System alerts, settings, data removal | Started | Schema only: `sys_alerts` (to a role or a user), `sys_workspace_settings` (one JSON per workspace, created with it), `sys_data_removal_requests` (pending, completed, cancelled) | Endpoints; the removal job that redacts a person after the waiting days | What stays for fiscal retention? |
| Files and photos | Started | `server/file-bucket-server` (self-hosted bucket with signed URLs, also the local stand-in); the server signs uploads; the app uploads, lists, previews images and deletes files on products, services, clients and sessions | Opening files that aren't images; image sizes; S3 and Firebase adapters; cleanup of unlinked objects | Firebase Storage needs the Blaze plan |
| Client sessions (history) | Started | `sc_sessions` with state, observations, used items (catalog or free text, an amount, optionally out of stock) and files; the client page lists them, a session page changes them. Bookings exist in the schema only | Bookings and rebookings; the professional of a session; editing a used item | Should a completed session lead to money in, and to an invoice? |
| Measures and pricing | Started | Products counted in units, ml or g with an amount per package; a debug-only prototype (Menu Drawer → Prototypes → Measures and pricing) explains partial use, margins, minimum price, selling at cost, minimum stock and bulk with example numbers | Purchase price, margins and minimum price on price tables; minimum stock alerts | What does selling at cost mean: purchase price or minimum price? |
| Prototypes | Started | Debug-only list in the Menu Drawer, each prototype on its own page under `/prototypes/`: measures and pricing, site and analytics; the animations moved to `../design_lib` (`design_animations`) (moved out of the modules, sample data only) | Whatever the user wants to try next | Which prototypes become real modules? |
| Change history | Started | `au_changes`: who, when and a full copy on every create, edit and delete of clients, legal entities, catalog items, locations, members, workspaces and price tables; appended only; a data removal request may redact copies once (`data_removal_request_id`) | A history page in the app | Which other records count as important? |
| Workers' own PJs (salão-parceiro) | Started | Schema only: `br_professionals` on a person, with an optional PJ of the workspace | Server and app | Do sales split between the salon's and the worker's PJ? |

## Modules

| Part | Status | What works | Next step | Open question |
| --- | --- | --- | --- | --- |
| Admin | Done | Workspace, fiscal data and members sections | Locations section | — |
| Schedule | Waiting | Placeholder | — | Staff only, or clients book online too? One or several services per booking? |
| Clients | Started | List, register, edit, delete: name, optional CPF (checked), email, phone; shared by the workspace | Search, history of sales | Which other client data matters? |
| Services | Started | List, register, edit, delete: name, description (for the invoice), price in cents; owners and admins only. Prices live in price tables (`ctl_price_tables`, `ctl_price_table_n_items`); every item must have a price in the default table (checked by the database); a Price tables page lists, creates (copying the default prices), renames and prices tables; a client can point to its own table (schema only) | Duration; using a client's table when selling | Price and duration per service or per worker? Commission here? |
| Products | Started | Same as services, its own list; a Stock page per product: what is in stock, its movements, recording one in or out (owners and admins) | Stock per location; products used in services | Selling only, or stock too? Products used in services? |
| Professionals | Waiting | Placeholder (renamed from Workers in the UI; the member role's code is still `worker`) | A professional role on a person, with an optional PJ | Commission or partner split, working hours, which services each does? |
| Financial | Started | A Financial group in the Menu Drawer: Money in and out (every record, totals in, out and balance, and a new record by hand; an issued invoice creates its record in the same transaction as its issued event), Invoices, and Stock movements of every product | Payments, installments, cash register; filters by period | Only invoices, or payments, cash register and worker shares too? |
| Invoices (most important) | Started | NFS-e for one service: events appended only (enforced by the database) with a full copy and the raw gateway exchange; history page step by step | Retry a not confirmed one, cancel, DANFSe PDF, several items, tax code per service | Issued by hand or when a sale is paid? One sale, several invoices? |
| Trinks import (development data) | Started | `server/trinks-import`: lists the key's establishments; imports clients, services and products (with stock) through the server's repositories, read only on Trinks, skipping what is there | Professionals, appointments | Keep it after real data exists? |
| Tax system integration (NFS-e, NF-e) | Started | Through `server/invoice-gateway-server`, with its fake national authority | The real national API; NF-e for products | When can the real API be used (certificate, credentials)? |
| Dashboard | Waiting | Placeholder | Propose a few numbers that lead to an action | Which numbers? |

## Server and data

| Part | Status | What works | Next step | Open question |
| --- | --- | --- | --- | --- |
| Server (`server/gestao-salao-server`) | Done | Token check with the service account; workspaces, members, legal entities, locations, clients and catalog endpoints; reads its own `.env` | `migrate.dart` should need only the database settings | — |
| Postgres | Done | Installed locally, migrations applied; wiped on every schema change for now | — | — |
| Firestore read copy | Waiting | Database created (São Paulo), locked | — | Which reads to copy? Suggested: the schedule |
| Hosting and deploy | Started | Install scripts and EC2 Manager actions in `server/gestao-salao-server/deploy/`; bundle builds and passes the actions check | Save the service in EC2 Manager, pick a domain, first deploy | Where will the app's web build be hosted? |

## Landing page (`../gestao_salao_landing`)

| Part | Status | What works | Next step | Open question |
| --- | --- | --- | --- | --- |
| Landing | Started | Built and tested, four languages, app icon | A git repo and a Firebase Hosting site | Version `0.1.0` and footer link `https://bfranca.dev`: right? |
