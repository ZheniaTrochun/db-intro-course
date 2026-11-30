const { PrismaClient } = require('./generated/prisma');
const prisma = new PrismaClient();

async function main() {
  const student = await prisma.students.findFirst();
  const course = await prisma.courses.findFirst();

  if (student && course) {
    const review = await prisma.course_reviews.upsert({
      where: {
        student_id_course_id: {
          student_id: student.student_id,
          course_id: course.course_id,
        },
      },
      update: { rating: 5 },
      create: {
        student_id: student.student_id,
        course_id: course.course_id,
        rating: 5,
      },
    });
    console.log('Student (with is_budget):', student);
    console.log('Created/updated review:', review);
  }
}

main()
  .catch(console.error)
  .finally(() => prisma.$disconnect());