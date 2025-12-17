-- Create expenses table
create table public.expenses (
  id uuid not null default gen_random_uuid (),
  user_id uuid not null references auth.users (id) on delete cascade,
  amount numeric not null,
  category text not null,
  description text not null,
  date timestamp with time zone not null,
  created_at timestamp with time zone null default now(),
  constraint expenses_pkey primary key (id)
);

-- Enable Row Level Security (RLS) for expenses
alter table public.expenses enable row level security;

-- Create policies for expenses
create policy "Users can view their own expenses" on public.expenses
  for select using (auth.uid() = user_id);

create policy "Users can insert their own expenses" on public.expenses
  for insert with check (auth.uid() = user_id);

create policy "Users can update their own expenses" on public.expenses
  for update using (auth.uid() = user_id);

create policy "Users can delete their own expenses" on public.expenses
  for delete using (auth.uid() = user_id);

-- Create profiles table (for subscription status)
create table public.profiles (
  id uuid not null references auth.users (id) on delete cascade,
  email text,
  username text,
  avatar_url text,
  is_pro boolean default false,
  updated_at timestamp with time zone,
  primary key (id)
);

-- Enable RLS for profiles
alter table public.profiles enable row level security;

-- Create policies for profiles
create policy "Users can view their own profile" on public.profiles
  for select using (auth.uid() = id);

create policy "Users can update their own profile" on public.profiles
  for update using (auth.uid() = id);

create policy "Users can insert their own profile" on public.profiles
  for insert with check (auth.uid() = id);

-- Function to handle new user signup
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, email, is_pro)
  values (new.id, new.email, false);
  return new;
end;
$$ language plpgsql security definer;

-- Trigger to automatically create profile on signup
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

