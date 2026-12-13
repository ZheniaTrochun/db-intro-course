-- Позначити всі наявні товари як доступні для продажу
ALTER TABLE products ADD COLUMN is_active BOOLEAN NOT NULL DEFAULT TRUE;
