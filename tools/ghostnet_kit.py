#!/usr/bin/env python3
"""Build and check the GhostNet preview kit (mARScom#136). Committed files only, no network, standard library only."""
import argparse
import hashlib
import html
import json
import posixpath
import re
import subprocess
import sys
import tarfile
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import unquote

CONFIG = "docs/ghostnet-preview/kit/kit.json"
REPO = "https://github.com/Alex-Pennington/mARScom"
MADE = {"MANIFEST.txt", "SHA256SUMS"}
MARK = '<span class="net"> (internet)</span>'
CSS = """body{max-width:60rem;margin:2rem auto;padding:0 1rem;font:1rem/1.5 sans-serif;color:#111;background:#fff}
table{border-collapse:collapse;margin:1rem 0}td,th{border:1px solid #888;padding:.35rem .5rem;text-align:left;vertical-align:top}
pre{background:#eee;padding:.7rem;overflow-x:auto}code{background:#eee;overflow-wrap:anywhere}.net,footer{color:#555;font-size:.85em}
nav{border-bottom:1px solid #888;padding-bottom:.5rem}h1,h2,h3{line-height:1.25}"""


def git(*args):
    out = subprocess.run(["git", *args], capture_output=True)
    if out.returncode:
        sys.exit(f"git {' '.join(args)}: {out.stderr.decode(errors='replace').strip()}")
    return out.stdout


def slug(text):
    text = re.sub(r"\[([^\]]*)\]\([^)]*\)", r"\1", text).replace("`", "").replace("*", "")
    return re.sub(r"[^\w\- ]", "", text.lower()).strip().replace(" ", "-")


class Page:
    """The part of Markdown that the papers use, as HTML."""

    def __init__(self, link):
        self.link, self.seen = link, {}

    def inline(self, text):
        kept = []

        def keep(value):
            kept.append(value)
            return f"\0{len(kept) - 1}\0"

        def anchor(m):
            target, outside = self.link(m[2])
            return keep(f'<a href="{html.escape(target)}">') + m[1] + keep("</a>" + (MARK if outside else ""))

        text = re.sub(r"`([^`]+)`", lambda m: keep(f"<code>{html.escape(m[1])}</code>"), text)
        text = re.sub(r"\[([^\]]+)\]\(([^)\s]+)\)", anchor, text)
        text = html.escape(text, quote=False)
        text = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", text)
        while "\0" in text:
            text = re.sub(r"\0(\d+)\0", lambda m: kept[int(m[1])], text)
        return text

    def cells(self, line, tag):
        parts = re.split(r"(?<!\\)\|", line.strip().strip("|"))
        return "<tr>" + "".join(f"<{tag}>{self.inline(p.strip())}</{tag}>" for p in parts) + "</tr>"

    def render(self, text):
        lines, out, i = text.splitlines(), [], 0
        item = re.compile(r"(\d+\.|[-*])\s+(.*)")
        starts = re.compile(r"#{1,6} |```|\||(\d+\.|[-*])\s+")
        while i < len(lines):
            line = lines[i]
            if not line.strip():
                i += 1
            elif line.startswith("```"):
                end = lines.index("```", i + 1)
                out.append("<pre><code>" + html.escape("\n".join(lines[i + 1:end])) + "</code></pre>")
                i = end + 1
            elif m := re.match(r"(#{1,6}) (.*)", line):
                name = slug(m[2])
                n = self.seen[name] = self.seen.get(name, -1) + 1
                level = len(m[1])
                out.append(f'<h{level} id="{name}{f"-{n}" if n else ""}">{self.inline(m[2])}</h{level}>')
                i += 1
            elif line.startswith("|"):
                out += ["<table>", self.cells(line, "th")]
                if not re.fullmatch(r"[|\-: ]+", lines[i + 1]):
                    sys.exit(f"table without a head: {line[:60]}")
                i += 2
                while i < len(lines) and lines[i].startswith("|"):
                    out.append(self.cells(lines[i], "td"))
                    i += 1
                out.append("</table>")
            elif m := item.match(line):
                tag = "ol" if m[1][0].isdigit() else "ul"
                out.append(f"<{tag}>")
                while i < len(lines) and (m := item.match(lines[i])):
                    words = [m[2]]
                    i += 1
                    while i < len(lines) and lines[i].startswith("  ") and lines[i].strip():
                        if item.match(lines[i].strip()):
                            sys.exit(f"list in a list is not supported: {lines[i][:60]}")
                        words.append(lines[i].strip())
                        i += 1
                    out.append(f"<li>{self.inline(' '.join(words))}</li>")
                out.append(f"</{tag}>")
            else:
                if line[0] in "> " or line.startswith("---"):
                    sys.exit(f"not supported: {line[:60]}")
                words = []
                while i < len(lines) and lines[i].strip() and not (words and starts.match(lines[i])):
                    words.append(lines[i].strip())
                    i += 1
                out.append(f"<p>{self.inline(' '.join(words))}</p>")
        return "\n".join(out)


def linker(source, commit, targets):
    def link(url):
        path, _, part = url.partition("#")
        part = "#" + part if part else ""
        if not path:
            return part, False
        if "://" not in path:
            if path in MADE:
                return path, False
            path = posixpath.normpath(posixpath.join(posixpath.dirname(source), path))
            return (targets[path] + part, False) if path in targets else (f"{REPO}/blob/{commit}/{path}{part}", True)
        m = re.fullmatch(re.escape(REPO) + r"/blob/([^/]+)/(.+)", path)
        if m and m[2] in targets and (m[1] == "pr1" or m[1] == targets["pr1_commit"]):
            return targets[m[2]] + part, False
        return url, True
    return link


def git_blob(revision, path):
    return git("show", f"{revision}:{path}")


def clean_install_text(source, text):
    """Leave any upgrade procedure out of the clean-install preview."""
    if source == "PR1.md":
        text = re.sub(r"(?ims)^## (?:how to )?(?:updat(?:e|ing)|upgrad(?:e|ing))\b.*?(?=^## |\Z)", "", text)
    if source == "docs/pr1/05-guide.md":
        # The preview ends the attempt even when the general guide allows a retry.
        retry = ("This is the one case in\n"
                 "   which you start again: do what the [known limits](04-limits.md) say, and write it down as a hint.")
        if text.count(retry) != 1:
            sys.exit("Review the PR1 guide refusal rule before rebuilding")
        text = text.replace(retry, "**Stop this attempt.** Record the refusal and mark later steps NOT RUN. "
                            "See [known limits](04-limits.md).")
    if "08-update.md" not in text:
        return text
    # Only adapt the reviewed references in the rendered preview. Keep PR1 intact.
    lines = []
    for line in text.splitlines():
        if "08-update.md" in line:
            if source == "PR1.md" and line.startswith("This text is for a first installation."):
                line = "This preview is for a first installation only. Do not update an existing installation."
            elif source == "docs/pr1/README.md" and line.startswith("| [Update from "):
                continue
            elif source == "docs/pr1/02-proofs.md" and line.startswith("| Update from "):
                line = line.replace(": see the [update page](08-update.md)", ".")
            elif source == "docs/pr1/04-limits.md" and line.startswith("| You want to install a later version"):
                line = line.split(" | ")[0] + " | Updates are outside this test. |"
            elif source == "docs/pr1/04-limits.md" and line.startswith("| The installer says **REFUSED"):
                line = (line.split(" | ")[0] + " | **Stop here.** Do not run the suggested commands. "
                        "Record the refusal and mark the remaining steps NOT RUN. |")
            if "08-update.md" in line:
                sys.exit(f"Review a new update reference in {source}")
        lines.append(line)
    return "\n".join(lines) + "\n"


def build(out, commit, read_blob=git_blob):
    """Build from a resolved commit and a reader of immutable repository blobs."""
    kit = json.loads(read_blob(commit, CONFIG))
    commits = {"kit": commit, "pr1": kit["pr1_commit"], "papers": kit["papers_commit"]}
    for ref in (*commits.values(), kit["index_commit"], kit["installer_commit"]):
        if not re.fullmatch(r"[0-9a-f]{40}", ref):
            sys.exit("A full commit ID is required")
    for path in ("station-pins.txt", "station-files.txt", "station-candidate.json", "station-tree.py"):
        if read_blob(commits["pr1"], path) != read_blob(kit["index_commit"], path):
            sys.exit(f"PR1 differs from the tested index: {path}")
    pins = dict(line.split() for line in read_blob(commits["pr1"], "station-pins.txt").decode().splitlines()
                if line.strip() and not line.startswith("#"))
    if pins.get("mARScom-station") != kit["installer_commit"]:
        sys.exit("Installer differs from the PR1 pin")
    for project, value in kit["source_commits"].items():
        if project.startswith("mARScom-") and pins.get(project) != value:
            sys.exit(f"Source revision differs from the PR1 pin: {project}")
    targets = {source: name for _, source, name in kit["pages"]}
    targets["pr1_commit"] = kit["pr1_commit"]
    if out.exists() or out.with_name(out.name + ".tar").exists():
        sys.exit(f"{out} exists. Give a new folder.")
    out.mkdir(parents=True)
    rows = []
    for group, source, name in kit["pages"]:
        if source == "docs/pr1/08-update.md":
            sys.exit("The update page is outside this preview")
        at = commits[group]
        text = clean_install_text(source, read_blob(at, source).decode())
        if name.endswith(".html"):
            body = Page(linker(source, at, targets)).render(text)
            title = html.escape(re.sub(r"[`*]", "", text.splitlines()[0].lstrip("# ")))
            origin = "PR1 paper" if group == "pr1" else "Preview supplement"
            text = (f'<!DOCTYPE html>\n<html lang="en"><head><meta charset="utf-8"><title>{title}</title>\n'
                    f"<style>{CSS}</style></head><body>\n"
                    f'<nav><a href="index.html">Start page</a> · {kit["kit_id"]} · Internal review draft</nav>\n{body}\n'
                    f"<footer><p>{origin}. Source: {source} at {at}</p></footer>\n</body></html>\n")
        (out / name).write_bytes(text.encode())
        rows.append((name, f"{source} at {at}"))
    lines = [f"Kit: {kit['kit_id']}", "State: internal review draft, not for distribution",
             f"PR1 papers: {kit['pr1_commit']}", f"Preview papers: {kit['papers_commit']}", f"Supplement: {commit}", f"INDEX: {kit['index_commit']}",
             f"INSTALLER: {kit['installer_commit']}", f"Replaces: {kit['replaces']}", "",
             "SHA-256, size in bytes, file, source"]
    for name, source in sorted(rows):
        data = (out / name).read_bytes()
        lines.append(f"{hashlib.sha256(data).hexdigest()} {len(data):>6} {name}  <- {source}")
    (out / "MANIFEST.txt").write_bytes(("\n".join(lines) + "\n").encode())
    names = sorted(p.name for p in out.iterdir())
    (out / "SHA256SUMS").write_bytes("".join(
        f"{hashlib.sha256((out / n).read_bytes()).hexdigest()}  {n}\n" for n in names).encode())
    archive = out.with_name(out.name + ".tar")
    with tarfile.open(archive, "w", format=tarfile.USTAR_FORMAT) as tar:
        for n in sorted(names + ["SHA256SUMS"]):
            info = tarfile.TarInfo(f"{kit['kit_id']}/{n}")
            info.size, info.mode = (out / n).stat().st_size, 0o644
            with (out / n).open("rb") as f:
                tar.addfile(info, f)
    print(f"{len(names) + 1} files in {out}")
    print(hashlib.sha256(archive.read_bytes()).hexdigest(), archive)


class Reader(HTMLParser):
    def __init__(self, text):
        super().__init__()
        self.links, self.ids, self.loads, self.text = [], set(), [], []
        self.feed(text)

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        self.block(tag)
        if "id" in a:
            self.ids.add(a["id"])
        if tag == "a":
            self.links.append(a.get("href", ""))
        elif tag in ("script", "link", "img", "iframe", "object", "embed", "form", "base") or "src" in a:
            self.loads.append(tag)

    def handle_endtag(self, tag):
        self.block(tag)

    def block(self, tag):
        """Text of two blocks or two cells is not one word."""
        # Keep the end of an inline command separate from the following prose.
        if tag not in ("a", "strong", "span"):
            self.text.append("\n")

    def handle_data(self, data):
        self.text.append(data)


PRIVATE = {
    "frequency": r"\b\d[\d.,]*\s?[kMG]Hz\b",
    "private address": r"\b(10|192\.168|172\.(1[6-9]|2\d|3[01]))(\.\d{1,3}){2,3}\b",
    "home folder": r"/(home|Users)/\w+",
    "mail address": r"[\w.+-]+@[\w-]+\.\w+",
    "key or token": r"BEGIN [A-Z ]*PRIVATE KEY|\bgh[pousr]_\w{20,}|\bsk-[\w-]{20,}|\bAKIA[0-9A-Z]{16}\b",
}


def check(folder, config):
    kit = json.loads(config.read_bytes())
    bad, moving, outside, local = [], set(), 0, 0
    listed = {}
    for line in (folder / "SHA256SUMS").read_text().splitlines():
        digest, _, name = line.partition("  ")
        listed[name] = digest
    present = {p.name for p in folder.iterdir()}
    wanted = {name for _, _, name in kit["pages"]} | MADE
    if present != wanted or set(listed) != wanted - {"SHA256SUMS"}:
        bad.append(f"file list differs: {sorted(present ^ wanted) or 'SHA256SUMS'}")
    for name, digest in listed.items():
        if name in present and hashlib.sha256((folder / name).read_bytes()).hexdigest() != digest:
            bad.append(f"{name}: changed")
    pages = {n: Reader((folder / n).read_text()) for n in sorted(present) if n.endswith(".html")}
    index, installer = kit["index_commit"], kit["installer_commit"]
    manifest = (folder / "MANIFEST.txt").read_text() if "MANIFEST.txt" in present else ""
    supplement = re.search(r"^Supplement: ([0-9a-f]{40})$", manifest, re.M)
    known = {index, installer, kit["pr1_commit"], kit["papers_commit"], *kit["source_commits"].values()} | set(supplement.groups() if supplement else ())
    for line in (f"Kit: {kit['kit_id']}", f"PR1 papers: {kit['pr1_commit']}", f"Preview papers: {kit['papers_commit']}", f"INDEX: {index}", f"INSTALLER: {installer}"):
        if line not in manifest.splitlines():
            bad.append(f"MANIFEST.txt: no line {line}")
    # A row for each file, with its true checksum and size.
    listing = {m[3]: (m[1], int(m[2])) for m in re.finditer(r"^([0-9a-f]{64}) +(\d+) (\S+)  <- ", manifest, re.M)}
    for name in sorted(wanted - MADE | set(listing)):
        data = (folder / name).read_bytes() if name in present else b""
        if listing.get(name) != (hashlib.sha256(data).hexdigest(), len(data)):
            bad.append(f"MANIFEST.txt: wrong row or no row for {name}")
    # A changed revision must never pass with a stale page provenance line.
    if not supplement:
        bad.append("MANIFEST.txt: missing kit commit")
    else:
        commits = {"kit": supplement[1], "papers": kit["papers_commit"], "pr1": kit["pr1_commit"]}
        for group, source, name in kit["pages"]:
            origin = f"{source} at {commits[group]}"
            if not any(row.endswith(f" {name}  <- {origin}") for row in manifest.splitlines()):
                bad.append(f"{name}: manifest source differs from the selected revision")
            if name in pages and origin not in (folder / name).read_text():
                bad.append(f"{name}: source stamp is missing")
    # The two commits that a person copies.
    for name, lines in {"index.html": (f"<td>INSTALLER</td><td><code>{installer}</code></td>", f"<td>INDEX</td><td><code>{index}</code></td>"),
                        "pr1-version.html": (f"git checkout {installer}\n", f"export MARSCOM_INDEX_REF={index}\n",
                                             f"Installer, mARScom-station: <code>{installer}</code>",
                                             f"Index, this repository: <code>{index}</code>")}.items():
        for line in lines:
            if name in present and (folder / name).read_text().count(line) != 1:
                bad.append(f"{name}: not one time: {line.strip()}")
    for name in sorted(present):
        text = "".join(pages[name].text) if name in pages else (folder / name).read_text()
        for commit in sorted(set(re.findall(r"\b[0-9a-f]{40}\b", text)) - known):
            bad.append(f"{name}: a commit that kit.json does not name: {commit}")
        if name not in kit["older_versions_allowed"]:
            # Only these two historical observations belong on the C12 support page.
            current = text
            if name == "pr1-03-support.html":
                current = current.replace("With candidate 10 the installation used about 1.5 GB.", "", 1)
                current = current.replace("The tone of Station Setup used it with candidate 11", "", 1)
            for m in re.finditer(r"(?i)\b(?:candidates? |c)(?:[1-9]|10|11)\b", current):
                bad.append(f"{name}: an older version: {m[0]}")
        for m in re.finditer(r"\bgit(?: +-C +\S+)? +(?:checkout|switch) +(\S+)|MARSCOM_INDEX_REF=([^\s,;)]*)", text):
            if (m[1] or m[2]) not in ((installer, "INSTALLER", "SUPPLEMENT") if m[1] else (index, "INDEX", "...")):
                bad.append(f"{name}: a command takes another version: {m[0]}")
        for what, pattern in PRIVATE.items():
            for m in re.finditer(pattern, text):
                bad.append(f"{name}: looks like a {what}: {m[0]}")
    for name, page in pages.items():
        raw = (folder / name).read_text()
        if name in ("pr1-05-guide.html", "pr1-04-limits.html"):
            required = "Stop this attempt." if name == "pr1-05-guide.html" else "Stop here."
            if required not in raw or "you start again" in raw:
                bad.append(f"{name}: version refusal must end the attempt")
        if page.loads:
            bad.append(f"{name}: loads {page.loads}")
        for url in page.links:
            if "08-update.md" in url or "/docs/ghostnet-preview/REPORT.md" in url:
                bad.append(f"{name}: unexpected update or external report link: {url}")
            if "://" in url:
                outside += 1
                if re.search(re.escape(f'<a href="{html.escape(url)}">') + r"(?:(?!</a>).)*</a>(?!" + re.escape(MARK) + ")",
                             raw, re.S):
                    bad.append(f"{name}: external link without its mark: {url}")
                if re.search(r"github\.com/[^/]+/[^/]+/(blob|tree|raw)/(?![0-9a-f]{40}(/|#|$))", url):
                    moving.add(url)
                continue
            local += 1
            target, _, part = url.partition("#")
            target = unquote(target) or name
            if target not in present:
                bad.append(f"{name}: no file for the link {url}")
            elif part and (target not in pages or part not in pages[target].ids):
                bad.append(f"{name}: no heading for the link {url}")
    for url in sorted(moving):
        if url in kit["moving_links_allowed"]:
            print("moving link, allowed:", url)
        else:
            bad.append(f"moving link: {url}")
    print(f"{len(present)} files, {len(pages)} pages, {local} local links, {outside} external links")
    for line in bad:
        print("FAIL", line)
    print("FAIL" if bad else "PASS")
    return int(bool(bad))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    b = commands.add_parser("build", help="write the kit folder and its .tar")
    b.add_argument("--out", type=Path, required=True)
    b.add_argument("--revision", default="HEAD", help="commit of the supplement (default HEAD)")
    c = commands.add_parser("check", help="check a built folder")
    c.add_argument("folder", type=Path)
    args = parser.parse_args()
    if args.command == "build":
        commit = git("rev-parse", "--verify", f"{args.revision}^{{commit}}").decode().strip()
        build(args.out, commit)
    else:
        raise SystemExit(check(args.folder, Path(__file__).resolve().parent.parent / CONFIG))
