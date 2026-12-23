<a href="https://handlehaul.com"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/handlehaul/handlehaul-skill/main/.github/assets/logo-on-dark.png"><img src="https://raw.githubusercontent.com/handlehaul/handlehaul-skill/main/.github/assets/logo.png" alt="HandleHaul" width="233" height="48"></picture></a>

# HandleHaul skill for Claude

An [Agent Skill](https://docs.claude.com/en/docs/agents-and-tools/agent-skills/overview) that teaches Claude how to use the [HandleHaul API](https://api.handlehaul.com/docs), one API for public social media data: which endpoint answers which question, what each call costs, how to paginate and how to handle errors. It covers all 95 endpoints: Instagram (41) and TikTok (19), generally available, and YouTube (8), Reddit (5), X (3), Telegram (1), Bluesky (3), Pinterest (2), Threads (5), Twitch (2), Snapchat (2), Facebook (2), SoundCloud (1) and Linktree (1) in beta.

With the skill installed, Claude knows to:

- **Research what's going viral** by TikTok hashtag, sound or keyword, or Instagram hashtag and trending Reels audio, and rank the results by engagement.
- **Vet creators**: profile, recent reels and posts, median engagement, posting cadence, account age and country.
- **Turn TikTok and YouTube transcripts into scripts or summaries**, using timed segments to find the hook, setup and payoff.
- **Research Reddit, X, Telegram, Bluesky, Pinterest, Threads, Twitch, Snapchat, Facebook, SoundCloud and Linktree** (beta): subreddit posts and threads, X and Threads profiles and posts, Telegram channel posts, Bluesky profiles, Pinterest pins, Twitch channels and videos, Snapchat profiles and Spotlight videos, Facebook Pages, SoundCloud profiles and Linktree links.
- **Read follower and following lists** on Instagram, compare them by id, check `meta.order` before calling anything recent, and never call a single missing row an unfollow.
- **Mine comments** for recurring questions, objections and requests.
- **Spend carefully**: numeric ids instead of usernames, only the pages it needs, an estimate before large jobs and a total at the end.

The skill works with either route to the API:

- the hosted **MCP server** at `https://api.handlehaul.com/mcp` (setup: [handlehaul-mcp](https://github.com/handlehaul/handlehaul-mcp)), or
- the **REST API** with curl, using `HANDLEHAUL_API_KEY` from the environment.

You need a HandleHaul API key: <https://api.handlehaul.com/signup> (email code or Google). An `hh_test_…` sandbox key returns sample data at no cost for trying things out. Each successful call costs 1 credit on every platform; failed calls and cache hits are free. Plans, or pay as you go from $20 at $2.50 per 1,000 calls; see <https://handlehaul.com/pricing>.

## Contents

```
handlehaul/
├── SKILL.md                 # when to use it, ground rules, question → endpoint map
└── reference/
    ├── endpoints.md         # every route, its MCP tool, page size and parameters
    ├── recipes.md           # five workflows with call order and budgets
    └── errors.md            # every error code, retry policy, rate limits
```

Endpoint facts come from the public [OpenAPI spec](https://api.handlehaul.com/openapi.json) and the [docs](https://api.handlehaul.com/docs).

## Install

### Claude Code

Copy the `handlehaul` folder into your personal skills folder (available in every project):

```bash
git clone https://github.com/handlehaul/handlehaul-skill.git
mkdir -p ~/.claude/skills
cp -R handlehaul-skill/handlehaul ~/.claude/skills/
```

Or into a project's `.claude/skills/` folder to share it with everyone working in that repository. Then set your key:

```bash
export HANDLEHAUL_API_KEY=hh_live_your_key
```

For tool calls instead of curl, also connect the MCP server:

```bash
claude mcp add --transport http handlehaul https://api.handlehaul.com/mcp \
  --header "X-Api-Key: $HANDLEHAUL_API_KEY" --scope user
```

### Claude.ai and Claude Desktop

1. Build the zip (or download it from the repository's releases, when available):

   ```bash
   ./build.sh   # writes dist/handlehaul-skill.zip
   ```

2. In Claude, open **Settings → Capabilities → Skills**, choose **Upload skill** and select `dist/handlehaul-skill.zip`. Skills need code execution to be turned on.
3. Add the HandleHaul MCP server as a custom connector (setup in [handlehaul-mcp](https://github.com/handlehaul/handlehaul-mcp#claude-desktop)) so Claude can call the tools. The skill then tells it which tool to use. Do not paste a live key into a chat.

### Claude API

Upload the same folder through the Skills API and attach it to requests that use the code execution tool. See the [Agent Skills docs](https://docs.claude.com/en/docs/agents-and-tools/agent-skills/overview).

## Build

`build.sh` checks the frontmatter and writes `dist/handlehaul-skill.zip` with the `handlehaul/` folder at the root of the archive, the layout Claude.ai expects. It needs `zip`, which ships with macOS and most Linux distributions.

## Try it

> *"Using HandleHaul, find the 10 most-shared TikToks under #booktok this week and tell me what their hooks have in common."*

> *"Vet @natgeo on Instagram: median engagement on the last 12 reels and how often they post."*

> *"Who did @nasa follow most recently? Just the first page."*

> *"What were the top posts in r/espresso this week, and what do the comments on the top one complain about?"*

## Rules the skill follows

- Public data only. Private accounts are reported as private, never worked around.
- HandleHaul's [acceptable use policy](https://api.handlehaul.com/docs/acceptable-use) applies: no stalking, harassment, spam or personal-data databases.
- The API key is read from the environment or the MCP connector and never printed.

## Links

- Website: <https://handlehaul.com>
- API docs: <https://api.handlehaul.com/docs>
- MCP server: <https://github.com/handlehaul/handlehaul-mcp>
- JavaScript / TypeScript SDK: <https://github.com/handlehaul/handlehaul-js>
- Python SDK: <https://github.com/handlehaul/handlehaul-python>
- Status: <https://api.handlehaul.com/status>
- Support: support@handlehaul.com

## License

MIT. Use of the hosted API is subject to the [HandleHaul API terms](https://api.handlehaul.com/terms). HandleHaul is operated by Oxynlabs, LLC.
