-- Create a table for public profiles using the auth.users table reference
create table public.profiles (
  id uuid not null references auth.users on delete cascade,
  email text,
  username text,
  full_name text,
  avatar_url text,
  updated_at timestamp with time zone,
  
  primary key (id),
  unique(username),
  constraint username_length check (char_length(username) >= 3)
);

-- Variable setup for Row Level Security (RLS)
alter table public.profiles enable row level security;

create policy "Public profiles are viewable by everyone."
  on public.profiles for select
  using ( true );

create policy "Users can insert their own profile."
  on public.profiles for insert
  with check ( auth.uid() = id );

create policy "Users can update own profile."
  on public.profiles for update
  using ( auth.uid() = id );

-- Set up a Trigger to automatically create a profile entry when a new user signs up via Supabase Auth
create function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, email, full_name)
  values (
    new.id, 
    new.email, 
    new.raw_user_meta_data->>'full_name'
  );
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();
