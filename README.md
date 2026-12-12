# Personal site — how to use it

This folder holds the source of the blog at **https://azdhan.is-cool.dev**.
Hugo (a program that turns Markdown files into web pages) builds it on the VPS.
nginx (the web server) serves the result.

## Where things live

| Thing | Place |
| --- | --- |
| Site source (this folder) | your computer and `/srv/blog` on the VPS |
| Built pages (live site) | `/var/www/azdhan.is-cool.dev` on the VPS |
| Server | `ubuntu@129.225.95.158` (SSH key: `~/.ssh/oracle-vps.key`) |
| Settings | `hugo.toml` |
| Posts | `content/blog/` |
| Homepage (the about page) | `content/_index.md` |
| Theme | hugo-bearblog, in `/srv/blog/themes/hugo-bearblog` |

## Add a post

1. Make a new file in `content/blog/`. Name it with dashes, no spaces.
   Example: `content/blog/reading-notes.md`
2. Start the file like this:

```
+++
title = "Reading notes"
date = "2026-12-09"
categories = ["thought notes"]
tags = ["reading"]
+++

Text of the post goes here. Use Markdown: `#` for a heading,
`**bold**`, `[link](https://example.com)`.
```

`categories` must be one of `personal essays`, `movie reviews` or
`thought notes` (the list lives in `hugo.toml` under `blogcategories`).
The header links each category to its page.

3. Do not set `draft = true`, or the post will not appear.
   Use `draft = true` when you want to keep a half-written post out of the site.
4. Save the file.

## Publish

Run this in the project folder (Git Bash):

```bash
bash deploy.sh
```

The script copies the source to the VPS and rebuilds the site there. It prints
the page count when it is done. Then open https://azdhan.is-cool.dev and hard
refresh the page (Ctrl+F5) to see the change.

You can also tell the agent "publish the site" and it runs the script for you.

## Edit a post that is already live

Open the file in `content/blog/`, change it, save it, then run `bash deploy.sh`.

## Delete a post

Remove its file from `content/blog/`, then run `bash deploy.sh`.

## Notes

- `hugo.toml` holds the title, the author name and the site address (`baseURL`).
  Change the address only if the domain changes.
- You cannot preview the site on this computer: Hugo runs on the VPS only.
  To check your work, publish it and open the live site.
- If the site shows an old page, the browser cache is the usual cause. Press
  Ctrl+F5.
