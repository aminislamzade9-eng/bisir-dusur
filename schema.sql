-- Bişir Düşür: Supabase schema
-- Run this in Supabase SQL Editor. Enable email auth in Authentication settings.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default 'Bişir Düşür istifadəçisi',
  avatar_url text,
  bio text,
  area text not null default 'Bakı',
  created_at timestamptz not null default now()
);

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  seller_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  description text not null,
  price numeric(10,2) not null check (price > 0),
  category text not null,
  area text not null default 'Bakı',
  image_urls text[] not null default '{}',
  is_available boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  buyer_id uuid not null references public.profiles(id) on delete cascade,
  seller_id uuid not null references public.profiles(id) on delete cascade,
  product_id uuid not null references public.products(id),
  quantity integer not null default 1 check (quantity > 0),
  unit_price numeric(10,2) not null check (unit_price > 0),
  total_price numeric(10,2) generated always as (quantity * unit_price) stored,
  note text,
  status text not null default 'pending'
    check (status in ('pending','accepted','preparing','ready','completed','cancelled')),
  created_at timestamptz not null default now()
);

create table if not exists public.conversations (
  id uuid primary key default gen_random_uuid(),
  buyer_id uuid not null references public.profiles(id) on delete cascade,
  seller_id uuid not null references public.profiles(id) on delete cascade,
  product_id uuid references public.products(id) on delete set null,
  created_at timestamptz not null default now(),
  unique (buyer_id, seller_id, product_id)
);

create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  sender_id uuid not null references public.profiles(id) on delete cascade,
  body text not null check (length(trim(body)) > 0),
  created_at timestamptz not null default now()
);

create index if not exists products_created_at_idx on public.products(created_at desc);
create index if not exists orders_buyer_idx on public.orders(buyer_id, created_at desc);
create index if not exists orders_seller_idx on public.orders(seller_id, created_at desc);
create index if not exists messages_conversation_idx on public.messages(conversation_id, created_at);

alter table public.profiles enable row level security;
alter table public.products enable row level security;
alter table public.orders enable row level security;
alter table public.conversations enable row level security;
alter table public.messages enable row level security;

create policy "Profiles visible to signed-in users" on public.profiles
for select to authenticated using (true);
create policy "Users create own profile" on public.profiles
for insert to authenticated with check (auth.uid() = id);
create policy "Users update own profile" on public.profiles
for update to authenticated using (auth.uid() = id) with check (auth.uid() = id);

create policy "Available products visible to all" on public.products
for select using (is_available = true or auth.uid() = seller_id);
create policy "Users create own products" on public.products
for insert to authenticated with check (auth.uid() = seller_id);
create policy "Sellers update own products" on public.products
for update to authenticated using (auth.uid() = seller_id) with check (auth.uid() = seller_id);
create policy "Sellers delete own products" on public.products
for delete to authenticated using (auth.uid() = seller_id);

create policy "Order parties can view orders" on public.orders
for select to authenticated using (auth.uid() = buyer_id or auth.uid() = seller_id);
create policy "Buyers create orders" on public.orders
for insert to authenticated with check (auth.uid() = buyer_id and buyer_id <> seller_id);
create policy "Order parties update status" on public.orders
for update to authenticated using (auth.uid() = buyer_id or auth.uid() = seller_id)
with check (auth.uid() = buyer_id or auth.uid() = seller_id);

create policy "Participants view conversations" on public.conversations
for select to authenticated using (auth.uid() = buyer_id or auth.uid() = seller_id);
create policy "Buyer starts conversations" on public.conversations
for insert to authenticated with check (auth.uid() = buyer_id and buyer_id <> seller_id);
create policy "Participants view messages" on public.messages
for select to authenticated using (
  exists (select 1 from public.conversations c
    where c.id = conversation_id and (c.buyer_id = auth.uid() or c.seller_id = auth.uid()))
);
create policy "Participants send messages" on public.messages
for insert to authenticated with check (
  auth.uid() = sender_id and exists (select 1 from public.conversations c
    where c.id = conversation_id and (c.buyer_id = auth.uid() or c.seller_id = auth.uid()))
);

-- Storage bucket for product photos. Public read; authenticated users can upload.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('product-photos','product-photos',true,8388608,array['image/jpeg','image/png','image/webp'])
on conflict (id) do nothing;

create policy "Product photos public read" on storage.objects
for select using (bucket_id = 'product-photos');
create policy "Authenticated users upload product photos" on storage.objects
for insert to authenticated with check (bucket_id = 'product-photos' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "Users update own product photos" on storage.objects
for update to authenticated using (bucket_id = 'product-photos' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "Users delete own product photos" on storage.objects
for delete to authenticated using (bucket_id = 'product-photos' and (storage.foldername(name))[1] = auth.uid()::text);

-- Automatically create a profile after sign-up.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, display_name)
  values (new.id, coalesce(new.raw_user_meta_data->>'display_name', 'Bişir Düşür istifadəçisi'))
  on conflict (id) do nothing;
  return new;
end;
$$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();
