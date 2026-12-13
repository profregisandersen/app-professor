-- App do Professor: estado do app por professor (v0.02)
-- Cada professor tem uma linha; ninguém lê a linha de outro (RLS).
create table if not exists public.app_estado (
  user_id uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  dados jsonb not null,
  atualizado_em timestamptz not null default now()
);
alter table public.app_estado enable row level security;
create policy "dono le" on public.app_estado for select to authenticated using ((select auth.uid()) = user_id);
create policy "dono cria" on public.app_estado for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "dono altera" on public.app_estado for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "dono apaga" on public.app_estado for delete to authenticated using ((select auth.uid()) = user_id);
revoke all on public.app_estado from anon;
grant select, insert, update, delete on public.app_estado to authenticated;

-- v0.04: cópias semanais (o app mantém as 8 mais recentes) e "cutucão" para o projeto não pausar
create table if not exists public.app_backup (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  criado_em timestamptz not null default now(),
  dados jsonb not null
);
create index if not exists app_backup_user_idx on public.app_backup (user_id, criado_em desc);
alter table public.app_backup enable row level security;
create policy "backup dono le" on public.app_backup for select to authenticated using ((select auth.uid()) = user_id);
create policy "backup dono cria" on public.app_backup for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "backup dono apaga" on public.app_backup for delete to authenticated using ((select auth.uid()) = user_id);
revoke all on public.app_backup from anon;
grant select, insert, delete on public.app_backup to authenticated;
create function public.ping() returns timestamptz language sql stable as $$ select now() $$;
revoke all on function public.ping() from public;
grant execute on function public.ping() to anon, authenticated;
