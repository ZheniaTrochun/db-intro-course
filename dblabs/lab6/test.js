const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function main()
{
    const newSeries = await prisma.book_series.upsert({
        where: {
            book_series_name: 'The Lord of the Rings',
        },
        update: {},
        create: {
            book_series_name: 'The Lord of the Rings',
        }
    });
    console.log(newSeries);

    const issue = await prisma.issue.findMany({
        where: {
            title: {
                contains: 'Fellowship',
            }
        }
    });

    if (issue.length === 0) {
        throw new Error('No issue');
    }
    console.log(issue);

    const updatedIssue = await prisma.issue.update({
        where: {
            issue_id: issue[0].issue_id,
        },
        data: {
            book_series_id: newSeries.book_series_id,
        },
        include: {
            book_series: true,
        }
    });
    console.log(updatedIssue);
}



main()
    .catch(e => {
        console.error(e);
        process.exit(1);
    })
    .finally(async () => {
        await prisma.$disconnect();
    });