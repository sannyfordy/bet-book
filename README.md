# Bet Book

A football betting tracker where each login keeps its own private book. Log bets by hand or from a bet slip
screenshot (read on your device, no AI service), settle them automatically from final scores,
track P&L, ROI and strike rate, and see a 7-day fixture look-ahead with model probabilities.

It is a single static page. It costs nothing to run:

- **Hosting:** GitHub Pages (or any static host).
- **Shared data and logins:** a free Supabase project.
- **Fixtures and results:** loaded in the browser from the free, keyless
  [open-matchday](https://github.com/oladeeayo/open-matchday) dataset (refreshed daily).
  Kick-off times are converted to UK time.
- **Slip reading:** [Tesseract.js](https://tesseract.projectnaptha.com/) OCR, running on the phone or computer.

## One-time setup

1. **Create the database.** Sign up at [supabase.com](https://supabase.com) (free), create a project
   (region: London), then open **SQL Editor > New query**, paste the contents of `setup.sql` and click **Run**.
2. **Lock sign-ups.** In **Authentication > Sign In / Providers**, turn off **Allow new users to sign up**.
3. **Create the two logins.** In **Authentication > Users > Add user > Create new user**, add your email
   and your mate's, each with a password, and tick **Auto Confirm User**.
4. **Connect the site.** In **Project Settings > API**, copy the **Project URL** and the **anon public** key
   into `config.js`. (The anon key is meant to be public: only the two accounts can read or write data.)
5. **Publish.** In this repository's **Settings > Pages**, set Source to **Deploy from a branch**, branch `main`,
   folder `/ (root)`. The site appears at `https://<your-github-name>.github.io/bet-book/` after a minute.
   GitHub Pages needs the repository to be public on a free plan; nothing secret is stored in it.

Optional: in Supabase **Authentication > URL Configuration**, set the Site URL to your Pages address so
"Forgot password" emails link back to the site.

## Files

- `index.html` – the whole app.
- `config.js` – your Supabase project URL and anon key.
- `setup.sql` – tables, access rules, live updates and slip storage.
