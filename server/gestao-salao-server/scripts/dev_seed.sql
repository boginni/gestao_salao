-- Gives an account that already signed in once two workspaces it owns.
-- psql -d gestao_salao -v email=you@example.com -f scripts/dev_seed.sql

with new_workspaces as (
  insert into ws_workspaces (name, address)
  values ('Downtown', '100 Main Street'), ('Beach', '200 Ocean Avenue')
  returning id
)
insert into ac_workspace_n_users (workspace_id, user_id, role)
select new_workspaces.id, ac_users.id, 'owner'
from new_workspaces, ac_users
where ac_users.email = :'email';
