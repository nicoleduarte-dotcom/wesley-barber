-- Banco de dados do app Wesley Soares Barber.
-- Cole tudo no Supabase em: SQL Editor > New query > Run.
-- Cada registro (cliente, atendimento, despesa, entrega, configuração) fica numa linha,
-- com os dados em JSON. As regras (RLS) garantem que cada usuário só vê e altera o que é dele.

create table if not exists public.registros (
  user_id    uuid        not null default auth.uid() references auth.users(id) on delete cascade,
  col        text        not null,
  id         text        not null,
  data       jsonb       not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  primary key (user_id, col, id)
);

alter table public.registros enable row level security;

drop policy if exists "dono le"      on public.registros;
drop policy if exists "dono cria"    on public.registros;
drop policy if exists "dono altera"  on public.registros;
drop policy if exists "dono apaga"   on public.registros;

create policy "dono le"     on public.registros for select to authenticated using (user_id = auth.uid());
create policy "dono cria"   on public.registros for insert to authenticated with check (user_id = auth.uid());
create policy "dono altera" on public.registros for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "dono apaga"  on public.registros for delete to authenticated using (user_id = auth.uid());

grant select, insert, update, delete on public.registros to authenticated;
revoke all on public.registros from anon;
