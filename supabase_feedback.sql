-- Create a table for user feedback
create table public.feedback (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references auth.users not null,
  message text not null,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Enable Row Level Security (RLS)
alter table public.feedback enable row level security;

-- Policy: Users can insert their own feedback
create policy "Users can insert their own feedback"
  on public.feedback for insert
  with check ( auth.uid() = user_id );

-- Policy: Users can only see their own feedback (Optional, or allow admins)
create policy "Users can see own feedback"
  on public.feedback for select
  using ( auth.uid() = user_id );

-- (Optional) If you want the feedback to be public or viewable by everyone, adjust policies accordingly.
-- But usually feedback is private between user and admin.
