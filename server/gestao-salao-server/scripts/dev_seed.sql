-- Gives an account that already signed in once two workspaces it owns.
-- psql -d gestao_salao -v email=you@example.com -f scripts/dev_seed.sql

with new_workspaces as (
  insert into workspaces (name, address)
  values ('Downtown', '100 Main Street'), ('Beach', '200 Ocean Avenue')
  returning id
)
insert into workspace_members (workspace_id, user_id, role)
select new_workspaces.id, users.id, 'owner'
from new_workspaces, users
where users.email = :'email';
