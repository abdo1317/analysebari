-- Paper Trading Schema

-- 1. Wallets (Holds USDT Balance)
create table public.paper_wallets (
  user_id uuid references auth.users primary key,
  balance numeric default 10000.00 not null, -- Start with $10,000
  updated_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- 2. Positions (Current Holdings)
create table public.paper_positions (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references auth.users not null,
  symbol text not null,
  amount numeric not null,
  average_buy_price numeric not null,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  unique(user_id, symbol)
);

-- 3. Transactions (History)
create table public.paper_transactions (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references auth.users not null,
  symbol text not null,
  type text check (type in ('BUY', 'SELL')) not null,
  amount numeric not null,
  price numeric not null,
  total_value numeric not null, -- amount * price
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Enable RLS
alter table public.paper_wallets enable row level security;
alter table public.paper_positions enable row level security;
alter table public.paper_transactions enable row level security;

-- Policies
create policy "Users can view own wallet" on public.paper_wallets for select using (auth.uid() = user_id);
create policy "Users can update own wallet" on public.paper_wallets for update using (auth.uid() = user_id);
create policy "Users can insert own wallet" on public.paper_wallets for insert with check (auth.uid() = user_id);

create policy "Users can view own positions" on public.paper_positions for select using (auth.uid() = user_id);
create policy "Users can modify own positions" on public.paper_positions for all using (auth.uid() = user_id);

create policy "Users can view own transactions" on public.paper_transactions for select using (auth.uid() = user_id);
create policy "Users can insert own transactions" on public.paper_transactions for insert with check (auth.uid() = user_id);

-- Trigger to create wallet on sign up (Optional, or handled in code)
-- For simplicity, checking wallet existence in frontend code is easier for now or auto-create.
