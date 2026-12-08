-- BLT Inventory & Accounting — çok kiracılı (multi-tenant) veritabanı TASLAĞI
-- Supabase / PostgreSQL. Test edilmedi: yayına almadan önce bir yazılımcı gözden geçirmeli.
create extension if not exists pgcrypto;

create table tenants (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  created_at timestamptz default now()
);

create table memberships (
  tenant_id uuid references tenants on delete cascade,
  user_id   uuid references auth.users on delete cascade,
  role text not null default 'staff' check (role in ('owner','staff')),
  primary key (tenant_id, user_id)
);

create or replace function my_tenants() returns setof uuid
language sql stable security definer set search_path = public as
$$ select tenant_id from memberships where user_id = auth.uid() $$;

create or replace function is_owner(t uuid) returns boolean
language sql stable security definer set search_path = public as
$$ select exists(select 1 from memberships where tenant_id = t and user_id = auth.uid() and role = 'owner') $$;

alter table tenants enable row level security;
alter table memberships enable row level security;
create policy tenants_sel on tenants for select using (id in (select my_tenants()));
create policy memb_sel on memberships for select using (user_id = auth.uid() or is_owner(tenant_id));

-- Mevcut uygulamadaki koleksiyonlar: her firmanın verisi tenant_id ile ayrılır
do $$
declare t text;
begin
  foreach t in array array['items','customers','sales','orders','ledger','payments','debts','invoices','catalog_extra','settings']
  loop
    execute format('create table %I (
      id text not null,
      tenant_id uuid not null references tenants on delete cascade,
      data jsonb not null default ''{}'',
      created_at timestamptz default now(),
      updated_at timestamptz default now(),
      primary key (tenant_id, id))', t);
    execute format('alter table %I enable row level security', t);
    execute format('alter table %I force row level security', t);
    execute format('create policy %I on %I for select using (tenant_id in (select my_tenants()))', t||'_sel', t);
    execute format('create policy %I on %I for insert with check (tenant_id in (select my_tenants()))', t||'_ins', t);
    execute format('create policy %I on %I for update using (tenant_id in (select my_tenants())) with check (tenant_id in (select my_tenants()))', t||'_upd', t);
    execute format('create policy %I on %I for delete using (is_owner(tenant_id))', t||'_del', t);
  end loop;
end $$;

-- Denetim kaydı (kim, ne zaman, neyi değiştirdi)
create table audit_log (
  id bigserial primary key,
  tenant_id uuid, user_id uuid, tablo text, kayit_id text, islem text,
  at timestamptz default now()
);
alter table audit_log enable row level security;
create policy audit_sel on audit_log for select using (is_owner(tenant_id));
