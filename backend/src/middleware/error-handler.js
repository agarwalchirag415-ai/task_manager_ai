import { HttpError } from '../utils/http-error.js';
import { isProd } from '../config/env.js';

// eslint-disable-next-line no-unused-vars
export const errorHandler = (err, req, res, next) => {
  if (err instanceof HttpError) {
    return res.status(err.status).json({
      error: { message: err.message, details: err.details ?? null },
    });
  }

  console.error('[unhandled]', err);
  return res.status(500).json({
    error: {
      message: 'Internal server error',
      details: isProd ? null : err.message,
    },
  });
};
