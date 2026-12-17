-- індекси під запити зрізів, свої 31 індекс PK і UNIQUE вже мають

-- заклади міста з фільтром по статусу: venuesByCity, activePromotionsByCity
CREATE INDEX idx_venue_city_status ON venue (city_id, status);

-- останні видимі відгуки закладу: latestVenueReviews, приховані в індекс не потрапляють
CREATE INDEX idx_review_venue_visible_recent ON review (venue_id, created_at DESC, review_id DESC) WHERE status = 'visible';

-- коментарі і фото відгуку: пошук при видаленні і каскад ON DELETE
CREATE INDEX idx_review_comment_review ON review_comment (review_id);
CREATE INDEX idx_photo_review_review ON photo_review (review_id);

-- акції закладу: CTR і активні акції
CREATE INDEX idx_promotion_venue ON promotion (venue_id);
