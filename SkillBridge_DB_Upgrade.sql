
BEGIN;

-- 1. User account controls
ALTER TABLE public.users
    ADD COLUMN IF NOT EXISTS is_active BOOLEAN NOT NULL DEFAULT TRUE;

ALTER TABLE public.users
    ADD COLUMN IF NOT EXISTS last_login_at TIMESTAMP WITHOUT TIME ZONE;

-- 2. Achievement definitions
CREATE TABLE IF NOT EXISTS public.achievements (
    id BIGSERIAL PRIMARY KEY,
    code VARCHAR(60) NOT NULL UNIQUE,
    name VARCHAR(120) NOT NULL,
    description TEXT NOT NULL,
    icon VARCHAR(30) NOT NULL DEFAULT '🏆',
    points INTEGER NOT NULL DEFAULT 0 CHECK (points >= 0),
    criteria_type VARCHAR(40) NOT NULL,
    criteria_target INTEGER NOT NULL DEFAULT 1 CHECK (criteria_target > 0),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 3. Achievements earned by users
CREATE TABLE IF NOT EXISTS public.user_achievements (
    id BIGSERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL
        REFERENCES public.users(id) ON DELETE CASCADE,
    achievement_id BIGINT NOT NULL
        REFERENCES public.achievements(id) ON DELETE CASCADE,
    progress INTEGER NOT NULL DEFAULT 0 CHECK (progress >= 0),
    is_unlocked BOOLEAN NOT NULL DEFAULT FALSE,
    earned_at TIMESTAMP WITHOUT TIME ZONE,
    created_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT user_achievements_user_badge_unique
        UNIQUE (user_id, achievement_id)
);

-- 4. Admin audit history
CREATE TABLE IF NOT EXISTS public.admin_audit_logs (
    id BIGSERIAL PRIMARY KEY,
    admin_user_id INTEGER
        REFERENCES public.users(id) ON DELETE SET NULL,
    action VARCHAR(100) NOT NULL,
    target_type VARCHAR(60),
    target_id BIGINT,
    details TEXT,
    ip_address VARCHAR(64),
    created_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 5. Performance indexes
CREATE INDEX IF NOT EXISTS idx_users_active
    ON public.users(is_active);

CREATE INDEX IF NOT EXISTS idx_user_achievements_user
    ON public.user_achievements(user_id);

CREATE INDEX IF NOT EXISTS idx_user_achievements_unlocked
    ON public.user_achievements(user_id, is_unlocked);

CREATE INDEX IF NOT EXISTS idx_admin_audit_created
    ON public.admin_audit_logs(created_at DESC);

CREATE INDEX IF NOT EXISTS idx_admin_audit_actor
    ON public.admin_audit_logs(admin_user_id);

-- 6. Initial achievement catalogue
INSERT INTO public.achievements
    (code, name, description, icon, points, criteria_type, criteria_target)
VALUES
    ('FIRST_SKILL', 'Skill Starter',
     'Add your first skill to SkillBridge.', '🌱', 10, 'skills', 1),

    ('SKILL_COLLECTOR', 'Skill Collector',
     'Add five skills to your profile.', '📚', 30, 'skills', 5),

    ('FIRST_POST', 'Community Voice',
     'Publish your first community post.', '💬', 10, 'posts', 1),

    ('COMMUNITY_STAR', 'Community Star',
     'Publish five community posts.', '⭐', 30, 'posts', 5),

    ('FIRST_SESSION', 'Learning Begins',
     'Complete your first learning session.', '🎓', 20, 'sessions', 1),

    ('SESSION_PRO', 'Knowledge Sharer',
     'Complete ten learning sessions.', '🏅', 75, 'sessions', 10),

    ('FIRST_CERTIFICATE', 'Certified Learner',
     'Earn your first SkillBridge certificate.', '📜', 25, 'certificates', 1)

ON CONFLICT (code) DO NOTHING;

COMMIT;
