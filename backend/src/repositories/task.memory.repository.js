import { randomUUID } from 'node:crypto';

const clone = (obj) => JSON.parse(JSON.stringify(obj));

export class InMemoryTaskRepository {
  constructor() {
    this.tasks = new Map();
  }

  async list() {
    return [...this.tasks.values()]
      .map(clone)
      .sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt));
  }

  async getById(id) {
    const task = this.tasks.get(id);
    return task ? clone(task) : null;
  }

  async create(input) {
    const now = new Date().toISOString();
    const task = {
      id: input.id ?? randomUUID(),
      title: input.title,
      description: input.description ?? '',
      priority: input.priority ?? 'medium',
      dueDate: input.dueDate ?? null,
      status: input.status ?? 'pending',
      subtasks: Array.isArray(input.subtasks) ? [...input.subtasks] : [],
      tags: Array.isArray(input.tags) ? [...input.tags] : [],
      createdAt: now,
      updatedAt: now,
    };
    this.tasks.set(task.id, task);
    return clone(task);
  }

  async update(id, patch) {
    const existing = this.tasks.get(id);
    if (!existing) return null;
    const updated = {
      ...existing,
      ...patch,
      id: existing.id,
      createdAt: existing.createdAt,
      updatedAt: new Date().toISOString(),
    };
    if (typeof patch.completed === 'boolean') {
      updated.status = patch.completed ? 'completed' : 'pending';
      delete updated.completed;
    }
    this.tasks.set(id, updated);
    return clone(updated);
  }

  async remove(id) {
    return this.tasks.delete(id);
  }
}
