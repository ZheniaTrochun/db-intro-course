-- Агрегація

select
    count(*) as total_tasks,
    count(*) filter (where status = 'done') as completed_tasks,
    coalesce(sum(estimated_hours), 0) as total_estimated_hours,
    round(avg(estimated_hours), 2) as average_estimated_hours,
    min(priority) as min_priority,
    max(priority) as max_priority
from tasks;


select
    status,
    count(*) as tasks_count,
    count(estimated_hours) as tasks_with_estimate,
    round(avg(estimated_hours), 2) as average_estimated_hours
from tasks
group by status
order by status;


select
    p.project_id,
    p.name as project_name,
    count(t.task_id) as tasks_count
from projects p
left join tasks t on t.project_id = p.project_id
group by p.project_id, p.name
having count(t.task_id) >= 2
order by tasks_count desc, p.project_id;


-- join

select
    p.name as project_name,
    t.task_id,
    t.title,
    t.status,
    t.priority
from projects p
inner join tasks t on t.project_id = p.project_id
order by p.project_id, t.task_id;


select
    p.project_id,
    p.name as project_name,
    count(t.task_id) as tasks_count
from projects p
left join tasks t on t.project_id = p.project_id
group by p.project_id, p.name
order by p.project_id;


select
    t.task_id,
    t.title,
    count(c.comment_id) as comments_count
from comments c
right join tasks t on t.task_id = c.task_id
group by t.task_id, t.title
order by t.task_id;


-- Багатотаблична агрегація

select
    u.user_id,
    u.name,
    count(t.task_id) as unfinished_tasks,
    coalesce(sum(t.estimated_hours), 0) as total_estimated_hours
from project_members pm
join users u on u.user_id = pm.user_id
left join tasks t
    on t.project_id = pm.project_id
    and t.assignee_id = pm.user_id
    and t.status <> 'done'
group by u.user_id, u.name
order by unfinished_tasks desc, u.user_id;


-- Підзапити

select
    p.project_id,
    p.name,
    (
        select count(*)
        from tasks t
        where t.project_id = p.project_id
    ) as tasks_count
from projects p
order by p.project_id;


select
    task_id,
    title,
    estimated_hours
from tasks
where estimated_hours > (
    select avg(estimated_hours)
    from tasks
)
order by estimated_hours desc;


select
    p.project_id,
    p.name,
    count(t.task_id) as tasks_count
from projects p
left join tasks t on t.project_id = p.project_id
group by p.project_id, p.name
having count(t.task_id) > (
    select avg(project_task_counts.tasks_count)
    from (
        select
            p2.project_id,
            count(t2.task_id) as tasks_count
        from projects p2
        left join tasks t2 on t2.project_id = p2.project_id
        group by p2.project_id
    ) as project_task_counts
)
order by tasks_count desc;
