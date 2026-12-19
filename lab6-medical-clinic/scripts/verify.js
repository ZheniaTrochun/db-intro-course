const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();
async function main() {
  const contact = await prisma.patient_emails.upsert({
    where: { patient_id: 1 },
    update: { email: 'olena.savchuk@example.com' },
    create: { patient_id: 1, email: 'olena.savchuk@example.com' },
  });
  console.log('Email пацієнта:', contact);
  const doctor = await prisma.doctors.update({
    where: { doctor_id: 1 },
    data: { is_accepting_new_patients: false },
    select: { doctor_id: true, first_name: true, last_name: true, is_accepting_new_patients: true },
  });
  console.log('Доступність лікаря:', doctor);
  const rows = await prisma.patients.findMany({
    orderBy: { patient_id: 'asc' },
    include: { patient_emails: { select: { email: true } }, appointments: { select: { appointment_id: true } } },
  });
  console.table(rows.map(p => ({id:p.patient_id,name:p.first_name+' '+p.last_name,email:p.patient_emails?.email??'(немає)',appointments:p.appointments.length,old_email_field_exists:'email' in p})));
  await prisma.doctors.update({ where: { doctor_id: 1 }, data: { is_accepting_new_patients: true } });
}
main().catch(e=>{console.error(e);process.exitCode=1}).finally(()=>prisma.$disconnect());
