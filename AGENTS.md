# Agent instructions

## Plans

- Write plans, and overviews of planned changes, to `docs/plans/<topic>.md` in this repository. Do not put them in the scratchpad or `/tmp`.
- `docs/plans` is in `.gitignore`: plans stay local and are not committed.

## Updating mbedTLS

- After an update, delete `docs/requirements.txt`, `scripts/ci.requirements.txt` and `tf-psa-crypto/scripts/ci.requirements.txt` from its source folder. They list Python packages for its documentation and CI, which the build doesn't use, and Dependabot reports vulnerabilities in them.
