# HandleHaul endpoint reference

Generated from `https://api.handlehaul.com/openapi.json`. Base URL `https://api.handlehaul.com/v1`, header `X-Api-Key`. All routes are `GET`.

Every route also takes `fresh=true` (skip the cache, always billed). List routes take `cursor` (except Reddit lists and one-page lists: YouTube channel videos and playlists, Threads, Facebook Page search). Instagram user routes take `by=username|id`. TikTok routes take `raw=true` (TikTok's own JSON in `data`, same price); beta routes always answer in HandleHaul's fields.

Instagram (41 endpoints) and TikTok (19) are generally available. YouTube, Reddit, X, Telegram, Bluesky, Pinterest, Threads, Twitch, Snapchat, Facebook, SoundCloud and Linktree are in beta: same key, envelope and credits; fields may still be added.

Cost: 1 credit per successful call or page unless marked free. On Instagram and TikTok, +1 credit when a username has to be looked up (`meta.lookup_credits`); numeric ids and TikTok secUids never pay it.

## Instagram: accounts

| Route | MCP tool | What it returns | Other parameters |
|---|---|---|---|
| `/instagram/users/by-username/{username}` | `get_profile` | Profile by username. The full public profile, including the numeric user id. 1 credit. |  |
| `/instagram/users/by-id/{id}` | `get_profile` | Profile by user id. The full public profile for a numeric user id. 1 credit. |  |
| `/instagram/users/{user}` | `get_profile` | Profile by username or id. Same as the two routes above; accepts either. 1 credit. |  |
| `/instagram/users/{user}/followers` | `get_followers` | Followers, newest first. Up to 25 accounts a page. 1 credit a page. | `strict_order` |
| `/instagram/users/{user}/following` | `get_following` | Following, newest first. Up to about 200 accounts a page, newest first. 1 credit a page (free from cache). | `strict_order` |
| `/instagram/users/{user}/posts` | `get_posts` | Recent posts. Newest posts first, about 12 a page. 1 credit a page. |  |
| `/instagram/search/users` | `search_users` | Search accounts by name. Up to about 40 results per search. 1 credit a page. | `q` required |
| `/instagram/users/{user}/reels` | `get_reels` | Reels of an account, newest first (or most viewed). 1 credit a page. Page size about 12. | `sort` (recent, views) |
| `/instagram/users/{user}/tagged` | `get_tagged_posts` | Posts the account is tagged in. 1 credit a page. Page size about 12. |  |
| `/instagram/users/{user}/reposts` | `get_reposts` | Posts the account reposted. 1 credit a page. Page size about 12. |  |
| `/instagram/users/{user}/longform` | `get_longform_videos` | Long-form videos from the profile's Features tab (separate from posts and reels). Most accounts have none. 1 credit a page. |  |
| `/instagram/users/{user}/stories` | `get_stories` | Live stories (last 24 hours). 1 credit a page. |  |
| `/instagram/users/{user}/highlights` | `get_highlights` | Story highlights of an account. 1 credit a page. |  |
| `/instagram/users/{user}/account-details` | `get_account_details` | When the account joined, its country and username changes. 1 credit. |  |
| `/instagram/users/{user}/related` | `get_similar_accounts` | Accounts similar to this one. 1 credit a page. Page size up to about 80. |  |
| `/instagram/users/{user}/following/search` | `search_following` | Search inside the accounts a user follows (does A follow B?). 1 credit a page, usually one page. | `q` required |

## Instagram: posts, comments, stories, highlights, Add Yours

| Route | MCP tool | What it returns | Other parameters |
|---|---|---|---|
| `/instagram/posts/stats` | `get_post_stats` | Like, comment and view counts for up to 20 posts in one call. 1 credit. | `ids` required |
| `/instagram/posts/{post}` | `get_post` | One post or reel by shortcode, id or URL. 1 credit. |  |
| `/instagram/posts/{post}/comments` | `get_comments` | Comments on a post. 1 credit a page. Page size about 15. | `sort` (top, newest) |
| `/instagram/posts/{post}/likers` | `get_post_likers` | Accounts that liked a post. 1 credit a page. Page size about 100. |  |
| `/instagram/posts/{post}/insights` | `get_post_insights` | Public insights for a post: likes, comments, type, creation time and whether it ran as a boosted ad. 1 credit. |  |
| `/instagram/posts/{post}/likers/all` | `get_all_post_likers` | Up to about 1,000 accounts that liked a post, in one call. 1 credit. |  |
| `/instagram/oembed` | `get_post_embed` | Embed data for a post or reel URL (oEmbed), or what an instagram.com/s/ share link points to. 1 credit. | `url` required |
| `/instagram/comments/{comment}/replies` | `get_comment_replies` | Replies to a comment. 1 credit a page. | `post` required |
| `/instagram/comments/{comment}/likers` | `get_comment_likers` | Accounts that liked a comment. 1 credit a page. |  |
| `/instagram/stories/{story}` | `get_story` | One story by id. 1 credit. |  |
| `/instagram/highlights/{highlight}` | `get_highlight_stories` | The stories inside a highlight. 1 credit a page. |  |
| `/instagram/add-yours/{template}` | `get_add_yours_template` | An Add Yours prompt (its id is `add_yours.template_id` on a story): its author, the prompt text and its start time. 1 credit. |  |
| `/instagram/add-yours/{template}/participants` | `get_add_yours_participants` | Accounts whose live story uses an Add Yours template. 1 credit a page. |  |
| `/instagram/add-yours/{template}/stories` | `get_add_yours_stories` | The Add Yours stories of up to 20 participants, in one call. 1 credit. | `user_ids` required |

## Instagram: hashtags, places, audio

| Route | MCP tool | What it returns | Other parameters |
|---|---|---|---|
| `/instagram/search/hashtags` | `search_hashtags` | Find hashtags. 1 credit a page. | `q` required |
| `/instagram/search/places` | `search_places` | Find places by name or near a point. 1 credit a page. | `q`, `lat`, `lng` |
| `/instagram/search/audio` | `search_audio` | Find songs and original audio. 1 credit a page. | `q` required |
| `/instagram/search/posts` | `search_posts` | Posts and reels for a keyword (Instagram top search results). 1 credit a page. Page size about 10. | `q` required |
| `/instagram/hashtags/{tag}` | `get_hashtag` | A hashtag and its post count. 1 credit. |  |
| `/instagram/hashtags/{tag}/posts` | `get_hashtag_posts` | Top posts for a hashtag. 1 credit a page. |  |
| `/instagram/places/{place}` | `get_place` | A place: name, category, address, contact. 1 credit. |  |
| `/instagram/places/{place}/posts` | `get_place_posts` | Top or recent posts tagged at a place. 1 credit a page. | `sort` (top, recent) |
| `/instagram/audio/trending` | `get_trending_audio` | Trending audio on Reels. 1 credit a page. |  |
| `/instagram/audio/{audio}` | `get_audio` | A song or original audio. 1 credit. |  |
| `/instagram/audio/{audio}/reels` | `get_audio_reels` | Reels that use an audio. 1 credit a page. |  |

## TikTok

| Route | MCP tool | What it returns | Other parameters |
|---|---|---|---|
| `/tiktok/users/{user}` | `tiktok_get_profile` | TikTok profile: bio, verified and private flags, follower, following, like and video counts. 1 credit. |  |
| `/tiktok/users/{user}/posts` | `tiktok_get_posts` | Videos and photo posts of a TikTok account, newest first. 1 credit a page. Page size about 16. |  |
| `/tiktok/users/{user}/reposts` | `tiktok_get_reposts` | Videos a TikTok account reposted. 1 credit a page. Page size up to 30. |  |
| `/tiktok/users/{user}/liked` | `tiktok_get_liked` | Videos a TikTok account liked (when its liked list is public). 1 credit a page. Page size about 16. |  |
| `/tiktok/users/{user}/followers` | `tiktok_get_followers` | Followers of a TikTok account. 1 credit a page. Page size about 30. |  |
| `/tiktok/users/{user}/following` | `tiktok_get_following` | Accounts a TikTok account follows. 1 credit a page. Page size about 30. |  |
| `/tiktok/users/{user}/playlists` | `tiktok_get_playlists` | Playlists of a TikTok account. 1 credit a page. |  |
| `/tiktok/users/{user}/stories` | `tiktok_get_stories` | Live stories of a TikTok account. 1 credit a page. |  |
| `/tiktok/users/{user}/suggested` | `tiktok_get_suggested` | Accounts TikTok suggests alongside this one (one page). 1 credit a page. Page size up to 30, one page. |  |
| `/tiktok/posts/{post}` | `tiktok_get_post` | One TikTok video or photo post by id or URL. 1 credit. |  |
| `/tiktok/posts/{post}/comments` | `tiktok_get_comments` | Comments on a TikTok post. 1 credit a page. Page size about 20. |  |
| `/tiktok/posts/{post}/transcript` | `tiktok_get_transcript` | Transcript of a TikTok video from its auto-captions. 1 credit. | `lang` |
| `/tiktok/comments/{comment}/replies` | `tiktok_get_comment_replies` | Replies to a TikTok comment. 1 credit a page. Page size about 3. | `post` required |
| `/tiktok/music/{music}` | `tiktok_get_music` | A TikTok sound: title, artist, duration and how many posts use it. 1 credit. |  |
| `/tiktok/music/{music}/posts` | `tiktok_get_music_posts` | Posts that use a TikTok sound. 1 credit a page. Page size up to 30. |  |
| `/tiktok/hashtags/{tag}` | `tiktok_get_hashtag` | A TikTok hashtag with its post and view counts. 1 credit. |  |
| `/tiktok/hashtags/{tag}/posts` | `tiktok_get_hashtag_posts` | Posts under a TikTok hashtag. 1 credit a page. Page size up to 30. |  |
| `/tiktok/search` | `tiktok_search` | Search TikTok: top videos, users, videos, photo posts, live streams or sounds. 1 credit a page. Page size about 10 to 12. | `q` required, `type` (top, users, videos, photo, live, music), `region` |
| `/tiktok/post/transcript` | `tiktok_get_transcript` | Transcript of a TikTok video, by url or id in the query. Same as /tiktok/posts/{post}/transcript. 1 credit. | `url`, `id`, `lang` |

## YouTube (beta)

`{channel}`: @handle, UC… channel id or youtube.com channel URL. `{video}`: 11-character id or a watch, youtu.be, /shorts/ or /embed/ link. `{playlist}`: PL…/UU… id or a URL with `list=`. URLs must be URL-encoded.

| Route | MCP tool | What it returns | Other parameters |
|---|---|---|---|
| `/youtube/channels/{channel}` | `youtube_get_channel` | Channel: title, handle, description, subscriber, view and video counts, avatar and banner. 1 credit. |  |
| `/youtube/channels/{channel}/videos` | `youtube_get_channel_videos` | Latest videos (about 30) or Shorts (up to about 48), newest first, one page. 1 credit. | `type` (videos, shorts) |
| `/youtube/playlists/{playlist}` | `youtube_get_playlist` | Videos in a playlist, up to 50, one page. 1 credit. |  |
| `/youtube/videos/{video}` | `youtube_get_video` | One video or Short: title, description, date, duration, tags and counts. 1 credit. |  |
| `/youtube/videos/{video}/comments` | `youtube_get_comments` | Comments, top or newest first. 1 credit a page. Page size about 20. | `sort` (top, newest) |
| `/youtube/videos/{video}/comments/{comment}/replies` | `youtube_get_comment_replies` | Replies to a comment, oldest first. 1 credit a page. Page size about 10 on the first page. |  |
| `/youtube/videos/{video}/transcript` | `youtube_get_transcript` | Transcript from the video's captions, with timed segments. 1 credit. | `lang` |
| `/youtube/search` | `youtube_search` | Search videos, channels or playlists. 1 credit a page. Page size 20. | `q` required, `type` (video, channel, playlist) |

## Reddit (beta)

`{subreddit}`: `python`, `r/python` or a reddit.com/r/ link. `{post}`: id (`1m4k2ab` or `t3_1m4k2ab`) or post link. `{username}`: `spez`, `u/spez` or a profile link. List routes return one page of up to 100 rows; `pagination.next_cursor` is always `null`.

| Route | MCP tool | What it returns | Other parameters |
|---|---|---|---|
| `/reddit/subreddits/{subreddit}` | `reddit_get_subreddit` | Name, id, description, weekly visitors and weekly contributions. 1 credit. |  |
| `/reddit/subreddits/{subreddit}/posts` | `reddit_get_subreddit_posts` | Posts: hot, new, top or rising. 1 credit. | `sort` (hot, new, top, rising), `time` (hour, day, week, month, year, all; with top), `limit` (1 to 100, default 25) |
| `/reddit/subreddits/{subreddit}/posts/{post}/comments` | `reddit_get_post_comments` | Comments on a post, replies included. 1 credit. | `limit` (1 to 100, default 25) |
| `/reddit/users/{username}` | `reddit_get_user` | Post and comment karma, cake day and avatar. 1 credit. |  |
| `/reddit/search` | `reddit_search` | Posts for a keyword. 1 credit. | `q` required, `limit` (1 to 100, default 25) |

## X (beta)

`{username}`: with or without @, or an x.com profile link. `{post}`: numeric id or an x.com/…/status/… link (URL-encoded).

| Route | MCP tool | What it returns | Other parameters |
|---|---|---|---|
| `/x/users/{username}` | `x_get_user` | Profile: name, bio, verification and exact follower, following and post counts. 1 credit. |  |
| `/x/users/{username}/posts` | `x_get_user_posts` | Latest posts and reposts, with likes, views, media and links. 1 credit a page. Page size about 20, up to 100. |  |
| `/x/posts/{post}` | `x_get_post` | One post: full text, author, counts, media, and the post it quotes or reposts. 1 credit. |  |

## Telegram, Bluesky, Pinterest (beta)

| Route | MCP tool | What it returns | Other parameters |
|---|---|---|---|
| `/telegram/channels/{channel}/posts` | `telegram_get_channel_posts` | Posts of a public channel (username, @username or t.me link), newest first: text, date and views. 1 credit a page. Page size about 20. |  |
| `/bluesky/users/{user}` | `bluesky_get_user` | Profile (handle, did:plc id or bsky.app link): name, bio, avatar and follower, following and post counts. 1 credit. |  |
| `/bluesky/users/{user}/posts` | `bluesky_get_user_posts` | Posts and reposts, newest first. 1 credit a page. Page size up to 100. |  |
| `/bluesky/users/{user}/followers` | `bluesky_get_user_followers` | Followers. 1 credit a page. Page size up to 100. |  |
| `/pinterest/users/{username}` | `pinterest_get_user` | Profile: name, bio, website and follower, board and pin counts. 1 credit. |  |
| `/pinterest/search` | `pinterest_search` | Pins for a keyword, with full-size images. 1 credit a page. Page size about 20. | `q` required |

## Threads (beta)

`{username}`: with or without @, or a threads.com profile link. `{post}`: the full threads.com or threads.net post link, URL-encoded (a post code alone is not enough). A Threads account that does not exist can answer a free `502 upstream_unavailable` that says it may not exist.

| Route | MCP tool | What it returns | Other parameters |
|---|---|---|---|
| `/threads/users/{username}` | `threads_get_user` | Profile: name, bio, bio links, avatar, verification, private flag and exact follower count. 1 credit. |  |
| `/threads/users/{username}/posts` | `threads_get_user_posts` | The latest few posts (usually 4 to 6, no older pages), newest first: text, date, likes, replies, reposts, quotes, shares and media. 1 credit. |  |
| `/threads/posts/{post}` | `threads_get_post` | One post with views, the author's follow-up posts in the thread and the top replies Threads shows first (up to about 30). 1 credit. |  |
| `/threads/search` | `threads_search` | Posts for a keyword, in Threads' own order (not by date). 1 credit. Page size about 10, one page. | `q` required |
| `/threads/search/users` | `threads_search_users` | Accounts by username or display name, with name, avatar and verification. 1 credit. Page size up to 10, one page. | `q` required |

## Twitch, Snapchat, Facebook, SoundCloud, Linktree (beta)

`{channel}`, `{username}`, `{profile}`: the name, or the platform's profile link (URL-encoded). `{spotlight}`: Spotlight id or snapchat.com/spotlight/ link. Facebook takes a Page or profile name, not a numeric id or profile.php link; a Facebook account that does not exist can answer a free `502 upstream_unavailable`. A Snapchat username with no public profile answers a free `404`.

| Route | MCP tool | What it returns | Other parameters |
|---|---|---|---|
| `/twitch/channels/{channel}` | `twitch_get_channel` | Channel: bio, exact follower count, partner status, live stream now (title, game, viewers), last stream, social links, 10 latest past broadcasts, 5 latest clips, up to 10 top clips, similar channels. 1 credit. |  |
| `/twitch/channels/{channel}/videos` | `twitch_get_channel_videos` | Past broadcasts, highlights and uploads: title, kind, date, duration, views, thumbnail, language and game. 1 credit a page. Page size 20. | `sort` (newest, views), `type` (archive, highlight, upload) |
| `/snapchat/users/{username}` | `snapchat_get_user` | Public profile: name, bio, website, category, subscriber count, related accounts, and when Snapchat shows them, highlights and Spotlight videos. 1 credit. |  |
| `/snapchat/spotlight/{spotlight}` | `snapchat_get_spotlight` | One Spotlight video: creator, caption, date, video file, views, likes, comments and shares. 1 credit. |  |
| `/facebook/profiles/{profile}` | `facebook_get_profile` | Public Page or profile: name, category, verification, bio, intro lines, website, email, phone, address, followers (as Facebook rounds them), rating text and review count. 1 credit. |  |
| `/facebook/search/pages` | `facebook_search_pages` | Pages by name: category, verification, exact like count and the linked Instagram account with its follower count. 1 credit. Page size up to 15, one page. | `q` required |
| `/soundcloud/users/{username}` | `soundcloud_get_user` | Profile: name, bio, city, country, verification and exact follower, following, track, playlist and like counts. 1 credit. |  |
| `/linktree/users/{username}` | `linktree_get_user` | Page: name, bio, avatar, every link in page order (title, URL, type) and the social links. 1 credit. |  |

## Utilities

| Route | MCP tool | What it returns | Other parameters |
|---|---|---|---|
| `/instagram/resolve` | `resolve_instagram_url` | Instagram URL to type, ids and the next tool to call (free) | `url` required |
| `/status` | `(none)` | Service status (no key) |  |
| `/account` | `get_balance` | Your balance and limits (free) |  |

Page sizes are approximate and set by the platform. The newest rows are on page one.
