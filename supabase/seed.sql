-- FESHTA Stage 2: Seed Data (Categories, Catalog Items, Venues, Packages in ETB)

insert into public.categories (name, slug, description, sort_order) values
  ('Food & Catering', 'food', 'Ethiopian and continental culinary experiences', 1),
  ('Beverages & Bar', 'drinks', 'Traditional coffee ceremony, mocktails, and open bar', 2),
  ('Decoration & Floral', 'decoration', 'Floral arches, stage styling, and ambient lighting', 3),
  ('Entertainment', 'entertainment', 'Live Ethio-Jazz bands, DJs, and bilingual MCs', 4)
on conflict (slug) do nothing;

insert into public.catalog_items (category_id, name, description, price_etb, unit, is_popular)
select id, 'Royal Ethiopian & Continental Buffet',
  'Traditional Doro Wat, Kitfo, Shiro, plus grilled medallions & pasta stations.',
  1200, 'per guest', true
from public.categories where slug = 'food';

insert into public.catalog_items (category_id, name, description, price_etb, unit, is_popular)
select id, 'Signature Mocktail & Coffee Ceremony',
  'Traditional Ethiopian Buna ceremony with fresh seasonal mocktails.',
  450, 'per guest', true
from public.categories where slug = 'drinks';

insert into public.catalog_items (category_id, name, description, price_etb, unit, is_popular)
select id, 'Champagne & Ivory Floral Archway',
  'Fresh white roses, eucalyptus, gold candelabras, and silk table runners.',
  45000, 'package', true
from public.categories where slug = 'decoration';

insert into public.catalog_items (category_id, name, description, price_etb, unit, is_popular)
select id, 'Live Ethio-Jazz Quintet',
  '3-hour live performance with full sound engineering and stage setup.',
  35000, 'flat fee', true
from public.categories where slug = 'entertainment';

insert into public.venues (name, description, location, capacity, price_per_day_etb) values
  ('Sheraton Addis – Lalibela Ballroom', 'Grand luxury ballroom with crystal chandeliers and private terrace.', 'Addis Ababa', 450, 120000),
  ('Kuriftu Entoto Forest Pavilion', 'Scenic mountain-view glass pavilion surrounded by eucalyptus forest.', 'Entoto, Addis Ababa', 220, 85000),
  ('Skylight Rooftop Garden', 'Open-air city skyline terrace ideal for sunset cocktails and galas.', 'Bole, Addis Ababa', 300, 95000);

insert into public.packages (name, tagline, event_type, base_price_etb, guest_range, is_featured) values
  ('The Ivory Royal Wedding', 'Timeless elegance with full-service coordination', 'Wedding', 380000, '150 – 300 Guests', true),
  ('Executive Summit & Gala', 'Polished corporate hosting with seamless AV', 'Corporate', 210000, '80 – 200 Guests', true),
  ('Intimate Milestone Soirée', 'Warm, curated celebration for birthdays & anniversaries', 'Birthday', 115000, '30 – 80 Guests', false);
