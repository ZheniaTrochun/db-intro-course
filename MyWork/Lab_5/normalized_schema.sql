-- ============================================
-- Lab 5: Фінальна нормалізована схема (3NF)
-- Проєкт: VideoHub (відеохостинг-платформа)
-- Степаненко Денис, ІМ-051
--
-- Призначення: канонічний DDL схеми після нормалізації.
-- Запускати на окремій/тестовій базі: скрипт перестворює таблиці.
-- ============================================

DROP TABLE IF EXISTS "VideoTag" CASCADE;
DROP TABLE IF EXISTS "Subscription" CASCADE;
DROP TABLE IF EXISTS "Like" CASCADE;
DROP TABLE IF EXISTS "Comment" CASCADE;
DROP TABLE IF EXISTS "Video" CASCADE;
DROP TABLE IF EXISTS "Tag" CASCADE;
DROP TABLE IF EXISTS "User" CASCADE;

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================
-- 1. User — користувач платформи
-- Ключ: id. Атрибути автентифікації й профілю залежать лише від id.
-- ============================================
CREATE TABLE "User" (
    id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email       VARCHAR(255) UNIQUE NOT NULL,
    username    VARCHAR(100) UNIQUE NOT NULL,
    password    VARCHAR(255),
    google_id   VARCHAR(255) UNIQUE,
    avatar      VARCHAR(500),
    banner      VARCHAR(500),
    description TEXT,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT check_auth_method CHECK (password IS NOT NULL OR google_id IS NOT NULL)
);

-- ============================================
-- 2. Video — відео користувача
-- Ключ: id. author_id — єдиний зв'язок з автором;
-- атрибути автора не дублюються у Video (немає транзитивних залежностей).
-- category/subcategory — атомарні незалежні атрибути відео (результат нормалізації).
-- ============================================
CREATE TABLE "Video" (
    id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title       VARCHAR(255) NOT NULL,
    description TEXT,
    url         VARCHAR(500) NOT NULL,
    thumbnail   VARCHAR(500),
    views       INTEGER NOT NULL DEFAULT 0 CHECK (views >= 0),
    category    VARCHAR(50),
    subcategory VARCHAR(50),
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    author_id   UUID NOT NULL REFERENCES "User"(id) ON DELETE CASCADE
);

-- ============================================
-- 3. Comment — коментар користувача до відео
-- Ключ: id. Обидва FK потрібні для ідентичності факту коментаря.
-- ============================================
CREATE TABLE "Comment" (
    id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    text        TEXT NOT NULL,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    user_id     UUID NOT NULL REFERENCES "User"(id) ON DELETE CASCADE,
    video_id    UUID NOT NULL REFERENCES "Video"(id) ON DELETE CASCADE
);

-- ============================================
-- 4. Like — факт лайка користувача під відео
-- Композитний ключ: (user_id, video_id). created_at залежить
-- від усієї пари, тому часткової залежності немає — 2NF виконано.
-- ============================================
CREATE TABLE "Like" (
    user_id     UUID NOT NULL REFERENCES "User"(id) ON DELETE CASCADE,
    video_id    UUID NOT NULL REFERENCES "Video"(id) ON DELETE CASCADE,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (user_id, video_id)
);

-- ============================================
-- 5. Subscription — факт підписки одного користувача на іншого
-- Композитний ключ: (subscriber_id, channel_id).
-- ============================================
CREATE TABLE "Subscription" (
    subscriber_id UUID NOT NULL REFERENCES "User"(id) ON DELETE CASCADE,
    channel_id    UUID NOT NULL REFERENCES "User"(id) ON DELETE CASCADE,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (subscriber_id, channel_id),
    CONSTRAINT check_no_self_subscribe CHECK (subscriber_id <> channel_id)
);

-- ============================================
-- 6. Tag — довідник тегів
-- Ключ: id; name унікальне й зберігається один раз.
-- ============================================
CREATE TABLE "Tag" (
    id   UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(50) UNIQUE NOT NULL
);

-- ============================================
-- 7. VideoTag — нормалізований зв'язок M:N між Video та Tag
-- Композитний ключ: (video_id, tag_id). Окремих неключових атрибутів
-- немає, тому часткові й транзитивні залежності неможливі.
-- ============================================
CREATE TABLE "VideoTag" (
    video_id UUID NOT NULL REFERENCES "Video"(id) ON DELETE CASCADE,
    tag_id   UUID NOT NULL REFERENCES "Tag"(id) ON DELETE CASCADE,
    PRIMARY KEY (video_id, tag_id)
);
