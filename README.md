# Stream clipper

Paste the link to a finished YouTube stream. The app downloads it, finds the loudest and busiest
moments, cuts them into vertical 1080x1920 clips, and (optionally) uploads them to your channel.
It runs on a server, so nothing needs to be installed on your own computer.

How moments are picked: loudness spikes (compared with the last minute, so a naturally loud
streamer does not dominate) plus how much the picture changes. Chat activity is not used, so it
works for streams with few viewers. It is a heuristic: review the clips before you post them.

## Deploy

Any host that can run a Dockerfile works (Railway, Render, Fly.io, a VPS).

1. Put this folder in a GitHub repo and create a new service from it.
2. Set the environment variables below.
3. Optional: attach a volume at `/data` so finished clips survive redeploys.
4. Open the service URL. The browser asks for a password: use `APP_PASSWORD` (any username).

| Variable | Needed | What it is |
|---|---|---|
| `APP_PASSWORD` | yes | Password for the whole app. Without it the app refuses requests. |
| `PUBLIC_URL` | for upload | The app's public address, e.g. `https://clipper.up.railway.app` |
| `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET` | for upload | From the Google setup below |
| `YT_REFRESH_TOKEN` | after first sign-in | Shown once after you connect YouTube; keeps the connection across redeploys |
| `YT_COOKIES` | usually | Contents of a Netscape-format `cookies.txt` (see "Downloads" below) |
| `MAX_SOURCE_MINUTES` | no | Longest stream accepted (default 360) |
| `USE_VISUAL` | no | Set to `0` to skip the on-screen-action pass and analyse faster (loudness only) |
| `YT_CATEGORY_ID` | no | Category for uploads (default 20, Gaming) |

## Google setup (for uploading)

1. In Google Cloud Console, create a project and enable **YouTube Data API v3**.
2. OAuth consent screen: choose External, add the scope `.../auth/youtube.upload`, add yourself as a test user,
   then **publish the app** (In production). If it stays in Testing, Google expires the sign-in after 7 days.
   You will see an "unverified app" warning when you sign in; that is expected for a personal app.
3. Credentials: create an **OAuth client ID** of type Web application, with the authorized redirect URI
   `https://YOUR-URL/auth/callback`.
4. Set `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET` and `PUBLIC_URL`, then redeploy.
5. In the app, click **Connect YouTube**, sign in, and copy the token it shows into `YT_REFRESH_TOKEN`.

## Things to know

- **Uploads start as private.** YouTube locks videos uploaded through the API to private for API projects that
  have not passed its compliance audit. Publish them from YouTube Studio, or apply for the audit.
- **Downloads.** YouTube often blocks downloads from hosting-company IP addresses ("Sign in to confirm you're
  not a bot"). Export cookies from a logged-in browser (a "cookies.txt" extension) and paste the whole file into
  `YT_COOKIES`. Streams that are public or unlisted can use a spare Google account rather than your main one,
  because using account cookies with downloaders carries some risk of the account being flagged.
- **Only finished streams.** A stream that is still live is rejected; run it after the stream ends.
- **yt-dlp updates itself** every time the container starts, because YouTube changes often. The image also
  includes Deno, which yt-dlp now needs for YouTube.
- Clips and job history are deleted after 7 days. The full downloaded recording is deleted as soon as the clips are cut.
