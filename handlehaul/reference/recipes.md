# Recipes

Five common jobs, with the calls in order and what each costs. Tool names are MCP; the REST route is in brackets. Costs assume no cache hits; repeats within the cache window are free.

## Contents

1. Viral research by hashtag, sound or keyword
2. Creator vetting and engagement
3. Transcripts to scripts
4. Followers and following, newest first
5. Comment mining

---

## 1. Viral research by hashtag, sound or keyword

**Goal:** find the posts that are working right now in a niche, and what they have in common.

**TikTok, by hashtag**

1. `tiktok_get_hashtag` (`/tiktok/hashtags/{tag}`, tag without `#`): post count and view count tell you how big the niche is. 1 credit.
2. `tiktok_get_hashtag_posts` (`/tiktok/hashtags/{tag}/posts`): up to 30 posts a page. Pass a name or the numeric id from step 1. 1 credit a page. Two or three pages are usually enough.
3. Rank client-side. The API does not sort these by views; you do. Useful columns: `counts.views`, `counts.likes`, `counts.comments`, `counts.shares`, `counts.saves`, `created_at`, `duration_seconds`, `music`, `hashtags`.

**TikTok, by sound:** `tiktok_get_music` (`/tiktok/music/{music}`, id or tiktok.com/music URL) for title and how many posts use it, then `tiktok_get_music_posts` (up to 30 a page).

**TikTok, by keyword:** `tiktok_search` (`/tiktok/search?q=&type=videos&region=US`). `type` is one of `top`, `users`, `videos`, `photo`, `live`, `music`; `region` is a 2-letter country code (default US). About 10 to 12 results a page.

**Instagram:** `get_hashtag_posts` (`/instagram/hashtags/{tag}/posts`) for top posts under a hashtag; `get_trending_audio` (`/instagram/audio/trending`) for sounds trending on Reels, then `get_audio_reels` (`/instagram/audio/{audio}/reels`) for the reels using one; `search_audio` to find a sound by name.

**Useful metrics**

- Engagement per view (TikTok): `(likes + comments + shares + saves) / views`.
- Share rate and save rate separately: shares and saves signal content people pass on or come back to.
- Views per day since `created_at`, so a 2-day-old post is not compared with a 2-month-old one.
- Counts can be `null` when a platform hides them. Leave those rows out of averages and say how many were excluded.

**Budget example:** 1 hashtag call + 3 pages of posts = 4 credits for about 90 TikToks.

---

## 2. Creator vetting and engagement

**Goal:** decide whether a creator is a fit: real reach, real engagement, consistent output, the right audience.

**Instagram**

1. `get_profile` (`/instagram/users/{user}`): `counts.followers`, `counts.following`, `counts.posts`, `is_verified`, `is_private`, `is_business`, `category`, `external_url`. Keep the numeric `id` for every later call (saves the lookup credit). 1 credit.
2. `get_reels` with `sort: recent` (`/instagram/users/{id}/reels`), and/or `get_posts` (`/instagram/users/{id}/posts`): about 12 a page. One or two pages gives the last 12 to 24 pieces. 1 credit a page.
3. `get_account_details` (`/instagram/users/{id}/account-details`): join month and year, country, number of username changes. 1 credit.
4. Optional: `get_similar_accounts` (`/instagram/users/{id}/related`) for lookalike creators to compare against, and a page of `get_comments` on one or two recent posts to see whether comments are real conversation.

**TikTok**

1. `tiktok_get_profile` (`/tiktok/users/{user}`): follower, following, like and video counts, verified and private flags, numeric id and secUid. Use the id or secUid afterwards.
2. `tiktok_get_posts` (`/tiktok/users/{id}/posts`): about 16 a page, newest first.

**What to compute and report**

- Engagement rate per post: `(likes + comments) / followers` for Instagram; `(likes + comments + shares + saves) / views` for TikTok. Report the **median**, not the mean, so one viral post does not hide a weak baseline.
- Median views on recent reels or videos against follower count.
- Posting cadence: gaps between `taken_at` / `created_at` dates.
- Red flags worth mentioning (not proof of anything): very low median engagement for the follower count, sudden spikes on a single post, frequent username changes, generic repeated comments.

**Budget example:** profile + 2 pages of reels + account details = 4 credits per Instagram creator (5 if the first call used a username that needed a lookup).

---

## 3. Transcripts to scripts

**Goal:** turn TikTok videos that performed well into a script outline the user can adapt.

1. Find candidates with recipe 1 or `tiktok_get_posts`. Prefer posts where `has_captions` is true: transcripts come from TikTok's captions.
2. `tiktok_get_transcript` (`/tiktok/post/transcript?url=` or `/tiktok/posts/{post}/transcript`): pass the post id or the tiktok.com video link. Optional `lang` (e.g. `en`); the default is the video's original language. 1 credit.
3. Check `available`. If `false`, the video has no captions yet: the call still cost 1 credit, so do not retry right away. Pick another video.
4. Use `segments` (`start`, `end`, `text`, in seconds) to find the hook (first 2 to 3 seconds), the setup, the payoff and the call to action. `languages` lists other caption languages you can request with `lang`.
5. Write a new script that keeps the structure and pacing, in the user's voice and on the user's topic. Do not hand back someone else's transcript as the user's script.

There is no transcript endpoint for Instagram Reels. Offer the caption from `get_post` instead.

**Budget example:** 5 transcripts = 5 credits.

---

## 4. Followers and following, newest first

**Goal:** answer "who did @x follow recently" or "who are @x's newest followers" on Instagram.

1. `get_profile` once to confirm the account is public and get the numeric `id`. If it answers `private_account`, stop: the list is not available.
2. `get_following` (`/instagram/users/{id}/following`): about 200 accounts a page, position 1 = most recent follow. Or `get_followers` (`/instagram/users/{id}/followers`): up to 25 a page, newest follower first.
3. Read `meta.order`. Only describe positions as recency when it is `"newest_first"`. For a job where order matters, pass `strict_order: true` (`?strict_order=true`): it always asks for newest first, and if no newest-first list is available you get `meta.order: "unspecified"` or `503 order_unavailable`. Check `meta.order` and retry shortly.
4. Read `meta.list_hidden`. If `true`, the account hides that list: say so, do not report it as empty.
5. Page only as far as needed: the newest rows are on page one. The 50 newest followers = 2 pages; the 200 most recent follows = 1 page.

**Rules to state to the user**

- Instagram does not share follow dates. HandleHaul gives the order, never a time.
- A page can occasionally be one row short. Never report an unfollow from a single comparison. Compare several snapshots taken over time and only call it an unfollow when the account is consistently absent.
- TikTok `tiktok_get_followers` / `tiktok_get_following` (about 30 a page) are not documented as newest first. Do not describe their order as recency.

**Budget example:** profile (1, +1 if a username had to be looked up) + 1 following page = 2 to 3 credits for the ~200 most recent follows.

---

## 5. Comment mining

**Goal:** pull what an audience is saying: recurring questions, objections, requests, language they use.

**Instagram**

1. Get the post: `get_post` accepts a shortcode, numeric id or instagram.com URL; `resolve_instagram_url` (free) turns any Instagram link into ids.
2. `get_comments` (`/instagram/posts/{post}/comments?sort=top|newest`): about 15 a page. `top` for the comments people engaged with most, `newest` for the latest reaction.
3. For threads that matter (high `reply_count`), `get_comment_replies` (`/instagram/comments/{comment}/replies?post={post}`): the post is required.

**TikTok**

1. `tiktok_get_comments` (`/tiktok/posts/{post}/comments`): top-level comments in TikTok's order, about 20 a page, with `like_count` and `reply_count`.
2. `tiktok_get_comment_replies` (`/tiktok/comments/{comment}/replies?post={post}`): about 3 a page, so only expand the few threads that matter.

**Analysis**

- Group comments into themes (questions, objections, praise, requests, complaints) and count each. Quote 1 to 3 short examples per theme.
- Weight by `like_count`: a question with 400 likes speaks for many people.
- Keep authors out of the output unless the user needs them; the point is themes, not people. Do not build lists of commenters for outreach (acceptable use forbids it).

**Budget example:** 5 pages of top comments on 4 posts = 20 credits for about 300 Instagram comments.
