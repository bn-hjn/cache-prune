# cache-prune

A shell utility for pruning model and package caches by file age. It reads a JSON configuration, defaults to a dry run, and reports candidate files before anything is removed.

The entry point is `bin/cache-prune`; shared parsing and formatting helpers live in `lib/prune.sh`.

Run the bundled example in dry-run mode:

    bin/cache-prune --config config/cache-prune.json

Apply removals with `--apply`. Run the test suite with:

    tests/run-tests.sh
