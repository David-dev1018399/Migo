--
-- Migo database schema
-- Run this in Supabase SQL Editor for a new project only.

create extension if not exists "uuid-ossp";
create table public.profiles (id uuid primary key references auth.users(id) on delete cascade, username text unique not null check (username ~ '^[A-Za-z0-9_]{3,24}$'), display_name text, about text, avatar_url text, created_at timestamptz default now());
create table public.dogs (id uuid primary key default uuid_generate_v4(), owner_id uuid references public.profiles(id) on delete cascade not null, name text not null, age text, species text not null default 'Dog', created_at timestamptz default now());
create table public.friend_requests (id uuid primary key default uuid_generate_v4(), sender_id uuid references public.profiles(id) on delete cascade not null, receiver_id uuid references public.profiles(id) on delete cascade not null, status text not null default 'pending' check(status in ('pending','accepted','declined')), created_at timestamptz default now(), unique(sender_id,receiver_id));
create table public.friendships (id uuid primary key default uuid_generate_v4(), user_a uuid references public.profiles(id) on delete cascade not null, user_b uuid references public.profiles(id) on delete cascade not null, created_at timestamptz default now(), unique(user_a,user_b), check(user_a<>user_b));
create table public.saved_places (id uuid primary key default uuid_generate_v4(), user_id uuid references public.profiles(id) on delete cascade not null, osm_id text not null, name text not null, address text, latitude numeric not null, longitude numeric not null, place_type text, created_at timestamptz default now(), unique(user_id,osm_id));
create table public.user_settings (user_id uuid primary key references public.profiles(id) on delete cascade, language text default 'English', appearance text default 'system', app_icon text default 'sun', sound_effects boolean default true, notifications boolean default true);
create table public.conversations (id uuid primary key default uuid_generate_v4(), created_at timestamptz default now());
create table public.conversation_members (conversation_id uuid references public.conversations(id) on delete cascade, user_id uuid references public.profiles(id) on delete cascade, primary key(conversation_id,user_id));
create table public.messages (id uuid primary key default uuid_generate_v4(), conversation_id uuid references public.conversations(id) on delete cascade not null, sender_id uuid references public.profiles(id) on delete cascade not null, body text not null check(length(body)>0), created_at timestamptz default now());
create table public.notifications (id uuid primary key default uuid_generate_v4(), user_id uuid references public.profiles(id) on delete cascade not null, actor_id uuid references public.profiles(id) on delete set null, type text not null, read_at timestamptz, created_at timestamptz default now());

alter table public.profiles enable row level security;
alter table public.dogs enable row level security;
alter table public.friend_requests enable row level security;
alter table public.friendships enable row level security;
alter table public.saved_places enable row level security;
alter table public.user_settings enable row level security;
alter table public.conversation_members enable row level security;
alter table public.messages enable row level security;
alter table public.notifications enable row level security;
create policy "public profiles are searchable" on public.profiles for select using (true);
create policy "own profile insert" on public.profiles for insert with check (auth.uid()=id);
create policy "own profile update" on public.profiles for update using (auth.uid()=id);
create policy "own dogs" on public.dogs for all using (auth.uid()=owner_id) with check (auth.uid()=owner_id);
create policy "requests participants" on public.friend_requests for all using (auth.uid()=sender_id or auth.uid()=receiver_id) with check (auth.uid()=sender_id);
create policy "own saved places" on public.saved_places for all using (auth.uid()=user_id) with check (auth.uid()=user_id);
create policy "own settings" on public.user_settings for all using (auth.uid()=user_id) with check (auth.uid()=user_id);
create policy "friend participants" on public.friendships for select using (auth.uid()=user_a or auth.uid()=user_b);
create policy "conversation members" on public.conversation_members for select using (auth.uid()=user_id);
create policy "message members" on public.messages for select using (exists(select 1 from conversation_members cm where cm.conversation_id=messages.conversation_id and cm.user_id=auth.uid()));
create policy "send messages" on public.messages for insert with check (auth.uid()=sender_id and exists(select 1 from conversation_members cm where cm.conversation_id=messages.conversation_id and cm.user_id=auth.uid()));
create policy "own notifications" on public.notifications for select using (auth.uid()=user_id);

create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path=public as $$ begin insert into public.profiles(id,username) values(new.id, coalesce(new.raw_user_meta_data->>'username','user_'||substr(new.id::text,1,8))); return new; end; $$;
create trigger on_auth_user_created after insert on auth.users for each row execute procedure public.handle_new_user();
