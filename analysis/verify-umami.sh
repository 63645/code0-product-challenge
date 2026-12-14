#!/usr/bin/env bash
# Recomputes the umami measurements quoted in the submission documents.
#
# Usage: analysis/verify-umami.sh <path-to-umami-checkout> <path-to-code0-catalog.db>
#
# The catalog is the SQLite code map that Code0's bundled indexer writes, built from
# umami at commit 71b7be542490e6b7b342e4cf6873af592fbc1833 (see analysis/README.md).
set -euo pipefail

UMAMI=${1:?path to umami checkout}
DB=${2:?path to Code0 catalog .db}
DB="$(cd "$(dirname "$DB")" && pwd)/$(basename "$DB")"
q() { sqlite3 "$DB" "$1"; }

echo "== What Code0's code map recorded"
q "select key || ': ' || value from meta where key in
   ('indexedCommit','fileCount','symbolCount','edgeCount','edgesResolved','edgesExternal',
    'routeCount','tableCount','httpCallCount','dbAccessCount','queueRefCount');"
echo "external edges that are really internal '@/' imports: $(q "select count(*) from edges where external=1 and dst_spec like '@/%';")"
echo "db_access by mode: $(q "select group_concat(mode || ' ' || n, ', ') from (select mode, count(*) n from db_access group by mode);")"

echo
echo "== What the source actually contains"
cd "$UMAMI"
echo "commit: $(git rev-parse HEAD)"
echo "tracked files: $(git ls-files | wc -l | tr -d ' ')"
echo "  .ts: $(git ls-files '*.ts' | wc -l | tr -d ' ')   .tsx: $(git ls-files '*.tsx' | wc -l | tr -d ' ')"
echo "API route files (src/app/api/**/route.ts): $(find src/app/api -name route.ts | wc -l | tr -d ' ')"
echo "Prisma models: $(grep -c '^model ' prisma/schema.prisma)"

echo
echo "== Dependents: Code0's code map vs the source"
printf '%-22s %8s %8s\n' module code0 actual
for m in lib/request lib/response permissions lib/prisma lib/clickhouse; do
  where="dst_file in ('src/$m.ts', 'src/$m.tsx', 'src/$m/index.ts')"
  code0=$(q "select count(distinct src_file) from edges where $where;")
  # Every real importer: files importing through the @/ alias (which Code0 leaves
  # unresolved) plus files importing by relative path (which Code0 does resolve).
  actual=$( { grep -rlE "from ['\"]@/$m['\"]" src; q "select distinct src_file from edges where $where;"; } | sort -u | grep -c . )
  printf '%-22s %8s %8s\n' "$m" "$code0" "$actual"
done
