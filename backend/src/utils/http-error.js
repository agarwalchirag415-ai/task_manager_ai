export class HttpError extends Error {
  constructor(status, message, details) {
    super(message);
    this.name = 'HttpError';
    this.status = status;
    this.details = details;
  }

  static notFound(message = 'Resource not found') {
    return new HttpError(404, message);
  }

  static badRequest(message = 'Bad request', details) {
    return new HttpError(400, message, details);
  }

  static internal(message = 'Internal server error') {
    return new HttpError(500, message);
  }
}
