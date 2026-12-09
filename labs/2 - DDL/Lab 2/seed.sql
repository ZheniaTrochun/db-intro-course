insert into users (user_id, name, email) values
    (1, 'Олексій Коваленко', 'oleksii@example.com'),
    (2, 'Марія Шевченко', 'maria@example.com'),
    (3, 'Іван Бондар', 'ivan@example.com'),
    (4, 'Софія Мельник', 'sofia@example.com'),
    (5, 'Дмитро Ткаченко', 'dmytro@example.com');

insert into projects (project_id, name, description) values
    (1, 'TaskFlow Web', 'Вебзастосунок для керування завданнями'),
    (2, 'Mobile Client', 'Мобільний клієнт TaskFlow'),
    (3, 'Internal Tools', 'Внутрішні інструменти команди');

insert into labels (label_id, name) values
    (1, 'backend'),
    (2, 'frontend'),
    (3, 'urgent'),
    (4, 'documentation'),
    (5, 'testing');

insert into project_members (project_id, user_id, role) values
    (1, 1, 'manager'),
    (1, 2, 'member'),
    (1, 3, 'member'),
    (2, 2, 'manager'),
    (2, 1, 'member'),
    (2, 4, 'member'),
    (2, 5, 'member'),
    (3, 5, 'manager');

insert into tasks (
    task_id,
    project_id,
    title,
    status,
    priority,
    created_at,
    due_date,
    assignee_id,
    estimated_hours,
    completed_at
) values
    (
        1, 1, 'Налаштувати репозиторій',
        'done', 1,
        '2026-01-05 09:00:00+02',
        '2026-01-10',
        2, 6.00,
        '2026-01-09 16:30:00+02'
    ),
    (
        2, 1, 'Реалізувати авторизацію',
        'in_progress', 2,
        '2026-01-06 10:00:00+02',
        '2026-02-01',
        3, 20.00,
        null
    ),
    (
        3, 1, 'Підготувати документацію',
        'todo', 3,
        '2026-01-07 11:00:00+02',
        null,
        null, 5.00,
        null
    ),
    (
        4, 2, 'Створити дизайн dashboard',
        'blocked', 2,
        '2026-01-08 12:00:00+02',
        '2026-02-10',
        4, 12.00,
        null
    ),
    (
        5, 2, 'Додати push-сповіщення',
        'todo', 4,
        '2026-01-09 13:00:00+02',
        null,
        null, null,
        null
    ),
    (
        6, 2, 'Підготувати реліз',
        'done', 1,
        '2026-01-10 09:30:00+02',
        '2026-01-20',
        1, 8.00,
        '2026-01-19 15:00:00+02'
    ),
    (
        7, 2, 'Написати тести',
        'in_progress', 3,
        '2026-01-11 14:00:00+02',
        '2026-02-15',
        4, 16.50,
        null
    );

insert into comments (
    comment_id,
    task_id,
    author_id,
    body,
    created_at
) values
    (1, 1, 1, 'Репозиторій налаштовано.', '2026-01-09 17:00:00+02'),
    (2, 2, 3, 'Авторизація ще в роботі.', '2026-01-12 10:30:00+02'),
    (3, 2, 1, 'Потрібно додати перевірку токена.', '2026-01-12 11:00:00+02'),
    (4, 4, 2, 'Очікуємо дизайн головного екрана.', '2026-01-13 09:15:00+02'),
    (5, 6, 1, 'Реліз підготовлено.', '2026-01-19 16:00:00+02'),
    (6, 3, 2, 'Документацію можна доповнити прикладами.', '2026-01-14 12:00:00+02');

insert into task_labels (task_id, label_id) values
    (1, 1),
    (1, 5),
    (2, 1),
    (2, 3),
    (3, 4),
    (4, 2),
    (4, 3),
    (6, 5),
    (7, 5);