#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

has_column fund_activity active || has_table fund_activity && psql <<EOF
ALTER TABLE "${SCHEMA}".fund_activity ADD COLUMN IF NOT EXISTS active boolean DEFAULT false;
EOF

has_table fund_activity &&  psql <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO "fund"(
  id, code, code3, description, cost_centre, catalyst_cost_centre, is_active)
SELECT
  s."id",
  fund, fund_3code, funddescription, costcentre, catalyst_costcentre,
  COALESCE(s.active, true)
FROM "${SCHEMA}".fund_activity AS s LEFT JOIN "fund" AS d ON d.code=s.fund
WHERE d.id IS NULL;

UPDATE "fund" AS f
SET is_active=COALESCE(fa.active, true)
FROM "${SCHEMA}".fund_activity AS fa WHERE fa.id=f.id AND fa."active" != f.is_active;
--
SELECT setval(
    pg_get_serial_sequence('fund', 'id'),
    (SELECT coalesce(max("id"), 0) FROM "fund") + 1, false);
EOF
