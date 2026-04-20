import { Router } from 'express';
import { taskRouter } from './task.routes.js';
import { aiRouter } from './ai.routes.js';

export const apiRouter = Router();

apiRouter.get('/health', (_req, res) => {
  res.json({ status: 'ok', uptime: process.uptime() });
});

apiRouter.use('/tasks', taskRouter);
apiRouter.use('/ai', aiRouter);
