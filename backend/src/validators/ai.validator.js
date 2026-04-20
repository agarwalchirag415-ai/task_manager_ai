import { z } from 'zod';

const priority = z.enum(['low', 'medium', 'high']);
const status = z.enum(['pending', 'completed']);

const taskSummary = z.object({
  id: z.string(),
  title: z.string(),
  priority,
  dueDate: z.string().nullable().optional(),
  status: status.optional(),
});

export const generateTaskSchema = z.object({
  title: z.string().trim().min(1).max(200),
  context: z.string().trim().max(500).optional(),
});

export const planDaySchema = z.object({
  tasks: z.array(taskSummary).max(200),
  timezone: z.string().trim().max(64).optional(),
});

export const parseTaskSchema = z.object({
  input: z.string().trim().min(1).max(500),
});

export const refineTaskSchema = z.object({
  task: z.object({
    title: z.string().trim().min(1).max(200),
    description: z.string().max(2000).optional(),
    priority: priority.optional(),
    dueDate: z.string().nullable().optional(),
    subtasks: z.array(z.string()).max(20).optional(),
    tags: z.array(z.string()).max(10).optional(),
  }),
  instruction: z.string().trim().min(1).max(500),
});

export const prioritizeSchema = z.object({
  tasks: z.array(taskSummary).max(200),
});

export const insightsSchema = z.object({
  tasks: z
    .array(
      taskSummary.extend({
        createdAt: z.string().optional(),
        updatedAt: z.string().optional(),
      }),
    )
    .max(500),
});

export const suggestTagsSchema = z.object({
  title: z.string().trim().min(1).max(200),
  description: z.string().trim().max(1000).optional(),
});
