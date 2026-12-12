# Cloud account setup (optional)

The game is fully playable in **guest mode** without any backend. Guest progress is saved only
on the current device in `user://systems_under_siege_guest.json`.

Cloud accounts use Supabase Auth and Postgres over HTTPS through Godot's `HTTPRequest`.
The browser build only contains the project URL and the **public anon key**. There is no
service-role key, admin secret, private password or privileged function in the client.

## 1. Create the project

1. Create a free Supabase project at <https://supabase.com>.
2. Open **Project Settings → API**.
3. Copy the **Project URL** (it must start with `https://`).
4. Copy the **anon / public key**. This key is safe to ship in a browser game because
   row-level security decides what each signed-in user may read and write.

Do **not** copy the `service_role` key. It is never used by this project.

## 2. Create the tables and security rules

1. In Supabase, open **SQL Editor → New query**.
2. Paste the whole contents of `backend/supabase_schema.sql`.
3. Run it once. If you are applying this to an existing database later, use
   `backend/migrations/001_initial.sql` instead.
4. Confirm the query finished without errors. The script is idempotent: running it again
   replaces the policies and view rather than duplicating them.

The script creates:

- `profiles` — one private row per user, with display name, XP, level, score, the complete
  JSON save data, and the opt-in leaderboard flag.
- `assessment_history` — an append-only log of answers with question ID, topic, objective,
  correctness and number of attempts. Duplicate syncs are ignored.
- `public_leaderboard` — a view exposing only opted-in pseudonyms, scores and levels.

Row-level security means a signed-in user can only read and update their own profile and
only insert answers with their own user ID. No user can read another user's save data.
There is no chat table and no free-text field shared between players.

## 3. Enable email sign-in

1. Open **Authentication → Providers → Email**.
2. Leave email/password sign-in enabled.
3. Decide whether to require email confirmation:
   - For a classroom demo, you may disable confirmation so sign-up signs the player in.
   - For a public deployment, keep confirmation enabled. The game shows: “Account created.
     Check your email to confirm it, then sign in.”
4. Under **Authentication → URL Configuration**, add your final HTTPS game URL to the
   site URL / redirect list if you use email confirmation links.

Passwords are handled by Supabase Auth. The game never stores a password on disk and never
sends one anywhere except the Supabase token endpoint over HTTPS.

## 4. Configure the game client

Copy `data/supabase_config.example.json` to `data/supabase_config.json` and fill in the two
values:

```json
{
  "url": "https://YOUR-PROJECT.supabase.co",
  "anon_key": "YOUR-PUBLIC-ANON-KEY"
}
```

Open the game. The title screen and **Cloud Account** screen will say exactly what is missing
if the URL does not start with `https://` or the key is still a placeholder. Press
**Reload Configuration** after editing the file in an exported build you control.

In an exported web build the JSON file is inside the game pack, so changing it requires a
re-export. Keep the placeholder file in source control and put real values only in the build
you publish.

## 5. Verify the connection

1. Launch the game and open **Cloud Account**.
2. Create an account or sign in.
3. Play one console. The status line should say “Saving progress to the cloud...” followed by
   “Progress saved to the cloud.”
4. Sign out, sign back in, and confirm XP, badges and topic mastery return.
5. In Supabase, open **Table Editor → profiles** and check that only your own row exists.
6. To test security, create a second account and confirm neither account can see the other's
   row through the API.

If the connection fails, the game shows a plain-English message and keeps playing locally.
It never freezes while waiting for the network; requests have a 20-second timeout and run
asynchronously.

## 6. HTTPS and browser export

The browser build must be served over HTTPS for `HTTPRequest` to work. Local testing on
`http://localhost` is accepted by browsers. A remote `http://` site will be blocked by the
browser before Godot sees the response.

`export_presets.cfg` is already configured for Web with the GL Compatibility renderer.
See the project `README.md` for export steps.

## 7. Leaderboard privacy

The leaderboard is off by default. A signed-in player may opt in and choose a pseudonym.
The `leaderboard_name_safe` constraint rejects email-like names and real-looking names with
dots. Only the pseudonym, score and level are visible in `public_leaderboard`; no display name
from the profile, email address, save data or answer history is exposed. Players can opt out
at any time from the Cloud Account screen.

## 8. What is still required from you

- A Supabase project URL.
- A public anon key.
- The SQL script executed once.
- Email provider settings for your deployment.
- HTTPS hosting for the exported Web build.

Nothing else is needed. Guest mode requires none of these steps.
