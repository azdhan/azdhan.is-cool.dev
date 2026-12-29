# Personal site — how to use it

This folder holds the source of the blog at **https://azdhan.is-cool.dev**.
Hugo (a program that turns Markdown files into web pages) builds it on the VPS.
nginx (the web server) serves the result. The same folder is backed up at
**https://github.com/azdhan/azdhan.is-cool.dev**.

## Where things live

| Thing | Place |
| --- | --- |
| Site source (this folder) | your computer, GitHub, and `/srv/blog` on the VPS |
| Built pages (live site) | `/var/www/azdhan.is-cool.dev` on the VPS |
| Server | `ubuntu@129.225.95.158` (SSH key: `~/.ssh/oracle-vps.key`) |
| Settings | `hugo.toml` |
| Homepage (the about page) | `content/_index.md` |
| All posts page | `content/blog/_index.md` → `/blog/` |
| Essays | `content/essays/` |
| Reviews | `content/reviews/` |
| Thought notes | `content/thought-notes/` |
| Tech | `content/tech/` |
| New post template | `template.md` |
| Theme | hugo-bearblog, in `/srv/blog/themes/hugo-bearblog` |

## Folder structure

```
content/
├─ _index.md                         →  /
├─ blog/
│  └─ _index.md                      →  /blog/
├─ essays/
│  ├─ _index.md                      →  /essays/
│  └─ my-essay.md                    →  /essays/my-essay/
├─ reviews/
│  ├─ _index.md                      →  /reviews/
│  ├─ movie-reviews/
│  │  ├─ _index.md                   →  /reviews/movie-reviews/
│  │  ├─ ctrl.md                     →  /reviews/movie-reviews/ctrl/
│  │  └─ ...
│  ├─ series-reviews/
│  │  └─ _index.md                   →  /reviews/series-reviews/
│  ├─ short-film-reviews/
│  │  └─ _index.md                   →  /reviews/short-film-reviews/
│  └─ book-reviews/
│     └─ _index.md                   →  /reviews/book-reviews/
└─ thought-notes/
   ├─ _index.md                      →  /thought-notes/
   └─ my-note.md                     →  /thought-notes/my-note/
```

The folder is the category. The filename is the URL slug. A post lives in
exactly one folder, so it has exactly one category.

## Categories vs tags

- **Category** = the folder you put the file in. One per post.
- **Tag** = a line in the file's front matter. As many per post as you want.
- All tags are listed automatically at **https://azdhan.is-cool.dev/tags/**.
  Each tag also gets its own page, e.g. `/tags/film/`.
- Use lowercase, hyphenated tags: `film`, `telugu`, `sci-fi`, `privacy`, `ai`.
- Do not tag a post with its category (`movie reviews`). The folder already
  says that. Tags should cut across categories.

There is no tag folder and no tag file to maintain. Hugo builds every tag page
from the `tags = [...]` lines in the posts.

## Write a new post

1. Copy `template.md` into the right folder. Rename it with lowercase letters
   and hyphens, no spaces.
2. Fill in `title`, `date` and `tags`.
3. Write the post in Markdown below the `+++` block.
4. Set `draft = false` when it is ready. While it is `true`, it stays off the
   live site.
5. Publish (see below).

Where to put it:

| Kind of writing | Folder | Example |
| --- | --- | --- |
| Essay | `content/essays/` | `my-first-essay.md` |
| Tech post | `content/tech/` | `my-tech-post.md` |
| Movie review | `content/reviews/movie-reviews/` | `ctrl-2024.md` |
| Series review | `content/reviews/series-reviews/` | `the-bear.md` |
| Short film review | `content/reviews/short-film-reviews/` | `a-short-film.md` |
| Book review | `content/reviews/book-reviews/` | `the-book.md` |
| Thought note | `content/thought-notes/` | `on-attention.md` |

The complete front matter:

```toml
+++
title = "CTRL (2024)"
date = "2026-12-12"
tags = ["film", "hindi", "ai"]
draft = false
+++

Write the post here. Use Markdown: `#` for a heading, `**bold**`,
`[link](https://example.com)`, `> quote`, `- list item`. A URL alone on a
line becomes a player or a picture (see "Links, videos and pictures").
```

The title is what readers see. The filename is what appears in the URL. They do
not have to match, but keeping them close is easier to manage.

## Links, videos and pictures

Write normal Markdown. The site turns it into normal text, links, lists and
headings. You never see the symbols on the page.

Put a video, a post or a picture URL alone on its own line. The site shows the
player or the picture. This works for:

| Paste this | You get |
| --- | --- |
| a YouTube link (also `youtu.be` and Shorts) | the video player |
| a Spotify link (track, album, playlist, episode, show) | the Spotify player |
| an X or Twitter post link | the post |
| an Instagram post or reel link | the post |
| a Vimeo link | the video player |
| a SoundCloud link | the player |
| an image URL ending in `.jpg`, `.png`, `.gif`, `.webp` and so on | the picture |
| an `.mp4` or `.webm` URL | the video |

Example:

```markdown
https://www.youtube.com/watch?v=mQ6STloEhq8

https://images.pexels.com/photos/9017731/pexels-photo-9017731.jpeg
```

If you give the link your own words, it stays a normal link:

```markdown
[the trailer](https://www.youtube.com/watch?v=mQ6STloEhq8)
```

Two rules for clean pages:

- Leave one empty line after a list. Without it, the next line joins the last
  list item.
- Do not put backslashes before `[` `]` `*` or `_`. The site reads the symbols
  as they are.

## Publish

The one command, from this folder in Git Bash:

```bash
bash publish.sh "add: ctrl review"
```

It commits everything, pushes to GitHub, then rebuilds the live site on the VPS.
If there is nothing new, it says so and does nothing.

If you want the steps separately:

```bash
git add -A
git commit -m "add: ctrl review"
git push
bash deploy.sh
```

`git push` only updates GitHub. `bash deploy.sh` is what updates the VPS.
`publish.sh` runs both.

After publishing, open https://azdhan.is-cool.dev and press Ctrl+F5 to bypass
the browser cache.

## Edit or delete a post

- Edit: open the file, change it, then run `bash publish.sh "edit: ..."`.
- Delete: remove the file, then run `bash publish.sh "remove: ..."`.
- Rename the file and the URL changes. If the old URL was shared, add an
  `aliases` line so the old link redirects:

```toml
aliases = ["/old-slug/"]
```

## Add a new category or subcategory

1. Make a folder inside `content/` (or inside `content/reviews/` for a review
   subcategory).
2. Add an `_index.md` inside it with a `title` and a short description.
3. If it is a top-level category, add its name to `blogcategories` in
   `hugo.toml`. The header reads that list.

## Notes

- `hugo.toml` holds the title, the author name and the site address (`baseURL`).
  Change the address only if the domain changes.
- You cannot preview the site on this computer: Hugo runs on the VPS only.
  To check your work, publish it and open the live site.
- If the site shows an old page, the browser cache is the usual cause. Press
  Ctrl+F5.
