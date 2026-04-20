import { HttpError } from '../utils/http-error.js';

export const notFound = (req, _res, next) => {
  next(HttpError.notFound(`Route not found: ${req.method} ${req.originalUrl}`));
};
