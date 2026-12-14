\set ON_ERROR_STOP on
\encoding UTF8

BEGIN;

-- Зчитуємо запити з поточного каталогу, щоб перевіряти саме queries.sql.
CREATE TEMP TABLE query_source (
    line_number INTEGER GENERATED ALWAYS AS IDENTITY,
    line TEXT
);
\copy query_source (line) FROM 'queries.sql' WITH (FORMAT csv, DELIMITER E'\x01', QUOTE E'\x02')

CREATE TEMP TABLE actual_results (query_id TEXT PRIMARY KEY, rows JSONB NOT NULL);
CREATE TEMP TABLE expected_results (query_id TEXT PRIMARY KEY, rows JSONB NOT NULL);

-- Очікувані рядки в порядку виведення, розраховані за setup.sql та seed.sql.
INSERT INTO expected_results (query_id, rows) VALUES
('Q1', '[{"total_books":5}]'),
('Q2', '[{"total_days":80,"avg_days":13.33}]'),
('Q3', '[
    {"loan_month":"2026-08-01","loan_count":1,"first_loan_date":"2026-08-25","last_loan_date":"2026-08-25"},
    {"loan_month":"2026-09-01","loan_count":4,"first_loan_date":"2026-09-01","last_loan_date":"2026-09-21"},
    {"loan_month":"2026-10-01","loan_count":3,"first_loan_date":"2026-10-01","last_loan_date":"2026-10-21"},
    {"loan_month":"2026-11-01","loan_count":1,"first_loan_date":"2026-11-12","last_loan_date":"2026-11-12"}
]'),
('Q4', '[
    {"loan_month":"2026-09-01","loan_count":4,"first_loan_date":"2026-09-01","last_loan_date":"2026-09-21"},
    {"loan_month":"2026-10-01","loan_count":3,"first_loan_date":"2026-10-01","last_loan_date":"2026-10-21"}
]'),
('Q5', '[
    {"loan_id":401,"book_title":"Хіба ревуть воли, як ясла повні?","reader_name":"Андрій Мельник","loan_date":"2026-08-25","return_date":"2026-09-03"},
    {"loan_id":1,"book_title":"Лісова пісня","reader_name":"Олена Коваль","loan_date":"2026-09-01","return_date":"2026-09-12"},
    {"loan_id":3,"book_title":"Захар Беркут","reader_name":"Олена Коваль","loan_date":"2026-09-02","return_date":"2026-09-20"},
    {"loan_id":403,"book_title":"Кобзар","reader_name":"Марія Бондар","loan_date":"2026-09-10","return_date":"2026-09-17"},
    {"loan_id":402,"book_title":"Хіба ревуть воли, як ясла повні?","reader_name":"Андрій Мельник","loan_date":"2026-09-21","return_date":"2026-10-07"},
    {"loan_id":2,"book_title":"Лісова пісня","reader_name":"Андрій Мельник","loan_date":"2026-10-01","return_date":null},
    {"loan_id":4,"book_title":"Кобзар","reader_name":"Марія Бондар","loan_date":"2026-10-20","return_date":null},
    {"loan_id":5,"book_title":"Хіба ревуть воли, як ясла повні?","reader_name":"Іван Шевченко","loan_date":"2026-10-21","return_date":null},
    {"loan_id":404,"book_title":"Захар Беркут","reader_name":"Олена Коваль","loan_date":"2026-11-12","return_date":"2026-12-01"}
]'),
('Q6', '[{"book_id":5,"book_title":"Борислав сміється"}]'),
('Q7', '[
    {"activity_month":"2026-08-01","issued_count":1,"returned_count":0},
    {"activity_month":"2026-09-01","issued_count":4,"returned_count":4},
    {"activity_month":"2026-10-01","issued_count":3,"returned_count":1},
    {"activity_month":"2026-11-01","issued_count":1,"returned_count":0},
    {"activity_month":"2026-12-01","issued_count":0,"returned_count":1}
]'),
('Q8', '[
    {"member_id":1,"reader_name":"Олена Коваль","loan_count":3},
    {"member_id":2,"reader_name":"Андрій Мельник","loan_count":3},
    {"member_id":3,"reader_name":"Марія Бондар","loan_count":2},
    {"member_id":4,"reader_name":"Іван Шевченко","loan_count":1},
    {"member_id":5,"reader_name":"Софія Ткаченко","loan_count":0}
]'),
('Q9', '[
    {"loan_id":404,"book_id":2,"duration_days":19},
    {"loan_id":3,"book_id":2,"duration_days":18},
    {"loan_id":402,"book_id":4,"duration_days":16}
]'),
('Q10', '[
    {"book_id":4,"book_title":"Хіба ревуть воли, як ясла повні?","loan_count":3},
    {"book_id":1,"book_title":"Лісова пісня","loan_count":2},
    {"book_id":2,"book_title":"Захар Беркут","loan_count":2},
    {"book_id":3,"book_title":"Кобзар","loan_count":2}
]'),
('Q11', '[
    {"author_id":4,"author_name":"Панас Мирний","book_count":1,"loan_count":3},
    {"author_id":5,"author_name":"Іван Білик","book_count":1,"loan_count":3},
    {"author_id":1,"author_name":"Леся Українка","book_count":1,"loan_count":2},
    {"author_id":2,"author_name":"Іван Франко","book_count":2,"loan_count":2},
    {"author_id":3,"author_name":"Тарас Шевченко","book_count":1,"loan_count":2}
]'),
('Q12', '[
    {"book_id":4,"book_title":"Хіба ревуть воли, як ясла повні?","author_count":2,"loan_count":3,"open_count":1,"late_return_count":1,"avg_completed_days":12.50},
    {"book_id":1,"book_title":"Лісова пісня","author_count":1,"loan_count":2,"open_count":1,"late_return_count":0,"avg_completed_days":11.00},
    {"book_id":2,"book_title":"Захар Беркут","author_count":1,"loan_count":2,"open_count":0,"late_return_count":2,"avg_completed_days":18.50},
    {"book_id":3,"book_title":"Кобзар","author_count":1,"loan_count":2,"open_count":1,"late_return_count":0,"avg_completed_days":7.00},
    {"book_id":5,"book_title":"Борислав сміється","author_count":1,"loan_count":0,"open_count":0,"late_return_count":0,"avg_completed_days":null}
]');

DO $$
DECLARE
    query_file TEXT;
    query_block TEXT;
    query_id TEXT;
    result_rows JSONB;
BEGIN
    SELECT string_agg(line, E'\n' ORDER BY line_number) INTO query_file FROM query_source;

    -- Кожен блок починається коментарем «-- Qn.» та містить один запит.
    FOR query_block IN
        SELECT part FROM regexp_split_to_table(query_file, '(?m)(?=^-- Q[0-9]+[.] )') AS parts(part)
        WHERE part <> ''
    LOOP
        query_id := substring(query_block FROM '^-- (Q[0-9]+)[.]');
        EXECUTE format(
            'SELECT COALESCE(jsonb_agg(to_jsonb(result)), ''[]''::jsonb) FROM (%s) AS result',
            regexp_replace(query_block, ';[[:space:]]*$', '')
        ) INTO result_rows;
        INSERT INTO actual_results VALUES (query_id, result_rows);
    END LOOP;
END;
$$;

CREATE TEMP TABLE test_results AS
SELECT COALESCE(expected.query_id, actual.query_id) AS query_id,
       CASE WHEN expected.rows = actual.rows THEN 'PASS' ELSE 'FAIL' END AS status
FROM expected_results AS expected
FULL OUTER JOIN actual_results AS actual ON actual.query_id = expected.query_id;

SELECT query_id, status
FROM test_results
ORDER BY substring(query_id FROM 2)::INTEGER;

SELECT COUNT(*) FILTER (WHERE status = 'PASS') AS passed,
       COUNT(*) FILTER (WHERE status = 'FAIL') AS failed
FROM test_results;

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM test_results WHERE status = 'FAIL') THEN
        RAISE EXCEPTION 'Є невдалі перевірки. Див. рядки зі статусом FAIL.';
    END IF;
END;
$$;

ROLLBACK;
