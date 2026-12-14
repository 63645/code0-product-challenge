# Reproducing the umami measurements

The figures in the documents come from two sources: the code map that Code0 builds, and the umami source itself. `verify-umami.sh` prints both side by side.

## 1. Check out umami at the commit used

```bash
git clone https://github.com/umami-software/umami.git
git -C umami checkout 71b7be542490e6b7b342e4cf6873af592fbc1833
```

## 2. Build Code0's code map

Code0 2.3.2 ships its indexer as `dist/indexer.js` inside the extension folder (on macOS, `~/.vscode/extensions/frigga.code0-2.3.2/`). It reads line-delimited JSON requests on stdin:

```bash
mkdir -p code0data
echo '{"type":"request","id":"1","method":"build","params":{"repoDir":"'"$PWD"'/umami","ref":"master","key":"umami"}}' \
  | node ~/.vscode/extensions/frigga.code0-2.3.2/dist/indexer.js --data-dir code0data
```

The catalog is written as a SQLite file under `code0data/client/` (named `umami-<hash>.db`). Indexing the same commit through the extension's own "Add a repository" flow gave identical counts: 1,821 files and 2,972 symbols.

## 3. Compare

```bash
analysis/verify-umami.sh umami code0data/client/umami-*.db
```

Requires `git`, `grep` and `sqlite3`.

Expected output, in part:

```
module                    code0   actual
lib/request                   1      182
lib/response                  1      163
permissions                   0      146
lib/prisma                    1      114
lib/clickhouse                1       84
```

"actual" counts every file that imports the module: through the `@/` path alias, which Code0 leaves unresolved, or by relative path, which it resolves.
