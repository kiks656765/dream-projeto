-- Cole tudo no Supabase > SQL Editor > Run
create table profiles(id uuid primary key references auth.users on delete cascade, email text, phone text, created_at timestamptz default now());
create table admins(user_id uuid primary key references auth.users on delete cascade);
create table subscriptions(user_id uuid primary key references auth.users on delete cascade, plan text not null check (plan in ('free','mensal','anual')), status text not null default 'active', expires_at timestamptz, updated_at timestamptz default now());
create table videos(id uuid primary key default gen_random_uuid(), category text not null check (category in ('fechada','meia','aranha')), title text not null, description text, video_url text not null, cover_url text, created_at timestamptz default now());
create table progress(user_id uuid references auth.users on delete cascade, video_id uuid references videos on delete cascade, primary key(user_id,video_id));
create table feedbacks(id uuid primary key default gen_random_uuid(), user_id uuid references auth.users on delete cascade, name text, rating int check (rating between 1 and 5), text text check (char_length(text)<=500), created_at timestamptz default now());

create function is_admin() returns boolean language sql security definer stable as $$ select exists(select 1 from admins where user_id=auth.uid()) $$;
create function has_access() returns boolean language sql security definer stable as $$ select is_admin() or exists(select 1 from subscriptions where user_id=auth.uid() and status='active' and (plan='free' or expires_at>now())) $$;
create function new_user() returns trigger language plpgsql security definer as $$ begin insert into profiles(id,email,phone) values(new.id,new.email,new.phone); return new; end $$;
create trigger on_user after insert on auth.users for each row execute function new_user();

alter table profiles enable row level security; alter table admins enable row level security; alter table subscriptions enable row level security;
alter table videos enable row level security; alter table progress enable row level security; alter table feedbacks enable row level security;

create policy p1 on profiles for select using (id=auth.uid());
create policy a1 on admins for select using (user_id=auth.uid());
create policy s1 on subscriptions for select using (user_id=auth.uid());
create policy s2 on subscriptions for insert with check (user_id=auth.uid() and plan='free');
create policy v1 on videos for select using (has_access());
create policy v2 on videos for insert with check (is_admin());
create policy v3 on videos for delete using (is_admin());
create policy g1 on progress for all using (user_id=auth.uid() and has_access()) with check (user_id=auth.uid() and has_access());
create policy f1 on feedbacks for select using (true);
create policy f2 on feedbacks for insert with check (user_id=auth.uid());
create policy f3 on feedbacks for delete using (user_id=auth.uid() or is_admin());

insert into storage.buckets(id,name,public) values('covers','covers',true);
create policy c1 on storage.objects for insert with check (bucket_id='covers' and is_admin());
create policy c2 on storage.objects for select using (bucket_id='covers');
