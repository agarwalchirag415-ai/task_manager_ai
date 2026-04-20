import { Router } from 'express';
import {
  createTask,
  deleteTask,
  getTask,
  listTasks,
  updateTask,
} from '../controllers/task.controller.js';
import { validateBody } from '../middleware/validate.js';
import {
  createTaskSchema,
  updateTaskSchema,
} from '../validators/task.validator.js';

export const taskRouter = Router();

taskRouter.get('/', listTasks);
taskRouter.post('/', validateBody(createTaskSchema), createTask);
taskRouter.get('/:id', getTask);
taskRouter.put('/:id', validateBody(updateTaskSchema), updateTask);
taskRouter.delete('/:id', deleteTask);
