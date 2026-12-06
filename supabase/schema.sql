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
