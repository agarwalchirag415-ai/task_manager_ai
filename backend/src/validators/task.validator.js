import { z } from 'zod';

export const PRIORITIES = ['low', 'medium', 'high'];

const isoDate = z
  .union([z.string().datetime({ offset: true }), z.string().date()])
  .transform((v) => new Date(v).toISOString())
  .nullable()
  .optional();

const subtasks = z
  .array(z.string().trim().min(1).max(200))
  .max(20)
  .optional();

const tags = z
  .array(z.string().trim().toLowerCase().min(1).max(24))
  .max(10)
  .optional();

export const createTaskSchema = z.object({
  id: z.string().uuid().optional(),
  title: z.string().trim().min(1, 'title is required').max(200),
  description: z.string().trim().max(2000).default(''),
  priority: z.enum(PRIORITIES).default('medium'),
  dueDate: isoDate,
  status: z.enum(['pending', 'completed']).default('pending'),
  subtasks,
  tags,
});

export const updateTaskSchema = z
  .object({
    title: z.string().trim().min(1).max(200).optional(),
    description: z.string().trim().max(2000).optional(),
    priority: z.enum(PRIORITIES).optional(),
    dueDate: isoDate,
    status: z.enum(['pending', 'completed']).optional(),
    completed: z.boolean().optional(),
    subtasks,
    tags,
  })
  .refine((v) => Object.keys(v).length > 0, {
    message: 'At least one field must be provided',
  });
