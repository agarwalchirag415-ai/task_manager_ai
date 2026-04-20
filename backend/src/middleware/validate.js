import { HttpError } from '../utils/http-error.js';

export const validateBody = (schema) => (req, _res, next) => {
  const result = schema.safeParse(req.body);
  if (!result.success) {
    return next(
      HttpError.badRequest('Validation failed', result.error.flatten()),
    );
  }
  req.body = result.data;
  next();
};
