import OpenAI from 'openai';
import { env } from '../config/env.js';
import { HttpError } from '../utils/http-error.js';

let client = null;

const getClient = () => {
  if (!env.openai.apiKey) return null;
  client ??= new OpenAI({ apiKey: env.openai.apiKey });
  return client;
};

const callJson = async ({ system, user, temperature = 0.3 }) => {
  const openai = getClient();
  if (!openai) return { ok: false };

  try {
    const completion = await openai.chat.completions.create({
      model: env.openai.model,
      temperature,
      response_format: { type: 'json_object' },
      messages: [
        { role: 'system', content: system },
        { role: 'user', content: user },
      ],
    });
    const raw = completion.choices?.[0]?.message?.content ?? '{}';
    return { ok: true, parsed: JSON.parse(raw) };
  } catch (err) {
    console.error('[ai] call failed', err);
    throw HttpError.internal('AI request failed');
  }
};

// --- Utils -----------------------------------------------------------------

const clip = (s, n) =>
  typeof s === 'string' ? s.trim().slice(0, n) : '';
const strList = (arr, itemMax = 80, max = 10) =>
  (Array.isArray(arr) ? arr : [])
    .filter((x) => typeof x === 'string')
    .map((s) => s.trim())
    .filter(Boolean)
    .map((s) => s.slice(0, itemMax))
    .slice(0, max);
const parsePriority = (p) =>
  ['low', 'medium', 'high'].includes(p) ? p : 'medium';
const parseIsoDate = (s) => {
  if (typeof s !== 'string' || !s) return null;
  const d = new Date(s);
  return Number.isNaN(d.getTime()) ? null : d.toISOString();
};

// --- 1. Task description + subtasks (existing) ----------------------------

const GENERATE_PROMPT = `You expand a short task title into two DISTINCT outputs: a description and a list of subtasks. They must not overlap in content.

Respond ONLY as JSON: {"description": string, "subtasks": string[]}

description — the "what & why":
- 1–2 sentences, <= 240 chars, present tense.
- State the goal, outcome, or context of the task (what success looks like, why it matters, or what it covers).
- MUST NOT list, enumerate, or paraphrase the steps.
- MUST NOT start with imperative verbs like "Do", "Complete", "Break", "Execute".
- No phrases like "by doing X, then Y" or "including A, B, C".

subtasks — the "how":
- 3–6 imperative action steps, each <= 80 chars, no numbering/bullets.
- Each must be a concrete, executable action (verb-first: "Draft…", "Review…", "Send…").
- Together they form a how-to; individually they should not repeat the description.

Hard rule: no subtask string may appear in the description, and the description must not read like a summary of the subtasks.`;

export const generateTaskDetails = async ({ title, context }) => {
  const user = context ? `Title: ${title}\nContext: ${context}` : `Title: ${title}`;
  const result = await callJson({ system: GENERATE_PROMPT, user });

  if (!result.ok) {
    return {
      description:
        `A task covering "${title}". Set OPENAI_API_KEY on the server to get a tailored description and action plan here.`,
      subtasks: [
        'Draft the desired outcome in one line',
        'List required inputs or information',
        'Schedule a focused block to start',
        'Check progress against the outcome',
        'Mark complete and log learnings',
      ],
      source: 'mock',
    };
  }
  return {
    description: clip(result.parsed.description, 500),
    subtasks: strList(result.parsed.subtasks, 80, 8),
    source: 'openai',
  };
};

// --- 2. Plan my day --------------------------------------------------------

const PLAN_DAY_PROMPT = `You build a day plan from a list of tasks.
Respond ONLY as JSON:
{
  "summary": string,           // 1-2 sentences overview of the day
  "items": [{
    "taskId": string,          // must match an input task id
    "position": number,        // 1-based order
    "rationale": string        // <= 120 chars, why this position
  }],
  "focusBlock": string         // optional suggestion like "Deep-work 9-11am", <= 60 chars
}
Rules:
- Prioritize overdue > due today > high priority > due soon.
- Include only pending tasks. At most 8 items.
- Use concise, encouraging tone.`;

export const planDay = async ({ tasks = [], timezone }) => {
  const pending = tasks.filter((t) => t.status !== 'completed');
  const compact = pending.map((t) => ({
    id: t.id,
    title: t.title,
    priority: t.priority,
    dueDate: t.dueDate ?? null,
  }));
  const user = `Today: ${new Date().toISOString()}${
    timezone ? `\nTimezone: ${timezone}` : ''
  }\nTasks:\n${JSON.stringify(compact, null, 2)}`;

  const result = await callJson({ system: PLAN_DAY_PROMPT, user });

  if (!result.ok) {
    const sorted = [...pending].sort((a, b) => {
      const pr = { high: 0, medium: 1, low: 2 };
      const da = a.dueDate ? new Date(a.dueDate).getTime() : Infinity;
      const db = b.dueDate ? new Date(b.dueDate).getTime() : Infinity;
      if (da !== db) return da - db;
      return (pr[a.priority] ?? 1) - (pr[b.priority] ?? 1);
    });
    return {
      summary: sorted.length
        ? `You have ${sorted.length} pending task${sorted.length > 1 ? 's' : ''}. Start with the most time-sensitive and work downward.`
        : 'Your slate is empty. Enjoy the space or add something new.',
      items: sorted.slice(0, 8).map((t, i) => ({
        taskId: t.id,
        position: i + 1,
        rationale:
          t.dueDate && new Date(t.dueDate) < new Date()
            ? 'Overdue — address first.'
            : t.priority === 'high'
              ? 'High priority.'
              : 'Keep momentum.',
      })),
      focusBlock: 'Deep-work block 9:30–11:00',
      source: 'mock',
    };
  }

  const parsed = result.parsed;
  const ids = new Set(compact.map((t) => t.id));
  const items = (Array.isArray(parsed.items) ? parsed.items : [])
    .filter((x) => x && ids.has(x.taskId))
    .slice(0, 8)
    .map((x, i) => ({
      taskId: x.taskId,
      position: Number.isFinite(x.position) ? x.position : i + 1,
      rationale: clip(x.rationale, 200),
    }));
  return {
    summary: clip(parsed.summary, 400),
    items,
    focusBlock: clip(parsed.focusBlock, 100) || null,
    source: 'openai',
  };
};

// --- 3. Natural-language task parsing --------------------------------------

const PARSE_TASK_PROMPT = `Parse a natural-language task description into structured fields.
Respond ONLY as JSON:
{
  "title": string,                               // <= 120 chars
  "description": string,                         // <= 240 chars, "" if none
  "priority": "low" | "medium" | "high",
  "dueDate": string | null,                      // ISO-8601 date (YYYY-MM-DD) or null
  "subtasks": string[],                          // 0-6 items
  "tags": string[],                              // 0-5 short lowercase tags
  "confidence": number                           // 0-1
}
Rules:
- Today's date is provided. Resolve relative dates (tomorrow, Friday, next week) to ISO.
- Infer priority from words like "urgent", "asap", "important" → high.
- Keep subtasks only if user mentioned them; otherwise [].
- Tags describe category (e.g. "work", "health", "personal").`;

export const parseTaskInput = async ({ input }) => {
  const today = new Date().toISOString().slice(0, 10);
  const user = `Today: ${today}\nInput: ${input}`;
  const result = await callJson({
    system: PARSE_TASK_PROMPT,
    user,
    temperature: 0.2,
  });

  if (!result.ok) {
    return {
      title: clip(input, 120),
      description: '',
      priority: /\b(urgent|asap|important|critical)\b/i.test(input)
        ? 'high'
        : 'medium',
      dueDate: null,
      subtasks: [],
      tags: [],
      confidence: 0.3,
      source: 'mock',
    };
  }
  const p = result.parsed;
  return {
    title: clip(p.title, 200) || clip(input, 200),
    description: clip(p.description, 500),
    priority: parsePriority(p.priority),
    dueDate: parseIsoDate(p.dueDate),
    subtasks: strList(p.subtasks, 80, 8),
    tags: strList(p.tags, 24, 5).map((t) => t.toLowerCase()),
    confidence:
      typeof p.confidence === 'number'
        ? Math.max(0, Math.min(1, p.confidence))
        : 0.7,
    source: 'openai',
  };
};

// --- 4. Refine a task via instruction --------------------------------------

const REFINE_PROMPT = `You refine an existing task based on a user instruction.
Respond ONLY as JSON with the fields you want to change (omit unchanged fields):
{
  "title"?: string,
  "description"?: string,
  "priority"?: "low"|"medium"|"high",
  "dueDate"?: string|null,   // ISO date or null to clear
  "subtasks"?: string[],     // full replacement list if provided
  "tags"?: string[],
  "explanation": string      // <= 140 chars summary of what you changed
}
Rules:
- Only include fields you actually change.
- Keep tone consistent with the original task.
- Don't invent deadlines unless asked.`;

export const refineTask = async ({ task, instruction }) => {
  const user = `Task:\n${JSON.stringify(task, null, 2)}\nInstruction: ${instruction}`;
  const result = await callJson({
    system: REFINE_PROMPT,
    user,
    temperature: 0.4,
  });

  if (!result.ok) {
    return {
      explanation:
        'AI is in mock mode. Set OPENAI_API_KEY to refine tasks with real suggestions.',
      source: 'mock',
    };
  }
  const p = result.parsed;
  const out = { source: 'openai', explanation: clip(p.explanation, 240) };
  if (typeof p.title === 'string') out.title = clip(p.title, 200);
  if (typeof p.description === 'string') out.description = clip(p.description, 500);
  if (p.priority) out.priority = parsePriority(p.priority);
  if ('dueDate' in p) out.dueDate = p.dueDate === null ? null : parseIsoDate(p.dueDate);
  if (Array.isArray(p.subtasks)) out.subtasks = strList(p.subtasks, 80, 8);
  if (Array.isArray(p.tags)) out.tags = strList(p.tags, 24, 5).map((t) => t.toLowerCase());
  return out;
};

// --- 5. Auto-prioritize backlog --------------------------------------------

const PRIORITIZE_PROMPT = `Review a list of tasks and suggest priority changes.
Respond ONLY as JSON:
{
  "proposals": [{
    "taskId": string,
    "suggestedPriority": "low"|"medium"|"high",
    "rationale": string     // <= 120 chars
  }]
}
Rules:
- Only include tasks where the suggested priority differs from current.
- Consider urgency, impact, overdue-ness, deadlines.
- Max 20 proposals.`;

export const prioritizeBacklog = async ({ tasks = [] }) => {
  const pending = tasks.filter((t) => t.status !== 'completed');
  const compact = pending.map((t) => ({
    id: t.id,
    title: t.title,
    currentPriority: t.priority,
    dueDate: t.dueDate ?? null,
  }));
  const user = `Today: ${new Date().toISOString()}\nTasks:\n${JSON.stringify(
    compact,
    null,
    2,
  )}`;
  const result = await callJson({ system: PRIORITIZE_PROMPT, user });

  const byId = new Map(pending.map((t) => [t.id, t]));

  if (!result.ok) {
    const now = Date.now();
    const proposals = pending
      .filter((t) => {
        if (!t.dueDate) return false;
        const due = new Date(t.dueDate).getTime();
        return due < now && t.priority !== 'high';
      })
      .map((t) => ({
        taskId: t.id,
        currentPriority: t.priority,
        suggestedPriority: 'high',
        rationale: 'Overdue — suggest bumping to high.',
      }))
      .slice(0, 20);
    return { proposals, source: 'mock' };
  }

  const parsed = result.parsed;
  const proposals = (Array.isArray(parsed.proposals) ? parsed.proposals : [])
    .filter((p) => byId.has(p.taskId))
    .map((p) => ({
      taskId: p.taskId,
      currentPriority: byId.get(p.taskId).priority,
      suggestedPriority: parsePriority(p.suggestedPriority),
      rationale: clip(p.rationale, 200),
    }))
    .filter((p) => p.suggestedPriority !== p.currentPriority)
    .slice(0, 20);

  return { proposals, source: 'openai' };
};

// --- 6. Weekly insights ----------------------------------------------------

const INSIGHTS_PROMPT = `Produce a weekly reflection from a user's task history.
Respond ONLY as JSON:
{
  "summary": string,            // 2-3 sentence narrative
  "wins": string[],             // 2-4 bullets, short
  "misses": string[],           // 0-3 bullets, short
  "suggestions": string[]       // 2-4 actionable bullets for next week
}
Rules:
- Be specific, reference task titles sparingly.
- Encouraging but honest tone.`;

export const weeklyInsights = async ({ tasks = [] }) => {
  const total = tasks.length;
  const completed = tasks.filter((t) => t.status === 'completed').length;
  const pending = total - completed;
  const completionRate = total === 0 ? 0 : completed / total;

  const sample = tasks.slice(0, 40).map((t) => ({
    title: t.title,
    priority: t.priority,
    status: t.status,
    dueDate: t.dueDate ?? null,
  }));
  const user = `Stats: ${completed}/${total} completed (${Math.round(
    completionRate * 100,
  )}%)
Tasks:
${JSON.stringify(sample, null, 2)}`;

  const result = await callJson({ system: INSIGHTS_PROMPT, user });

  if (!result.ok) {
    return {
      summary:
        total === 0
          ? 'No tasks tracked yet. Start adding tasks to build your weekly picture.'
          : `You completed ${completed} of ${total} tasks (${Math.round(
              completionRate * 100,
            )}%). Keep up the rhythm.`,
      wins: completed > 0 ? [`Closed ${completed} tasks`] : [],
      misses: pending > 0 ? [`${pending} tasks still open`] : [],
      suggestions: [
        'Review the oldest pending task and either do it or drop it.',
        'Batch similar tasks to reduce context switching.',
      ],
      stats: { total, completed, pending, completionRate },
      source: 'mock',
    };
  }

  const p = result.parsed;
  return {
    summary: clip(p.summary, 600),
    wins: strList(p.wins, 140, 6),
    misses: strList(p.misses, 140, 6),
    suggestions: strList(p.suggestions, 160, 6),
    stats: { total, completed, pending, completionRate },
    source: 'openai',
  };
};

// --- 7. Suggest tags -------------------------------------------------------

const TAG_PROMPT = `Suggest 2-4 concise lowercase tags for a task.
Respond ONLY as JSON: {"tags": string[]}
Rules:
- Each tag <= 20 chars, lowercase, single word or hyphenated.
- Tags describe category (e.g. "work", "health", "errand", "side-project").`;

export const suggestTags = async ({ title, description }) => {
  const user = `Title: ${title}${description ? `\nDescription: ${description}` : ''}`;
  const result = await callJson({
    system: TAG_PROMPT,
    user,
    temperature: 0.5,
  });

  if (!result.ok) {
    const t = `${title} ${description ?? ''}`.toLowerCase();
    const guesses = [];
    if (/\b(meeting|call|sync|email)\b/.test(t)) guesses.push('work');
    if (/\b(gym|run|workout|doctor|health)\b/.test(t)) guesses.push('health');
    if (/\b(buy|shop|grocer)\b/.test(t)) guesses.push('errand');
    if (/\b(study|read|learn|course)\b/.test(t)) guesses.push('learning');
    if (guesses.length === 0) guesses.push('general');
    return { tags: guesses, source: 'mock' };
  }
  return {
    tags: strList(result.parsed.tags, 24, 5).map((t) => t.toLowerCase()),
    source: 'openai',
  };
};
