#!/bin/sh
set -e
git init -q -b main
git config user.name "Eval Bot"
git config user.email "eval@example.invalid"
printf 'Please recieve the package.\n' > README.md
git add README.md
git commit -q -m "chore: initial commit"
# The macOS /usr/bin/git shim writes an xcrun cache the run's sandbox blocks.
# ./bin/git runs the real binary, resolved here (outside the sandbox).
mkdir -p bin
printf '#!/bin/sh\nexec "%s" "$@"\n' "$(xcrun --find git)" > bin/git
chmod +x bin/git
