# Build this kit again

**For reviewers**

You need Git, Python 3.9 or later (tested with 3.12), and a clone of mARScom that has both commits of [MANIFEST.txt](MANIFEST.txt). The
program uses only the Python standard library, reads committed files only and makes no network request.

```sh
git clone https://github.com/Alex-Pennington/mARScom.git
cd mARScom
git checkout SUPPLEMENT
python3 -I tools/ghostnet_kit.py build --out ../kit-1
python3 -I tools/ghostnet_kit.py build --out ../kit-2
diff -r ../kit-1 ../kit-2
cmp ../kit-1.tar ../kit-2.tar
python3 -I tools/ghostnet_kit.py check ../kit-1
```

Put the supplement commit of MANIFEST.txt in place of SUPPLEMENT. If Git does not know a commit, get it with
`git fetch origin COMMIT`. `diff` and `cmp` must print nothing. `check` must end with `PASS`.

The build writes a folder and one archive beside it, with the ending `.tar`. Equal commits give equal files, also on
another computer. The files have no build date.

`check` stops on: a file that is missing, added or changed; a local link or a heading that does not exist; an external
link without its mark; a page that loads something from the internet; a commit that `kit.json` does not name; a command
that takes another version than the two commits of candidate 10; a start page or a PR1 text with other commits; the name
of an older candidate, unless `kit.json` names the page; a link to a branch that can move, unless `kit.json` names it; and text that looks like a
frequency, a private address, a home folder, a mail address, a key or a token. The program knows the usual
forms of these faults, not each form. A person must read the papers too: the program does not find a real call sign.
