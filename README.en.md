[한국어](README.md) | **English**

# sidecar

[![Release](https://img.shields.io/github/v/release/kaameo-lab/sidecar)](https://github.com/kaameo-lab/sidecar/releases/latest)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Claude Code 2.1.312](https://img.shields.io/badge/Claude%20Code-2.1.312%20mod-d97757.svg)](https://claude.com/blog/claude-code-mods)

**A pane that sits beside Claude Code.** When Claude offers options or asks questions, answer them with a button. See at a glance what this session decided and what is left, how the files you touched fit together, and what each turn did.

> **Language.** The pane's text and its model prompts are Korean, so the log lines and the summary come out in Korean. Option detection is tuned for Korean answers: lettered lists (`a)`, `b)`), `Q1 - …` blocks and lists near a `?` are taken in any language, but the cue words that offer a list without a `?` ("중에서", "골라", …) are Korean.

<p align="center">
  <img src="docs/media/demo.gif" alt="The sidecar pane beside a Claude Code conversation: Claude asks questions Q1 to Q4, buttons appear in the pane, an answer is picked for each and sent, and the summary fills in what is left to do (2x speed)" width="100%">
</p>

## Install

Inside Claude Code:

```
/plugin install sidecar --marketplace kaameo-lab/sidecar
/reload-plugins
/sidecar
```

<details>
<summary><strong>From a terminal, or from a clone</strong></summary>

```sh
claude plugin marketplace add kaameo-lab/sidecar
claude plugin install sidecar@kaameo-lab
```

To try it for one session without installing:

```sh
git clone https://github.com/kaameo-lab/sidecar
claude --plugin-dir ./sidecar
```

Update with `claude plugin update sidecar@kaameo-lab`, remove with `claude plugin uninstall sidecar@kaameo-lab`.

</details>

**Requirements**: checked with Claude Code 2.1.312. Mods are an early access feature of Claude Code, so their API may change between versions. Tracking changed files needs git (without it, only files changed by the Edit and Write tools are counted).

### Getting updates

New versions show up under [Releases](https://github.com/kaameo-lab/sidecar/releases). Auto-update is off by default for a marketplace you added yourself, such as kaameo-lab. Turn it on once for kaameo-lab under **Marketplaces** in `/plugin`: Claude Code then fetches a new version within ten minutes of your first message in a session, and loads it on the next launch or `/reload-plugins`. To update right away:

```sh
claude plugin update sidecar@kaameo-lab
```

then run `/reload-plugins` inside Claude Code.

## What you see

<!-- Full screen: docs/media/docked-session.png -->

| Section | What it shows | When it changes |
| --- | --- | --- |
| **선택지** (options) | The options and questions not yet answered, as buttons. Pressing one sends it as if you had typed it. A recommended answer is marked `✓추천`. | When an answer asks something new, and when you send or skip |
| **요약** (summary) | The session's goal, what it is doing now, what was decided, what is left, and the files changed this session | Every 3 turns, or when you press `↻ 갱신` |
| **작업 그림** (diagram) | Two tabs. **작업 흐름** (flow of work) lists the session's tasks in order, each `[끝]` done, `[진행]` going on or `[대기]` waiting, with what it changed and where it stands (the latest 6). **파일** (files) draws the files it created (green) or changed (yellow) as boxes and lines, each with what changed in it. | When the summary is refreshed |
| **로그** (log) | One row per turn: what you asked and what Claude did. Press a row to unfold its detail lines. | Each time a turn ends |

<p align="center">
  <img src="docs/media/summary.png" alt="The sidecar pane's summary (the goal, five decisions, the changed files, four open items), its diagram (run.py and the Gateway config files joined by boxes and lines), and its log (what was asked and what was done each turn)" width="560">
</p>

The pane opens when an interactive session starts and when an answer holds options. Its colours follow your Claude Code theme.

## Usage

| Command or key | What it does |
| --- | --- |
| `/sidecar` | Open the pane |
| `/sidecar close` | Close the pane. It stays closed, even when an answer holds options, until `/sidecar` opens it again. |
| `ctrl+x tab` | Move focus to the pane |
| `a` `b` `c` … | (With focus in the pane) pick a simple option |
| Press a section title | Fold or unfold the section |

### Formats taken as options

| Format | Example | Answer sent |
| --- | --- | --- |
| Lettered list | `a) 세션 쿠키` `b) JWT` | `b) JWT` |
| Numbered list | When a `?` is nearby, or the line right before offers it ("다음 중에서 고르시면", "방법은 두 가지") | `1) …` |
| Q block | `❓ Q1 - title: question` with `➡️ recommended answer` and `a) b)` under it | The `Q1: …` lines, sent together |
| Numbered questions | `1. 닫을까요?` `2. 만들까요?` closing the answer | The `1번: …` lines, sent together |
| Lettered headings | A paragraph under each `**A. option**`, ending with "어느 쪽으로 할까요?" | `a) option` |

Q blocks and numbered questions are answered one by one, by picking an option or by pressing `✎ 직접` and typing in the field that opens right under that question, and then sent together. Text you were typing stays as that question's answer when you move on to another. Once a question has an answer its button reads `✎ 수정` (edit), and pressing it opens the field with that answer in it, to add to or change. The bottom field is a **note to add** (덧붙일 말): what you write there goes out under the chosen answers after a blank line, and under the chosen option for simple options too. Below the dotted line after the last question, the text that will be sent is previewed in a bordered box, followed by a status line per question, the note field and the send buttons. When there are recommended answers, "모두 추천대로 보내기" (send all as recommended) works too. An option cut short by the pane's width sends only its key (`b`), so no text you did not see goes out in your name.

A question stays until you send it from sidecar. An answer that asks nothing (a turn a background task's notice started, say) leaves it, and new questions join after it. A number asked again (`Q2'`) takes its old place, and the answer you picked for it goes if it now reads otherwise. "고른 것만 보내기" (send only the picked) takes out only what it sent. You can pick and send while a turn runs; the answer goes in once that turn ends. A question you answered by typing in the prompt stays, so clear it with its own `넘기기` (skip) or `모두 지우기` (clear all) under the list. Of simple options only the latest stay, and under Q blocks they show as buttons that only press.

## What it touches

| What it does | How |
| --- | --- |
| Writes one log line per turn | One Haiku call (`$.model.complete`), sent the turn's first request line and its answer. |
| Writes the summary and the diagram | One fork of the current session (`$.model.fork`) every 3 turns, or on `↻ 갱신`. The forked conversation is sent a summary prompt with the last answer and the list of changed files. |
| Finds the changed files | Runs `git`, and nothing else, with `$.process.run`: only the five commands [below](#commands-it-runs). Their output goes only into the pane and the store below. It does not change the work tree, the index or the stash list. |
| Saves and restores the pane | Per session, the log (last 30 rows), the summary, the changed files, and the questions not yet answered with the answers picked for them, in a store of sidecar's own inside the Claude Code settings folder. Only the latest 20 sessions are kept. The session id (`$.session.id`) is used only as this store's key (`session:<id>`). |
| Sends answers | With `$.prompt.submit`, only when you press a button. What it sends is what the preview box shows: the options picked or answers typed, and the note added. It never adds the session id, the file list, the log or the summary. |
| Moves focus to a field | With `$.ui.focus` and `$.ui.open` (`focus`), only when you press a `✎` button. Text you have begun in the prompt keeps the focus there, and `$.ui.toast` says so. |

Model calls go out through the Claude Code account you are using, and no other network requests are made. git, too, runs only on this computer. `claude plugin validate .` shows exactly what it hooks and calls.

### Commands it runs

It runs these when a session starts, when a turn of the main conversation ends, and before making a summary. It waits up to 5 seconds for each, and moves on if the folder is not a git repository or a command fails.

| Command | Why |
| --- | --- |
| `git rev-parse --show-toplevel` | Finds the repository's root |
| `git ls-files --others --exclude-standard --full-name -z` | The untracked files. Those there when the session began are left out; new ones count. |
| `git stash create` | Keeps the work tree as the session found it, as a commit object only. No ref points at it, so nothing appears in the stash list. |
| `git rev-parse HEAD` | Takes HEAD as the base when nothing is uncommitted |
| `git diff --name-only --no-renames -z <base>` | The names of the files changed since the base, which is the commit id one of the two commands above gave. |

### Hooks

| Event | What it does |
| --- | --- |
| `session.start` | Registers `/sidecar`, restores the saved pane, settles the git base, opens the pane |
| `session.end` | Saves the pane. On `/clear` or `/resume` it empties the pane. |
| `ui.close` | When you close the sidecar pane, remembers it, so the pane does not open by itself until `/sidecar` |
| `command.run` (`/sidecar`) | Opens the pane, or closes it with `close` |
| `turn.start` | Adds a log row for each turn of the main conversation |
| `tool.call` (Edit, Write, NotebookEdit) | Records the path a successful call changed |
| `turn.complete` | Adds the questions an answer asks after the ones still open, writes the log line, finds the changed files, summarises every 3 turns |
| `ui.render` (`Pane`) | Draws the sidecar pane |

No hook blocks or changes an event or a call made by other code; each passes it on as it came. `command.run` and `ui.render` answer only sidecar's own command and pane.

## What is a guess

- **Option detection is a heuristic.** It misses what does not fit the formats above, and rarely takes a list of steps as options. The formats were measured against local conversation logs (some two thousand answers), and only the ones with few false hits went in.
- **The summary and the diagram are written by a model.** The changed files come from tool calls and git, but the goal, the decisions, and the boxes and lines are the model's reading of the conversation.

## Troubleshooting

**The pane does not open.** Run `/sidecar` after `/reload-plugins`. In a narrow terminal Claude Code may not place a pane it opens by itself; `/sidecar` always opens it.

**Options are not picked up.** Check that the answer fits the [formats table](#formats-taken-as-options). If it fits and still is not picked up, please open an [issue](https://github.com/kaameo-lab/sidecar/issues) with that answer.

**A question I answered is still there.** When you answer by typing in the prompt, sidecar cannot tell which question you answered, so it leaves them all. Clear it with `넘기기` or `모두 지우기`.

**The pane is empty after a resume.** A session started fresh with `claude --resume` is restored. After `/clear` or `/resume` inside Claude Code the pane starts empty. Sessions from before 0.4.0 have nothing saved.

**The changed files are empty.** Outside a git repository only files changed by the Edit and Write tools are counted.

## Layout

| File | What it holds |
| --- | --- |
| [`hooks/register.tsx`](hooks/register.tsx) | Event hooks, state, saving and restoring, drawing the pane |
| [`hooks/parse.ts`](hooks/parse.ts) | Finding options and questions in an answer |
| [`hooks/digest.ts`](hooks/digest.ts) | The log and summary prompts, and reading what the model returns |
| [`hooks/diagram.ts`](hooks/diagram.ts) | Drawing the diagram as boxes and lines (a tree when narrow) |
| [`hooks/width.ts`](hooks/width.ts) | Width counting that takes Hangul as two cells |
| [`tests/`](tests) | Tests of the pure functions, and pane tests drawn on terminal and desktop |

## Development

```sh
claude --plugin-dir .            # load it; reload after changes
claude plugin test .
claude plugin validate .
npx -p typescript@5.6.3 tsc --noEmit -p .
```

GitHub Actions runs the tests and validation on pull requests and on main, and when a pull request that raises the version is merged into main, it tags that version and makes its Release. Rules and structure are in [CLAUDE.md](CLAUDE.md). Bugs and suggestions go to [GitHub Issues](https://github.com/kaameo-lab/sidecar/issues).

## License

[MIT](LICENSE)
