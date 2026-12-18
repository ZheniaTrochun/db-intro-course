BEGIN;

CREATE TABLE grade_feedback (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    enrollment_id bigint NOT NULL,
    assessment_id bigint NOT NULL,
    body text NOT NULL CHECK (btrim(body) <> ''),
    created_at timestamptz DEFAULT current_timestamp,
    FOREIGN KEY (enrollment_id, assessment_id) REFERENCES grades ON DELETE RESTRICT ON UPDATE RESTRICT
);

CREATE INDEX grade_feedback_grade_idx ON grade_feedback (enrollment_id, assessment_id, id);

INSERT INTO grade_feedback (enrollment_id, assessment_id, body, created_at)
SELECT enrollment_id, assessment_id, feedback, NULL
FROM grades
WHERE btrim(feedback) <> '';

COMMIT;
