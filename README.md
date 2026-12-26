<a href="https://handlehaul.com"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/handlehaul/handlehaul-skill/main/.github/assets/logo-on-dark.png"><img src="https://raw.githubusercontent.com/handlehaul/handlehaul-skill/main/.github/assets/logo.png" alt="HandleHaul" width="233" height="48"></picture></a>

The [HandleHaul](https://handlehaul.com) agent skill: it teaches Claude to get public social media data, from 14 platforms. For Claude Code:

```bash
git clone https://github.com/handlehaul/handlehaul-skill.git
mkdir -p ~/.claude/skills && cp -R handlehaul-skill/handlehaul ~/.claude/skills/
export HANDLEHAUL_API_KEY=<your key>
```

Ask "How many followers does @natgeo have on Instagram?" and Claude makes this call:

```bash
curl -s "https://api.handlehaul.com/v1/instagram/users/natgeo" -H "X-Api-Key: $HANDLEHAUL_API_KEY"
```

```json
{
  "data": { "id": "87873026", "username": "natgeo", "is_private": false, "counts": { "followers": 34026, "following": 426, "posts": 56 } },
  "meta": { "request_id": "req_...", "credits_charged": 0 }
}
```

(Shortened, with sample data from a test key.) The skill knows which endpoint answers a question, what a call costs, how to page and what to do with an error. It works with the [REST API](https://api.handlehaul.com/docs) and with the [MCP server](https://github.com/handlehaul/handlehaul-mcp).

## API key

Create a key at [api.handlehaul.com/signup](https://api.handlehaul.com/signup) and set it as `HANDLEHAUL_API_KEY`. The key spends your credits, so do not paste it into a chat or a file you commit. The skill reads it from the environment and does not print it.

## Setup

### Claude Code

The commands above install it for all your projects. To share it with a team, copy the `handlehaul` folder to `.claude/skills/` in the repository. To use tools instead of curl, also add the MCP server:

```bash
claude mcp add --transport http handlehaul https://api.handlehaul.com/mcp \
  --header "X-Api-Key: $HANDLEHAUL_API_KEY" --scope user
```

### Claude.ai and Claude Desktop

1. Run `./build.sh`. It writes `dist/handlehaul-skill.zip`.
2. In Claude, open **Settings**, **Capabilities**, **Skills**, choose **Upload skill** and pick the zip. Skills need code execution to be on.
3. Add the MCP server ([how to](https://github.com/handlehaul/handlehaul-mcp#claude-desktop)), so that Claude can make the calls.

### Claude API

Upload the `handlehaul` folder with the Skills API. See the [Agent Skills docs](https://docs.claude.com/en/docs/agents-and-tools/agent-skills/overview).

## Errors

Failed calls are free. The skill tells Claude which errors are answers ("this account is private"), which ones to fix, and which ones to try again. The list is in [errors.md](handlehaul/reference/errors.md).

## Retries

`429` and `5xx` answers are tried again after `Retry-After`, three times at most. Other `4xx` errors are not repeated.

## Paging

Each page of a list is one billed call, so say how much you need. For a job of more than about 20 calls, the skill tells Claude to give you an estimate first. [Prices](https://handlehaul.com/pricing).

- A list can end early. `meta.truncated` is `true` when the API knows that rows are missing.
- Follow lists do not promise an order, and have no dates.

## Platforms

Instagram and TikTok, and in beta YouTube, Reddit, X, Telegram, Bluesky, Pinterest, Threads, Twitch, Snapchat, Facebook, SoundCloud and Linktree. Every endpoint is in [endpoints.md](handlehaul/reference/endpoints.md). [recipes.md](handlehaul/reference/recipes.md) has five workflows. Things to ask:

- "Find 10 TikToks under #booktok with many shares and tell me what their openings have in common."
- "What is the median engagement of @natgeo on its last 12 reels?"
- "What were the top posts in r/espresso this week, and what do the comments on the first one say?"

Public data only. The [acceptable use policy](https://api.handlehaul.com/docs/acceptable-use) applies: no stalking, harassment, spam or personal-data databases.

## Test keys

Keys that start with `hh_test_` return sample data and cost nothing. Claude tells you when an answer is sample data.

## Links

- [API docs](https://api.handlehaul.com/docs) and [OpenAPI document](https://api.handlehaul.com/openapi.json)
- [MCP server](https://github.com/handlehaul/handlehaul-mcp), [JavaScript SDK and CLI](https://github.com/handlehaul/handlehaul-js) and [Python SDK](https://github.com/handlehaul/handlehaul-python)
- [Changelog](CHANGELOG.md)
- Support: [support@handlehaul.com](mailto:support@handlehaul.com)

HandleHaul is operated by Oxynlabs, LLC and is not affiliated with Instagram, Meta, TikTok, YouTube, Google, Reddit, X, Telegram, Bluesky, Pinterest, Threads, Twitch, Snapchat, Facebook, SoundCloud or Linktree.

MIT © Oxynlabs, LLC. The API is covered by the [API terms](https://api.handlehaul.com/terms).
