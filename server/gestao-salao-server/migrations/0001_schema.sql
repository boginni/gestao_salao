-- The whole schema. While there is no real data it is rewritten in place:
-- wipe the database and apply it again (see README).

create table users (
  id uuid primary key default gen_random_uuid(),
  firebase_uid text not null unique,
  email text not null default '',
  created_at timestamptz not null default now(),
  last_seen_at timestamptz not null default now()
);

create table workspaces (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  address text not null default '',
  created_at timestamptz not null default now()
);

create table workspace_members (
  workspace_id uuid not null references workspaces (id),
  user_id uuid not null references users (id),
  role text not null check (role in ('owner', 'admin', 'worker')),
  created_at timestamptz not null default now(),
  primary key (workspace_id, user_id)
);

create index workspace_members_user_id_index on workspace_members (user_id);

-- A workspace's PJs. The CNPJ is text: since July 2026 its first twelve
-- characters may be letters (IN RFB 2.229/2024).
create table legal_entities (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references workspaces (id),
  cnpj text not null check (cnpj ~ '^[0-9A-Z]{12}[0-9]{2}$'),
  legal_name text not null check (legal_name <> ''),
  trade_name text not null default '',
  municipal_registration text not null default '',
  tax_regime text not null
    check (tax_regime in ('mei', 'simplesNacional', 'lucroPresumido', 'lucroReal')),
  postal_code text not null check (postal_code ~ '^[0-9]{8}$'),
  street text not null check (street <> ''),
  street_number text not null check (street_number <> ''),
  complement text not null default '',
  district text not null check (district <> ''),
  city text not null check (city <> ''),
  state text not null check (state ~ '^[A-Z]{2}$'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (workspace_id, cnpj)
);

-- A workspace's addresses. Each may name the PJ that issues its invoices by
-- default; the repository checks that PJ belongs to the same workspace.
create table locations (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references workspaces (id),
  name text not null check (name <> ''),
  postal_code text not null check (postal_code ~ '^[0-9]{8}$'),
  street text not null check (street <> ''),
  street_number text not null check (street_number <> ''),
  complement text not null default '',
  district text not null check (district <> ''),
  city text not null check (city <> ''),
  state text not null check (state ~ '^[A-Z]{2}$'),
  default_legal_entity_id uuid references legal_entities (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index locations_workspace_id on locations (workspace_id);
