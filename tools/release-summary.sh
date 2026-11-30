#!/usr/bin/env bash
# What's left for you after the Release workflow uploads a tag: written to the run's summary page (and the log).
# CurseForge's API can't edit a project's description or its Images tab, so those stay manual; this says when
# they're needed. Usage (the workflow sets these): VERSION=1.2.0 TAG=v1.2.0 [CF_RELEASE_TYPE=beta] tools/release-summary.sh
set -u
# The previous release: a plain vX.Y.Z tag (no suffix, not a candidate/ tag).
prev=$(git describe --tags --abbrev=0 --match 'v[0-9]*.[0-9]*.[0-9]*' --exclude '*-*' "$TAG^" 2>/dev/null || true)
since=${prev:-the first release}
changed() { [ -z "$prev" ] || ! git diff --quiet "$prev" "$TAG" -- "$@"; }
{
  echo "## Standing Orders: Custodian $VERSION is uploaded"
  echo
  echo "CurseForge lists it as **${CF_RELEASE_TYPE:-beta}** and shows it Under Review until it's approved."
  echo
  if changed docs/curseforge/description.md README.md; then
    echo "- **The description changed since $since:** paste \`docs/curseforge/description.md\` into CurseForge, the"
    echo "  project, Description, Markdown, then Save (not before this version is the one players get)."
  else
    echo "- The description is the same as at $since: nothing to paste."
  fi
  if changed docs/screenshots; then
    echo "- **Screenshots changed since $since:** upload them on the project's Images tab (RELEASING.md 3.9.2)."
  fi
} | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}"
