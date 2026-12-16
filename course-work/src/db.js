const { PrismaClient, Prisma } = require('@prisma/client');
class AppError extends Error {
  constructor(status, message) { super(message); this.status = status; }
}
const check = (ok, message, status = 400) => { if (!ok) throw new AppError(status, message); };
const int = (v, name) => { const n = Number(v); check(Number.isInteger(n) && n > 0, `${name}: потрібне додатне ціле число`); return n; };
const text = (v, name) => { check(typeof v === 'string' && v.trim(), `${name}: обов’язкове поле`); return v.trim(); };
const money = (v) => { const n = Number(v); check(n > 0, 'Сума має бути більшою за 0'); return n; };
module.exports = { prisma: new PrismaClient(), Prisma, AppError, check, int, text, money };
