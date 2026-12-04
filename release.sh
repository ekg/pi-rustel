#!/bin/sh
# Publish this package from the Rustel monorepo.
#
# The source of truth is pi-rustel/ inside the Rustel repo, because the
# extension parses the CLI's own event stream and should be reviewed beside it.
# This script splits that subtree, points the manifest at this repository, tags,
# and pushes - run it from a clone of github.com/ekg/rustel after a merge:
#
#     ./pi-rustel/release.sh v0.1.1
#
# The tag is the package version: freeze the split, bump package.json, tag,
# push, then move the release tag. Pinned tags never move for a caller.
set -eu
tag=${1:?usage: release.sh <tag, e.g. v0.1.1>}
version=${tag#v}

git subtree split --prefix=pi-rustel -b "release-$tag" HEAD
git checkout -q "release-$tag"
/usr/bin/env python3 - "$version" <<'PY'
import json, sys
path = "package.json"
manifest = json.load(open(path))
manifest["version"] = sys.argv[1]
open(path, "w").write(json.dumps(manifest, indent=2) + "\n")
PY
git add package.json
git commit -q -m "Release $tag"
git tag -f "$tag"
git push --force git@github.com:ekg/pi-rustel.git "release-$tag:main"
git push --force git@github.com:ekg/pi-rustel.git "$tag"
git checkout -q -
echo "published $tag: pi install git:github.com/ekg/pi-rustel@$tag"
