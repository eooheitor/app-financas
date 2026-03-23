-- ╔══════════════════════════════════════════════╗
-- ║        FINVAULT — Supabase SQL Setup         ║
-- ║  Cole este SQL no Query Editor do Supabase   ║
-- ╚══════════════════════════════════════════════╝

-- ── 1. PROFILES (dados do usuário: carteira) ──
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  wallet numeric(12,2) default null,
  updated_at timestamptz default now()
);

-- Cria perfil automaticamente ao cadastrar usuário
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer as $$
begin
  insert into public.profiles (id)
  values (new.id)
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();


-- ── 2. TRANSACTIONS ──
create table if not exists public.transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  amount numeric(12,2) not null,
  type text not null check (type in ('income','expense')),
  category text not null,
  date date not null,
  recurring_month text default null,
  created_at timestamptz default now()
);

create index if not exists transactions_user_id_idx on public.transactions(user_id);
create index if not exists transactions_date_idx on public.transactions(date desc);


-- ── 3. VAULTS (cofres/metas) ──
create table if not exists public.vaults (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  icon text default '🎯',
  target numeric(12,2) not null,
  current numeric(12,2) default 0,
  created_at timestamptz default now()
);

create index if not exists vaults_user_id_idx on public.vaults(user_id);


-- ── 4. RECURRING (fixos mensais) ──
create table if not exists public.recurring (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  amount numeric(12,2) not null,
  type text not null check (type in ('income','expense')),
  category text not null,
  day integer not null default 1 check (day between 1 and 31),
  created_at timestamptz default now()
);

create index if not exists recurring_user_id_idx on public.recurring(user_id);


-- ── 5. ROW LEVEL SECURITY (cada usuário vê só os seus dados) ──

-- profiles
alter table public.profiles enable row level security;
create policy "Users can view own profile" on public.profiles for select using (auth.uid() = id);
create policy "Users can update own profile" on public.profiles for update using (auth.uid() = id);
create policy "Users can insert own profile" on public.profiles for insert with check (auth.uid() = id);

-- transactions
alter table public.transactions enable row level security;
create policy "Users can view own transactions" on public.transactions for select using (auth.uid() = user_id);
create policy "Users can insert own transactions" on public.transactions for insert with check (auth.uid() = user_id);
create policy "Users can delete own transactions" on public.transactions for delete using (auth.uid() = user_id);
create policy "Users can update own transactions" on public.transactions for update using (auth.uid() = user_id);

-- vaults
alter table public.vaults enable row level security;
create policy "Users can view own vaults" on public.vaults for select using (auth.uid() = user_id);
create policy "Users can insert own vaults" on public.vaults for insert with check (auth.uid() = user_id);
create policy "Users can update own vaults" on public.vaults for update using (auth.uid() = user_id);
create policy "Users can delete own vaults" on public.vaults for delete using (auth.uid() = user_id);

-- recurring
alter table public.recurring enable row level security;
create policy "Users can view own recurring" on public.recurring for select using (auth.uid() = user_id);
create policy "Users can insert own recurring" on public.recurring for insert with check (auth.uid() = user_id);
create policy "Users can delete own recurring" on public.recurring for delete using (auth.uid() = user_id);
create policy "Users can update own recurring" on public.recurring for update using (auth.uid() = user_id);
