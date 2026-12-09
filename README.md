# Pagewise

A book-review website: browse and search books, read and write reviews, compare books or genres,
get recommendations, and open free textbook PDFs. Plain HTML/CSS/JavaScript, with Supabase as the database.

## Files
- `index.html` – the whole website
- `config.js` – your Supabase URL and publishable key
- `supabase/schema.sql` – tables, security rules and sample data
- `package.json` and `dev-server.js` – the `npm run dev` local server
- `vercel.json` – Vercel settings (no build step needed)

## 1. Set up Supabase
1. Create a project at supabase.com.
2. Open **SQL Editor → New query**, paste `supabase/schema.sql`, click **Run**.
   Then run **`supabase/upgrade.sql`** the same way. Without it, logged-in users cannot post reviews
   and the admin panel does not work (see "Accounts" below).
   Then run **`supabase/upgrade2.sql`**. It adds main characters, film adaptations, character adjectives,
   "book vs film" opinions, English descriptions and longer sample reviews.
   (To re-run schema.sql, delete the old tables first: Table Editor → each table → Delete.)
3. Click **Connect** and copy the **Project URL** and **Publishable key** (`sb_publishable_...`).
4. Paste both into `config.js`.

## Run locally
Install Node.js 18+ (nodejs.org), then in the project folder:
```bash
npm run dev
```
Open http://localhost:3000. The page reloads automatically when you save a file.
No `npm install` is needed. Without keys in `config.js` the site shows sample books ("demo mode").
To use another port: `PORT=4000 npm run dev` (Mac/Linux), `$env:PORT=4000; npm run dev` (Windows PowerShell)
or `set PORT=4000&& npm run dev` (Windows cmd).

## 2. Put it on GitHub
```bash
git init
git add .
git commit -m "Pagewise"
git branch -M main
git remote add origin https://github.com/YOUR-NAME/pagewise.git
git push -u origin main
```

## 3. Deploy on Vercel
1. vercel.com → **Add New → Project** → import the GitHub repo.
2. Framework Preset: **Other**. Leave Build Command and Output Directory empty.
3. Click **Deploy**. Every `git push` updates the site.

## Adding books and PDFs
Open Supabase → **Table Editor → books** → Insert row. Put a link in `pdf_url` (for example a Google Drive
"anyone with the link" URL) and the book gets a **Read / Download PDF** button. Link genres in `book_genres`.

## Safety notes
- Only the publishable key belongs in this repo. Never commit the secret / `service_role` key.
- Visitors can read data and add reviews or suggestions. Logged-in users can delete only their own reviews.
  Only admins can add or delete books and read or delete suggestions.

## Accounts, ratings and the admin panel
1. In Supabase SQL Editor, run `supabase/schema.sql` first (new project only), then **`supabase/upgrade.sql`** (always).
   This fixes rating permissions and adds accounts and admin permissions. It keeps your existing data.
2. Accounts use email + password. For easy testing: Authentication → Sign In / Providers → Email → turn off "Confirm email".
   Before launch, add your Vercel URL under Authentication → URL Configuration → Site URL.
3. **Make yourself admin:** sign up on the site, then run in the SQL Editor:
   `insert into admins (user_id) select id from auth.users where email = 'YOUR@EMAIL.COM';`
   Log in again and open **My list → Admin panel** to add and delete books and read suggestions.
4. Dark mode: the ◐ button in the header. Saved books: "Save for later" on any book (stored in the browser).

## Team names
Open `index.html`, find `const TEAM = [...]` near the top of the script and put your group's names there.
They appear in the footer and on the About page.

## English-practice features (Unit 2: Stories)
- **Book pages:** main characters, adjectives for characters, "Book vs. film", share buttons, and a review helper
  with sentence starters that counts words, adjectives, comparisons and if-sentences.
- **Compare:** comparative sentences ("more gripping than", "as highly as") and superlatives ("the funniest book").
- **For you:** recommendations as conditionals ("If you like…, you should read…", "If I were you, I would…"),
  remembered choices, and a button that uses your saved and highly rated books.
- **About:** the driving question, how the site works (frontend, backend, database, API) and the team.
