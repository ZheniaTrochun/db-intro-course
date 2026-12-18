import "dotenv/config";
import { randomUUID } from "node:crypto";
import { PrismaPg } from "@prisma/adapter-pg";
import { PrismaClient } from "./prisma/generated/client.ts";

const prisma = new PrismaClient({
  adapter: new PrismaPg({ connectionString: process.env.DATABASE_URL }),
});

async function main() {
  const uniqueId = randomUUID();
  const user = await prisma.user.create({
    data: {
      name: "Prisma Lab Check",
      username: `prisma-lab-${uniqueId}`,
      email: `prisma-lab-${uniqueId}@example.invalid`,
    },
  });

  const conversation = await prisma.conversation.create({
    data: {
      title: "Prisma migration verification",
      type: "group",
      participants: {
        create: {
          role: "owner",
          user: { connect: { userId: user.userId } },
        },
      },
    },
  });

  const message = await prisma.message.create({
    data: {
      content: "Prisma migrations and client are working.",
      editedAt: new Date(),
      conversation: { connect: { conversationId: conversation.conversationId } },
      sender: { connect: { userId: user.userId } },
    },
  });

  await prisma.reaction.create({
    data: {
      reactionType: "like",
      message: { connect: { messageId: message.messageId } },
      user: { connect: { userId: user.userId } },
    },
  });

  const attachmentType = await prisma.attachmentType.upsert({
    where: { mimeType: "text/plain" },
    create: { mimeType: "text/plain", description: "Plain text file" },
    update: {},
  });

  await prisma.attachment.create({
    data: {
      fileName: "prisma-verification.txt",
      sizeBytes: 0n,
      storageKey: `prisma-lab/${uniqueId}`,
      message: { connect: { messageId: message.messageId } },
      type: { connect: { attachmentTypeId: attachmentType.attachmentTypeId } },
    },
  });

  const result = await prisma.message.findUnique({
    where: { messageId: message.messageId },
    include: {
      reactions: true,
      attachments: {
        select: {
          attachmentId: true,
          fileName: true,
          type: { select: { mimeType: true } },
        },
      },
    },
  });
  console.log(JSON.stringify(result, null, 2));
}

main()
  .catch((error) => {
    console.error(error);
    process.exitCode = 1;
  })
  .finally(async () => prisma.$disconnect());
