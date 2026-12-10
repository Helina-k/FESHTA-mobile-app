-- FESHTA Stage 2: Row Level Security (RLS), Auth Triggers & Storage Policies

-- Helper: Check if current user has a specific role
create or replace function public.has_role(target_role public.app_role)
returns boolean as $$
  select exists (
    select 1
    from public.user_roles ur
    join public.profiles p on p.id = ur.user_id
    where ur.user_id = auth.uid()
      and ur.role = target_role
      and p.status = 'active'
  );
$$ language sql security definer stable;

-- Helper: Check if current user is active
create or replace function public.is_active_user()
returns boolean as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and status = 'active'
  );
$$ language sql security definer stable;

-- Auto-create profile & default customer role on Supabase Auth signup
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, full_name, email, phone)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', 'FESHTA Customer'),
    new.email,
    new.raw_user_meta_data->>'phone'
  );

  insert into public.user_roles (user_id, role)
  values (new.id, 'customer');

  return new;
end;
$$ language plpgsql security definer;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Enable RLS on all tables
alter table public.profiles enable row level security;
alter table public.user_roles enable row level security;
alter table public.account_status_history enable row level security;
alter table public.categories enable row level security;
alter table public.catalog_items enable row level security;
alter table public.catalog_item_images enable row level security;
alter table public.venues enable row level security;
alter table public.packages enable row level security;
alter table public.package_items enable row level security;
alter table public.events enable row level security;
alter table public.event_guests enable row level security;
alter table public.event_items enable row level security;
alter table public.event_schedules enable row level security;
alter table public.bookings enable row level security;
alter table public.booking_status_history enable row level security;
alter table public.booking_notes enable row level security;
alter table public.booking_assignments enable row level security;
alter table public.budgets enable row level security;
alter table public.budget_items enable row level security;
alter table public.revenue_records enable row level security;
alter table public.conversations enable row level security;
alter table public.conversation_participants enable row level security;
alter table public.messages enable row level security;
alter table public.notifications enable row level security;
alter table public.activity_logs enable row level security;
alter table public.application_settings enable row level security;

-- Profiles: users read/update own; admins & ops read all
create policy "Users view own profile" on public.profiles
  for select using (id = auth.uid() or public.has_role('admin') or public.has_role('operations'));

create policy "Users update own profile" on public.profiles
  for update using (id = auth.uid() and public.is_active_user());

-- User Roles: read own or admin
create policy "Read own role or admin" on public.user_roles
  for select using (user_id = auth.uid() or public.has_role('admin'));

-- Catalog, Categories, Venues, Packages: public read for active items, ops/admin manage
create policy "Read active categories" on public.categories
  for select using (is_active = true or public.has_role('operations') or public.has_role('admin'));
create policy "Ops manage categories" on public.categories
  for all using (public.has_role('operations') or public.has_role('admin'));

create policy "Read active catalog items" on public.catalog_items
  for select using (is_active = true or public.has_role('operations') or public.has_role('admin'));
create policy "Ops manage catalog items" on public.catalog_items
  for all using (public.has_role('operations') or public.has_role('admin'));

create policy "Read active venues" on public.venues
  for select using (is_active = true or public.has_role('operations') or public.has_role('admin'));
create policy "Ops manage venues" on public.venues
  for all using (public.has_role('operations') or public.has_role('admin'));

create policy "Read active packages" on public.packages
  for select using (is_active = true or public.has_role('operations') or public.has_role('admin'));
create policy "Ops manage packages" on public.packages
  for all using (public.has_role('operations') or public.has_role('admin'));

-- Events & Bookings: customers own theirs; ops & admin read/update
create policy "Customers manage own events" on public.events
  for all using (
    (customer_id = auth.uid() and public.is_active_user())
    or public.has_role('operations')
    or public.has_role('admin')
  );

create policy "Customers manage own bookings" on public.bookings
  for select using (
    customer_id = auth.uid()
    or public.has_role('operations')
    or public.has_role('admin')
  );

create policy "Customers create draft or submitted bookings" on public.bookings
  for insert with check (
    customer_id = auth.uid()
    and public.is_active_user()
    and status in ('draft', 'submitted')
  );

create policy "Ops update bookings" on public.bookings
  for update using (public.has_role('operations') or public.has_role('admin'));

-- Messages & Notifications
create policy "Participants read messages" on public.messages
  for select using (
    exists (
      select 1 from public.conversation_participants cp
      where cp.conversation_id = messages.conversation_id
        and cp.user_id = auth.uid()
    )
    or public.has_role('operations')
  );

create policy "Participants send messages" on public.messages
  for insert with check (
    sender_id = auth.uid() and public.is_active_user()
  );

create policy "Users read own notifications" on public.notifications
  for select using (user_id = auth.uid());

create policy "Users update own notifications" on public.notifications
  for update using (user_id = auth.uid());

-- Storage Buckets
insert into storage.buckets (id, name, public)
values ('catalog-images', 'catalog-images', true)
on conflict (id) do nothing;

insert into storage.buckets (id, name, public)
values ('avatars', 'avatars', true)
on conflict (id) do nothing;

create policy "Public read catalog images" on storage.objects
  for select using (bucket_id = 'catalog-images');

create policy "Ops upload catalog images" on storage.objects
  for insert with check (
    bucket_id = 'catalog-images'
    and (public.has_role('operations') or public.has_role('admin'))
  );

create policy "Users upload own avatar" on storage.objects
  for insert with check (
    bucket_id = 'avatars' and auth.role() = 'authenticated'
  );
