// test: insert + query через Prisma Client.
// Створює тимчасові Category/Video, читає їх з include і чистить за собою.
const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function main() {
  const stamp = Date.now();
  const author = await prisma.user.findFirst({
    orderBy: { username: 'asc' },
  });
  if (!author) throw new Error('No users found — run prisma/seed.sql first');

  const category = await prisma.category.create({
    data: { name: `Prisma Test ${stamp}` },
  });

  const video = await prisma.video.create({
    data: {
      title: `Prisma Client Insert Test ${stamp}`,
      url: `https://cdn.videohub.com/videos/prisma-test-${stamp}.mp4`,
      duration: 42,
      authorId: author.id,
      categoryId: category.id,
    },
  });

  const inserted = await prisma.video.findUnique({
    where: { id: video.id },
    include: { author: true, category: true },
  });

  console.log('INSERT + QUERY OK');
  console.log({
    title: inserted.title,
    duration: inserted.duration,
    author: inserted.author.username,
    category: inserted.category.name,
  });

  await prisma.video.delete({ where: { id: video.id } });
  await prisma.category.delete({ where: { id: category.id } });
  console.log('CLEANUP OK');
}

main()
  .catch((err) => {
    console.error(err);
    process.exitCode = 1;
  })
  .finally(() => prisma.$disconnect());
