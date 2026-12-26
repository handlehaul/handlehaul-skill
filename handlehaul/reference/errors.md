# Errors, retries and speed limits

Full list: `https://api.handlehaul.com/docs/errors`.

Every error has an HTTP status and a stable `error.code`. Failed calls are free.

```json
{
  "error": {
    "code": "private_account",
    "message": "This account is private. The API only covers public accounts.",
    "request_id": "req_...",
    "docs": "https://api.handlehaul.com/docs/errors"
  },
  "meta": { "request_id": "req_...", "credits_charged": 0 }
}
```

These fields can also be there:

| Field | What it says |
|---|---|
| `retryable` | `true` when the same call can work later, `false` when something has to change first |
| `param`, `allowed` | On a `400`: the parameter that is wrong, and the values it takes |
| `doc_url` | The docs entry for this code |
| `details` | More about the error, for example where to add credits on a `402` |
| `retry_after_seconds` | MCP only: how long to wait. REST sends the `Retry-After` header |

Through MCP, the same JSON comes back as a tool error.

## What to do with each code

| Status | Code | What to do |
|---|---|---|
| 400 | `invalid_request` | Fix the parameter named in `param` or in the message. |
| 400 | `invalid_cursor` | The cursor was changed, or belongs to another list. Start again without a cursor. |
| 401 | `missing_api_key` | Ask the user to set `HANDLEHAUL_API_KEY` or the header of the MCP server. |
| 401 | `invalid_api_key` | The key is wrong or was revoked. Ask the user to check it in the dashboard. |
| 402 | `insufficient_credits` | Stop. Ask the user to add credits. |
| 402 | `promo_limit` | The free pages of this list are used up. Stop and tell the user. |
| 403 | `private_account` | The account is private. Say so. |
| 403 | `video_unavailable` | YouTube plays this video to signed-in viewers only. Say so. |
| 403 | `geo_restricted` | Instagram shows this item in some countries only. Say so. |
| 403 | `account_not_approved` | The HandleHaul account is in review. Test keys work meanwhile. |
| 403 | `account_suspended`, `account_closed`, `account_rejected` | Stop. The user should write to support@handlehaul.com. |
| 403 | `ip_not_allowed` | The key only works from certain addresses. The user can change that in the dashboard. |
| 403 | `purchase_locked` | About buying in the dashboard, not about this call. |
| 404 | `user_not_found` | No such account. Check the spelling, or use a search tool. |
| 404 | `post_not_found`, `item_not_found`, `not_found` | The post or item is not there, or is no longer public. Check the link or id. |
| 404 | `transcript_not_found` | The YouTube video has no captions. Say so. |
| 429 | `rate_limited`, `promo_rate_limited` | Too many calls a second. Wait, then try again. |
| 429 | `concurrency_limited` | Too many calls at the same time. Send fewer, then try again. |
| 429 | `key_quota_exceeded` | The key reached its monthly cap. Stop. The user can raise it. |
| 429 | `too_many_bad_keys` | Too many wrong keys from this address. Fix the key first. |
| 5xx | `upstream_unavailable`, `upstream_timeout` | Temporary. Wait, then try again. |
| 503 | `service_busy` | Temporary. Wait for `Retry-After`, then try again. |
| 503 | `platform_disabled` | This platform is switched off. Do not try again. |
| 500 | `internal_error` | Try again once or twice. If it stays, give the user the `request_id`. |

## Trying again

- Try `429`, `500`, `502`, `503` and `504` again with a growing delay, and wait for `Retry-After` when it is there. Three tries are enough.
- Leave out `key_quota_exceeded`, `too_many_bad_keys`, `platform_disabled` and every error with `retryable: false`.
- Never repeat `400`, `401`, `402`, `403` or `404`.
- A `502` or `504` can come without a JSON body. Treat it as temporary.

```bash
# Up to 3 tries, waiting for Retry-After
curl -s --retry 2 --retry-max-time 60 "https://api.handlehaul.com/v1/instagram/users/natgeo" \
  -H "X-Api-Key: $HANDLEHAUL_API_KEY"
```

## Speed limits

- They are per account, shared by all its keys. More keys do not give more speed.
- `get_balance` or `GET /account` returns `limits.requests_per_second` and `limits.concurrent_requests`. Read them before you send calls in parallel.
- Every answer has `X-RateLimit-Limit` and `X-RateLimit-Remaining` headers.
