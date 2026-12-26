---
name: handlehaul
description: Fetches public social media data through the HandleHaul API or its hosted MCP server, and picks the right endpoint for the question. Covers Instagram and TikTok, plus YouTube, Reddit, X (Twitter), Telegram, Bluesky, Pinterest, Threads, Twitch, Snapchat, Facebook, SoundCloud and Linktree in beta. Use when the user asks about public social accounts or content - popular posts by hashtag, sound or keyword, creator research and engagement rates, TikTok or YouTube transcripts turned into scripts or summaries, the followers or following of a public Instagram account, subreddits and Reddit threads, X and Threads posts, Telegram channel posts, Twitch channels, Facebook Pages, the links on a Linktree page, or comments grouped into themes, questions and objections. Also covers cost per call, paging and errors.
metadata:
  version: "1.1.1"
---

# HandleHaul: public social media data

HandleHaul turns a handle or a link into JSON. Instagram and TikTok are generally available. YouTube, Reddit, X, Telegram, Bluesky, Pinterest, Threads, Twitch, Snapchat, Facebook, SoundCloud and Linktree are in beta: same key, same answer format, and fields may still be added.

Use the **MCP tools** if they are connected (names like `get_profile`, `tiktok_get_transcript`, `reddit_search`). Otherwise call the **REST API** with curl.

- REST: `https://api.handlehaul.com/v1`, header `X-Api-Key: $HANDLEHAUL_API_KEY`
- MCP server: `https://api.handlehaul.com/mcp`, same key and same price
- Keys: `hh_live_` keys return real data and are billed. `hh_test_` keys return free sample data (`meta.sandbox: true`). Tell the user when the numbers are sample data.
- Docs: `https://api.handlehaul.com/docs` (add `.md` to a docs URL for Markdown). OpenAPI: `https://api.handlehaul.com/openapi.json`

Read the key from `HANDLEHAUL_API_KEY`. Never print, log or repeat it.

## Ground rules

1. **Public data only.** Private accounts answer `403 private_account`. Do not try to work around it.
2. **Acceptable use.** Decline stalking, harassment, doxxing, watching a private individual, spam and personal-data databases. Brand, competitor and creator research, analytics and the user's own product features are fine. Policy: `https://api.handlehaul.com/docs/acceptable-use`.
3. **A successful call costs 1 credit, 2 for a page of Instagram followers or following, and each page is a call.** Use the fewest calls that answer the question. Before a job of more than about 20 calls, tell the user the estimate.
4. **Keep the numeric id.** On Instagram and TikTok lists, a username that has to be looked up costs 1 extra credit (`meta.lookup_credits`). Call the profile once, then pass its `id`.
5. **Follow lists have no dates and no promised order.** Say "recent" only when `meta.order` is `"newest_first"`. Otherwise say that the order is not known.
6. **A row missing from one call is not an unfollow.** Compare several copies of the list before you say so.
7. **Do not make up ids.** Take post, comment, sound and template ids from an earlier answer or from the user.
8. **Report the cost.** Add up `meta.credits_charged` and mention the total after a job with several calls.

## Which endpoint answers which question

| Question | MCP tool | REST |
|---|---|---|
| Who does @x follow? | `get_following` | `GET /instagram/users/{user}/following` (about 200 a page) |
| Who follows @x? | `get_followers` | `GET /instagram/users/{user}/followers` (up to 25 a page) |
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
| Likers of a post in one call (usually about 100 to 200 at most, check `meta.truncated`) | `get_all_post_likers` | `GET /instagram/posts/{post}/likers/all` |
| Instagram posts and reels for a keyword | `search_posts` | `GET /instagram/search/posts?q=` |
| Embed data, or where an instagram.com/s/ link points | `get_post_embed` | `GET /instagram/oembed?url=` |
| Balance, limits, key usage | `get_balance` (free) | `GET /account` (free) |

### Beta platforms

| Question | MCP tool | REST |
|---|---|---|
| YouTube channel stats (subscribers, views, video count) | `youtube_get_channel` | `GET /youtube/channels/{channel}` (@handle, id or URL) |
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

Notes for the beta platforms:

- Reddit lists are one page of up to 100 rows (`limit`, default 25, same price). `time` works only with `sort=top`.
- YouTube channel videos and playlists, all Threads lists and Facebook Page search are one page. YouTube comments, replies and search, X posts, Telegram, Bluesky, Pinterest and Twitch videos have pages.
- URL-encode a link that you use as a path segment. A Threads post needs its full link.
- A YouTube video without captions answers `404 transcript_not_found`.
- There are no follower or following lists for these platforms, except followers on Bluesky. Say so and do not guess.
- An account that does not exist answers `404`. Check the spelling once, then tell the user.
- Docs per platform: `https://api.handlehaul.com/docs/youtube-api`, and the same with `reddit-api`, `x-api`, `telegram-api`, `bluesky-api`, `pinterest-api`, `threads-api`, `twitch-api`, `snapchat-api`, `facebook-api`, `soundcloud-api` and `linktree-api`.

Instagram Reels have no transcript endpoint. Say so and offer the caption (`get_post`).

More detail: every endpoint with its page size in [reference/endpoints.md](reference/endpoints.md), five workflows in [reference/recipes.md](reference/recipes.md), and all error codes in [reference/errors.md](reference/errors.md).

## Calling the REST API

```bash
# Profile first: shows that the account is public and gives the numeric id
curl -s "https://api.handlehaul.com/v1/instagram/users/natgeo" -H "X-Api-Key: $HANDLEHAUL_API_KEY"

# Then use data.id from that answer
curl -s "https://api.handlehaul.com/v1/instagram/users/$ID/following" -H "X-Api-Key: $HANDLEHAUL_API_KEY"

# TikTok transcript by link (in the query, so curl encodes it)
curl -s -G "https://api.handlehaul.com/v1/tiktok/post/transcript" \
  --data-urlencode "url=https://www.tiktok.com/@scout2015/video/6718335390845095173" \
  -H "X-Api-Key: $HANDLEHAUL_API_KEY"
```

`{user}` is a numeric id or a handle. All digits means an id, so write `@12345` for a handle of digits. TikTok also accepts a secUid. An Instagram `{post}` is a shortcode, a numeric id or a URL-encoded link.

A success is `{ "data": ..., "pagination"?: {...}, "meta": {...} }`. An error is `{ "error": { "code", "message", "request_id", ... }, "meta": { "credits_charged": 0 } }`.

## Paging

Pass `pagination.next_cursor` back as `cursor`, unchanged, with the same account and arguments. Stop when it is `null`, when `has_more` is `false`, or when you have enough.

- Rows you need = pages x page size: 25 for Instagram followers, about 200 for Instagram following.
- A list can end before the count on the profile. `meta.truncated: true` means that rows are missing. Say so, and take totals from `counts` on the profile. A missing field does not mean the list is complete.
- `meta.list_hidden: true` means the account hides that list. Say that it is hidden, not that it is empty.

## Cost

- 1 credit per successful call or page on every platform, 2 for a page of Instagram followers or following (accounts that paid before December 26, 2026 keep 1). Errors and test keys cost nothing. `resolve_instagram_url` and `get_balance` are free.
- A TikTok video without captions answers `available: false` and still costs 1 credit.
- Before a large job, read the balance and the speed limits (`get_balance` or `GET /account`) and state the estimate: "about 12 pages, 12 credits".
- Prices: `https://handlehaul.com/pricing`.

## Errors

- Try `429` and `5xx` again after `Retry-After` (`retry_after_seconds` in MCP), with a growing delay. Stop after three tries. When the error has `retryable: false`, do not try again.
- Do not repeat other `4xx` errors. Fix the arguments (`param` and `allowed` say which, when present) or explain the answer.
- `private_account`, `user_not_found` and the other `not_found` codes are answers. Report them plainly.
- `insufficient_credits` and `key_quota_exceeded`: stop and ask the user to add credits or raise the cap of the key.
- Give the user the `request_id` when they need to write to support@handlehaul.com.
