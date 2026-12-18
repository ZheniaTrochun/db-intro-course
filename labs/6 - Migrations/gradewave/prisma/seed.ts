import { PrismaClient } from "../generated/baseline-client/index.js";

const prisma = new PrismaClient();

try {
  const result = await prisma.$transaction(async (db) => {
    if (await db.groups.count() > 0) {
      throw new Error("Тестові дані встановлюються лише на порожню схему лаби №5.");
    }

    const [group1, group2, group3] = await Promise.all(
      ["ГРУПА-1", "ГРУПА-2", "ГРУПА-3"].map((code) => db.groups.create({ data: { code } })),
    );

    const [student1, student2, student3, student4] = await Promise.all(
      [group1, group1, group2, group3].map(({ id: group_id }, index) => {
        const number = index + 1;
        return db.students.create({
          data: {
            group_id,
            student_number: `СТУДЕНТ-${number}`,
            full_name: `Студент Тестовий ${number}`,
          },
        });
      }),
    );

    const [teacher1, teacher2, teacher3] = await Promise.all(
      [1, 2, 3].map((number) => db.teachers.create({
        data: {
          full_name: `Вчитель Тестовий ${number}`,
          email: `teacher${number}@example.test`,
        },
      })),
    );

    const [databases, networks, mathematics] = await Promise.all(
      [
        { code: "DB", title: "Бази даних" },
        { code: "NET", title: "Комп’ютерні мережі" },
        { code: "MATH", title: "Дискретна математика" },
      ].map((data) => db.courses.create({ data })),
    );

    const [offering1, offering2, offering3, offering4] = await Promise.all(
      [
        { course_id: databases.id, group_id: group1.id, teacher_id: teacher1.id, term: 1 },
        { course_id: networks.id, group_id: group2.id, teacher_id: teacher2.id, term: 1 },
        { course_id: mathematics.id, group_id: group3.id, teacher_id: teacher3.id, term: 2 },
        { course_id: databases.id, group_id: group1.id, teacher_id: teacher1.id, term: 2 },
      ].map((offering) => db.course_offerings.create({
        data: { ...offering, academic_year: 2026 },
      })),
    );

    const [enrollment1, enrollment2, enrollment3, , enrollment5] = await Promise.all(
      [
        { offering_id: offering1.id, student_id: student1.id },
        { offering_id: offering1.id, student_id: student2.id },
        { offering_id: offering2.id, student_id: student3.id },
        { offering_id: offering3.id, student_id: student4.id },
        { offering_id: offering4.id, student_id: student1.id },
      ].map((data) => db.enrollments.create({ data })),
    );

    const [assessment1, assessment2, assessment3, , assessment5] = await Promise.all(
      [
        { offering_id: offering1.id, title: "Р1", max_score: 20, status: "open" },
        { offering_id: offering1.id, title: "Р2", max_score: 30, status: "open" },
        { offering_id: offering2.id, title: "Р3", max_score: 10, status: "open" },
        { offering_id: offering3.id, title: "Р4", max_score: 15, status: "draft" },
        { offering_id: offering4.id, title: "Р5", max_score: 20, status: "open" },
      ].map((data) => db.assessments.create({ data })),
    );

    const grades = await db.grades.createMany({
      data: [
        { enrollment_id: enrollment1.id, assessment_id: assessment1.id, points: 18, feedback: "Тестовий коментар 1" },
        { enrollment_id: enrollment2.id, assessment_id: assessment1.id, points: 10, feedback: "Тестовий коментар 2" },
        { enrollment_id: enrollment1.id, assessment_id: assessment2.id, points: 24, feedback: "Тестовий коментар 3" },
        { enrollment_id: enrollment3.id, assessment_id: assessment3.id, points: 6 },
        { enrollment_id: enrollment5.id, assessment_id: assessment5.id, points: 0 },
      ],
    });

    return { grades: grades.count, comments: await db.grades.count({ where: { feedback: { not: null } } }) };
  });

  console.log(`Оцінок: ${result.grades}; коментарів: ${result.comments}.`);
} finally {
  await prisma.$disconnect();
}
