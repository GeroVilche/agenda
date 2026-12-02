-- =========================================================
-- Agenda: tablas, seguridad, limpieza automática y tiempo real
-- =========================================================

create table if not exists public.items (
  id         text primary key,
  user_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  date       date not null,
  time       text not null default '',
  text       text not null check (char_length(text) <= 500),
  cat        text not null default 'otro',
  kind       text not null default 'tarea' check (kind in ('tarea','evento','nota')),
  done       boolean not null default false,
  created    bigint not null default (extract(epoch from now()) * 1000)::bigint,
  updated_at timestamptz not null default now()
);
create index if not exists items_user_date on public.items (user_id, date);

create table if not exists public.notes (
  user_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  date       date not null,
  text       text not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, date)
);

-- updated_at automático
create or replace function public.touch_updated_at() returns trigger
language plpgsql set search_path = '' as $$
begin new.updated_at := now(); return new; end $$;
drop trigger if exists items_touch on public.items;
create trigger items_touch before update on public.items for each row execute function public.touch_updated_at();
drop trigger if exists notes_touch on public.notes;
create trigger notes_touch before update on public.notes for each row execute function public.touch_updated_at();

-- Seguridad: cada usuaria solo ve y toca sus propias filas
alter table public.items enable row level security;
alter table public.notes enable row level security;

drop policy if exists "items propios" on public.items;
create policy "items propios" on public.items for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);

drop policy if exists "notas propias" on public.notes;
create policy "notas propias" on public.notes for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);

revoke all on public.items, public.notes from anon;
grant select, insert, update, delete on public.items, public.notes to authenticated;

-- Tiempo real: lo que se anota en el celu aparece solo en la compu y viceversa
do $$ begin
  if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and tablename='items') then
    alter publication supabase_realtime add table public.items;
  end if;
  if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and tablename='notes') then
    alter publication supabase_realtime add table public.notes;
  end if;
end $$;

-- Limpieza diaria: borra lo anterior a 15 días (hora de Argentina).
-- Corre a las 06:00 UTC = 03:00 en Buenos Aires, después del backup de las 02:00.
create extension if not exists pg_cron with schema pg_catalog;
grant usage on schema cron to postgres;

select cron.unschedule('limpiar-agenda') where exists (select 1 from cron.job where jobname = 'limpiar-agenda');
select cron.schedule('limpiar-agenda', '0 6 * * *', $$
  delete from public.items where date < (now() at time zone 'America/Argentina/Buenos_Aires')::date - 15;
  delete from public.notes where date < (now() at time zone 'America/Argentina/Buenos_Aires')::date - 15;
$$);
