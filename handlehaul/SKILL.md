---
name: handlehaul
description: Fetches public Instagram and TikTok data through the HandleHaul API or its hosted MCP server, and picks the right endpoint for the question. Use when the user asks about public social accounts or content - viral research by hashtag, sound or keyword, creator vetting and engagement rates, TikTok transcripts turned into scripts, who an Instagram account followed or was followed by most recently, or mining comments for themes, questions and objections. Covers cost per call, pagination and error handling.
---

# HandleHaul: public Instagram and TikTok data

HandleHaul turns a handle into public social data as JSON. Use it through the **MCP tools** if they are connected (tool names like `get_following`, `tiktok_get_transcript`), otherwise through the **REST API** with curl.

- REST base URL: `https://api.handlehaul.com/v1`, header `X-Api-Key: $HANDLEHAUL_API_KEY`
- MCP server: `https://api.handlehaul.com/mcp` (same key, same price)
- Keys: `kd_live_…` is billed; `kd_test_…` returns free sample data (`meta.sandbox: true`). Say so if the user is on a test key: the numbers are not real.
- Docs: `https://api.handlehaul.com/docs` (add `.md` to any docs URL for Markdown). OpenAPI: `https://api.handlehaul.com/openapi.json`

Never print, log or echo the API key. Read it from `HANDLEHAUL_API_KEY`.

## Ground rules

1. **Public data only.** Private accounts answer `403 private_account` (free). Do not try to work around it.
2. **Acceptable use.** No stalking, harassment, doxxing, monitoring a private individual who would not expect it, spam or building personal-data databases. Decline those requests. Brand, competitor and creator research, analytics and the user's own product features are fine. Policy: `https://api.handlehaul.com/docs/acceptable-use`.
3. **Every successful call or page costs 1 credit.** Plan the smallest number of calls that answers the question, and tell the user the estimate before jobs over about 20 calls.
4. **Use numeric ids after the first lookup.** On user and list endpoints, a username HandleHaul has to look up adds 1 credit (`meta.lookup_credits`). Call the profile once, keep `id`, pass the id afterwards.
5. **No follow dates exist.** Instagram does not share when a follow happened. Lists give order (position 1 = newest), never a timestamp.
6. **Never call a row missing from one page an unfollow.** A page can occasionally be one row short. Confirm over several calls before saying anyone unfollowed.
7. **Report cost.** Every response has `meta.credits_charged` and `meta.credits_remaining`. Sum `credits_charged` and mention the total at the end of multi-call work.

## Which endpoint answers which question

| Question | MCP tool | REST |
|---|---|---|
| Who did @x follow most recently? | `get_following` | `GET /instagram/users/{user}/following` (~200 a page, newest first) |
| Who are @x's newest followers? | `get_followers` | `GET /instagram/users/{user}/followers` (up to 25 a page, newest first) |
| Profile, counts, is it public, numeric id | `get_profile` | `GET /instagram/users/{user}` |
| Recent posts / reels with counts | `get_posts`, `get_reels` (`sort` recent or views) | `GET /instagram/users/{user}/posts`, `/reels?sort=views` |
| Account age, country, username changes | `get_account_details` | `GET /instagram/users/{user}/account-details` |
| Lookalike creators / competitors | `get_similar_accounts`, `tiktok_get_suggested` | `GET /instagram/users/{user}/related`, `/tiktok/users/{user}/suggested` |
| Counts for many posts at once | `get_post_stats` (1 to 20 posts, 1 credit) | `GET /instagram/posts/stats?ids=a,b,c` |
| Comments on a post | `get_comments`, `tiktok_get_comments` | `GET /instagram/posts/{post}/comments?sort=top\|newest`, `/tiktok/posts/{post}/comments` |
| Top posts for a hashtag | `get_hashtag_posts`, `tiktok_get_hashtag_posts` | `GET /instagram/hashtags/{tag}/posts`, `/tiktok/hashtags/{tag}/posts` |
| Posts using a sound | `get_audio_reels`, `tiktok_get_music_posts` | `GET /instagram/audio/{audio}/reels`, `/tiktok/music/{music}/posts` |
| Trending Reels audio | `get_trending_audio` | `GET /instagram/audio/trending` |
| Keyword search on TikTok | `tiktok_search` (`type`: top, users, videos, photo, live, music; `region`) | `GET /tiktok/search?q=&type=&region=` |
| TikTok video to text | `tiktok_get_transcript` | `GET /tiktok/post/transcript?url=` or `/tiktok/posts/{post}/transcript` |
| An Instagram link to ids | `resolve_instagram_url` (free) | `GET /instagram/resolve?url=` (free) |
| Balance, limits, key usage | `get_balance` (free) | `GET /account` (free) |

The full endpoint list with page sizes is in [reference/endpoints.md](reference/endpoints.md). Workflows for the five common jobs are in [reference/recipes.md](reference/recipes.md). Error codes and retry rules are in [reference/errors.md](reference/errors.md).

There is no transcript endpoint for Instagram Reels. If asked, say so and offer the reel's caption (`get_post`) instead.

## Calling the REST API

```bash
# Profile first: confirms the account is public and returns the numeric id
curl -s "https://api.handlehaul.com/v1/instagram/users/instagram" -H "X-Api-Key: $HANDLEHAUL_API_KEY"

# Then use the id (no lookup credit)
curl -s "https://api.handlehaul.com/v1/instagram/users/25025320/following" -H "X-Api-Key: $HANDLEHAUL_API_KEY"

# TikTok transcript by link (URL in the query, so no path encoding needed)
curl -s -G "https://api.handlehaul.com/v1/tiktok/post/transcript" \
  --data-urlencode "url=https://www.tiktok.com/@user/video/7300000000000000000" \
  -H "X-Api-Key: $HANDLEHAUL_API_KEY"
```

`{user}` is a numeric id or a handle; all digits means an id, so write `@12345` for an all-digit handle (or add `?by=username`). TikTok `{user}` also accepts a secUid. Instagram `{post}` is a shortcode, numeric id or URL-encoded instagram.com link.

Every success is `{ "data": ..., "pagination"?: {...}, "meta": {...} }`. Every error is `{ "error": { "code", "message", "request_id" }, "meta": { "credits_charged": 0 } }`.

## Pagination

List responses carry `pagination.next_cursor`, `pagination.has_more` and `pagination.page_size`. Pass `next_cursor` back as `cursor` (`?cursor=` in REST) until it is `null` or you have enough.

- Each page is a separate billed call. The newest rows are on page one, so stop as soon as the question is answered.
- Cursors are opaque and sealed: never build or edit one (that answers `400 invalid_cursor`). A cursor only works for the endpoint and account that issued it.
- `position` on follow lists keeps counting across pages.
- To get "the N most recent", compute pages = ceil(N / page size): 25 for Instagram followers, about 200 for Instagram following.

## Follow lists: read the meta

- `meta.order` is `"newest_first"` or `"unspecified"` on the rare call where only another order was available. If it is `unspecified`, do not describe positions as recency. `strict_order: true` always asks for newest first; if no newest-first list is available you get `meta.order: "unspecified"` or `503 order_unavailable`. Check `meta.order` and retry shortly.
- `meta.list_hidden: true` means the account hides that list: the page is empty, the list is not. Say the list is hidden, not that it is empty.
- TikTok follower and following lists are not documented as newest first. Do not claim recency for them.

## Cost and caching

- 1 credit per successful call or page. Cache hits, errors, `429` answers and sandbox calls cost 0. `resolve` and `account` are always free.
- `fresh: true` skips the cache and always charges. Use it only when the user needs data from this minute.
- A TikTok transcript for a video without captions still costs 1 credit and returns `available: false`.
- Before a large job, check the balance (`get_balance` / `GET /account`) and state the estimate: "about 12 pages, 12 credits".
- Prices: `https://handlehaul.com/pricing`.

## Errors in one line each

- Retry `429`, `502`, `503`, `504` with exponential backoff and jitter, honouring `Retry-After`. They are free.
- Do not retry `400`, `401`, `402`, `403`, `404`: the answer will not change. Explain it to the user instead.
- `private_account` and `user_not_found` (and `meta.list_hidden: true` on a success) are answers, not failures. Report them plainly.
- `insufficient_credits` / `key_quota_exceeded`: stop and tell the user to top up or raise the key's cap in the dashboard.
- Quote `request_id` when the user needs to contact support@handlehaul.com.
