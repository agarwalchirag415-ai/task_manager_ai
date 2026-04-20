import { randomUUID } from 'node:crypto';
import { TaskDocument } from '../models/task.model.js';

const toDto = (doc) => (doc ? doc.toJSON() : null);

export class MongoTaskRepository {
  async list() {
    const docs = await TaskDocument.find().sort({ createdAt: -1 }).exec();
    return docs.map(toDto);
  }

  async getById(id) {
    return toDto(await TaskDocument.findById(id).exec());
  }

  async create(input) {
    const doc = await TaskDocument.create({
      _id: input.id ?? randomUUID(),
      title: input.title,
      description: input.description ?? '',
      priority: input.priority ?? 'medium',
      dueDate: input.dueDate ?? null,
      status: input.status ?? 'pending',
      subtasks: Array.isArray(input.subtasks) ? [...input.subtasks] : [],
      tags: Array.isArray(input.tags) ? [...input.tags] : [],
    });
    return toDto(doc);
  }

  async update(id, patch) {
    const { completed, ...rest } = patch;
    const update = { ...rest };
    if (typeof completed === 'boolean') {
      update.status = completed ? 'completed' : 'pending';
    }
    const doc = await TaskDocument.findByIdAndUpdate(id, update, {
      new: true,
      runValidators: true,
    }).exec();
    return toDto(doc);
  }

  async remove(id) {
    const { deletedCount } = await TaskDocument.deleteOne({ _id: id }).exec();
    return deletedCount > 0;
  }
}
