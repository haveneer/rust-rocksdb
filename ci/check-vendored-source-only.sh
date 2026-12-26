#!/usr/bin/env bash
# librocksdb-sys builds RocksDB and Snappy only from its bundled sources: each variable that would
# make build.rs link a prebuilt library or use other headers fails the build at once, naming the
# variable. Run from the repository root; exits 0 when every variable is refused.
set -uo pipefail
vars=(ROCKSDB_LIB_DIR ROCKSDB_STATIC ROCKSDB_COMPILE ROCKSDB_INCLUDE_DIR
      SNAPPY_LIB_DIR SNAPPY_STATIC SNAPPY_COMPILE)
for v in "${vars[@]}"; do
  out=$(env "$v=/nonexistent" cargo check --quiet -p librocksdb-sys 2>&1)
  rc=$?
  if [ "$rc" -ne 0 ] && grep -qF "$v is set" <<<"$out"; then
    echo "refused: $v"
  else
    echo "not refused: $v (exit $rc)"; tail -5 <<<"$out"; exit 1
  fi
done
echo "every source override is refused"
