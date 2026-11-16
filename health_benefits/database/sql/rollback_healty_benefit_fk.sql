-- Removes only the new FK. No rows or columns are removed.
BEGIN;
SET LOCAL lock_timeout = '5s';
ALTER TABLE public.healty_benefit
    DROP CONSTRAINT IF EXISTS healty_benefit_benefit_id_fkey;
COMMIT;
