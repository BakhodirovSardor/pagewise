-- Run ONCE in Supabase > SQL Editor, AFTER schema.sql and upgrade.sql. Safe to run again. Keeps your data.
-- Adds the English-practice features: main characters, film adaptations, adjectives for characters,
-- "book vs film" opinions, English descriptions for every book and longer sample reviews.

alter table books add column if not exists characters jsonb not null default '[]';
alter table books add column if not exists film text;
alter table reviews add column if not exists character_adjectives text[] not null default '{}';
alter table reviews add column if not exists film_opinion text;
alter table reviews drop constraint if exists reviews_film_opinion_check;
alter table reviews add constraint reviews_film_opinion_check check (film_opinion in ('book','film','equal'));

-- English descriptions (the project is for an English class)
update books set description = v.d from (values
  ('Tarbiya (10-sinf darsligi)', 'The secrets of happiness and success: an Upbringing (Tarbiya) textbook for 10th-grade students in Uzbek secondary schools.'),
  ('Adabiyot (9-sinf darsligi, 2025)', 'The 2025 Literature textbook for 9th-grade students in Uzbek secondary schools.'),
  ('Adabiyot (9-sinf darsligi, 2019)', 'The 4th edition of the Literature textbook for 9th-grade students in Uzbek secondary schools.'),
  ('Adabiyot (8-sinf darsligi)', 'A Literature textbook for 8th-grade students in Uzbek secondary schools.'),
  ('Jahon tarixi (8-sinf darsligi)', 'World history from the 13th to the 15th century: a new textbook for 8th-grade students.'),
  ('Tabiiy fanlar (5-sinf, Qoraqalpoq tilida)', 'A natural sciences textbook in the Karakalpak language for 5th-grade students.'),
  ('Русский язык как иностранный (10 класс)', 'Russian as a foreign language: a textbook for 10th-grade students in schools that teach in Uzbek and other languages (level B1+).'),
  ('Русский язык как иностранный (9 класс, 2022)', 'Russian as a foreign language: a textbook for 9th-grade students in schools that teach in Uzbek and other languages (level B1.3).'),
  ('Русский язык (9 класс, 2019)', 'A Russian language textbook for 9th-grade students in schools that teach in Uzbek and other languages.'),
  ('Русский язык как иностранный (8 класс)', 'Russian as a foreign language: a textbook for 8th-grade students in schools that teach in Uzbek and other languages (level B1.2).'),
  ('Русский язык как иностранный (3 класс)', 'Russian as a foreign language: a textbook for 3rd-grade students in schools that teach in Uzbek and other languages (level A1.2).')
) as v(t, d) where books.title = v.t;

-- Main characters and film adaptations
update books set film = v.f, characters = v.c::jsonb from (values
  ('The Hobbit', 'The Hobbit film trilogy (2012–2014)', '[
    {"name":"Bilbo Baggins","about":"a quiet hobbit who loves his comfortable home"},
    {"name":"Gandalf","about":"a wise wizard who starts the adventure"},
    {"name":"Thorin Oakenshield","about":"the proud leader of the dwarves"},
    {"name":"Smaug","about":"a greedy dragon who guards the treasure"}]'),
  ('Dune', 'Dune: Part One (2021) and Dune: Part Two (2024)', '[
    {"name":"Paul Atreides","about":"a young nobleman with unusual powers"},
    {"name":"Lady Jessica","about":"Paul''s mother, a strong and careful teacher"},
    {"name":"Baron Harkonnen","about":"the cruel enemy of Paul''s family"},
    {"name":"Chani","about":"a Fremen girl who lives in the desert"}]'),
  ('Pride and Prejudice', 'Pride & Prejudice (2005)', '[
    {"name":"Elizabeth Bennet","about":"a clever young woman who speaks her mind"},
    {"name":"Mr Darcy","about":"a rich man who seems proud at first"},
    {"name":"Jane Bennet","about":"Elizabeth''s kind and gentle older sister"},
    {"name":"Mr Wickham","about":"a charming officer who hides the truth"}]')
) as v(t, f, c) where books.title = v.t;

-- Sample reviews: the original ones get longer, better-structured text, and new ones are added.
-- One single statement (no temporary table): the Supabase SQL Editor does not keep temporary tables
-- between statements. "upd" rewrites the reviews that already exist; the final insert adds the missing ones.
with s(title, n, r, body, a, ca, fo) as (values
  ('Ikigai','Mia',5,'Ikigai is about finding your reason to get up every morning. The authors visited Okinawa in Japan, where many people live past 100, and they describe their simple daily habits. I found the book calm and inspiring, and the short chapters make it easy to read. I would recommend it to anyone who feels stressed or lost. If you like books about happiness, you will love this one.','{inspiring,thoughtful,practical}','{}',null),
  ('Ikigai','Timur',4,'A short and thoughtful book about living a long and happy life. Some ideas, like eating until you are 80% full, are very practical. However, a few chapters repeat the same message, so the middle felt a little slow. Overall, it is a good choice for a quiet weekend.','{thoughtful,slow}','{}',null),
  ('Why We Sleep','Omar',5,'Matthew Walker explains why sleep is one of the most important things for our health. The book is full of surprising facts: for example, people who sleep less than six hours a night get ill more often. It is more scientific than most self-help books, but the language is still clear. After reading it, I go to bed earlier. I would recommend it to every student before exams!','{thoughtful,practical}','{}',null),
  ('Why We Sleep','Dilnoza',4,'A fascinating but long book. The first half about dreams and memory is gripping, but the chapters about medicine are slower and more difficult. Still, it changed my habits, so I think it is worth reading.','{gripping,slow}','{}',null),
  ('Atomic Habits','Lena',5,'Atomic Habits shows that small changes, repeated every day, lead to big results. James Clear gives clear and practical steps, such as making good habits easy and bad habits difficult. It is better organised than most self-help books, and every chapter ends with a short summary. Because of this book, I now read ten pages every day. If you want to change your routine, you should definitely read it.','{practical,inspiring}','{}',null),
  ('Atomic Habits','Bekzod',5,'Fast-paced and easy to understand. The examples from sport and business are interesting and memorable. I think it is the most useful book I have read this year.','{practical,fast-paced}','{}',null),
  ('The Hobbit','Sam',4,'The Hobbit is a fun and cosy adventure about Bilbo, a quiet hobbit who leaves his comfortable home to help a group of dwarves. At the start Bilbo is nervous, but he slowly becomes brave and clever. The riddle game with Gollum is my favourite part. However, the middle of the journey is a little slow. I would recommend it to younger readers and to anyone who likes fantasy.','{funny,slow}','{brave,clever}','book'),
  ('The Hobbit','Aziza',5,'A magical and gripping story. Tolkien describes the world so well that I could imagine every forest and mountain. Thorin is proud and sometimes selfish, which makes him an interesting character. The book is shorter and funnier than the films, and I enjoyed it more.','{gripping,funny}','{proud,selfish}','book'),
  ('The Hobbit','Jamshid',4,'I watched the films first. The films have more action, but the book has more humour and heart. Gandalf is wise and mysterious, and Bilbo is kinder than I expected. If you have only seen the films, you should give the book a try.','{funny,emotional}','{mysterious,kind}','equal'),
  ('Dune','Aida',4,'Dune is a huge and gripping story about Paul Atreides, a young nobleman whose family takes control of the desert planet Arrakis. The world is amazing: giant sandworms, political plots and a precious spice. Paul is clever and ambitious, but he also has doubts, which makes him realistic. The book is longer and more serious than I expected, so it is not for everyone.','{gripping,thoughtful}','{clever,ambitious}','equal'),
  ('Dune','Rustam',5,'One of the greatest science-fiction novels ever written. The new films look incredible, but the book explains what the characters think and feel much better. Baron Harkonnen is a truly cruel and selfish villain, and Chani is brave and loyal.','{gripping,emotional}','{selfish,loyal}','book'),
  ('Pride and Prejudice','Nina',5,'Pride and Prejudice is a witty story about Elizabeth Bennet and the proud Mr Darcy. At first they dislike each other, but slowly they learn that first impressions can be wrong. Elizabeth is clever and brave, and she is not afraid to say what she thinks. The dialogue is sharper than in many modern novels. If you enjoy romantic stories, you should read this classic.','{funny,emotional}','{clever,proud}','book'),
  ('Pride and Prejudice','Kamila',4,'The language is old-fashioned, so the first chapters were slow for me. Once I got used to it, though, I could not stop reading. Jane is the kindest character in the book. The 2005 film is beautiful, and I think it is easier to understand than the book.','{emotional,slow}','{kind,proud}','film'),
  ('Foundations of Computer Science (4th Edition)','Sardor',5,'An essential textbook for anyone who is starting computer science. It explains data representation, computer hardware, operating systems, networks and algorithms in clear, simple English. Every chapter has diagrams, key terms and practice questions, which makes it practical for self-study. Some chapters are quite dense, but they are well organised. I would recommend it to every student who wants to work in IT.','{thoughtful,practical}','{}',null)
),
upd as (
  update reviews set rating = s.r, body = s.body, adjectives = s.a::text[], character_adjectives = s.ca::text[], film_opinion = s.fo
  from books b, s
  where reviews.book_id = b.id and b.title = s.title and reviews.reviewer_name = s.n and reviews.user_id is null
  returning reviews.id
)
insert into reviews (book_id, reviewer_name, rating, body, adjectives, character_adjectives, film_opinion)
select b.id, s.n, s.r, s.body, s.a::text[], s.ca::text[], s.fo from books b join s on s.title = b.title
where not exists (select 1 from reviews x where x.book_id = b.id and x.reviewer_name = s.n and x.user_id is null);
