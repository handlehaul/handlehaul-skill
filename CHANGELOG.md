# Changelog

The version is `metadata.version` in [`handlehaul/SKILL.md`](handlehaul/SKILL.md).

## 1.1.1 (2026-12-26)

- A page of Instagram followers or following costs 2 credits. Accounts that paid before December 26, 2026 keep 1.

## 1.1.0 (2026-12-26)

First numbered version.

- All error codes, with the fields `retryable`, `param`, `allowed` and `doc_url`, and clearer rules for trying again.
- `meta.truncated`: the skill says when a list ended early.
- Corrected: the likers of a post in one call are usually about 100 to 200 at most. The skill said about 1,000.
- Corrected: a Threads or Facebook account that does not exist answers `404`.
- Follow lists: the skill no longer calls any row recent unless `meta.order` says so.
- Samples no longer use ids that do not exist. Shorter README.
