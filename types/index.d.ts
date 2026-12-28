export type Choice = { key: string; label: string }

// One "Q1 - ..." question: its short title, the answer Claude suggests
// (its arrow line), any a/b/c options inside it, and the key of the option
// the suggestion names ('' when it names none).
export type Item = { id: string; title: string; suggestion: string; choices: Choice[]; pick: string }

// What the options section holds: the questions not yet answered from it.
export type View = {
  // The latest plain a/b/c options and the question they answer, until one is
  // pressed or they are skipped.
  question: string
  choices: Choice[]
  // The Q questions not yet sent or skipped, in the order they were first asked.
  items: Item[]
  // Item id → the answer picked for it.
  answers: Record<string, string>
  // The item whose own field is open, or ''.
  editing: string
  // How many such fields have been opened: each is drawn under a key of its own.
  opened: number
  // What that field holds, not yet its answer.
  draft: string
  // The bottom field: a note sent under the answers (with plain options alone,
  // the reply itself).
  note: string
}

// One turn of the main conversation: what was asked, and a one-line gist and
// a few lines of detail of what Claude did ('' until the summary lands).
export type Entry = {
  id: string
  at: number
  prompt: string
  // Who started the turn: the person, or the engine for a background task's
  // notice (its row reads 알림, its prompt the notice's summary).
  from: 'person' | 'notice'
  gist: string
  detail: string
  status: 'working' | 'done' | 'stopped'
}

// A box of the work diagram: a file or module this session built on.
export type DiagramNode = { id: string; label: string; note: string; status: 'new' | 'changed' | 'other' }

// An import or call from one box to another.
export type DiagramEdge = { from: string; to: string }

// One piece of the session's work, as the summary lists them in order: what
// it is, whether it is done, going on, or waiting on the person, and what it
// changed or where it stands.
export type Task = { name: string; status: 'done' | 'doing' | 'waiting'; detail: string }

export type Summary = {
  goal: string
  // What the session is doing or waiting on now.
  now: string
  decisions: string[]
  open: string[]
  tasks: Task[]
  nodes: DiagramNode[]
  edges: DiagramEdge[]
  // When it was made; 0 before the first.
  at: number
  isBusy: boolean
  // Why the last refresh made nothing, or ''.
  error: string
}

export type Stats = {
  startedAt: number
  turns: number
  // Turns since the summary was last refreshed.
  sinceSummary: number
  // Absolute paths Edit, Write and NotebookEdit changed, or git found changed
  // since `base`, first change first.
  files: string[]
  // The commit git compares the work tree with: the tree as the session found
  // it, or '' outside a repository.
  base: string
  // Absolute paths git did not track when the session began.
  untracked: string[]
}

export type Folded = {
  choices: boolean
  summary: boolean
  diagram: boolean
  log: boolean
  // The log entry shown whole, or ''.
  open: string
  // Closed by the person: no answer opens it again until /sidecar.
  isClosed: boolean
  // The diagram's tab: the flow of work, or the files it touched.
  tab: 'flow' | 'files'
}

// What the store keeps of one session so a resumed one draws its pane
// again, the questions still open among it.
export type Saved = {
  // The atoms' shape tags when it was saved.
  shape: string
  log: Entry[]
  summary: Summary
  stats: Stats
  folded: Folded
  view: View
}

declare module 'claude-code' {
  interface PluginState {
    'sidecar': {
      view: Shaped<View>
      log: Shaped<Entry[]>
      summary: Shaped<Summary>
      stats: Shaped<Stats>
      folded: Shaped<Folded>
    }
  }
}
