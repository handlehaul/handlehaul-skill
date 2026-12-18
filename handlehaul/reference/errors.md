# Errors, retries and rate limits

Source: `https://api.handlehaul.com/docs/errors` and `https://api.handlehaul.com/docs/rate-limits`.

Every error has an HTTP status and a stable `error.code`. **Failed calls are never charged**, and neither are HandleHaul's own `429` answers (`meta.credits_charged: 0`).

```json
{
  "error": {
    "code": "private_account",
    "message": "This account is private. The API only covers public accounts.",
    "request_id": "req_4kd9…",
    "docs": "https://api.handlehaul.com/docs/errors"
  },
  "meta": { "request_id": "req_4kd9…", "credits_charged": 0 }
}
```

Through MCP, the same code and message come back as a tool error.

## What to do with each code

| Status | Code | What to do |
|---|---|---|
| 400 | `invalid_request` | Fix the parameters (see `error.message` and `error.details`). Do not retry as is. |
| 400 | `invalid_cursor` | The cursor was edited or belongs to another endpoint or account. Start again without a cursor. |
| 401 | `missing_api_key` | No key sent. Ask the user to set `HANDLEHAUL_API_KEY` or configure the MCP header. |
| 401 | `invalid_api_key` | Key wrong or revoked. Ask the user to check it in the dashboard. |
| 402 | `insufficient_credits` | Out of credits. Stop and tell the user to buy a pack. |
| 402 | `promo_limit` | Free live test calls only cover the first 5 pages of a list. Stop and tell the user. |
| 403 | `private_account` | The account is private. Report it; the API only covers public accounts. |
| 403 | `account_not_approved` | Account still in review. Sandbox (`hh_test_`) keys work meanwhile. |
| 403 | `account_suspended`, `account_closed`, `account_rejected` | Stop. The user should contact support@handlehaul.com. |
| 403 | `ip_not_allowed` | The key has an IP allowlist that excludes this machine. |
| 403 | `purchase_locked` | Dashboard purchase rule; not an API-call problem. |
| 404 | `user_not_found` | No account with that username or id. Check spelling; try `search_users`. |
| 404 | `not_found` | The post, comment, hashtag, sound or place does not exist (or is no longer public). |
| 429 | `rate_limited` | Too many requests per second. Wait `Retry-After`, then retry. |
| 429 | `concurrency_limited` | Too many requests in flight. Lower parallelism, then retry. |
| 429 | `promo_rate_limited` | Free live test calls run at 1 request per second. Wait `Retry-After`. |
| 429 | `key_quota_exceeded` | The key hit its monthly credit cap. Stop; the user can raise the cap. |
| 429 | `too_many_bad_keys` | Too many invalid keys from this address. Wait a minute and fix the key. |
| 502 | `upstream_unavailable` | Temporary. Retry with backoff. On Threads and Facebook it can also mean the account does not exist (the message says it may not exist): retry once at most, then say so. |
| 503 | `order_unavailable` | Only with `strict_order=true`: no newest-first list right now. Retry shortly, or call without `strict_order` and check `meta.order`. |
| 503 | `service_busy` | At capacity. Retry after `Retry-After` (usually a few seconds). |
| 503 | `platform_disabled` | That platform is not enabled. Do not retry. |
| 504 | `upstream_timeout` | Temporary. Retry with backoff. |
| 500 | `internal_error` | Retry once or twice; if it persists, give the user the `request_id`. |

## Retry policy

- Retry `429`, `502`, `503` (except `platform_disabled`) and `504` with exponential backoff and jitter, honouring `Retry-After` when present. Three attempts is plenty for interactive work.
- Never retry `400`, `401`, `402`, `403` or `404`: the answer will not change.
- Never retry a successful call just to get different data; use `fresh: true` once if the user needs live data, knowing it is always billed.

```bash
# Minimal retry loop for scripts
for i in 1 2 3; do
  code=$(curl -s -o out.json -w "%{http_code}" "https://api.handlehaul.com/v1/instagram/users/instagram" \
    -H "X-Api-Key: $HANDLEHAUL_API_KEY")
  case "$code" in
    429|502|503|504) sleep $((i * i + RANDOM % 2)) ;;
    *) break ;;
  esac
done
```

## Rate limits

- Limits are per account, shared by all its keys: extra keys do not add speed.
- Every response carries `X-RateLimit-Limit` and `X-RateLimit-Remaining`.
- Speed depends on the account: 1 to 2 requests a second for sandbox keys, live test calls and accounts in review; 10 to 30 a second with paid packs. Check `limits` in `get_balance` / `GET /account` before running pages in parallel, and stay under `limits.concurrent_requests`.
