-- Backup migration file - tenant_id is now in schema.sql
-- This file ensures compatibility if schema was created before the fix
ALTER TABLE sys_user ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT NULL;
