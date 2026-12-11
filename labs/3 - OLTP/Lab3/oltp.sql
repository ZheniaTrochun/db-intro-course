-- select

select task_id, title, status, priority, due_date
from tasks
where status = 'todo';


select task_id, project_id, title, status, assignee_id
from tasks
where status in ('in_progress', 'blocked');


-- insert

insert into tasks (
    task_id,
    project_id,
    title,
    status,
    priority,
    due_date,
    assignee_id,
    estimated_hours
)
values (
    8,
    1,
    'Підготувати тести',
    'todo',
    3,
    current_date + 14,
    2,
    10.00
);


select task_id, title, status, assignee_id, estimated_hours
from tasks
where task_id = 8;


-- insert + update

insert into comments (
    comment_id,
    task_id,
    author_id,
    body
)
values (
    7,
    8,
    2,
    'Потрібно додати тести для нового завдання.'
);


update tasks
set status = 'in_progress'
where task_id = 8;


select comment_id, task_id, author_id, body
from comments
where comment_id = 7;


select task_id, title, status
from tasks
where task_id = 8;


-- update

select task_id, title, status, completed_at
from tasks
where task_id = 3;

update tasks
set
    status = 'done',
    completed_at = current_timestamp
where task_id = 3;


select task_id, title, status, completed_at
from tasks
where task_id = 3;


-- delete

select comment_id, task_id, author_id, body
from comments
where comment_id = 6;


delete from comments
where comment_id = 6;


select comment_id, task_id, author_id, body
from comments
where comment_id = 6;


select task_id, label_id
from task_labels
where task_id = 7
  and label_id = 5;


delete from task_labels
where task_id = 7
  and label_id = 5;


select task_id, label_id
from task_labels
where task_id = 7
  and label_id = 5;
