import { asyncHandler } from '../utils/async-handler.js';
import { taskService } from '../services/task.service.js';

export const listTasks = asyncHandler(async (_req, res) => {
  const tasks = await taskService.listTasks();
  res.json({ data: tasks });
});

export const getTask = asyncHandler(async (req, res) => {
  const task = await taskService.getTask(req.params.id);
  res.json({ data: task });
});

export const createTask = asyncHandler(async (req, res) => {
  const task = await taskService.createTask(req.body);
  res.status(201).json({ data: task });
});

export const updateTask = asyncHandler(async (req, res) => {
  const task = await taskService.updateTask(req.params.id, req.body);
  res.json({ data: task });
});

export const deleteTask = asyncHandler(async (req, res) => {
  await taskService.deleteTask(req.params.id);
  res.status(204).send();
});
