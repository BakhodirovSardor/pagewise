-- Run ONCE in Supabase > SQL Editor, AFTER schema.sql. Safe to run again. Keeps your data.
-- Adds: accounts on reviews, admin panel permissions, and fixes rating/read permissions.
alter table reviews add column if not exists user_id uuid references auth.users on delete set null;
create table if not exists admins (user_id uuid primary key references auth.users on delete cascade);
alter table admins enable row level security;

create or replace function is_admin() returns boolean language sql stable security definer set search_path = public
as $$ select exists (select 1 from admins where user_id = auth.uid()) $$;

-- Everyone (logged in or not) can read
drop policy if exists "read genres" on genres;       create policy "read genres" on genres for select to anon, authenticated using (true);
drop policy if exists "read books" on books;         create policy "read books" on books for select to anon, authenticated using (true);
drop policy if exists "read book_genres" on book_genres; create policy "read book_genres" on book_genres for select to anon, authenticated using (true);
drop policy if exists "read reviews" on reviews;     create policy "read reviews" on reviews for select to anon, authenticated using (true);
-- Ratings: anyone can add one; logged-in users can delete their own
drop policy if exists "add reviews" on reviews;
create policy "add reviews" on reviews for insert to anon, authenticated with check (user_id is null or user_id = auth.uid());
drop policy if exists "delete own reviews" on reviews;
create policy "delete own reviews" on reviews for delete to authenticated using (user_id = auth.uid() or is_admin());
drop policy if exists "add suggestions" on suggestions;
create policy "add suggestions" on suggestions for insert to anon, authenticated with check (true);
-- Admin only
drop policy if exists "admin suggestions" on suggestions; create policy "admin suggestions" on suggestions for select to authenticated using (is_admin());
drop policy if exists "admin delete suggestions" on suggestions; create policy "admin delete suggestions" on suggestions for delete to authenticated using (is_admin());
drop policy if exists "admin books" on books; create policy "admin books" on books for all to authenticated using (is_admin()) with check (is_admin());
drop policy if exists "admin genres" on genres; create policy "admin genres" on genres for insert to authenticated with check (is_admin());
drop policy if exists "admin book_genres" on book_genres; create policy "admin book_genres" on book_genres for all to authenticated using (is_admin()) with check (is_admin());
drop policy if exists "own admin row" on admins; create policy "own admin row" on admins for select to authenticated using (user_id = auth.uid());

grant select on genres, books, book_genres, reviews to anon, authenticated;
grant insert on reviews, suggestions to anon, authenticated;
grant delete on reviews to authenticated;
grant select, delete on suggestions to authenticated;
grant insert, update, delete on books, book_genres to authenticated;
grant insert on genres to authenticated;
grant select on admins to authenticated;
