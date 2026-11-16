-- Adds the shared-primary-key reference without changing rows or identity settings.
BEGIN;
SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '30s';
LOCK TABLE public.benefit, public.healty_benefit IN SHARE ROW EXCLUSIVE MODE;

DO $migration$
DECLARE
    existing_fk record;
BEGIN
    IF EXISTS (
        SELECT 1 FROM public.healty_benefit h
        LEFT JOIN public.benefit b ON b.id = h.id
        WHERE b.id IS NULL
    ) THEN
        RAISE EXCEPTION 'Missing parent benefit IDs; no data was changed';
    END IF;
    IF EXISTS (
        SELECT 1 FROM public.healty_benefit h
        JOIN public.benefit b ON b.id = h.id
        WHERE (h.source, h.source_service_id)
              IS DISTINCT FROM (b.source, b.source_service_id)
    ) THEN
        RAISE EXCEPTION 'Service identity mismatch; no data was changed';
    END IF;

    SELECT * INTO existing_fk FROM pg_constraint
    WHERE conrelid = 'public.healty_benefit'::regclass
      AND conname = 'healty_benefit_benefit_id_fkey';
    IF FOUND THEN
        IF existing_fk.contype <> 'f'
           OR existing_fk.confrelid <> 'public.benefit'::regclass
           OR existing_fk.conkey <> ARRAY[(SELECT attnum FROM pg_attribute
                WHERE attrelid='public.healty_benefit'::regclass AND attname='id')]::smallint[]
           OR existing_fk.confkey <> ARRAY[(SELECT attnum FROM pg_attribute
                WHERE attrelid='public.benefit'::regclass AND attname='id')]::smallint[]
           OR existing_fk.confdeltype <> 'r' OR existing_fk.confupdtype <> 'r'
           OR existing_fk.condeferrable THEN
            RAISE EXCEPTION 'Existing constraint differs from requested FK';
        END IF;
    ELSE
        ALTER TABLE public.healty_benefit
            ADD CONSTRAINT healty_benefit_benefit_id_fkey
            FOREIGN KEY (id) REFERENCES public.benefit(id)
            ON UPDATE RESTRICT ON DELETE RESTRICT;
    END IF;
END
$migration$;

ALTER TABLE public.healty_benefit
    VALIDATE CONSTRAINT healty_benefit_benefit_id_fkey;
COMMIT;
