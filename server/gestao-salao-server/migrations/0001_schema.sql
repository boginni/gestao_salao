-- The whole schema. While there is no real data it is rewritten in place:
-- wipe the database and apply it again (see README).
--
-- Table names start with their area: ac_ access, ws_ workspaces, br_ basic
-- registry, ctl_ catalog and stock, fn_ financial, sys_ system, au_ audit.
-- A junction table is named <first singular>_n_<last plural> and has its own
-- id.
--
-- Each kind of thing (a role, a contact type…) is a row of a type table: an
-- id that other tables keep, and a code the API sends and the app turns into
-- its enum, icon and text. Ids never change once given.

create table ac_users (
  id uuid primary key default gen_random_uuid(),
  firebase_uid text not null unique,
  email text not null default '',
  created_at timestamptz not null default now(),
  last_seen_at timestamptz not null default now()
);

-- What a member may do in a workspace.
create table ac_member_roles (
  id smallint primary key,
  code text not null unique
);

insert into ac_member_roles (id, code) values
  (1, 'owner'),
  (2, 'admin'),
  (3, 'worker');

create table ws_workspaces (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  address text not null default '',
  created_at timestamptz not null default now()
);

-- Whether a person is someone (CPF) or a company (CNPJ).
create table br_person_types (
  id smallint primary key,
  code text not null unique
);

insert into br_person_types (id, code) values
  (1, 'natural'),
  (2, 'legal');

-- How a contact reaches a person.
create table br_contact_types (
  id smallint primary key,
  code text not null unique
);

insert into br_contact_types (id, code) values
  (1, 'email'),
  (2, 'phone');

-- A PJ's tax regime.
create table br_tax_regimes (
  id smallint primary key,
  code text not null unique
);

insert into br_tax_regimes (id, code) values
  (1, 'mei'),
  (2, 'simplesNacional'),
  (3, 'lucroPresumido'),
  (4, 'lucroReal');

-- Everyone and every company a workspace deals with. A person is natural or
-- legal, and its details live in the table of its kind, under the same id.
-- Its roles (member, client, professional) are tables of their own.
create table br_persons (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references ws_workspaces (id),
  person_type_id smallint not null references br_person_types (id),
  created_at timestamptz not null default now(),
  unique (id, workspace_id),
  unique (id, workspace_id, person_type_id)
);

create index br_persons_workspace_id on br_persons (workspace_id);

-- How to reach a person, one row per email or phone.
create table br_contacts (
  id uuid primary key default gen_random_uuid(),
  person_id uuid not null,
  workspace_id uuid not null,
  contact_type_id smallint not null references br_contact_types (id),
  value text not null check (value <> ''),
  created_at timestamptz not null default now(),
  foreign key (person_id, workspace_id)
    references br_persons (id, workspace_id) on delete cascade
);

create index br_contacts_person_id on br_contacts (person_id);

create table br_addresses (
  id uuid primary key default gen_random_uuid(),
  person_id uuid not null,
  workspace_id uuid not null,
  postal_code text not null check (postal_code ~ '^[0-9]{8}$'),
  street text not null check (street <> ''),
  street_number text not null check (street_number <> ''),
  complement text not null default '',
  district text not null check (district <> ''),
  city text not null check (city <> ''),
  state text not null check (state ~ '^[A-Z]{2}$'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (person_id, workspace_id)
    references br_persons (id, workspace_id) on delete cascade
);

create index br_addresses_person_id on br_addresses (person_id);

-- The CPF is optional here but an invoice needs it; eleven digits when given.
-- Person type 1 is natural.
create table br_natural_persons (
  person_id uuid primary key,
  workspace_id uuid not null,
  person_type_id smallint not null default 1 check (person_type_id = 1),
  name text not null check (name <> ''),
  cpf text not null default '' check (cpf = '' or cpf ~ '^[0-9]{11}$'),
  updated_at timestamptz not null default now(),
  foreign key (person_id, workspace_id, person_type_id)
    references br_persons (id, workspace_id, person_type_id) on delete cascade,
  unique (person_id, workspace_id)
);

-- A workspace's members: who may open it, with which role, and the person
-- the workspace keeps for them. A user in two workspaces is a person in each,
-- so neither sees the other's records. The owner's person starts as a
-- placeholder named after their email, to be filled in later.
create table ac_workspace_n_users (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references ws_workspaces (id),
  user_id uuid not null references ac_users (id),
  role_id smallint not null references ac_member_roles (id),
  person_id uuid not null,
  created_at timestamptz not null default now(),
  unique (workspace_id, user_id),
  unique (workspace_id, person_id),
  foreign key (person_id, workspace_id)
    references br_natural_persons (person_id, workspace_id)
);

create index ac_workspace_n_users_user_id on ac_workspace_n_users (user_id);

-- A workspace's PJs, which issue its invoices. The CNPJ is text: since July
-- 2026 its first twelve characters may be letters (IN RFB 2.229/2024).
-- Person type 2 is legal.
create table br_legal_entities (
  person_id uuid primary key,
  workspace_id uuid not null,
  person_type_id smallint not null default 2 check (person_type_id = 2),
  cnpj text not null check (cnpj ~ '^[0-9A-Z]{12}[0-9]{2}$'),
  legal_name text not null check (legal_name <> ''),
  trade_name text not null default '',
  municipal_registration text not null default '',
  municipality_code text not null default ''
    check (municipality_code = '' or municipality_code ~ '^[0-9]{7}$'),
  tax_regime_id smallint not null references br_tax_regimes (id),
  updated_at timestamptz not null default now(),
  foreign key (person_id, workspace_id, person_type_id)
    references br_persons (id, workspace_id, person_type_id) on delete cascade,
  unique (person_id, workspace_id),
  unique (workspace_id, cnpj)
);

-- A workspace's addresses. Each may name the PJ that issues its invoices by
-- default; the repository checks that PJ belongs to the same workspace.
create table ws_locations (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references ws_workspaces (id),
  name text not null check (name <> ''),
  postal_code text not null check (postal_code ~ '^[0-9]{8}$'),
  street text not null check (street <> ''),
  street_number text not null check (street_number <> ''),
  complement text not null default '',
  district text not null check (district <> ''),
  city text not null check (city <> ''),
  state text not null check (state ~ '^[A-Z]{2}$'),
  default_legal_entity_id uuid references br_legal_entities (person_id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (id, workspace_id)
);

create index ws_locations_workspace_id on ws_locations (workspace_id);

-- People the salon serves, shared by every location.
create table br_clients (
  person_id uuid primary key,
  workspace_id uuid not null,
  price_table_id uuid,
  created_at timestamptz not null default now(),
  unique (person_id, workspace_id),
  foreign key (person_id, workspace_id)
    references br_natural_persons (person_id, workspace_id) on delete cascade
);

create index br_clients_workspace_id on br_clients (workspace_id);

-- Who does the services (Lei 13.352/2016, profissional-parceiro). Many are
-- hired as a company, so a professional may name the PJ they bill through.
create table br_professionals (
  person_id uuid primary key,
  workspace_id uuid not null,
  legal_entity_person_id uuid,
  created_at timestamptz not null default now(),
  foreign key (person_id, workspace_id)
    references br_natural_persons (person_id, workspace_id) on delete cascade,
  unique (person_id, workspace_id),
  foreign key (legal_entity_person_id, workspace_id)
    references br_legal_entities (person_id, workspace_id)
);

create index br_professionals_workspace_id on br_professionals (workspace_id);

-- What the salon sells: services and products. Invoices copy what they need,
-- so changing an item never changes a past sale.
-- Whether a catalog item is a service or a product.
create table ctl_item_types (
  id smallint primary key,
  code text not null unique
);

insert into ctl_item_types (id, code) values
  (1, 'service'),
  (2, 'product');

-- What a product is counted in. Stock and use are whole numbers of it, like
-- money in cents: a 1000 ml shampoo moves 30 when 30 ml are used.
create table ctl_measure_types (
  id smallint primary key,
  code text not null unique
);

insert into ctl_measure_types (id, code) values
  (1, 'unit'),
  (2, 'milliliter'),
  (3, 'gram');

create table ctl_items (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references ws_workspaces (id),
  item_type_id smallint not null references ctl_item_types (id),
  name text not null check (name <> ''),
  description text not null default '',
  measure_type_id smallint not null default 1 references ctl_measure_types (id),
  -- How much of the measure one package holds: 1000 for a 1000 ml bottle.
  content_amount integer not null default 1 check (content_amount > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (id, workspace_id),
  unique (id, workspace_id, item_type_id)
);

create index ctl_items_workspace_id on ctl_items (workspace_id);

-- Prices live in price tables, so one item can cost differently in each. A
-- workspace starts with one default table, the one the app shows today.
create table ctl_price_tables (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references ws_workspaces (id),
  name text not null check (name <> ''),
  is_default boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (id, workspace_id)
);

create unique index ctl_price_tables_one_default_per_workspace
on ctl_price_tables (workspace_id) where is_default;

-- The table a client is charged from, such as a cost price for a partner;
-- none means the default table. How it is used is still to be defined.
alter table br_clients
  add foreign key (price_table_id, workspace_id)
  references ctl_price_tables (id, workspace_id);

-- An item's price in one price table, in cents.
create table ctl_price_table_n_items (
  id uuid primary key default gen_random_uuid(),
  price_table_id uuid not null,
  item_id uuid not null,
  workspace_id uuid not null,
  price_cents integer not null check (price_cents >= 0),
  updated_at timestamptz not null default now(),
  unique (price_table_id, item_id),
  foreign key (price_table_id, workspace_id)
    references ctl_price_tables (id, workspace_id) on delete cascade,
  foreign key (item_id, workspace_id)
    references ctl_items (id, workspace_id) on delete cascade
);

-- Every item has a price in its workspace's default table. Checked when the
-- transaction commits, so an item and its price are saved together.
create function require_default_price() returns trigger
language plpgsql as $$
begin
  if not exists (select 1 from ctl_items where id = new.id) then
    return null;
  end if;

  if not exists (
    select 1
    from ctl_price_table_n_items
    join ctl_price_tables on ctl_price_tables.id = ctl_price_table_n_items.price_table_id
    where ctl_price_table_n_items.item_id = new.id
      and ctl_price_tables.is_default
  ) then
    raise exception 'item % has no price in the default price table', new.id;
  end if;

  return null;
end;
$$;

create constraint trigger ctl_items_have_a_default_price
after insert on ctl_items
deferrable initially deferred
for each row execute function require_default_price();

-- Which locations of a workspace offer an item, and which serve a client.
-- Seeds: how no rows is read (every location, or none) is still to be
-- defined.
create table ws_location_n_items (
  id uuid primary key default gen_random_uuid(),
  location_id uuid not null,
  item_id uuid not null,
  workspace_id uuid not null,
  created_at timestamptz not null default now(),
  unique (location_id, item_id),
  foreign key (location_id, workspace_id)
    references ws_locations (id, workspace_id) on delete cascade,
  foreign key (item_id, workspace_id)
    references ctl_items (id, workspace_id) on delete cascade
);

create index ws_location_n_items_item_id on ws_location_n_items (item_id);

create table ws_location_n_clients (
  id uuid primary key default gen_random_uuid(),
  location_id uuid not null,
  client_person_id uuid not null,
  workspace_id uuid not null,
  created_at timestamptz not null default now(),
  unique (location_id, client_person_id),
  foreign key (location_id, workspace_id)
    references ws_locations (id, workspace_id) on delete cascade,
  foreign key (client_person_id, workspace_id)
    references br_clients (person_id, workspace_id) on delete cascade
);

create index ws_location_n_clients_client_person_id
on ws_location_n_clients (client_person_id);

-- Whether a stock movement brings products in or takes them out.
create table ctl_movement_directions (
  id smallint primary key,
  code text not null unique
);

insert into ctl_movement_directions (id, code) values
  (1, 'incoming'),
  (2, 'outgoing');

-- Every time products come in or go out, counted in the product's measure.
-- Only products move: item type 2 is product. An item with movements can't be
-- deleted or turned into a service.
create table ctl_stock_movements (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null,
  item_id uuid not null,
  item_type_id smallint not null default 2 check (item_type_id = 2),
  location_id uuid,
  direction_id smallint not null references ctl_movement_directions (id),
  quantity integer not null check (quantity > 0),
  reason text not null default '',
  created_by_user_id uuid not null references ac_users (id),
  created_at timestamptz not null default now(),
  foreign key (item_id, workspace_id, item_type_id)
    references ctl_items (id, workspace_id, item_type_id),
  foreign key (location_id, workspace_id)
    references ws_locations (id, workspace_id)
);

create index ctl_stock_movements_item_id on ctl_stock_movements (item_id);

-- Files a workspace keeps in the storage bucket, such as photos. A file is
-- one upload; its variants are the sizes made from it, the original among
-- them. Paths, not URLs: the URL is built when the file is served, so a
-- bucket or domain change doesn't touch these rows.
--
-- REFACTOR: deleting a row doesn't delete its objects in the bucket yet, and
-- a file no item links to anymore is kept; a cleanup job comes with uploads.
create table sys_file_variant_types (
  id smallint primary key,
  code text not null unique
);

insert into sys_file_variant_types (id, code) values
  (1, 'original'),
  (2, 'icon'),
  (3, 'small'),
  (4, 'large');

create table sys_files (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references ws_workspaces (id),
  name text not null check (name <> ''),
  content_type text not null check (content_type <> ''),
  uploaded_by_user_id uuid not null references ac_users (id),
  created_at timestamptz not null default now(),
  unique (id, workspace_id)
);

create index sys_files_workspace_id on sys_files (workspace_id);

create table sys_file_variants (
  id uuid primary key default gen_random_uuid(),
  file_id uuid not null,
  workspace_id uuid not null,
  variant_type_id smallint not null references sys_file_variant_types (id),
  bucket_path text not null unique check (bucket_path <> ''),
  size_bytes bigint not null check (size_bytes >= 0),
  width integer check (width > 0),
  height integer check (height > 0),
  created_at timestamptz not null default now(),
  unique (file_id, variant_type_id),
  foreign key (file_id, workspace_id)
    references sys_files (id, workspace_id) on delete cascade
);

-- An item's files, in the order the app shows them.
create table ctl_item_n_files (
  id uuid primary key default gen_random_uuid(),
  item_id uuid not null,
  file_id uuid not null,
  workspace_id uuid not null,
  position integer not null default 0 check (position >= 0),
  created_at timestamptz not null default now(),
  unique (item_id, file_id),
  foreign key (item_id, workspace_id)
    references ctl_items (id, workspace_id) on delete cascade,
  foreign key (file_id, workspace_id)
    references sys_files (id, workspace_id) on delete cascade
);

create index ctl_item_n_files_file_id on ctl_item_n_files (file_id);

-- A client's own files, such as a consent form or a reference photo.
create table br_client_n_files (
  id uuid primary key default gen_random_uuid(),
  client_person_id uuid not null,
  file_id uuid not null,
  workspace_id uuid not null,
  position integer not null default 0 check (position >= 0),
  created_at timestamptz not null default now(),
  unique (client_person_id, file_id),
  foreign key (client_person_id, workspace_id)
    references br_clients (person_id, workspace_id) on delete cascade,
  foreign key (file_id, workspace_id)
    references sys_files (id, workspace_id) on delete cascade
);

create index br_client_n_files_file_id on br_client_n_files (file_id);

-- A session is the work done on a client: what was used, photos, notes. A
-- client's sessions are their history. It isn't what the schedule shows:
-- that is its bookings, below.
create table sc_session_states (
  id smallint primary key,
  code text not null unique
);

insert into sc_session_states (id, code) values
  (1, 'scheduled'),
  (2, 'ongoing'),
  (3, 'cancelled'),
  (4, 'completed');

create table sc_sessions (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null,
  client_person_id uuid not null,
  location_id uuid,
  professional_person_id uuid,
  state_id smallint not null default 1 references sc_session_states (id),
  started_at timestamptz,
  finished_at timestamptz,
  observations text not null default '',
  created_by_user_id uuid not null references ac_users (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (id, workspace_id),
  check (finished_at is null or started_at is null or finished_at >= started_at),
  foreign key (client_person_id, workspace_id)
    references br_clients (person_id, workspace_id) on delete cascade,
  foreign key (location_id, workspace_id)
    references ws_locations (id, workspace_id),
  foreign key (professional_person_id, workspace_id)
    references br_professionals (person_id, workspace_id)
    on delete set null (professional_person_id)
);

create index sc_sessions_client_person_id on sc_sessions (client_person_id);

-- A service or product used in a session. The item is optional: without it,
-- the name is free text ("toner 7.1, the client's own"). With it, the name
-- is a copy, so renaming the item never changes the history. Using a product
-- may take it out of stock, as a movement of its own.
create table sc_session_n_items (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null,
  workspace_id uuid not null,
  item_id uuid,
  name text not null check (name <> ''),
  -- In the product's measure; null when it wasn't measured.
  quantity_used integer check (quantity_used > 0),
  stock_movement_id uuid unique references ctl_stock_movements (id),
  observations text not null default '',
  position integer not null default 0 check (position >= 0),
  created_at timestamptz not null default now(),
  check (stock_movement_id is null or item_id is not null),
  foreign key (session_id, workspace_id)
    references sc_sessions (id, workspace_id) on delete cascade,
  foreign key (item_id, workspace_id)
    references ctl_items (id, workspace_id) on delete set null (item_id)
);

create index sc_session_n_items_session_id on sc_session_n_items (session_id);

create table sc_session_n_files (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null,
  file_id uuid not null,
  workspace_id uuid not null,
  position integer not null default 0 check (position >= 0),
  created_at timestamptz not null default now(),
  unique (session_id, file_id),
  foreign key (session_id, workspace_id)
    references sc_sessions (id, workspace_id) on delete cascade,
  foreign key (file_id, workspace_id)
    references sys_files (id, workspace_id) on delete cascade
);

create index sc_session_n_files_file_id on sc_session_n_files (file_id);

-- What the schedule shows: a time held for a session. A session may have
-- several. A cancelled booking stays, and rebooking adds a new one pointing
-- at the booking it replaces.
create table sc_booking_states (
  id smallint primary key,
  code text not null unique
);

insert into sc_booking_states (id, code) values
  (1, 'scheduled'),
  (2, 'cancelled'),
  (3, 'rescheduled'),
  (4, 'attended'),
  (5, 'missed');

create table sc_bookings (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null,
  session_id uuid not null,
  location_id uuid,
  professional_person_id uuid,
  state_id smallint not null default 1 references sc_booking_states (id),
  starts_at timestamptz not null,
  ends_at timestamptz not null check (ends_at > starts_at),
  replaces_booking_id uuid unique references sc_bookings (id),
  created_by_user_id uuid not null references ac_users (id),
  created_at timestamptz not null default now(),
  foreign key (session_id, workspace_id)
    references sc_sessions (id, workspace_id) on delete cascade,
  foreign key (location_id, workspace_id)
    references ws_locations (id, workspace_id),
  foreign key (professional_person_id, workspace_id)
    references br_professionals (person_id, workspace_id)
    on delete set null (professional_person_id)
);

create index sc_bookings_session_id on sc_bookings (session_id);
create index sc_bookings_starts_at on sc_bookings (workspace_id, starts_at);

-- Whether money came in or went out.
create table fn_record_directions (
  id smallint primary key,
  code text not null unique
);

insert into fn_record_directions (id, code) values
  (1, 'incoming'),
  (2, 'outgoing');

-- One row per invoice, for its number; what it is lives in its events. The
-- same legal entity never uses a series and number twice.
create table fn_invoices (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references ws_workspaces (id),
  legal_entity_id uuid not null references br_legal_entities (person_id),
  series text not null check (series ~ '^[0-9]{1,5}$'),
  number integer not null check (number > 0),
  created_at timestamptz not null default now(),
  unique (legal_entity_id, series, number),
  unique (id, workspace_id)
);

create index fn_invoices_workspace_id on fn_invoices (workspace_id);

-- Money that came in or went out, in cents. A first preview: payments,
-- installments and changes are still to be defined.
create table fn_records (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references ws_workspaces (id),
  location_id uuid,
  invoice_id uuid unique,
  direction_id smallint not null references fn_record_directions (id),
  amount_cents integer not null check (amount_cents >= 0),
  description text not null default '',
  occurred_at timestamptz not null default now(),
  created_by_user_id uuid not null references ac_users (id),
  created_at timestamptz not null default now(),
  unique (id, workspace_id),
  foreign key (location_id, workspace_id)
    references ws_locations (id, workspace_id),
  foreign key (invoice_id, workspace_id)
    references fn_invoices (id, workspace_id)
);

create index fn_records_workspace_id on fn_records (workspace_id);

-- What happened in an invoice event.
create table fn_invoice_event_types (
  id smallint primary key,
  code text not null unique
);

insert into fn_invoice_event_types (id, code) values
  (1, 'issueRequested'),
  (2, 'issued'),
  (3, 'rejected'),
  (4, 'failed');

-- Every step of an invoice, with who, when and a full copy of its data at
-- that moment, plus the raw gateway request and response. Appended only.
create table fn_invoice_events (
  id uuid primary key default gen_random_uuid(),
  invoice_id uuid not null references fn_invoices (id),
  workspace_id uuid not null references ws_workspaces (id),
  sequence integer not null check (sequence > 0),
  event_type_id smallint not null references fn_invoice_event_types (id),
  created_by_user_id uuid not null references ac_users (id),
  created_at timestamptz not null default now(),
  data jsonb not null,
  request_body text,
  response_body text,
  unique (invoice_id, sequence)
);

create function refuse_invoice_event_changes() returns trigger
language plpgsql as $$
begin
  raise exception 'invoice events are appended only';
end;
$$;

create trigger fn_invoice_events_are_appended_only
before update or delete on fn_invoice_events
for each row execute function refuse_invoice_event_changes();

-- What an alert is about.
create table sys_alert_types (
  id smallint primary key,
  code text not null unique
);

insert into sys_alert_types (id, code) values
  (1, 'dataRemovalRequested');

-- Something the system tells a workspace's members: everyone with a role, or
-- one user. Its details are in data, by alert type.
create table sys_alerts (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references ws_workspaces (id),
  alert_type_id smallint not null references sys_alert_types (id),
  recipient_role_id smallint references ac_member_roles (id),
  recipient_user_id uuid references ac_users (id),
  data jsonb not null default '{}',
  due_at timestamptz,
  resolved_at timestamptz,
  resolved_by_user_id uuid references ac_users (id),
  created_at timestamptz not null default now(),
  check (recipient_role_id is not null or recipient_user_id is not null)
);

create index sys_alerts_workspace_id on sys_alerts (workspace_id);

-- A workspace's own settings, one row each. What they hold isn't defined
-- yet: data starts empty and becomes typed columns once a setting settles.
create table sys_workspace_settings (
  workspace_id uuid primary key references ws_workspaces (id),
  data jsonb not null default '{}',
  updated_at timestamptz not null default now(),
  updated_by_user_id uuid references ac_users (id)
);

-- Where a data removal request stands.
create table sys_data_removal_statuses (
  id smallint primary key,
  code text not null unique
);

insert into sys_data_removal_statuses (id, code) values
  (1, 'pending'),
  (2, 'completed'),
  (3, 'cancelled');

-- A person asking for their data to be removed (LGPD). It waits until due_at;
-- then the person is anonymized and the sensitive fields of their history are
-- replaced. Fiscal documents keep their copy, on their legal basis. Keeps no
-- foreign key to the person, so it outlives it.
create table sys_data_removal_requests (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references ws_workspaces (id),
  person_id uuid not null,
  status_id smallint not null references sys_data_removal_statuses (id),
  requested_by_user_id uuid not null references ac_users (id),
  requested_at timestamptz not null default now(),
  due_at timestamptz not null,
  completed_by_user_id uuid references ac_users (id),
  completed_at timestamptz
);

create index sys_data_removal_requests_workspace_id
on sys_data_removal_requests (workspace_id);

-- Audit: every save of a tracked record, with who, when and a full copy of the
-- record after it (the last copy, for a deletion). Appended only. A change
-- keeps no foreign key to its record, so it outlives the record.

create table au_record_types (
  id smallint primary key,
  code text not null unique
);

insert into au_record_types (id, code) values
  (1, 'person'),
  (2, 'item'),
  (3, 'location'),
  (4, 'member'),
  (5, 'workspace'),
  (6, 'priceTable'),
  (7, 'session');

create table au_change_types (
  id smallint primary key,
  code text not null unique
);

insert into au_change_types (id, code) values
  (1, 'created'),
  (2, 'updated'),
  (3, 'deleted');

create table au_changes (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references ws_workspaces (id),
  record_type_id smallint not null references au_record_types (id),
  record_id uuid not null,
  change_type_id smallint not null references au_change_types (id),
  changed_by_user_id uuid not null references ac_users (id),
  changed_at timestamptz not null default now(),
  data jsonb not null,
  data_removal_request_id uuid references sys_data_removal_requests (id)
);

create index au_changes_record on au_changes (record_type_id, record_id);

-- Two exceptions, each opened by its transaction first: deleting the whole
-- workspace (app.deleting_workspace_id) removes its changes, and a data
-- removal (app.data_removal_request_id) may replace a change's data once,
-- marking it with that request and touching nothing else.
create function refuse_audit_changes() returns trigger
language plpgsql as $$
declare
  is_workspace_deletion boolean;
  is_data_removal boolean;
begin
  is_workspace_deletion := tg_op = 'DELETE'
    and old.workspace_id::text
      = current_setting('app.deleting_workspace_id', true);

  if is_workspace_deletion then
    return old;
  end if;

  is_data_removal := tg_op = 'UPDATE'
    and old.data_removal_request_id is null
    and new.data_removal_request_id::text
      = current_setting('app.data_removal_request_id', true)
    and new.id = old.id
    and new.workspace_id = old.workspace_id
    and new.record_type_id = old.record_type_id
    and new.record_id = old.record_id
    and new.change_type_id = old.change_type_id
    and new.changed_by_user_id = old.changed_by_user_id
    and new.changed_at = old.changed_at;

  if is_data_removal then
    return new;
  end if;

  raise exception 'audit changes are appended only';
end;
$$;

create trigger au_changes_are_appended_only
before update or delete on au_changes
for each row execute function refuse_audit_changes();
