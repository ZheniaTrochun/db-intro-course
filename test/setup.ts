import 'dotenv/config';

const testUrl = process.env.TEST_DATABASE_URL;
if (!testUrl) throw new Error('TEST_DATABASE_URL is not set');
if (testUrl === process.env.DATABASE_URL) throw new Error('TEST_DATABASE_URL matches DATABASE_URL');
process.env.DATABASE_URL = testUrl;