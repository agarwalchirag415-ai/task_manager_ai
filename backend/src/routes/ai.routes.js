import { Router } from 'express';
import {
  generateTask,
  planDayCtrl,
  parseTaskCtrl,
  refineCtrl,
  prioritizeCtrl,
  insightsCtrl,
  suggestTagsCtrl,
} from '../controllers/ai.controller.js';
import { validateBody } from '../middleware/validate.js';
import {
  generateTaskSchema,
  planDaySchema,
  parseTaskSchema,
  refineTaskSchema,
  prioritizeSchema,
  insightsSchema,
  suggestTagsSchema,
} from '../validators/ai.validator.js';

export const aiRouter = Router();

aiRouter.post('/generate', validateBody(generateTaskSchema), generateTask);
aiRouter.post('/plan-day', validateBody(planDaySchema), planDayCtrl);
aiRouter.post('/parse-task', validateBody(parseTaskSchema), parseTaskCtrl);
aiRouter.post('/refine', validateBody(refineTaskSchema), refineCtrl);
aiRouter.post('/prioritize', validateBody(prioritizeSchema), prioritizeCtrl);
aiRouter.post('/insights', validateBody(insightsSchema), insightsCtrl);
aiRouter.post('/suggest-tags', validateBody(suggestTagsSchema), suggestTagsCtrl);
