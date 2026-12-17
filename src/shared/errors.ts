export class AppError extends Error {
  constructor(message: string, public readonly code: string) {
    super(message);
    this.name = new.target.name;
  }
}
export class ValidationError extends AppError { constructor(m: string) { super(m, 'VALIDATION'); } }
export class NotFoundError extends AppError { constructor(m: string) { super(m, 'NOT_FOUND'); } }
export class ConflictError extends AppError { constructor(m: string) { super(m, 'CONFLICT'); } }
export class ForeignKeyError extends AppError { constructor(m: string) { super(m, 'FOREIGN_KEY'); } }
export class ForbiddenError extends AppError { constructor(m: string) { super(m, 'FORBIDDEN'); } }

interface SqlErrorLike {
  sqlState?: string;
  constraint?: string;
  detail?: string;
  message?: string;
}

export function toAppError(e: unknown): Error {
  if (e instanceof AppError) return e;
  const err = e as SqlErrorLike;
  const msg = err?.message ?? String(e);
  switch (err?.sqlState) {
    case '23505': return new ConflictError(`Unique constraint violated (${err.constraint}): ${err.detail ?? ''}`);
    case '23503': return new ForeignKeyError(`Foreign key constraint violated (${err.constraint}): ${err.detail ?? ''}`);
    case '23514': return new ValidationError(`CHECK constraint violated (${err.constraint})`);
    case '23502': return new ValidationError(`Not-null constraint violated: ${msg}`);
    case '40001':
    case '40P01': return new ConflictError('Concurrent transaction conflict, please retry');
  }
  if (/must have exactly one target/i.test(msg)) return new ValidationError(msg);
  if (/invalid promotion status transition/i.test(msg)) return new ConflictError(msg);
  if (/promotion \d+ (cannot be activated|requires a reviewer|can be reviewed only)/i.test(msg)) return new ForbiddenError(msg);
  return e instanceof Error ? e : new Error(msg);
}