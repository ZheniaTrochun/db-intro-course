CREATE FUNCTION enforce_promotion_transition() RETURNS TRIGGER AS $$
DECLARE
    reviewer_role user_role;
    venue_state venue_status;
BEGIN
    IF NEW.status = OLD.status THEN
        RETURN NEW;
    END IF;

    IF NOT (
        (OLD.status = 'draft' AND NEW.status = 'pending')
        OR (OLD.status = 'pending' AND NEW.status IN ('active', 'rejected'))
        OR (OLD.status = 'active' AND NEW.status = 'ended')
        OR (OLD.status = 'rejected' AND NEW.status = 'draft')
    ) THEN
        RAISE EXCEPTION 'Invalid promotion status transition: % -> %', OLD.status, NEW.status;
    END IF;

    IF NEW.status IN ('active', 'rejected') THEN
        IF NEW.reviewed_by IS NULL THEN
            RAISE EXCEPTION 'Promotion % requires a reviewer to become %', NEW.promotion_id, NEW.status;
        END IF;
        SELECT role INTO reviewer_role FROM users WHERE user_id = NEW.reviewed_by;
        IF reviewer_role IS NULL OR reviewer_role = 'user' THEN
            RAISE EXCEPTION 'Promotion % can be reviewed only by a moderator or admin', NEW.promotion_id;
        END IF;
        IF NEW.reviewed_at IS NULL THEN
            NEW.reviewed_at := NOW();
        END IF;
    END IF;

    IF NEW.status = 'active' THEN
        SELECT status INTO venue_state FROM venue WHERE venue_id = NEW.venue_id;
        IF venue_state <> 'approved' THEN
            RAISE EXCEPTION 'Promotion % cannot be activated: venue % is not approved', NEW.promotion_id, NEW.venue_id;
        END IF;
        IF NEW.ends_at < NOW() THEN
            RAISE EXCEPTION 'Promotion % cannot be activated: it has already expired', NEW.promotion_id;
        END IF;
    END IF;

    IF NEW.status = 'draft' THEN
        NEW.reviewed_by := NULL;
        NEW.reviewed_at := NULL;
        NEW.review_note := NULL;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_promotion_transition
BEFORE UPDATE OF status ON promotion
FOR EACH ROW EXECUTE FUNCTION enforce_promotion_transition();

CREATE FUNCTION end_expired_promotions() RETURNS INT AS $$
DECLARE
    affected INT;
BEGIN
    UPDATE promotion
    SET status = 'ended'
    WHERE status = 'active' AND ends_at < NOW();
    GET DIAGNOSTICS affected = ROW_COUNT;
    RETURN affected;
END;
$$ LANGUAGE plpgsql;