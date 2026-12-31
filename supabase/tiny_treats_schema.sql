-- ============================================================================
-- TINY TREATS — VIJAYAWADA | COMPLETE SUPABASE POSTGRESQL SCHEMA & SEED DATA
-- Project REST API: https://guzhmzseqldnyeflmfrm.supabase.co/rest/v1/
--
-- Run this entire script in the Supabase Dashboard -> SQL Editor.
-- It creates all normalized tables, indexes, Row Level Security (RLS) policies,
-- explicit Data API grants, and seeds 100% of the content for all 5 pages:
--   1. Home
--   2. Menu
--   3. About
--   4. Gallery
--   5. Visit Us (+ live Order submission table)
-- ============================================================================

begin;

-- Clean slate for repeatable runs in SQL Editor
drop table if exists public.orders cascade;
drop table if exists public.gallery_photo_likes cascade;
drop table if exists public.gallery_photos cascade;
drop table if exists public.contact_cards cascade;
drop table if exists public.cafe_stats cascade;
drop table if exists public.about_values cascade;
drop table if exists public.about_story cascade;
drop table if exists public.play_showcase cascade;
drop table if exists public.combos cascade;
drop table if exists public.menu_items cascade;
drop table if exists public.menu_categories cascade;
drop table if exists public.trust_badges cascade;
drop table if exists public.page_heroes cascade;
drop table if exists public.site_settings cascade;

-- ============================================================================
-- 1. SITE SETTINGS (Single-row global brand, navigation, footer & cafe info)
-- ============================================================================
create table public.site_settings (
  id bigint generated always as identity primary key,
  brand_name text not null,
  brand_first text not null,
  brand_second text not null,
  brand_tagline text not null,
  footer_tagline text not null,
  city text not null,
  address_short text not null,
  address_full text not null,
  opening_hours_label text not null,
  opening_hours_short text not null,
  opening_hours_detailed text not null,
  is_open_now boolean not null default true,
  primary_phone text not null,
  secondary_phone text not null,
  whatsapp_number text not null,
  instagram_handle text not null,
  instagram_handle_alt text not null,
  instagram_hashtag text not null,
  instagram_cta text not null,
  facebook_url text not null,
  instagram_url text not null,
  maps_url text not null,
  latitude numeric(9,6) not null,
  longitude numeric(9,6) not null,
  currency_symbol text not null default '₹',
  mascot_image_url text not null,
  order_cta_label text not null,
  footer_find_title text not null,
  footer_find_subtitle text not null,
  bestsellers_eyebrow text not null,
  bestsellers_title text not null,
  bestsellers_subtitle text not null,
  savoury_title text not null,
  savoury_subtitle text not null,
  savoury_pill text not null,
  menu_meta_note text not null,
  play_section_title text not null,
  play_section_subtitle text not null,
  about_quote_line1 text not null,
  about_quote_line2 text not null,
  about_quote_subtext text not null,
  about_quote_image_url text not null,
  gallery_strip_text text not null,
  gallery_strip_cta text not null,
  gallery_strip_image_url text not null,
  order_card_title text not null,
  order_card_subtitle text not null,
  order_payment_note text not null,
  order_whatsapp_cta text not null,
  order_security_note text not null,
  developed_by_label text not null default 'Developed by',
  developed_by_name text not null default 'Thirumani IT Solutions',
  updated_at timestamptz not null default now()
);

-- ============================================================================
-- 2. PAGE HEROES (Per-page hero headline, badges, callouts & visuals)
-- ============================================================================
create table public.page_heroes (
  id bigint generated always as identity primary key,
  page_slug text not null unique check (page_slug in ('home', 'menu', 'about', 'gallery', 'visit_us')),
  pill_badge text not null,
  title_line1 text not null,
  title_accent1 text not null,
  title_line2 text,
  title_accent2 text,
  subtitle text not null,
  primary_cta_label text,
  primary_cta_target text,
  secondary_cta_label text,
  secondary_cta_target text,
  sticker_lines text[] not null default '{}',
  callout_title text,
  callout_subtitle text,
  review_quote text,
  review_stars integer not null default 5 check (review_stars between 1 and 5),
  hero_image_url text not null,
  secondary_image_url text,
  updated_at timestamptz not null default now()
);

-- ============================================================================
-- 3. TRUST BADGES (Shown under Hero on Home, About, Visit Us)
-- ============================================================================
create table public.trust_badges (
  id bigint generated always as identity primary key,
  icon_key text not null,
  label text not null,
  display_order integer not null default 0
);

-- ============================================================================
-- 4. MENU CATEGORIES (Filter tabs & Home category quick-strip)
-- ============================================================================
create table public.menu_categories (
  id bigint generated always as identity primary key,
  slug text not null unique,
  name text not null,
  short_name text not null,
  subtitle text not null,
  icon_key text not null,
  section text not null check (section in ('sweet', 'savoury')),
  image_url text not null,
  show_on_home_strip boolean not null default false,
  display_order integer not null default 0
);

-- ============================================================================
-- 5. MENU ITEMS (All ice cream bowls, sundaes, shakes, brownies & savouries)
-- ============================================================================
create table public.menu_items (
  id bigint generated always as identity primary key,
  category_id bigint not null references public.menu_categories(id) on delete cascade,
  slug text not null unique,
  name text not null,
  description text not null,
  price numeric(10,2) not null check (price >= 0),
  rating numeric(2,1) not null default 4.8 check (rating >= 0 and rating <= 5),
  badge_text text,
  badge_style text check (badge_style in ('red', 'gold', 'pink', 'mint')),
  image_url text not null,
  is_bestseller boolean not null default false,
  is_featured_menu boolean not null default true,
  is_savoury boolean not null default false,
  is_default_favorite boolean not null default false,
  is_available boolean not null default true,
  display_order integer not null default 0,
  created_at timestamptz not null default now()
);

-- ============================================================================
-- 6. COMBOS (Promo banner & combo offers on Menu page)
-- ============================================================================
create table public.combos (
  id bigint generated always as identity primary key,
  slug text not null unique,
  eyebrow text not null,
  title text not null,
  description text not null,
  price numeric(10,2) not null check (price >= 0),
  cta_label text not null,
  rating_text text not null,
  rating_subtext text not null,
  image_url text not null,
  is_active boolean not null default true,
  display_order integer not null default 0
);

-- ============================================================================
-- 7. PLAY. EAT. REPEAT. SHOWCASE (Home page bottom strip)
-- ============================================================================
create table public.play_showcase (
  id bigint generated always as identity primary key,
  item_type text not null check (item_type in ('badge', 'photo')),
  title text not null,
  subtitle text,
  icon_key text,
  image_url text,
  display_order integer not null default 0
);

-- ============================================================================
-- 8. ABOUT STORY, VALUES & STATS (About page)
-- ============================================================================
create table public.about_story (
  id bigint generated always as identity primary key,
  eyebrow text not null,
  title_prefix text not null,
  title_accent text not null,
  paragraph_1 text not null,
  paragraph_2 text not null,
  bullets jsonb not null default '[]'::jsonb,
  signature text not null,
  badge_text text not null,
  primary_image_url text not null,
  secondary_image_url text not null
);

create table public.about_values (
  id bigint generated always as identity primary key,
  icon_key text not null,
  title text not null,
  description text not null,
  tags text not null,
  display_order integer not null default 0
);

create table public.cafe_stats (
  id bigint generated always as identity primary key,
  icon_key text not null,
  accent_color text not null,
  value_text text not null,
  label_text text not null,
  display_order integer not null default 0
);

-- ============================================================================
-- 9. GALLERY PHOTOS & LIKES (Gallery page bento grid + Instagram strip)
-- ============================================================================
create table public.gallery_photos (
  id bigint generated always as identity primary key,
  category text not null check (category in ('Cafe', 'Ice Cream', 'Friends', 'Games')),
  caption text not null,
  icon_key text not null,
  image_url text not null,
  inset_image_url text,
  is_featured_large boolean not null default false,
  is_instagram boolean not null default false,
  base_likes integer not null default 42 check (base_likes >= 0),
  display_order integer not null default 0,
  created_at timestamptz not null default now()
);

create table public.gallery_photo_likes (
  id bigint generated always as identity primary key,
  photo_id bigint not null references public.gallery_photos(id) on delete cascade,
  created_at timestamptz not null default now()
);

-- ============================================================================
-- 10. CONTACT CARDS (Visit Us 4 bottom info cards)
-- ============================================================================
create table public.contact_cards (
  id bigint generated always as identity primary key,
  icon_key text not null,
  title text not null,
  line_1 text not null,
  line_2 text,
  status_badge text,
  action_label text,
  action_type text not null check (action_type in ('maps', 'status', 'whatsapp', 'socials')),
  action_value text,
  display_order integer not null default 0
);

-- ============================================================================
-- 11. ORDERS (Customer orders placed via Visit Us form or Cart drawer)
-- ============================================================================
create table public.orders (
  id bigint generated always as identity primary key,
  customer_name text not null check (char_length(trim(customer_name)) >= 2),
  customer_phone text not null check (char_length(trim(customer_phone)) >= 8),
  menu_item_id bigint references public.menu_items(id) on delete set null,
  item_name text not null,
  quantity integer not null default 1 check (quantity > 0 and quantity <= 50),
  order_items jsonb not null default '[]'::jsonb,
  note text,
  total_amount numeric(10,2) not null check (total_amount >= 0),
  source text not null default 'visit_us_form' check (source in ('visit_us_form', 'cart_drawer', 'combo_banner')),
  status text not null default 'pending_whatsapp' check (status in ('pending_whatsapp', 'confirmed', 'preparing', 'completed', 'cancelled')),
  created_at timestamptz not null default now()
);

-- ============================================================================
-- INDEXES (Query & FK Performance Best Practices)
-- ============================================================================
create index idx_menu_items_category_id on public.menu_items (category_id);
create index idx_menu_items_bestseller on public.menu_items (is_bestseller, display_order) where is_bestseller = true;
create index idx_menu_items_savoury on public.menu_items (is_savoury, display_order);
create index idx_menu_categories_order on public.menu_categories (display_order);
create index idx_gallery_photos_category on public.gallery_photos (category, display_order);
create index idx_gallery_photos_instagram on public.gallery_photos (is_instagram, display_order) where is_instagram = true;
create index idx_gallery_photo_likes_photo_id on public.gallery_photo_likes (photo_id);
create index idx_orders_menu_item_id on public.orders (menu_item_id);
create index idx_orders_created_at on public.orders (created_at desc);

-- ============================================================================
-- ROW LEVEL SECURITY (RLS) + EXPLICIT DATA API GRANTS
-- ============================================================================
alter table public.site_settings enable row level security;
alter table public.page_heroes enable row level security;
alter table public.trust_badges enable row level security;
alter table public.menu_categories enable row level security;
alter table public.menu_items enable row level security;
alter table public.combos enable row level security;
alter table public.play_showcase enable row level security;
alter table public.about_story enable row level security;
alter table public.about_values enable row level security;
alter table public.cafe_stats enable row level security;
alter table public.gallery_photos enable row level security;
alter table public.gallery_photo_likes enable row level security;
alter table public.contact_cards enable row level security;
alter table public.orders enable row level security;

-- Explicit schema & table grants for Supabase Data API
grant usage on schema public to anon, authenticated;

grant select on public.site_settings to anon, authenticated;
grant select on public.page_heroes to anon, authenticated;
grant select on public.trust_badges to anon, authenticated;
grant select on public.menu_categories to anon, authenticated;
grant select on public.menu_items to anon, authenticated;
grant select on public.combos to anon, authenticated;
grant select on public.play_showcase to anon, authenticated;
grant select on public.about_story to anon, authenticated;
grant select on public.about_values to anon, authenticated;
grant select on public.cafe_stats to anon, authenticated;
grant select on public.gallery_photos to anon, authenticated;
grant select, insert on public.gallery_photo_likes to anon, authenticated;
grant select on public.contact_cards to anon, authenticated;

-- Orders: INSERT only for public clients (never expose customer phone numbers via SELECT)
revoke select, update, delete on public.orders from anon, authenticated;
grant insert on public.orders to anon, authenticated;

-- Public Read Policies for Storefront Content
create policy "site_settings_public_read" on public.site_settings for select to anon, authenticated using (true);
create policy "page_heroes_public_read" on public.page_heroes for select to anon, authenticated using (true);
create policy "trust_badges_public_read" on public.trust_badges for select to anon, authenticated using (true);
create policy "menu_categories_public_read" on public.menu_categories for select to anon, authenticated using (true);
create policy "menu_items_public_read" on public.menu_items for select to anon, authenticated using (is_available = true);
create policy "combos_public_read" on public.combos for select to anon, authenticated using (is_active = true);
create policy "play_showcase_public_read" on public.play_showcase for select to anon, authenticated using (true);
create policy "about_story_public_read" on public.about_story for select to anon, authenticated using (true);
create policy "about_values_public_read" on public.about_values for select to anon, authenticated using (true);
create policy "cafe_stats_public_read" on public.cafe_stats for select to anon, authenticated using (true);
create policy "gallery_photos_public_read" on public.gallery_photos for select to anon, authenticated using (true);
create policy "gallery_photo_likes_public_read" on public.gallery_photo_likes for select to anon, authenticated using (true);
create policy "gallery_photo_likes_public_insert" on public.gallery_photo_likes for insert to anon, authenticated with check (photo_id is not null);
create policy "contact_cards_public_read" on public.contact_cards for select to anon, authenticated using (true);

-- Public Order Submission Policy (validated at DB layer)
create policy "orders_public_insert" on public.orders
  for insert
  to anon, authenticated
  with check (
    char_length(trim(customer_name)) >= 2
    and char_length(trim(customer_phone)) >= 8
    and quantity > 0
    and total_amount >= 0
  );

-- ============================================================================
-- SEED DATA (100% OF CONTENT FOR ALL 5 SCREENS)
-- ============================================================================

-- 1. Site Settings
insert into public.site_settings (
  brand_name, brand_first, brand_second, brand_tagline, footer_tagline,
  city, address_short, address_full,
  opening_hours_label, opening_hours_short, opening_hours_detailed, is_open_now,
  primary_phone, secondary_phone, whatsapp_number,
  instagram_handle, instagram_handle_alt, instagram_hashtag, instagram_cta,
  facebook_url, instagram_url, maps_url, latitude, longitude,
  currency_symbol, mascot_image_url, order_cta_label,
  footer_find_title, footer_find_subtitle,
  bestsellers_eyebrow, bestsellers_title, bestsellers_subtitle,
  savoury_title, savoury_subtitle, savoury_pill, menu_meta_note,
  play_section_title, play_section_subtitle,
  about_quote_line1, about_quote_line2, about_quote_subtext, about_quote_image_url,
  gallery_strip_text, gallery_strip_cta, gallery_strip_image_url,
  order_card_title, order_card_subtitle, order_payment_note, order_whatsapp_cta, order_security_note,
  developed_by_label, developed_by_name
) values (
  'TINY TREATS',
  'TINY',
  'TREATS',
  'CUTE HIDDEN ICE CREAM CAFE • VIJAYAWADA',
  'Cute Hidden Ice Cream Cafe',
  'Vijayawada',
  'High School Rd, Auto Nagar, Vijayawada',
  'High School Rd, Auto Nagar, Vijayawada, Andhra Pradesh 520007',
  'Open Daily',
  '11 AM – 10 PM',
  '11:00 AM – 10:00 PM',
  true,
  '+91 63056 17779',
  '',
  '916305617779',
  '@tiny_treats.vij',
  '@tinytreats.vijayawada',
  '#TinyTreatsVijayawada',
  'Tag us & get featured! Share your Tiny Treats moments with #TinyTreatsVijayawada ♡',
  'https://facebook.com/tinytreats.vijayawada',
  'https://instagram.com/tiny_treats.vij',
  'https://www.google.com/maps/search/?api=1&query=16.499246,80.669801',
  16.499246,
  80.669801,
  '₹',
  'assets/images/mascot_cone.jpg',
  'Order Now',
  'Find us in Vijayawada',
  'High School Rd, Auto Nagar, Vijayawada, Andhra Pradesh 520007 — Open Daily 11 AM – 10 PM',
  'OUR FAVOURITES',
  'Bestsellers',
  'Fresh scoops, warm burgers & lots of love in every cup.',
  'Savoury Treats',
  'Burgers, sandwiches & crispy fries — made hot & fresh! ♡',
  'Hot • Fresh • Yummy ♡',
  'Prices incl. all the happiness ♡',
  'Play. Eat. Repeat.',
  'Good ice cream tastes better with a little fun. Grab a seat, play a game, stay a while!',
  '“Adulting Happens.',
  'Ice Cream Helps.”',
  'Your little sweet escape in the heart of Vijayawada ♡',
  'assets/images/hero_brownie_bowl.jpg',
  'Good vibes start here ♡',
  'View More Photos',
  'assets/images/cafe_connect_four.jpg',
  'Place Your Order',
  'Fill this in & we''ll confirm on WhatsApp!',
  'Pay at cafe / on delivery',
  'Order Now on WhatsApp',
  'We''ll confirm your order on WhatsApp shortly!',
  'Developed by',
  'Thirumani IT Solutions'
);

-- 2. Page Heroes (all 5 pages)
insert into public.page_heroes (
  page_slug, pill_badge, title_line1, title_accent1, title_line2, title_accent2,
  subtitle, primary_cta_label, primary_cta_target, secondary_cta_label, secondary_cta_target,
  sticker_lines, callout_title, callout_subtitle, review_quote, review_stars,
  hero_image_url, secondary_image_url
) values
(
  'home',
  'Cute Hidden Spot in Vijayawada ♡',
  'Cute Hidden Spot in',
  'Vijayawada',
  'Adulting Happens.',
  'Ice Cream Helps.',
  'Tiny scoops, big comforts & cozy corners — your little sweet escape in the heart of Vijayawada.',
  'Explore Menu',
  'menu',
  'Visit Us',
  'visit_us',
  array['Scoops', 'Shakes', 'Sundaes'],
  'Chocolate Brownie Bowl',
  'from ₹149',
  'Brownie happiness in every bite!',
  5,
  'assets/images/hero_brownie_bowl.jpg',
  null
),
(
  'menu',
  'Fresh Scoops • Made Daily ♡',
  'Our',
  'Menu',
  null,
  null,
  'Fresh scoops, warm brownies & lots of love in every cup. ♡',
  null,
  null,
  null,
  null,
  array['Scoops', 'Shakes', 'Sundaes'],
  null,
  null,
  'Made fresh daily, served with love!',
  5,
  'assets/images/menu_mango_tango.jpg',
  null
),
(
  'about',
  'Our Story • Since Vijayawada with Love ♡',
  'About',
  'Tiny Treats',
  'A Cute Hidden Spot in',
  'Vijayawada',
  'Tiny scoops, big comforts & cozy corners — we started as a little escape for sweet cravings, board games and slow conversations in the heart of Vijayawada.',
  'Visit Us',
  'visit_us',
  'Explore Menu',
  'menu',
  array['Cozy Corners', 'Games', 'Sweet Treats'],
  'Our Little Corner in Vijayawada',
  null,
  null,
  5,
  'assets/images/cafe_interior_main.jpg',
  'assets/images/hero_brownie_bowl.jpg'
),
(
  'gallery',
  'Made with love in Vijayawada ♡',
  'Our',
  'Gallery',
  null,
  null,
  'Sweet moments, cozy corners & lots of smiles — take a peek inside Tiny Treats!',
  null,
  null,
  null,
  null,
  array['Cafe • Scoops', '• Smiles'],
  'Real photos from our cute corner ♡',
  null,
  null,
  5,
  'assets/images/cafe_interior_main.jpg',
  'assets/images/hero_brownie_bowl.jpg'
),
(
  'visit_us',
  'Find Us • We''re Near You ♡',
  'Visit Us in',
  'Vijayawada',
  'Come for Ice Cream, Stay for the',
  'Cozy.',
  'Your cute little escape is waiting — fresh scoops, cozy corners & happy moments, right in the heart of Vijayawada.',
  null,
  null,
  null,
  null,
  array['Scoops', 'Shakes', 'Sundaes'],
  null,
  null,
  'A cute hidden spot you''ll keep coming back to!',
  5,
  'assets/images/cafe_interior_main.jpg',
  null
);

-- 3. Trust Badges
insert into public.trust_badges (icon_key, label, display_order) values
  ('heart', 'Made Fresh Daily', 1),
  ('star', '4.9 Loved by Vijayawada', 2),
  ('smile', 'Cozy & Instagrammable', 3);

-- 4. Menu Categories
insert into public.menu_categories (slug, name, short_name, subtitle, icon_key, section, image_url, show_on_home_strip, display_order) values
  ('ice-cream-bowls', 'Ice Cream Bowls', 'Ice Cream', 'Scoops • Shakes • Sundaes', 'ice_cream', 'sweet', 'assets/images/hero_brownie_bowl.jpg', true, 1),
  ('sundaes', 'Sundaes', 'Sundaes', 'Fudge • Nuts • Swirls', 'sundae', 'sweet', 'assets/images/menu_cookie_crumble.jpg', false, 2),
  ('shakes', 'Shakes', 'Shakes', 'Thick • Creamy • Chilled', 'shake', 'sweet', 'assets/images/menu_combo_shake.jpg', false, 3),
  ('brownies', 'Brownies', 'Brownies', 'Warm • Gooey • Fudgy', 'brownie', 'sweet', 'assets/images/hero_brownie_bowl.jpg', false, 4),
  ('burgers', 'Burgers', 'Burgers', 'Crispy • Cheesy • Loaded', 'burger', 'savoury', 'assets/images/menu_chicken_burger.jpg', true, 5),
  ('sandwiches', 'Sandwiches', 'Sandwiches', 'Grilled • Fresh • Toasted', 'sandwich', 'savoury', 'assets/images/menu_grilled_sandwich.jpg', true, 6),
  ('french-fries', 'French Fries', 'Fries', 'Crispy • Spicy • Peri Peri', 'fries', 'savoury', 'assets/images/menu_peri_peri_fries.jpg', true, 7);

-- 5. Menu Items
insert into public.menu_items (
  category_id, slug, name, description, price, rating, badge_text, badge_style,
  image_url, is_bestseller, is_featured_menu, is_savoury, is_default_favorite, display_order
) values
  -- Ice Cream Bowls (Sweet)
  (
    (select id from public.menu_categories where slug = 'ice-cream-bowls'),
    'chocolate-brownie-bowl',
    'Chocolate Brownie Bowl',
    'Warm brownie, vanilla & chocolate scoops, fudge drizzle',
    149.00, 4.9, 'BESTSELLER', 'red',
    'assets/images/hero_brownie_bowl.jpg',
    true, true, false, false, 1
  ),
  (
    (select id from public.menu_categories where slug = 'ice-cream-bowls'),
    'cookie-crumble',
    'Cookie Crumble',
    'Cookies, cream scoops & crunchy crumble magic',
    129.00, 4.8, 'MUST TRY', 'gold',
    'assets/images/menu_cookie_crumble.jpg',
    false, true, false, false, 2
  ),
  (
    (select id from public.menu_categories where slug = 'ice-cream-bowls'),
    'strawberry-bliss',
    'Strawberry Bliss',
    'Fresh strawberry scoops, berry sauce & soft crunch',
    139.00, 4.7, null, null,
    'assets/images/menu_strawberry_bliss.jpg',
    false, true, false, false, 3
  ),
  (
    (select id from public.menu_categories where slug = 'ice-cream-bowls'),
    'mango-tango',
    'Mango Tango',
    'Alphonso mango scoops, juicy cubes & creamy drizzle',
    139.00, 4.8, 'NEW', 'pink',
    'assets/images/menu_mango_tango.jpg',
    false, true, false, false, 4
  ),
  -- Sundaes
  (
    (select id from public.menu_categories where slug = 'sundaes'),
    'hot-fudge-sundae',
    'Hot Fudge Sundae',
    'Double vanilla bean scoops drowned in warm dark fudge & nuts',
    159.00, 4.9, 'BESTSELLER', 'red',
    'assets/images/hero_brownie_bowl.jpg',
    false, true, false, false, 5
  ),
  (
    (select id from public.menu_categories where slug = 'sundaes'),
    'berry-swirl-sundae',
    'Berry Swirl Sundae',
    'Strawberry & vanilla scoops layered with compote & sprinkles',
    149.00, 4.8, 'NEW', 'pink',
    'assets/images/menu_strawberry_bliss.jpg',
    false, true, false, false, 6
  ),
  -- Shakes
  (
    (select id from public.menu_categories where slug = 'shakes'),
    'belgian-choco-shake',
    'Belgian Choco Shake',
    'Thick creamy chocolate milkshake topped with whipped cream & chips',
    139.00, 4.9, 'MUST TRY', 'gold',
    'assets/images/menu_combo_shake.jpg',
    false, true, false, false, 7
  ),
  (
    (select id from public.menu_categories where slug = 'shakes'),
    'oreo-cookie-shake',
    'Oreo Cookie Shake',
    'Blended Oreo cookies, vanilla gelato & dark fudge swirl',
    149.00, 4.8, 'BESTSELLER', 'red',
    'assets/images/menu_cookie_crumble.jpg',
    false, true, false, false, 8
  ),
  -- Brownies
  (
    (select id from public.menu_categories where slug = 'brownies'),
    'sizzling-fudge-brownie',
    'Sizzling Fudge Brownie',
    'Warm gooey walnut brownie crowned with chilled vanilla scoop',
    159.00, 4.9, 'BESTSELLER', 'red',
    'assets/images/hero_brownie_bowl.jpg',
    false, true, false, false, 9
  ),
  -- Savoury Treats
  (
    (select id from public.menu_categories where slug = 'burgers'),
    'chicken-burger',
    'Chicken Burger',
    'Crispy chicken, cheesy sauce, fresh lettuce & soft bun',
    149.00, 4.8, 'BESTSELLER', 'red',
    'assets/images/menu_chicken_burger.jpg',
    true, true, true, false, 10
  ),
  (
    (select id from public.menu_categories where slug = 'burgers'),
    'veg-burger',
    'Veg Burger',
    'Crunchy veg patty, cheese, tangy mayo & fresh veggies',
    99.00, 4.6, null, null,
    'assets/images/menu_veg_burger.jpg',
    false, true, true, false, 11
  ),
  (
    (select id from public.menu_categories where slug = 'sandwiches'),
    'grilled-chicken-sandwich',
    'Grilled Chicken Sandwich',
    'Grilled chicken, cheese, herbs & creamy mayo, toasted golden',
    129.00, 4.7, 'MUST TRY', 'gold',
    'assets/images/menu_grilled_sandwich.jpg',
    true, true, true, false, 12
  ),
  (
    (select id from public.menu_categories where slug = 'sandwiches'),
    'veg-club-sandwich',
    'Veg Club Sandwich',
    'Triple-layered veggies, cheese & mint mayo, served fresh',
    99.00, 4.6, null, null,
    'assets/images/menu_veg_club_sandwich.jpg',
    false, true, true, false, 13
  ),
  (
    (select id from public.menu_categories where slug = 'french-fries'),
    'peri-peri-french-fries',
    'Peri Peri French Fries',
    'Crispy fries tossed in spicy peri peri masala',
    99.00, 4.8, 'SPICY FAVOURITE', 'red',
    'assets/images/menu_peri_peri_fries.jpg',
    true, true, true, true, 14
  ),
  (
    (select id from public.menu_categories where slug = 'french-fries'),
    'cheesy-french-fries',
    'Cheesy French Fries',
    'Golden fries loaded with creamy cheese sauce & herbs',
    119.00, 4.8, null, null,
    'assets/images/menu_cheesy_fries.jpg',
    false, true, true, false, 15
  );

-- 6. Combos
insert into public.combos (
  slug, eyebrow, title, description, price, cta_label, rating_text, rating_subtext, image_url, display_order
) values
  (
    'tiny-treats-combo',
    'Can''t Decide?',
    'Try Our Tiny Treats Combo! ♡',
    'Any 2 bowls + 1 shake = ₹249 only!',
    249.00,
    'Explore Combos',
    '4.9',
    'Loved by Vijayawada',
    'assets/images/menu_combo_shake.jpg',
    1
  ),
  (
    'date-night-duo',
    'Sweet Duo',
    'Cozy Date Night Combo ♡',
    '2 Chocolate Brownie Bowls + 1 Cheesy Fries = ₹349 only!',
    349.00,
    'Add Combo',
    '4.9',
    'Couple Favourite',
    'assets/images/hero_brownie_bowl.jpg',
    2
  ),
  (
    'game-night-squad',
    'Squad Pack',
    'Board Game Squad Combo ♡',
    '2 Burgers + 2 Ice Cream Bowls + Peri Peri Fries = ₹499 only!',
    499.00,
    'Add Combo',
    '4.8',
    'Best for 3-4 Friends',
    'assets/images/menu_chicken_burger.jpg',
    3
  );

-- 7. Play. Eat. Repeat. Showcase (Home bottom section)
insert into public.play_showcase (item_type, title, subtitle, icon_key, image_url, display_order) values
  ('badge', 'Board Games', null, 'games', null, 1),
  ('badge', 'Cozy Corners', null, 'heart', null, 2),
  ('badge', 'Sweet Treats', null, 'ice_cream', null, 3),
  ('photo', 'Blue Connect Four', 'Play while you slurp!', 'games', 'assets/images/cafe_connect_four.jpg', 4),
  ('photo', 'Tiny Treats Cozy Corner', null, null, 'assets/images/cafe_interior_main.jpg', 5),
  ('photo', 'Adulting Happens Ice Cream Helps', null, null, 'assets/images/cafe_red_wall.jpg', 6),
  ('photo', 'Scoops & Games Table', null, null, 'assets/images/cafe_connect_four.jpg', 7),
  ('photo', 'Warm Cafe Counter', null, null, 'assets/images/cafe_counter_wide.jpg', 8);

-- 8. About Story, Values & Stats
insert into public.about_story (
  eyebrow, title_prefix, title_accent, paragraph_1, paragraph_2,
  bullets, signature, badge_text, primary_image_url, secondary_image_url
) values (
  'OUR STORY',
  'From a Tiny Idea to Your',
  'Happy Place ♡',
  'It all began with one simple craving — a place in Vijayawada where anyone could pause, smile and enjoy a scoop of happiness.',
  'What started as a tiny counter with big dreams is now your favourite hidden spot to relax, celebrate and play.',
  '[
    {"icon": "heart", "text": "Fresh scoops made daily with love"},
    {"icon": "people", "text": "A space for friends, family & little celebrations"},
    {"icon": "games", "text": "Games, cozy seating & good vibes always"}
  ]'::jsonb,
  '— Team Tiny Treats ♡',
  'Served with Love, Daily! ♡',
  'assets/images/hero_brownie_bowl.jpg',
  'assets/images/cafe_friends_games.jpg'
);

insert into public.about_values (icon_key, title, description, tags, display_order) values
  (
    'sofa',
    'Cozy Corner',
    'Soft seating, warm lights & Instagrammable nooks made for long chats and sweet breaks.',
    'Sit • Relax • Snap',
    1
  ),
  (
    'games',
    'Play Games',
    'Board games, Connect Four & more — because ice cream tastes better with a little fun!',
    'Play • Laugh • Repeat',
    2
  ),
  (
    'ice_cream',
    'Fresh Treats',
    'Small-batch scoops, warm brownies, shakes & sundaes — made fresh every single day.',
    'Scoops • Shakes • Sundaes',
    3
  );

insert into public.cafe_stats (icon_key, accent_color, value_text, label_text, display_order) values
  ('ice_cream', '#F28B82', '10K+', 'Happy Scoops Served', 1),
  ('heart', '#E53945', '4.9★', 'Loved by Vijayawada', 2),
  ('games', '#5B9BD5', '15+', 'Games to Play & Enjoy', 3),
  ('location', '#E86A7A', '100%', 'Cozy & Instagrammable Vibes', 4);

-- 9. Gallery Photos
insert into public.gallery_photos (
  category, caption, icon_key, image_url, inset_image_url, is_featured_large, is_instagram, base_likes, display_order
) values
  (
    'Cafe',
    'Our Instagrammable Red Wall',
    'camera',
    'assets/images/cafe_interior_main.jpg',
    'assets/images/cafe_red_wall.jpg',
    true, false, 184, 1
  ),
  (
    'Ice Cream',
    'Ice Cream Bowls You''ll Love',
    'ice_cream',
    'assets/images/hero_brownie_bowl.jpg',
    null,
    false, true, 142, 2
  ),
  (
    'Friends',
    'Friends & Sweet Moments',
    'smile',
    'assets/images/cafe_friends_smiling.jpg',
    null,
    false, true, 129, 3
  ),
  (
    'Games',
    'Game Time at Tiny Treats',
    'games',
    'assets/images/cafe_connect_four.jpg',
    null,
    false, true, 116, 4
  ),
  (
    'Ice Cream',
    'Scoops, Shakes & Sundaes',
    'sundae',
    'assets/images/menu_cookie_crumble.jpg',
    null,
    false, true, 138, 5
  ),
  (
    'Cafe',
    'Fresh Scoops, Warm Vibes',
    'store',
    'assets/images/cafe_counter_wide.jpg',
    null,
    false, true, 108, 6
  ),
  (
    'Friends',
    'Play. Eat. Repeat.',
    'games',
    'assets/images/cafe_friends_games.jpg',
    null,
    false, false, 151, 7
  ),
  (
    'Cafe',
    'Adulting Happens. Ice Cream Helps.',
    'heart',
    'assets/images/cafe_red_wall.jpg',
    null,
    false, true, 165, 8
  );

-- 10. Contact Cards (Visit Us 4 bottom cards)
insert into public.contact_cards (
  icon_key, title, line_1, line_2, status_badge, action_label, action_type, action_value, display_order
) values
  (
    'location',
    'Visit Us',
    'High School Rd, Auto Nagar,',
    'Vijayawada, Andhra Pradesh 520007',
    null,
    'Get Directions',
    'maps',
    'https://www.google.com/maps/search/?api=1&query=16.499246,80.669801',
    1
  ),
  (
    'clock',
    'Opening Hours',
    'Open Daily',
    '11:00 AM – 10:00 PM',
    'Open Now',
    null,
    'status',
    null,
    2
  ),
  (
    'phone',
    'Call / WhatsApp',
    '+91 63056 17779',
    null,
    null,
    'Chat Now',
    'whatsapp',
    'https://wa.me/916305617779',
    3
  ),
  (
    'instagram',
    'Follow Us',
    '@tinytreats.vijayawada',
    'Tag us to get featured! ♡',
    null,
    null,
    'socials',
    'https://instagram.com/tiny_treats.vij',
    4
  );

commit;
