# Pocket Expense Tracker website

This is a dependency-free static landing page for Pocket Expense Tracker v2.0.0.

## Deploy

Publish the contents of this directory as the web root. The `download/` folder contains the release APK used by the Download APK button. If a CDN or host has a file-size limit, replace that local file with the same release asset at the same relative path or change the link in `index.html`.

The site does not require a build step. For local preview:

```powershell
python -m http.server 4173
```

Then open `http://127.0.0.1:4173/` from this directory.

Before publishing, replace the placeholder canonical domain in `robots.txt` and `sitemap.xml` with the real site URL. A separate support email is not configured in the application, so the privacy page links to the repository issue tracker.
