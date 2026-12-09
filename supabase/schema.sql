-- Pagewise: run this whole script once in Supabase > SQL Editor > New query
create table genres (id bigint generated always as identity primary key, name text unique not null);
create table books (
  id bigint generated always as identity primary key,
  title text not null, author text not null, description text,
  cover_url text, pdf_url text, year int, color text default '#cfe9e5');
create table book_genres (
  book_id bigint references books on delete cascade,
  genre_id bigint references genres on delete cascade,
  primary key (book_id, genre_id));
create table reviews (
  id bigint generated always as identity primary key,
  book_id bigint not null references books on delete cascade,
  reviewer_name text not null check (char_length(reviewer_name) between 1 and 40),
  rating int not null check (rating between 1 and 5),
  body text not null check (char_length(body) between 1 and 1000),
  adjectives text[] not null default '{}',
  created_at timestamptz not null default now());
create table suggestions (
  id bigint generated always as identity primary key,
  title text not null check (char_length(title) between 1 and 150),
  author text check (char_length(author) <= 150),
  note text check (char_length(note) <= 500),
  created_at timestamptz not null default now());

-- Row Level Security: visitors can read, and can only ADD reviews/suggestions
alter table genres enable row level security;
alter table books enable row level security;
alter table book_genres enable row level security;
alter table reviews enable row level security;
alter table suggestions enable row level security;

create policy "read genres" on genres for select to anon using (true);
create policy "read books" on books for select to anon using (true);
create policy "read book_genres" on book_genres for select to anon using (true);
create policy "read reviews" on reviews for select to anon using (true);
create policy "add reviews" on reviews for insert to anon with check (true);
create policy "add suggestions" on suggestions for insert to anon with check (true);

grant select on genres, books, book_genres, reviews to anon;
grant insert on reviews, suggestions to anon;

-- Genres
insert into genres (name) values
  ('Self-development'),
  ('Science'),
  ('Fantasy'),
  ('Sci-fi'),
  ('Classic'),
  ('Computer Science'),
  ('Textbooks');

-- Books with covers and Drive PDF links
insert into books (title, author, year, color, cover_url, pdf_url, description) values
(
  'Ikigai',
  'Héctor García & Francesc Miralles',
  2016,
  '#f3d9d6',
  'https://covers.openlibrary.org/b/isbn/9780143130727-L.jpg',
  null,
  'Explains how a sense of purpose, healthy eating and small daily joys can help you live longer and happier.'
),
(
  'Why We Sleep',
  'Matthew Walker',
  2017,
  '#c9d3f5',
  'https://covers.openlibrary.org/b/isbn/9781501144318-L.jpg',
  null,
  'A sleep scientist explains how good sleep makes us healthier, safer, smarter and more productive.'
),
(
  'Atomic Habits',
  'James Clear',
  2018,
  '#f6c177',
  'https://covers.openlibrary.org/b/isbn/9780735211292-L.jpg',
  null,
  'A practical guide to building good habits and breaking bad ones through tiny daily changes.'
),
(
  'The Hobbit',
  'J.R.R. Tolkien',
  1937,
  '#a9c8a0',
  'https://covers.openlibrary.org/b/isbn/9780547928227-L.jpg',
  null,
  'A quiet hobbit joins a band of dwarves on a dangerous journey to win back their treasure from a dragon.'
),
(
  'Dune',
  'Frank Herbert',
  1965,
  '#e3b27a',
  'https://covers.openlibrary.org/b/isbn/9780441172719-L.jpg',
  null,
  'A young nobleman''s family takes control of a desert planet, the only source of the most valuable substance in the universe.'
),
(
  'Pride and Prejudice',
  'Jane Austen',
  1813,
  '#e8c1d4',
  'https://covers.openlibrary.org/b/isbn/9780141439518-L.jpg',
  'https://www.gutenberg.org/ebooks/1342.html.images',
  'Elizabeth Bennet learns that first impressions can be wrong, in a witty story about love, money and manners.'
),
(
  'Foundations of Computer Science (4th Edition)',
  'Behrouz Forouzan',
  2018,
  '#c5d9e8',
  'https://covers.openlibrary.org/b/isbn/9781473751040-L.jpg',
  'https://drive.google.com/file/d/1qx--17mQzYWXPvlKZyYd-ByV7AT7Y9Kk/view?usp=drivesdk',
  'Comprehensive introduction to computer science fundamentals, data representation, hardware, operating systems, networks, and algorithms.'
),
(
  'Tarbiya (10-sinf darsligi)',
  'N. Ismatova, Z. Zamonov et al.',
  2021,
  '#f3e5ab',
  'https://drive.google.com/thumbnail?id=11hE06cRvylbrSXucLKzbh-I5AKaIRfKX&sz=w600',
  'https://drive.google.com/file/d/11hE06cRvylbrSXucLKzbh-I5AKaIRfKX/view?usp=drivesdk',
  'Baxt va muvaffaqiyat sirlari — 10-sinf o''quvchilari uchun umumiy o''rta ta''lim maktablari darsligi.'
),
(
  'Adabiyot (9-sinf darsligi, 2025)',
  'Respublika ta''lim markazi',
  2025,
  '#d8e2dc',
  'https://drive.google.com/thumbnail?id=1ca-EvPWzLGRKkd6w78d4gpjJV-RBe_R_&sz=w600',
  'https://drive.google.com/file/d/1ca-EvPWzLGRKkd6w78d4gpjJV-RBe_R_/view?usp=drivesdk',
  'Umumiy o''rta ta''lim maktablarining 9-sinfi uchun Adabiyot fanidan 2025-yilgi darslik.'
),
(
  'Adabiyot (9-sinf darsligi, 2019)',
  'Q. Yo''ldoshev, V. Qodirov, J. Yo''ldoshbekov',
  2019,
  '#e2ece9',
  'https://drive.google.com/thumbnail?id=1h8t1ktLF_Xk_vC1lcg99NOW7vQcmJNuY&sz=w600',
  'https://drive.google.com/file/d/1h8t1ktLF_Xk_vC1lcg99NOW7vQcmJNuY/view?usp=drivesdk',
  'Umumiy o''rta ta''lim maktablarining 9-sinfi uchun Adabiyot fanidan 4-nashr darslik.'
),
(
  'Adabiyot (8-sinf darsligi)',
  'Respublika ta''lim markazi',
  2022,
  '#dfe7fd',
  'https://drive.google.com/thumbnail?id=1KsvinRSoSdfAeMWs60wraeGCowlyR1wp&sz=w600',
  'https://drive.google.com/file/d/1KsvinRSoSdfAeMWs60wraeGCowlyR1wp/view?usp=drivesdk',
  'Umumiy o''rta ta''lim maktablarining 8-sinfi uchun Adabiyot darsligi.'
),
(
  'Jahon tarixi (8-sinf darsligi)',
  'Maktabgacha va maktab ta''limi vazirligi',
  2024,
  '#fde4cf',
  'https://drive.google.com/thumbnail?id=1Elb95vbEWcmhaaRNb0q0MN11jXjP1LLp&sz=w600',
  'https://drive.google.com/file/d/1Elb95vbEWcmhaaRNb0q0MN11jXjP1LLp/view?usp=drivesdk',
  'XIII–XV asrlar jahon tarixi — 8-sinf uchun yangi nashr darslik.'
),
(
  'Tabiiy fanlar (5-sinf, Qoraqalpoq tilida)',
  'Respublika ta''lim markazi',
  2024,
  '#cdeac0',
  'https://drive.google.com/thumbnail?id=1a0RGeK1O5BsmIL95VchKYtROiUvwV_5Q&sz=w600',
  'https://drive.google.com/file/d/1a0RGeK1O5BsmIL95VchKYtROiUvwV_5Q/view?usp=drivesdk',
  '5-sinf o''quvchilari uchun Qoraqalpoq tilidagi tabiiy fanlar darsligi.'
),
(
  'Русский язык как иностранный (10 класс)',
  'М. Н. Коношонок и др.',
  2022,
  '#ffd6a5',
  'https://drive.google.com/thumbnail?id=1_r9zLB8EP5DmqlbCkXPNxUQ-CdTWD6wy&sz=w600',
  'https://drive.google.com/file/d/1_r9zLB8EP5DmqlbCkXPNxUQ-CdTWD6wy/view?usp=drivesdk',
  'Учебник для 10 класса школ среднего общего образования с узбекским и другими языками обучения (уровень В1+).'
),
(
  'Русский язык как иностранный (9 класс, 2022)',
  'О. Я. Веч, М. Ю. Иванцова, Н. Т. Юлдашева',
  2022,
  '#fdffb6',
  'https://drive.google.com/thumbnail?id=1UoGk4eTBCXWOBLwx4Ht8hRXWb3bhYHVA&sz=w600',
  'https://drive.google.com/file/d/1UoGk4eTBCXWOBLwx4Ht8hRXWb3bhYHVA/view?usp=drivesdk',
  'Учебник для 9 класса школ среднего общего образования с узбекским и другими языками обучения (уровень В1.3).'
),
(
  'Русский язык (9 класс, 2019)',
  'Р. М. Усманова, К. Н. Кадиров',
  2019,
  '#caffbf',
  'https://drive.google.com/thumbnail?id=1SxCwJ5hzAnmRz9Kj1fU0bHIcyFD95394&sz=w600',
  'https://drive.google.com/file/d/1SxCwJ5hzAnmRz9Kj1fU0bHIcyFD95394/view?usp=drivesdk',
  'Учебник для 9 класса школ общего среднего образования с узбекским и другими языками обучения.'
),
(
  'Русский язык как иностранный (8 класс)',
  'О. Я. Веч, Е. В. Ардатова, Н. Т. Юлдашева',
  2022,
  '#9bf6ff',
  'https://drive.google.com/thumbnail?id=1Hv-2Z3pJUoprn3fqA5v2CPfVW8irIDYU&sz=w600',
  'https://drive.google.com/file/d/1Hv-2Z3pJUoprn3fqA5v2CPfVW8irIDYU/view?usp=drivesdk',
  'Учебник для 8 класса школ среднего общего образования с узбекским и другими языками обучения (уровень В1.2).'
),
(
  'Русский язык как иностранный (3 класс)',
  'З. Х. Абдураимова и др.',
  2022,
  '#bdb2ff',
  'https://drive.google.com/thumbnail?id=1ssvJNt2YGm_3VbbKJV5y-4xW17Y0bsRv&sz=w600',
  'https://drive.google.com/file/d/1ssvJNt2YGm_3VbbKJV5y-4xW17Y0bsRv/view?usp=drivesdk',
  'Учебник для 3 класса школ среднего общего образования с узбекским и другими языками обучения (уровень А1.2).'
);

insert into book_genres select b.id, g.id from books b, genres g where (b.title, g.name) in (values
  ('Ikigai','Self-development'),
  ('Why We Sleep','Science'),
  ('Atomic Habits','Self-development'),
  ('The Hobbit','Fantasy'),
  ('Dune','Sci-fi'),
  ('Pride and Prejudice','Classic'),
  ('Foundations of Computer Science (4th Edition)','Computer Science'),
  ('Foundations of Computer Science (4th Edition)','Textbooks'),
  ('Tarbiya (10-sinf darsligi)','Textbooks'),
  ('Adabiyot (9-sinf darsligi, 2025)','Textbooks'),
  ('Adabiyot (9-sinf darsligi, 2019)','Textbooks'),
  ('Adabiyot (8-sinf darsligi)','Textbooks'),
  ('Jahon tarixi (8-sinf darsligi)','Textbooks'),
  ('Tabiiy fanlar (5-sinf, Qoraqalpoq tilida)','Textbooks'),
  ('Русский язык как иностранный (10 класс)','Textbooks'),
  ('Русский язык как иностранный (9 класс, 2022)','Textbooks'),
  ('Русский язык (9 класс, 2019)','Textbooks'),
  ('Русский язык как иностранный (8 класс)','Textbooks'),
  ('Русский язык как иностранный (3 класс)','Textbooks')
);

insert into reviews (book_id, reviewer_name, rating, body, adjectives)
select b.id, v.n, v.r, v.t, v.a from books b join (values
  ('Ikigai','Mia',5,'I liked this book a lot. It is calm and inspiring, and I want to try its ideas.','{inspiring,thoughtful}'::text[]),
  ('Why We Sleep','Omar',5,'Surprising and full of facts. I now go to bed earlier!','{thoughtful,practical}'::text[]),
  ('Atomic Habits','Lena',5,'Clear, practical and easy to read. Better than most self-help books.','{practical,inspiring}'::text[]),
  ('The Hobbit','Sam',4,'A fun and cosy adventure, but the middle is a little slow.','{funny,slow}'::text[]),
  ('Dune','Aida',4,'A huge and gripping world. It is longer and more serious than I expected.','{gripping,thoughtful}'::text[]),
  ('Pride and Prejudice','Nina',5,'Witty and romantic. The dialogue is sharper than in modern novels.','{funny,emotional}'::text[]),
  ('Foundations of Computer Science (4th Edition)','Sardor',5,'Essential CS textbook covering architecture, networking, and data representation clearly.','{thoughtful,practical}'::text[])
) as v(title,n,r,t,a) on v.title = b.title;
