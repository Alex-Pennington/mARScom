# Rebuild the review kit

Use Git and Python 3.9 or later with the full mARScom history. The manifest records the kit commit as Supplement, the draft text as Preview papers and the upstream project pages as PR1 papers. Obtain all three commits first. Replace SUPPLEMENT below with the full kit commit. Keep the working tree clean.

```sh
git checkout SUPPLEMENT
python3 -I tools/ghostnet_kit.py build --out ../kit-1
python3 -I tools/ghostnet_kit.py build --out ../kit-2
diff -r ../kit-1 ../kit-2
cmp ../kit-1.tar ../kit-2.tar
python3 -I tools/ghostnet_kit.py check ../kit-1
python3 -I tools/ghostnet_kit.py check ../kit-2
sha256sum ../kit-1.tar ../kit-2.tar
```

Use fresh output names. The builder reads committed text and makes no network request. Both comparisons should be silent, both checks should end in PASS and the two archive hashes must agree. Verify that local headings resolve, every outside link is marked, no page needs remote assets and the installation commands use the selected pair. A human still needs to review the text for sensitive data and walk the user experience.

## Refresh PR1 notes

Change only the pr1_commit field of docs/ghostnet-preview/kit/kit.json for a documentation refresh against the same tested software. Inspect the new PR1 diff first. Exclude upgrade steps. The builder omits update directions and links in the rendered PR1 pages. Check that practice stops on any live queue change and that a version refusal ends the attempt in both the rendered guide and known limits. If the software or guide flow changes, stop for a fresh qualification and review. Give a changed artifact its own revision and preserve the previous manifest. Use papers_commit for an approved change to the supplement text. Record all three commit IDs with the archive hash.
