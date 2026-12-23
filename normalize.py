#!/usr/bin/env python3
"""Normalize Markdown sources before publish.

Some editors insert a backslash before punctuation (\\[link](url),
\\*\\*bold\\*\\*) and a blank line after every wrapped line. Markdown treats
those as literal characters and paragraph breaks, so readers see raw
formatting. This rewrites each file body into plain Markdown: escapes
removed (outside code fences and inline code), wrapped lines rejoined,
blank runs collapsed to one. Front matter is left untouched.

Run by publish.sh/publish.bat on every publish; safe to run by hand:
    python normalize.py [content-dir ...]
"""

import re
import sys
from pathlib import Path

PUNCT = r"""!"#$%&'()*+,-./:;<=>?@[\]^_`{|}~"""
ESCAPE_RE = re.compile(r"\\([" + re.escape(PUNCT) + r"])")
# shortcut: a line joins the previous one when the previous line has no
# terminal punctuation; upgrade if a fragment paragraph ever gets merged.
TERMINAL_RE = re.compile(r"""[.!?:]["”’')\]]*\s*$""")
HEADING_RE = re.compile(r"#{1,6}\s")
LIST_RE = re.compile(r"([-*+]\s|\d+[.)]\s)")
ORDERED_RE = re.compile(r"\d+[.)]\s")


def unescape_line(line: str) -> str:
    """Strip backslash escapes outside inline code spans."""
    out = []
    i = 0
    n = len(line)
    while i < n:
        if line[i] == "`":
            j = i
            while j < n and line[j] == "`":
                j += 1
            ticks = line[i:j]
            end = line.find(ticks, j)
            if end == -1:
                out.append(line[i:])
                break
            out.append(line[i : end + len(ticks)])
            i = end + len(ticks)
        else:
            j = line.find("`", i)
            if j == -1:
                j = n
            out.append(ESCAPE_RE.sub(r"\1", line[i:j]))
            i = j
    return "".join(out)


def is_fence(line: str) -> bool:
    t = line.lstrip()
    return t.startswith("```") or t.startswith("~~~")


LIST_MARKER_RE = re.compile(r"[-*+](\s|$)")


def is_structural(line: str) -> bool:
    t = line.strip()
    if not t:
        return True
    if line.startswith(("    ", "\t")):
        return True
    if HEADING_RE.match(t):
        return True
    if t.startswith(("+++", ">", "|")):
        return True
    if LIST_MARKER_RE.match(t):
        return True
    if ORDERED_RE.match(t):
        return True
    if t in ("---", "***", "___"):
        return True
    return False


def indent_of(line: str) -> int:
    return len(line) - len(line.lstrip(" \t"))


def can_join(prev: str, cur: str) -> bool:
    p = prev.strip()
    if not p or p.endswith("\\"):
        return False
    if is_structural(prev) or is_structural(cur):
        return False
    if TERMINAL_RE.search(p):
        return False
    c = cur.strip()
    return c[0].isalnum() or c[0] in '[("“\'‘*_`'


def normalize_body(lines: list[str]) -> list[str]:
    out: list[str] = []
    in_fence = False
    blank_pending = False
    for raw in lines:
        if is_fence(raw):
            if blank_pending and out and out[-1].strip() != "":
                out.append("")
            out.append(raw.rstrip())
            in_fence = not in_fence
            blank_pending = False
            continue
        if in_fence:
            out.append(raw)
            blank_pending = False
            continue
        line = unescape_line(raw)
        if line.strip() in ("&#x20;", "&nbsp;", "&nbsp"):
            line = ""
        if line.strip() == "":
            blank_pending = True
            continue
        if out and blank_pending:
            prev, cur = out[-1], line
            same_list = (
                LIST_RE.match(prev.strip())
                and LIST_RE.match(cur.strip())
                and indent_of(prev) == indent_of(cur)
            )
            if can_join(prev, cur):
                out[-1] = prev.rstrip() + " " + cur.strip()
            elif same_list:
                out.append(line)
            else:
                out.append("")
                out.append(line)
        else:
            out.append(line)
        blank_pending = False
    return out


def normalize_file(path: Path) -> bool:
    # utf-8-sig: tolerate (and drop) a BOM some editors add.
    text = path.read_text(encoding="utf-8-sig")
    lines = text.split("\n")
    # Front matter: +++ ... +++ (TOML) at the very top.
    head = []
    body = lines
    if lines and lines[0].strip() == "+++":
        for idx in range(1, len(lines)):
            if lines[idx].strip() == "+++":
                head = lines[: idx + 1]
                body = lines[idx + 1 :]
                break
    new_body = normalize_body(body)
    new_lines = head + new_body
    # Collapse any blank runs normalize_body may have kept at the edges.
    while new_lines and new_lines[-1].strip() == "":
        new_lines.pop()
    new_text = "\n".join(new_lines) + "\n"
    if new_text != text:
        path.write_text(new_text, encoding="utf-8", newline="\n")
        return True
    return False


def main() -> int:
    roots = [Path(a) for a in sys.argv[1:]] or [Path("content")]
    changed = 0
    for root in roots:
        files = sorted(root.rglob("*.md")) if root.is_dir() else [root]
        for f in files:
            if normalize_file(f):
                changed += 1
                print(f"normalized {f}")
    print(f"{changed} file(s) changed")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
