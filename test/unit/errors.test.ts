import { describe, it, expect } from 'vitest';
import { toAppError, ConflictError, ForeignKeyError, ValidationError } from '../../src/shared/errors';

describe('toAppError', () => {
  it('23505 -> ConflictError', () =>
    expect(toAppError({ sqlState: '23505', constraint: 'x', message: 'm' })).toBeInstanceOf(ConflictError));
  it('23503 -> ForeignKeyError', () =>
    expect(toAppError({ sqlState: '23503', message: 'm' })).toBeInstanceOf(ForeignKeyError));
  it('23514 -> ValidationError', () =>
    expect(toAppError({ sqlState: '23514', message: 'm' })).toBeInstanceOf(ValidationError));
  it('тригер -> ValidationError', () =>
    expect(toAppError(new Error('PHOTO 1 must have exactly one target'))).toBeInstanceOf(ValidationError));
});