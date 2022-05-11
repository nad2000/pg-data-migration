#!/usr/bin/env bash

DBUSER=rfda
if [ ! -S /run/postgresql/.s.PGSQL.5432 ] ; then
  export PGHOST=localhost
fi
export PGDATABASE="${2-rfda}"
export SCHEMA="${1-rfda}"
export PGUSER=$DBUSER

psql -XSn10ztq -c "SELECT 1 FROM \"${SCHEMA}\".panel_master LIMIT 0" >&/dev/null &&  psql <<EOF
INSERT INTO "panel"(
  "id", "state", code, description, active, fund_id)
SELECT
  s."id", 'active', panel, s.description, s.active, m.id
FROM "${SCHEMA}".panel_master AS s JOIN "fund" AS m ON m.code=s.fund
LEFT JOIN "panel" AS d ON d.id=s.id
WHERE d.id IS NULL;
EOF
