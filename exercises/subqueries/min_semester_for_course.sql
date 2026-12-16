with recursive course_semesters as (
    select
        c.course_id,
        1 as semester
    from course c
    where not exists (
        select 1
        from course_prerequisite cp
        where cp.course_id = c.course_id
    )

    union all

    select
        cp.course_id,
        cs.semester + 1
    from course_prerequisite cp
    join course_semesters cs
        on cs.course_id = cp.prerequisite_course_id
)

select
    c.course_id,
    c.course_name,
    coalesce(max(cs.semester), 1) as min_year
from course c
left join course_semesters cs
    on cs.course_id = c.course_id
group by c.course_id, c.course_name
order by min_year asc, c.course_name;