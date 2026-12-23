---
name: handlehaul
description: Fetches public social media data through the HandleHaul API or its hosted MCP server - Instagram and TikTok, plus YouTube, Reddit, X (Twitter), Telegram, Bluesky, Pinterest, Threads, Twitch, Snapchat, Facebook, SoundCloud and Linktree in beta - and picks the right endpoint for the question. Use when the user asks about public social accounts or content - viral research by hashtag, sound or keyword, creator vetting and engagement rates, TikTok or YouTube transcripts turned into scripts or summaries, who an Instagram account followed or was followed by most recently, subreddit and Reddit thread research, X and Threads posts, Telegram channel posts, Twitch channels, Facebook Pages, a creator's Linktree links, or mining comments for themes, questions and objections. Covers cost per call, pagination and error handling.
---

# HandleHaul: public social media data

HandleHaul is one API for public social media data: it turns a handle into JSON. Instagram (41 endpoints) and TikTok (19) are generally available. YouTube (8), Reddit (5), X (3), Telegram (1), Bluesky (3), Pinterest (2), Threads (5), Twitch (2), Snapchat (2), Facebook (2), SoundCloud (1) and Linktree (1) are in beta: same key, same response envelope, same credits, and routes and fields stable enough to build on (fields may still be added). Use it through the **MCP tools** if they are connected (tool names like `get_following`, `tiktok_get_transcript`, `youtube_get_transcript`, `reddit_search`), otherwise through the **REST API** with curl.

- REST base URL: `https://api.handlehaul.com/v1`, header `X-Api-Key: $HANDLEHAUL_API_KEY`
- MCP server: `https://api.handlehaul.com/mcp` (same key, same price)
- Keys: `hh_live_…` is billed; `hh_test_…` returns free sample data (`meta.sandbox: true`). Say so if the user is on a test key: the numbers are not real.
- Docs: `https://api.handlehaul.com/docs` (add `.md` to any docs URL for Markdown). OpenAPI: `https://api.handlehaul.com/openapi.json`

Never print, log or echo the API key. Read it from `HANDLEHAUL_API_KEY`.

## Ground rules

1. **Public data only.** Private accounts answer `403 private_account` (free). Do not try to work around it.
2. **Acceptable use.** No stalking, harassment, doxxing, monitoring a private individual who would not expect it, spam or building personal-data databases. Decline those requests. Brand, competitor and creator research, analytics and the user's own product features are fine. Policy: `https://api.handlehaul.com/docs/acceptable-use`.
3. **Every successful call or page costs 1 credit.** Plan the smallest number of calls that answers the question, and tell the user the estimate before jobs over about 20 calls.
4. **Use numeric ids after the first lookup.** On Instagram and TikTok user and list endpoints, a username HandleHaul has to look up adds 1 credit (`meta.lookup_credits`). Call the profile once, keep `id`, pass the id afterwards.
5. **No follow dates exist.** Instagram does not share when a follow happened. Lists never carry a timestamp, and their order is not promised.
6. **Never call a row missing from one page an unfollow.** A page can occasionally be one row short. Confirm over several calls before saying anyone unfollowed.
7. **Report cost.** Every response has `meta.credits_charged` and `meta.credits_remaining`. Sum `credits_charged` and mention the total at the end of multi-call work.

## Which endpoint answers which question

| Question | MCP tool | REST |
|---|---|---|
| Who does @x follow? | `get_following` | `GET /instagram/users/{user}/following` (~200 a page, no order promised) |
| Who follows @x? | `get_followers` | `GET /instagram/users/{user}/followers` (up to 25 a page, no order promised) |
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
| Does @a follow @b? | `search_following` | `GET /instagram/users/{user}/following/search?q=` |
| All likers of a post at once (up to ~1,000) | `get_all_post_likers` | `GET /instagram/posts/{post}/likers/all` |
| Instagram posts and reels for a keyword | `search_posts` | `GET /instagram/search/posts?q=` |
| Embed data, or where an instagram.com/s/ link points | `get_post_embed` | `GET /instagram/oembed?url=` |
| Balance, limits, key usage | `get_balance` (free) | `GET /account` (free) |

### Beta platforms

| Question | MCP tool | REST |
|---|---|---|
| YouTube channel stats (subscribers, views, video count) | `youtube_get_channel` | `GET /youtube/channels/{channel}` (@handle, UC… id or URL) |
| A channel's latest videos or Shorts | `youtube_get_channel_videos` | `GET /youtube/channels/{channel}/videos?type=videos\|shorts` (one page) |
| One YouTube video's details and counts | `youtube_get_video` | `GET /youtube/videos/{video}` |
| YouTube video to text | `youtube_get_transcript` | `GET /youtube/videos/{video}/transcript?lang=` |
| YouTube comments and replies | `youtube_get_comments`, `youtube_get_comment_replies` | `GET /youtube/videos/{video}/comments?sort=top\|newest`, `/comments/{comment}/replies` |
| Videos in a playlist / keyword search on YouTube | `youtube_get_playlist`, `youtube_search` | `GET /youtube/playlists/{playlist}`, `/youtube/search?q=&type=video\|channel\|playlist` |
| What a subreddit is about, its size | `reddit_get_subreddit` | `GET /reddit/subreddits/{subreddit}` |
| Hot / new / top / rising posts in a subreddit | `reddit_get_subreddit_posts` | `GET /reddit/subreddits/{subreddit}/posts?sort=&time=&limit=` |
| A Reddit thread's comments | `reddit_get_post_comments` | `GET /reddit/subreddits/{subreddit}/posts/{post}/comments?limit=` |
| Reddit posts about a keyword | `reddit_search` | `GET /reddit/search?q=&limit=` |
| A Reddit account's karma and age | `reddit_get_user` | `GET /reddit/users/{username}` |
| X (Twitter) profile and exact counts | `x_get_user` | `GET /x/users/{username}` |
| An X account's latest posts / one X post | `x_get_user_posts`, `x_get_post` | `GET /x/users/{username}/posts`, `/x/posts/{post}` |
| Posts of a public Telegram channel | `telegram_get_channel_posts` | `GET /telegram/channels/{channel}/posts` |
| Bluesky profile, posts, followers | `bluesky_get_user`, `bluesky_get_user_posts`, `bluesky_get_user_followers` | `GET /bluesky/users/{user}`, `/posts`, `/followers` |
| Pinterest profile / pins for a keyword | `pinterest_get_user`, `pinterest_search` | `GET /pinterest/users/{username}`, `/pinterest/search?q=` |
| Threads profile and exact follower count / an account's latest few posts | `threads_get_user`, `threads_get_user_posts` | `GET /threads/users/{username}`, `/posts` (latest 4 to 6, one page) |
| One Threads post with its top replies | `threads_get_post` | `GET /threads/posts/{post}` (full threads.com link, URL-encoded) |
| Threads posts or accounts for a keyword | `threads_search`, `threads_search_users` | `GET /threads/search?q=`, `/threads/search/users?q=` |
| Twitch channel: followers, live now, recent videos and clips | `twitch_get_channel` | `GET /twitch/channels/{channel}` |
| A Twitch channel's videos | `twitch_get_channel_videos` | `GET /twitch/channels/{channel}/videos?sort=newest\|views&type=archive\|highlight\|upload` |
| Snapchat public profile / one Spotlight video | `snapchat_get_user`, `snapchat_get_spotlight` | `GET /snapchat/users/{username}`, `/snapchat/spotlight/{spotlight}` |
| Facebook Page or profile details | `facebook_get_profile` | `GET /facebook/profiles/{profile}` (page name or link; not numeric ids or profile.php links) |
| Facebook Pages by name, with the linked Instagram account | `facebook_search_pages` | `GET /facebook/search/pages?q=` |
| SoundCloud profile and exact counts | `soundcloud_get_user` | `GET /soundcloud/users/{username}` |
| Every link on a Linktree page | `linktree_get_user` | `GET /linktree/users/{username}` |

Beta notes:

- Reddit list routes return one page of up to 100 rows (`limit`, default 25, same price at any limit); `pagination.next_cursor` is always `null`. `time` works only with `sort=top`.
- YouTube channel videos and playlists, every Threads list (posts and both searches) and Facebook Page search are one page; YouTube comments, replies and search, X posts, Telegram, Bluesky, Pinterest and Twitch video lists page with `cursor`.
- A link used as a path segment (a YouTube, X, Reddit, Threads or other profile or post URL) must be URL-encoded. A Threads post needs its full link; the post code alone is not enough.
- Every beta route takes `fresh=true`. Beta routes always answer in HandleHaul's own fields (`raw=true` is ignored there).
- HandleHaul has no follower or following route for YouTube, Reddit, X, Telegram, Pinterest, Threads, Twitch, Snapchat, Facebook, SoundCloud or Linktree; on Bluesky it has followers only. Say so rather than guessing.
- A Threads or Facebook account that does not exist can answer `502 upstream_unavailable` (free) with a message that it may not exist: retry once at most, then tell the user the account may not exist. A Snapchat username with no public profile answers a free `404`.
- Per-platform docs: `https://api.handlehaul.com/docs/youtube-api` (and `/docs/reddit-api`, `/docs/x-api`, `/docs/telegram-api`, `/docs/bluesky-api`, `/docs/pinterest-api`, `/docs/threads-api`, `/docs/twitch-api`, `/docs/snapchat-api`, `/docs/facebook-api`, `/docs/soundcloud-api`, `/docs/linktree-api`).

The full endpoint list with page sizes is in [reference/endpoints.md](reference/endpoints.md). Workflows for the five common jobs are in [reference/recipes.md](reference/recipes.md). Error codes and retry rules are in [reference/errors.md](reference/errors.md).

There is no transcript endpoint for Instagram Reels. If asked, say so and offer the reel's caption (`get_post`) instead. TikTok and YouTube videos do have transcripts.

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

- Each page is a separate billed call. Posts, reels and videos have the newest rows on page one, so stop as soon as the question is answered.
- Cursors are opaque and sealed: never build or edit one (that answers `400 invalid_cursor`). A cursor only works for the endpoint and account that issued it.
- `position` on follow lists keeps counting across pages.
- To get N rows, compute pages = ceil(N / page size): 25 for Instagram followers, about 200 for Instagram following.

## Follow lists: read the meta

- Instagram follow lists do not promise an order. `meta.order` says what order each page came in: `"newest_first"` or `"unspecified"`. If it is `unspecified`, do not describe positions as recency: say the order is unknown. To find new follows, compare whole lists by `id`. Newest-first access is on request (support@handlehaul.com).
- `meta.list_hidden: true` means the account hides that list: the page is empty, the list is not. Say the list is hidden, not that it is empty.
- TikTok follower and following lists are not documented as newest first. Do not claim recency for them.

## Cost

- 1 credit per successful call or page, on every platform, beta included. Errors, `429` answers and sandbox calls cost 0. `resolve` and `account` are always free.
- `fresh: true` skips the cache. Use it only when the user needs data from this minute.
- A TikTok transcript for a video without captions still costs 1 credit and returns `available: false`.
- Before a large job, check the balance (`get_balance` / `GET /account`) and state the estimate: "about 12 pages, 12 credits".
- Plans, or pay as you go from $20 at $2.50 per 1,000 calls ($2.00 per 1,000 for extra credits on a plan). Prepaid credits last 6 months from purchase, and unused plan credits roll over one month. Prices: `https://handlehaul.com/pricing`.

## Errors in one line each

- Retry `429`, `502`, `503`, `504` with exponential backoff and jitter, honouring `Retry-After`. They are free.
- Do not retry `400`, `401`, `402`, `403`, `404`: the answer will not change. Explain it to the user instead.
- `private_account` and `user_not_found` (and `meta.list_hidden: true` on a success) are answers, not failures. Report them plainly.
- `insufficient_credits` / `key_quota_exceeded`: stop and tell the user to top up or raise the key's cap in the dashboard.
- Quote `request_id` when the user needs to contact support@handlehaul.com.
