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
   (To re-run it, delete the old tables first: Table Editor → each table → Delete.)
3. Click **Connect** and copy the **Project URL** and **Publishable key** (`sb_publishable_...`).
4. Paste both into `config.js`.

## Run locally
Install Node.js 18+ (nodejs.org), then in the project folder:
```bash
npm run dev
```
Open http://localhost:3000. The page reloads automatically when you save a file.
No `npm install` is needed. Without keys in `config.js` the site shows sample books ("demo mode").
To use another port: `PORT=4000 npm run dev` (Mac/Linux) or `set PORT=4000 && npm run dev` (Windows).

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
- Visitors can read data and add reviews or suggestions. They cannot edit or delete anything.
"# pagewise" 
