import assert from "node:assert/strict";
import { PrismaClient } from "@prisma/client";

const prisma = new PrismaClient();
const body = "Новий коментар через Prisma Client";

try {
  const result = await prisma.$transaction(async (db) => {
    const key = await db.grades.findFirstOrThrow({
      where: {
        enrollments: { students: { student_number: "СТУДЕНТ-1" } },
        assessments: { title: "Р1" },
      },
      select: { enrollment_id: true, assessment_id: true },
    });
    const created = await db.grade_feedback.create({ data: { ...key, body } });
    const grade = await db.grades.findUniqueOrThrow({
      where: { enrollment_id_assessment_id: key },
      select: {
        points: true,
        assessments: { select: { max_points: true } },
        grade_feedback: { orderBy: { id: "asc" } },
      },
    });

    assert.equal(grade.points.toFixed(2), "18.00");
    assert.equal(grade.assessments.max_points.toFixed(2), "20.00");
    assert.ok(grade.grade_feedback.some((comment) =>
      comment.body === "Тестовий коментар 1" && comment.created_at === null
    ));
    assert.ok(grade.grade_feedback.some((comment) =>
      comment.id === created.id && comment.body === body && comment.created_at instanceof Date
    ));

    return {
      points: grade.points.toFixed(2),
      max_points: grade.assessments.max_points.toFixed(2),
      inserted_id: created.id.toString(),
      comments: grade.grade_feedback.map(({ id, body, created_at }) => ({
        id: id.toString(),
        body,
        created_at,
      })),
    };
  });

  console.log(JSON.stringify(result, null, 2));
} finally {
  await prisma.$disconnect();
}
