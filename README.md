# Diavwan Picnic

Website for the Diavwan Picnic, 25th and 26th December 2026, Obi-Ayagha Town.

- Arrival day (25th): meet at Dr Onaks House
- Picnic day (26th): games and events
- Register page: guests add their name and pick GC (Grand Child) or GGC (Great Grand Child)

Single static page: open `index.html` in a browser.

## Shared sign-up list (Supabase)

Names are stored in a Supabase table so every visitor sees the same GC and GGC lists.

1. Create a free project at https://supabase.com.
2. In the project, open **SQL Editor**, paste the contents of `supabase-setup.sql`, and run it.
3. Open **Project Settings -> API** and copy the **Project URL** and the **publishable key** (or the legacy `anon` key).
4. Put them in `index.html`:

   ```js
   const SUPABASE_URL = "https://YOUR-PROJECT.supabase.co";
   const SUPABASE_KEY = "YOUR-PUBLIC-KEY";
   ```
5. Commit and push. Vercel redeploys automatically.

The public key is meant to be visible in a website. Row Level Security (set up by the SQL file) lets the public read the list and add names only: nobody can edit or delete entries from the site. To remove a name, open **Table Editor -> registrations** in Supabase and delete the row.

While the two values above are empty, the page falls back to saving names in each visitor's own browser only.

## Admin panel and sponsors

The site has three extra pages: `#sponsor` (sponsor pledges), `#admin` (admin panel, link in the footer).

1. **Authentication -> Sign In / Providers**: turn off *Allow new users to sign up*.
2. **Authentication -> Users -> Add user -> Create new user** (your admin email + a strong password, tick *Auto Confirm User*). Create only your own user: everyone who exists when the SQL runs becomes an admin.
3. Open `supabase-admin-setup.sql` (nothing to edit) and run it in the SQL Editor.
4. Open `/#admin` on the site and sign in.

The admin panel manages registrations (category, team, games, check-in, private notes, delete, CSV export), shows who is assigned to each game and team, and lists sponsor pledges (mark received, delete, CSV export). Only the user listed in the `admins` table can read or change that data; the public can only add names and sponsor pledges.
