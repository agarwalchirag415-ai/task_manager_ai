import { asyncHandler } from '../utils/async-handler.js';
import {
  generateTaskDetails,
  planDay,
  parseTaskInput,
  refineTask,
  prioritizeBacklog,
  weeklyInsights,
  suggestTags,
} from '../services/ai.service.js';

const jsonOk = (res, data) => res.json({ data });

export const generateTask = asyncHandler(async (req, res) =>
  jsonOk(res, await generateTaskDetails(req.body)),
);

export const planDayCtrl = asyncHandler(async (req, res) =>
  jsonOk(res, await planDay(req.body)),
);

export const parseTaskCtrl = asyncHandler(async (req, res) =>
  jsonOk(res, await parseTaskInput(req.body)),
);

export const refineCtrl = asyncHandler(async (req, res) =>
  jsonOk(res, await refineTask(req.body)),
);

export const prioritizeCtrl = asyncHandler(async (req, res) =>
  jsonOk(res, await prioritizeBacklog(req.body)),
);

export const insightsCtrl = asyncHandler(async (req, res) =>
  jsonOk(res, await weeklyInsights(req.body)),
);

export const suggestTagsCtrl = asyncHandler(async (req, res) =>
  jsonOk(res, await suggestTags(req.body)),
);
