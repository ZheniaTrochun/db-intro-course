class AppError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

const badRequest = (message) => new AppError(400, message);
const notFound = (message) => new AppError(404, message);
const conflict = (message) => new AppError(409, message);

// Коди помилок PostgreSQL -> зрозуміла відповідь клієнту.
function fromDatabase(err) {
  switch (err.code) {
    case '23503': return badRequest('Посилання на запис, якого не існує');
    case '23505': return conflict('Такий запис уже існує');
    case '23514': return badRequest('Значення не проходить перевірку CHECK');
    default: return null;
  }
}

module.exports = { AppError, badRequest, notFound, conflict, fromDatabase };
