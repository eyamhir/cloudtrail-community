# Cloudtrail

Cloudtrail is an MIT-licensed job search workspace. It imports text-based PDF and DOCX CVs, compares saved skills to listings, and searches by any job title entered by the user.

## Public accounts

Set `PUBLIC_SIGNUP=true` to enable individual accounts and sign-up. Set `SECURE_SESSION_COOKIE=true` on an HTTPS deployment. Use a separate PostgreSQL database for the public edition. Each user has a private profile and tracker.

### Email sign-in and account security

Set `PUBLIC_APP_URL` to the public HTTPS origin, `AUTH_SECRET` to a stable random secret of at least 32 characters, `AUTH_RESEND_KEY` to a sending-only API key, and `AUTH_FROM_EMAIL` to an address on a verified sending domain. Set these in the hosting environment. For local HTTPS testing, use the origin that actually serves the UI. Keep the secret stable across restarts. It protects codes and authenticator keys.

The email settings activate verified email registration, password recovery and security emails. Existing username accounts use **Ancien compte avec nom d’utilisateur** once, then **Account settings → Vérifier mon email** to link their existing workspace. The database adds separate tables for email identities, temporary challenges, and attempt limits. User IDs, CVs, and saved applications stay attached to the same accounts. Legacy password hashes upgrade when checked successfully.

Verification codes expire after 10 minutes and reset links after 30 minutes. Both are consumed on successful use. Resetting the password closes every session and requires a second factor if enabled. In **Activer la 2FA**, enter the displayed key into a time-based authenticator and save the one-time backup codes when prompted.

Before enabling this on your public service, test an actual signup, reset email, and security alert with the configured sender. Delivery failures are logged without addresses, credentials, or codes. A user can request a fresh code if an email fails to arrive.

Users review the suggested job title and can add a location. Saving the CV automatically searches remote feeds, a limited public index of Tanitjobs and Welcome to the Jungle listings, and the member’s synced job alerts. No Brave key is required. Public mode excludes the operator’s mailbox and Brave credentials.

Starter modular monolith:
- React + TypeScript + Vite
- FastAPI + SQLAlchemy
- PostgreSQL
- Docker Compose
- Pytest API tests
- Explicit approval endpoint; no email or external form submission is implemented

## Run on Windows

Prerequisites: Docker Desktop for Windows, running with Linux containers.

1. Extract this folder and open PowerShell in it.
2. Create `.env` from the example:

   ```powershell
   Copy-Item .env.example .env
   ```

3. Edit `.env`: change `POSTGRES_PASSWORD`, and make the password in `DATABASE_URL` match it.
4. Start the stack:

   ```powershell
   docker compose up --build
   ```

5. Open:
   - Dashboard: http://localhost:5173
   - API docs: http://localhost:8000/docs
   - Health check: http://localhost:8000/health

Stop with Ctrl+C, then `docker compose down`.
To also delete the local database volume, use `docker compose down -v` (this permanently deletes its data).

## Tests

```powershell
docker compose run --rm api pytest
```

## Test the CV and matching flow

1. Choose **My CV**. Upload either CV, click **Read CV**, and check the skills. With an existing profile, choose **Edit profile** to skip the upload.
2. Confirm the job title, select up to five countries and optionally choose **Years of experience**. Click **Save profile & find jobs**. The search opens automatically. These preferences are part of your saved profile. Changes on **Find jobs** apply to the current search only.
3. Choose **Find jobs**, then **Try a sample match**. The app ranks a sample DevOps listing against the saved CV and highlights matching skills. This works without a mailbox or a search API key.
4. Choose **Search jobs** to refresh. Board links open the original searches. Indexed titles and locations are inferred from public posting URLs and may be incomplete. Only part of the Welcome to the Jungle index is checked. Verify eligibility, dates and employer details on the original site.
5. Use **Track job** on a listing or **My tracker → Add a job** to try tracking a posting. Reload the tab to confirm the saved job remains in the list.

## Find matching jobs

Choose **Prepare application** and paste missing job details. Cloudtrail looks for published recruiting addresses in the description and structured job details on supported public pages. Verify any suggested recipient. If there is no email, enter a verified address or use the original application form.

Open **Vérifier d’autres sources** to add an announcement screenshot or document, copy visible comments or profile text, or enter the official company site. Cloudtrail checks bounded public Contact and Careers pages on that HTTPS site where robots rules permit. It displays each distinct email with its sources and links. It does not construct addresses from names. The Docker images include English and French OCR for PNG and JPEG. PDF attachments need a text layer. When a board hides content or requires account access, open the page in your browser and paste the relevant text with its link.

Review the one-page CV selection, letter and message. The PDF layout uses embedded Latin fonts. The editor may omit items from long profiles to fit one page. Oversized edits must be shortened before export. Editable Word copies can paginate differently. **Download draft + 2 PDFs** produces an unsent .eml file containing your current edits. Open it in a compatible desktop client and use Edit as new if needed. Cloudtrail has no send action.

When Tanitjobs is unavailable, the app can use a dated public job URL index for up to seven days. The app retries the live index on each uncached search. To update the fallback before a release, run `python -c "from app.board_index import save_public_index; print(save_public_index())"` in the backend folder with the dependencies installed. It stores only the date and public vacancy paths.

### Optional Gmail sync for public accounts

1. Create job alerts on your boards, including LinkedIn and Indeed. In Gmail, apply the label **JobAlerts** to alert emails and set filters for future alerts.
2. In **Find jobs → Connect Gmail**, generate a private script, replace the default code in a private [Apps Script project](https://script.google.com/home/projects/create), save and run **install** once. Review the script and Google permissions before authorizing. GmailApp requests broad Gmail access. Never share this script or its embedded connection token. No Gmail password is entered into Cloudtrail.
3. Select **Check sync**, then save your CV or search again. Every 15 minutes the script checks up to 30 labeled threads from the past 14 days. It shares only recognizable job links and titles with Cloudtrail. Up to 150 links are stored per account, replaced on sync and removed on disconnect. Alerts reflect each board’s own location filters. Opaque tracking links may be unavailable.
4. Select **Create Gmail draft** after reviewing your application. The script checks every minute. A single pending draft is held in server memory for up to five minutes and removed when claimed. A restart or script failure can lose it. Check Gmail Drafts before retrying. This optional queue is intended for a single web worker. Google quotas and hosting limits apply.
5. Disconnect in Cloudtrail to invalidate the token. Delete the script and revoke permissions in Google to remove access. Run **refreshAlerts** for an immediate import or **stopSync** to stop the timer.

1. Open **My CV**, select either language version of your PDF, click **Read CV**, and save the reviewed profile.
2. Open **Find jobs**, choose a role and countries, and search. New profiles start with Tunisia, local and remote roles and any experience. **Worldwide** is optional. Use **Add country** for additional destinations. For remote roles, each selected country is a possible work base.
3. Open a listing on its source or use **Track job** to fill the existing opportunity form. Enter the employer if the source did not provide it, then add the opportunity.

Choose **0 years · First job** for a first job or enter the years you have. The app checks minimum requirements in the available text, using the lower bound of a range. For example, two years qualifies for a 2–4 year minimum. For 0–2 years, senior titles without a stated minimum are filtered out. To see only explicit requirements, turn off **Include jobs with no stated minimum**. Extraction is approximate, especially with title-only listings. The ranking rewards relevant titles, junior signals and shared skills. Internships are excluded. The score is a relative fit score.

Country coverage varies by source. Public posting URLs may identify only a city. For alerts with no identifiable country, use **Include email alerts with an unconfirmed country**. Check the original post for work authorization, location, and experience requirements.

Jobicy supplies recent remote listings through its [public API](https://jobicy.com/jobs-rss-feed). Remote eligibility is screened against the work base using the source’s location labels. Check the employer’s location requirements before applying.

### Private deployments with IMAP

1. Create email job alerts for your target roles and locations on [LinkedIn](https://www.linkedin.com/help/linkedin/answer/a511279/job-alerts-on-linkedin?lang=en), [Indeed](https://www.indeed.com/help/job-seekers/articles/204488890-starting-stopping-and-managing-job-alerts), [Tanitjobs](https://www.tanitjobs.com/aide-candidat/alertes-emploi), and [Welcome to the Jungle](https://help.welcometothejungle.com/en/how-to-optimize-your-job-search-by-activating-alerts). Send them to one mailbox.
2. Create a top-level mail folder or Gmail label called `JobAlerts`. Use email rules to put the four boards' job alerts there automatically. If using Gmail, keep the label visible in IMAP.
3. Add these settings to the project's `.env`. For Gmail, use a [Google app password](https://support.google.com/mail/answer/185833), which requires 2-Step Verification and may be unavailable for some accounts. For another provider, use its TLS IMAP hostname and supported app credential.

   ```dotenv
   JOB_ALERT_IMAP_HOST=imap.gmail.com
   JOB_ALERT_IMAP_USER=your_email_address
   JOB_ALERT_IMAP_PASSWORD=your_mail_app_password
   JOB_ALERT_IMAP_FOLDER=JobAlerts
   ```

4. Reload the API with `docker compose up -d --force-recreate api`, then click **Search jobs**. The app checks up to ten alerts per board from the last 14 days and ranks recognizable posting links and available snippets against the saved CV. The alert's location and work-mode settings determine which regions it covers. Some emails contain only a search link or use an opaque tracking URL. Those won't yield individual results.

The app opens the configured folder read-only and does not follow tracking links or save email bodies to the database. Keep the mail credential in `.env`. Search runs when requested in the dashboard.

As an alternative, set `BRAVE_SEARCH_API_KEY` in `.env` and leave `JOB_ALERT_IMAP_USER` empty to rank indexed postings via the [Brave Search API](https://api-dashboard.search.brave.com/documentation/quickstart). Each search can use up to four Brave requests. Indexed listings can be incomplete or expired.

The dashboard also supports manual opportunity entry and review approval.

The development API uses `create_all` to initialize tables. Add Alembic migrations before evolving the schema or deploying to production.

## Hosted deployment on Render

The root Dockerfile serves the frontend and API from one origin. The Render Blueprint uses a free web service and a free private PostgreSQL instance. Render allows one free database per workspace, and it expires after 30 days. [Render free plan limits](https://render.com/docs/free)

1. Connect a copy of this repository in [Render Blueprints](https://dashboard.render.com/blueprints). The root configuration is `render.yaml`.
2. The Blueprint enables public sign-up and HTTPS session cookies. Render supplies the HTTPS URL and PostgreSQL connection string.
3. Open the Render URL and create an account. Follow the test flow above. The hosted database starts empty. For a single-user deployment, disable public sign-up, configure the default `cloudtrail` login and a private password of at least 16 characters, and configure optional job sources in Render's Environment settings.

Do not commit `.env`, CVs, database copies, or mail credentials. The root `.dockerignore` excludes these from the production build context.

## Security

- `.env` is ignored by Git; only placeholders belong in `.env.example`.
- The AI key is not used in this milestone.
- No email sender or browser submission exists.
- Before production, add authentication, TLS, rate limiting, managed secrets, backups, and database migrations.
- Later, approval must be bound to immutable job, recipient and document versions, and invalidated if any of them change.
- Do not expose this development stack directly to the public internet.
