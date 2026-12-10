-- FESHTA Stage 2: Initial Normalized PostgreSQL Schema
-- Default currency: Ethiopian Birr (ETB)

create extension if not exists "uuid-ossp";

-- Enums
create type public.app_role as enum ('customer', 'admin', 'operations');
create type public.account_status as enum ('active', 'inactive', 'suspended');
create type public.booking_status as enum (
  'draft',
  'submitted',
  'under_review',
  'changes_requested',
  'confirmed',
  'completed',
  'cancelled'
);

-- Shared updated_at trigger function
create or replace function public.handle_updated_at()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

-- 1. User Management
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  email text not null unique,
  phone text,
  avatar_url text,
  status public.account_status not null default 'active',
  department text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.user_roles (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  role public.app_role not null default 'customer',
  assigned_by uuid references public.profiles(id),
  created_at timestamptz not null default now(),
  unique (user_id, role)
);

create table public.account_status_history (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  previous_status public.account_status,
  new_status public.account_status not null,
  changed_by uuid references public.profiles(id),
  reason text,
  created_at timestamptz not null default now()
);

-- 2. Catalog Management
create table public.categories (
  id uuid primary key default uuid_generate_v4(),
  name text not null unique,
  slug text not null unique,
  description text,
  is_active boolean not null default true,
  sort_order int not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.catalog_items (
  id uuid primary key default uuid_generate_v4(),
  category_id uuid not null references public.categories(id) on delete restrict,
  name text not null,
  description text,
  price_etb numeric(12, 2) not null check (price_etb >= 0),
  unit text not null default 'package',
  is_active boolean not null default true,
  is_popular boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.catalog_item_images (
  id uuid primary key default uuid_generate_v4(),
  catalog_item_id uuid not null references public.catalog_items(id) on delete cascade,
  storage_path text not null,
  is_primary boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.venues (
  id uuid primary key default uuid_generate_v4(),
  name text not null,
  description text,
  location text not null,
  capacity int not null check (capacity > 0),
  price_per_day_etb numeric(12, 2) not null check (price_per_day_etb >= 0),
  image_url text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.packages (
  id uuid primary key default uuid_generate_v4(),
  name text not null,
  tagline text,
  event_type text not null,
  base_price_etb numeric(12, 2) not null check (base_price_etb >= 0),
  guest_range text,
  is_featured boolean not null default false,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.package_items (
  id uuid primary key default uuid_generate_v4(),
  package_id uuid not null references public.packages(id) on delete cascade,
  catalog_item_id uuid not null references public.catalog_items(id) on delete cascade,
  quantity int not null default 1 check (quantity > 0),
  unique (package_id, catalog_item_id)
);

-- 3. Event & Booking Management
create table public.events (
  id uuid primary key default uuid_generate_v4(),
  customer_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  event_type text not null,
  event_date date not null,
  start_time text,
  guest_count int not null default 50 check (guest_count > 0),
  venue_id uuid references public.venues(id) on delete set null,
  package_id uuid references public.packages(id) on delete set null,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.event_guests (
  id uuid primary key default uuid_generate_v4(),
  event_id uuid not null references public.events(id) on delete cascade,
  full_name text not null,
  email text,
  phone text,
  rsvp_status text not null default 'pending',
  dietary_notes text,
  created_at timestamptz not null default now()
);

create table public.event_items (
  id uuid primary key default uuid_generate_v4(),
  event_id uuid not null references public.events(id) on delete cascade,
  catalog_item_id uuid not null references public.catalog_items(id) on delete restrict,
  quantity int not null default 1 check (quantity > 0),
  unit_price_etb numeric(12, 2) not null check (unit_price_etb >= 0),
  created_at timestamptz not null default now(),
  unique (event_id, catalog_item_id)
);

create table public.event_schedules (
  id uuid primary key default uuid_generate_v4(),
  event_id uuid not null references public.events(id) on delete cascade,
  title text not null,
  scheduled_time text not null,
  description text,
  created_at timestamptz not null default now()
);

create table public.bookings (
  id uuid primary key default uuid_generate_v4(),
  booking_code text not null unique,
  event_id uuid not null unique references public.events(id) on delete cascade,
  customer_id uuid not null references public.profiles(id) on delete cascade,
  status public.booking_status not null default 'draft',
  estimated_cost_etb numeric(12, 2) not null default 0,
  submitted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.booking_status_history (
  id uuid primary key default uuid_generate_v4(),
  booking_id uuid not null references public.bookings(id) on delete cascade,
  previous_status public.booking_status,
  new_status public.booking_status not null,
  changed_by uuid references public.profiles(id),
  note text,
  created_at timestamptz not null default now()
);

create table public.booking_notes (
  id uuid primary key default uuid_generate_v4(),
  booking_id uuid not null references public.bookings(id) on delete cascade,
  author_id uuid not null references public.profiles(id) on delete cascade,
  is_internal boolean not null default true,
  content text not null,
  created_at timestamptz not null default now()
);

create table public.booking_assignments (
  id uuid primary key default uuid_generate_v4(),
  booking_id uuid not null references public.bookings(id) on delete cascade,
  staff_id uuid not null references public.profiles(id) on delete cascade,
  assigned_by uuid references public.profiles(id),
  created_at timestamptz not null default now(),
  unique (booking_id, staff_id)
);

-- 4. Financial Management (ETB)
create table public.budgets (
  id uuid primary key default uuid_generate_v4(),
  event_id uuid not null unique references public.events(id) on delete cascade,
  target_budget_etb numeric(12, 2) not null default 0 check (target_budget_etb >= 0),
  allocated_etb numeric(12, 2) not null default 0 check (allocated_etb >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.budget_items (
  id uuid primary key default uuid_generate_v4(),
  budget_id uuid not null references public.budgets(id) on delete cascade,
  label text not null,
  amount_etb numeric(12, 2) not null check (amount_etb >= 0),
  created_at timestamptz not null default now()
);

create table public.revenue_records (
  id uuid primary key default uuid_generate_v4(),
  booking_id uuid not null references public.bookings(id) on delete cascade,
  amount_etb numeric(12, 2) not null check (amount_etb >= 0),
  recorded_at timestamptz not null default now()
);

-- 5. Communication
create table public.conversations (
  id uuid primary key default uuid_generate_v4(),
  booking_id uuid references public.bookings(id) on delete set null,
  subject text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.conversation_participants (
  id uuid primary key default uuid_generate_v4(),
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  joined_at timestamptz not null default now(),
  unique (conversation_id, user_id)
);

create table public.messages (
  id uuid primary key default uuid_generate_v4(),
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  sender_id uuid not null references public.profiles(id) on delete cascade,
  body text not null,
  created_at timestamptz not null default now()
);

create table public.notifications (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  body text not null,
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

-- 6. System Management
create table public.activity_logs (
  id uuid primary key default uuid_generate_v4(),
  actor_id uuid references public.profiles(id) on delete set null,
  action text not null,
  entity_type text not null,
  entity_id uuid,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table public.application_settings (
  key text primary key,
  value jsonb not null,
  updated_at timestamptz not null default now()
);

-- Indexes
create index idx_user_roles_user on public.user_roles(user_id);
create index idx_catalog_items_category on public.catalog_items(category_id);
create index idx_events_customer on public.events(customer_id);
create index idx_bookings_customer on public.bookings(customer_id);
create index idx_bookings_status on public.bookings(status);
create index idx_messages_conversation on public.messages(conversation_id, created_at);
create index idx_notifications_user on public.notifications(user_id, is_read);

-- Updated_at triggers
create trigger set_profiles_updated_at before update on public.profiles
  for each row execute function public.handle_updated_at();
create trigger set_categories_updated_at before update on public.categories
  for each row execute function public.handle_updated_at();
create trigger set_catalog_items_updated_at before update on public.catalog_items
  for each row execute function public.handle_updated_at();
create trigger set_venues_updated_at before update on public.venues
  for each row execute function public.handle_updated_at();
create trigger set_packages_updated_at before update on public.packages
  for each row execute function public.handle_updated_at();
create trigger set_events_updated_at before update on public.events
  for each row execute function public.handle_updated_at();
create trigger set_bookings_updated_at before update on public.bookings
  for each row execute function public.handle_updated_at();
create trigger set_budgets_updated_at before update on public.budgets
  for each row execute function public.handle_updated_at();
create trigger set_conversations_updated_at before update on public.conversations
  for each row execute function public.handle_updated_at();
