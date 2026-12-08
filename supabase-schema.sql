-- ===== Confess.id — Skema Supabase =====
-- Jalankan seluruh file ini di Supabase Dashboard > SQL Editor > New query > Run.

create table if not exists public.confessions (
  id uuid primary key default gen_random_uuid(),
  text text not null check (char_length(text) between 1 and 500),
  tag text not null default 'Lainnya',
  nickname text check (nickname is null or char_length(nickname) <= 24),
  reactions jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.comments (
  id uuid primary key default gen_random_uuid(),
  confession_id uuid not null references public.confessions(id) on delete cascade,
  text text not null check (char_length(text) between 1 and 300),
  nickname text check (nickname is null or char_length(nickname) <= 24),
  created_at timestamptz not null default now()
);

create index if not exists idx_confessions_created_at on public.confessions (created_at desc);
create index if not exists idx_comments_confession on public.comments (confession_id, created_at);

-- ===== Row Level Security =====
alter table public.confessions enable row level security;
alter table public.comments enable row level security;

drop policy if exists "public read confessions" on public.confessions;
create policy "public read confessions"
  on public.confessions for select
  to anon, authenticated
  using (true);

drop policy if exists "public insert confessions" on public.confessions;
create policy "public insert confessions"
  on public.confessions for insert
  to anon, authenticated
  with check (true);

drop policy if exists "public read comments" on public.comments;
create policy "public read comments"
  on public.comments for select
  to anon, authenticated
  using (true);

drop policy if exists "public insert comments" on public.comments;
create policy "public insert comments"
  on public.comments for insert
  to anon, authenticated
  with check (true);

-- ===== Fungsi reaksi =====
-- Reaksi hanya bisa di-increment/decrement lewat RPC ini,
-- jadi pengunjung tidak bisa mengubah atau menghapus isi confession.
create or replace function public.react(c_id uuid, r_key text, dir int default 1)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if r_key not in ('heart', 'laugh', 'cry', 'wow', 'love') then
    raise exception 'invalid reaction key';
  end if;

  update public.confessions
  set reactions = jsonb_set(
    coalesce(reactions, '{}'::jsonb),
    array[r_key],
    to_jsonb(greatest(0, coalesce((reactions ->> r_key)::int, 0) + greatest(-1, least(1, dir))))
  )
  where id = c_id;

  if not found then
    raise exception 'confession not found';
  end if;
end;
$$;

grant execute on function public.react(uuid, text, int) to anon, authenticated;
