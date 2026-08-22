-- Run this whole file once in Supabase: Project > SQL Editor > New query > paste > Run

create extension if not exists "pgcrypto";

create table lists (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  color text not null default '#5B5FEF',
  created_at timestamptz not null default now()
);

create table tasks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  list_id uuid not null references lists(id) on delete cascade,
  parent_id uuid references tasks(id) on delete cascade,
  name text not null,
  due_date date,
  created_date date not null default current_date,
  status text not null default 'open' check (status in ('open','pending','waiting','completed')),
  priority text not null default 'nn' check (priority in ('uq','iq','un','nn')),
  completed_date date,
  created_at timestamptz not null default now()
);

create table comments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  task_id uuid not null references tasks(id) on delete cascade,
  text text not null default '',
  created_at timestamptz not null default now()
);

create table attachments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  comment_id uuid not null references comments(id) on delete cascade,
  name text not null,
  type text,
  size bigint,
  path text not null,
  created_at timestamptz not null default now()
);

alter table lists enable row level security;
alter table tasks enable row level security;
alter table comments enable row level security;
alter table attachments enable row level security;

create policy "own lists" on lists for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own tasks" on tasks for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own comments" on comments for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own attachments" on attachments for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- Storage bucket for attachments (private; accessed via signed URLs from the app)
insert into storage.buckets (id, name, public) values ('attachments', 'attachments', false)
on conflict (id) do nothing;

create policy "own files read" on storage.objects for select
  using (bucket_id = 'attachments' and auth.uid()::text = (storage.foldername(name))[1]);
create policy "own files write" on storage.objects for insert
  with check (bucket_id = 'attachments' and auth.uid()::text = (storage.foldername(name))[1]);
create policy "own files delete" on storage.objects for delete
  using (bucket_id = 'attachments' and auth.uid()::text = (storage.foldername(name))[1]);

-- realtime sync
alter publication supabase_realtime add table lists, tasks, comments, attachments;
