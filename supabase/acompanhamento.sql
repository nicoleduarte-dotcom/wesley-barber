-- Acompanhamento da Nicole (gestora): ela vê os dados do Wesley só para leitura,
-- o último acesso dele, os dias em que usou o app e os recados (sugestões/dificuldades).
-- Rode DEPOIS de criar o usuário da Nicole em Authentication > Users.
-- Troque SEU-EMAIL-AQUI pelo e-mail com que a Nicole vai entrar (a única coisa a mudar).

alter table public.registros add column if not exists created_at timestamptz not null default now();

-- quem acompanha quem
create table if not exists public.gestores (
  gestor_id uuid not null references auth.users(id) on delete cascade,
  dono_id   uuid not null references auth.users(id) on delete cascade,
  primary key (gestor_id, dono_id)
);
alter table public.gestores enable row level security;
drop policy if exists "ve o proprio vinculo" on public.gestores;
create policy "ve o proprio vinculo" on public.gestores for select to authenticated
  using (gestor_id = auth.uid() or dono_id = auth.uid());
grant select on public.gestores to authenticated;

-- a gestora pode LER (só ler) os registros de quem ela acompanha
drop policy if exists "gestora le" on public.registros;
create policy "gestora le" on public.registros for select to authenticated
  using (exists (select 1 from public.gestores g where g.gestor_id = auth.uid() and g.dono_id = registros.user_id));

-- um registro por dia de uso do app
create table if not exists public.acessos (
  user_id   uuid not null default auth.uid() references auth.users(id) on delete cascade,
  dia       date not null,
  ultimo    timestamptz not null default now(),
  aberturas int  not null default 1,
  primary key (user_id, dia)
);
alter table public.acessos enable row level security;
drop policy if exists "dono registra" on public.acessos;
drop policy if exists "dono atualiza" on public.acessos;
drop policy if exists "dono e gestora leem" on public.acessos;
create policy "dono registra" on public.acessos for insert to authenticated with check (user_id = auth.uid());
create policy "dono atualiza" on public.acessos for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "dono e gestora leem" on public.acessos for select to authenticated
  using (user_id = auth.uid() or exists (select 1 from public.gestores g where g.gestor_id = auth.uid() and g.dono_id = acessos.user_id));
grant select, insert, update on public.acessos to authenticated;
revoke all on public.acessos from anon;
revoke all on public.gestores from anon;

create or replace function public.registrar_acesso() returns void
language sql security invoker set search_path = public as $$
  insert into public.acessos (user_id, dia) values (auth.uid(), (now() at time zone 'America/Sao_Paulo')::date)
  on conflict (user_id, dia) do update set ultimo = now(), aberturas = acessos.aberturas + 1;
$$;
grant execute on function public.registrar_acesso() to authenticated;

-- liga a Nicole (gestora) ao Wesley (dono = o outro usuário mais antigo)
insert into public.gestores (gestor_id, dono_id)
select n.id, w.id
from auth.users n
join lateral (select id from auth.users where id <> n.id order by created_at limit 1) w on true
where lower(n.email) = lower('SEU-EMAIL-AQUI')
on conflict do nothing;

-- confere: deve mostrar 1 linha com os dois e-mails
select n.email as gestora, w.email as acompanha
from public.gestores g join auth.users n on n.id = g.gestor_id join auth.users w on w.id = g.dono_id;
