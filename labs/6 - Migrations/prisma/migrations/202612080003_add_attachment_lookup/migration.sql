CREATE TABLE attachment_types (
    attachment_type_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    mime_type TEXT NOT NULL UNIQUE,
    description TEXT NOT NULL
);

INSERT INTO attachment_types (mime_type, description)
SELECT DISTINCT mime_type, mime_type
FROM attachments
ON CONFLICT (mime_type) DO NOTHING;

ALTER TABLE attachments
    ADD COLUMN attachment_type_id UUID;

UPDATE attachments AS a
SET attachment_type_id = t.attachment_type_id
FROM attachment_types AS t
WHERE t.mime_type = a.mime_type;

ALTER TABLE attachments
    ALTER COLUMN attachment_type_id SET NOT NULL,
    ADD CONSTRAINT attachments_attachment_type_id_fkey
        FOREIGN KEY (attachment_type_id)
        REFERENCES attachment_types(attachment_type_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE;

CREATE INDEX attachments_attachment_type_id_idx ON attachments (attachment_type_id);
