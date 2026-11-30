BEGIN;

SET LOCAL search_path = pg_catalog;
SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

ALTER TABLE loteria_numeros.importaciones
    ADD COLUMN IF NOT EXISTS slot smallint NOT NULL DEFAULT 1;

ALTER TABLE loteria_numeros.numeros
    ADD COLUMN IF NOT EXISTS slot smallint NOT NULL DEFAULT 1;

DO $migration$
BEGIN
    IF NOT EXISTS (
        SELECT 1
          FROM pg_catalog.pg_constraint AS constraint_
          JOIN pg_catalog.pg_class AS relation_
            ON relation_.oid = constraint_.conrelid
          JOIN pg_catalog.pg_namespace AS namespace_
            ON namespace_.oid = relation_.relnamespace
         WHERE namespace_.nspname = 'loteria_numeros'
           AND relation_.relname = 'importaciones'
           AND constraint_.conname = 'importaciones_slot_check'
    ) THEN
        ALTER TABLE loteria_numeros.importaciones
            ADD CONSTRAINT importaciones_slot_check
            CHECK (slot IN (1, 2));
    END IF;

    IF NOT EXISTS (
        SELECT 1
          FROM pg_catalog.pg_constraint AS constraint_
          JOIN pg_catalog.pg_class AS relation_
            ON relation_.oid = constraint_.conrelid
          JOIN pg_catalog.pg_namespace AS namespace_
            ON namespace_.oid = relation_.relnamespace
         WHERE namespace_.nspname = 'loteria_numeros'
           AND relation_.relname = 'numeros'
           AND constraint_.conname = 'numeros_slot_check'
    ) THEN
        ALTER TABLE loteria_numeros.numeros
            ADD CONSTRAINT numeros_slot_check
            CHECK (slot IN (1, 2));
    END IF;
END
$migration$;

DROP INDEX IF EXISTS loteria_numeros.importaciones_una_activa_idx;

CREATE UNIQUE INDEX IF NOT EXISTS importaciones_una_activa_por_slot_idx
    ON loteria_numeros.importaciones (slot)
    WHERE estado = 'progreso';

CREATE INDEX IF NOT EXISTS idx_numeros_slot_numero
    ON loteria_numeros.numeros (slot, numero);

CREATE INDEX IF NOT EXISTS idx_numeros_slot_fracciones
    ON loteria_numeros.numeros (slot, fracciones);

COMMIT;
