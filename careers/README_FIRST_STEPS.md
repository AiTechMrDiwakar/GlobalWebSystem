# GWS Aavika Careers Portal — Starter v1

This is a static frontend starter designed to live inside the existing GWS GitHub Pages website at:

`/careers/`

## Included
- Careers landing page and opportunity cards
- Student email/password sign-up and login UI
- Supabase connection placeholder
- Initial database schema with Row Level Security
- Six starter internship listings

## Step 1 — Add files to your website repository
Copy the entire `careers` folder into the root of your existing GlobalWebSystem website repository. The final structure should look like:

```
GlobalWebSystem/
  index.html
  ...existing website files...
  careers/
    index.html
    styles.css
    config.js
    app.js
    supabase_setup.sql
    README_FIRST_STEPS.md
```

Do not replace or delete the existing website files.

## Step 2 — Create the Supabase project
1. Open https://supabase.com/dashboard
2. Create a new project named `GWS-Aavika-Careers`.
3. Save the database password securely.
4. Open Project Settings → API.
5. Copy the Project URL and the publishable key (or legacy anon key).

## Step 3 — Configure the portal
Open `careers/config.js` and replace:
- `PASTE_SUPABASE_PROJECT_URL_HERE`
- `PASTE_SUPABASE_PUBLISHABLE_OR_ANON_KEY_HERE`

Only use the publishable/anon key in browser code. NEVER put a `service_role` or secret key in `config.js`.

## Step 4 — Create the database
1. In Supabase, open SQL Editor → New query.
2. Paste the full contents of `careers/supabase_setup.sql`.
3. Run it.
4. In Authentication settings, configure email confirmation and allowed redirect URLs for your GitHub Pages domain.

## Step 5 — Create the founder/admin account
1. Open the deployed `/careers/` page.
2. Create an account using the founder's own email.
3. Confirm the email if email confirmation is enabled.
4. In Supabase SQL Editor run the final `update public.profiles...` statement from the SQL file, replacing the placeholder with the founder's verified email.
5. Keep admin account credentials private.

## Important limitations of this first build
- The public careers page and student registration/login are the first functional slice once Supabase is configured.
- Admin dashboard, candidate review screens, profile editor, application tracking UI, resume upload, tasks, attendance and certificate verification are later development steps.
- Admin role is set only by a trusted database administrator, not by public registration.
- Do not collect sensitive identity documents until a secure upload workflow and retention policy are implemented.
- Internship duration, stipend, working hours and eligibility must be stated accurately in each approved vacancy before publishing.

## Deployment
Commit/push the `careers` folder to the same branch and publishing source currently used by your GWS GitHub Pages website. GitHub Pages will publish the new path at:

`https://aitechmrdiwakar.github.io/GlobalWebSystem/careers/`

If the site uses a custom workflow, include the `careers/` folder in its deployment artifact.
