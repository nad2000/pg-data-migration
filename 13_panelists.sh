#!/usr/bin/env bash

DBUSER=rfda
if [ ! -S /run/postgresql/.s.PGSQL.5432 ] ; then
  export PGHOST=localhost
fi
export PGDATABASE="${2-rfda}"
export SCHEMA="${1-rfda}"
export PGUSER=$DBUSER
export APP=stage

psql -XSn10ztq -c "SELECT 1 FROM \"${SCHEMA}\".panellist LIMIT 0" >&/dev/null &&  psql <<EOF
INSERT INTO panellist(
  "role", elected_on, expires_on,
  is_active, fund_type,
  fund_id, panel_id, person_id)
SELECT -- DISTINCT ON (panel, person, fund)
  role, elected, expires, s.active, fundtype,
  fund.id, panel.id, person.id
FROM "${SCHEMA}".panellist AS s
JOIN panel ON panel.code=s.panel
JOIN person ON person.code=s.person
JOIN fund ON fund.code=s.fund
-- ORDER BY s.panel, s.person, s.fund, s.elacted DESC, s.expires DESC
ON CONFLICT (panel_id, person_id, elected_on, expires_on)
DO UPDATE
SET (
  "role", elected_on, expires_on,
  is_active, fund_type,
  fund_id, panel_id, person_id)
= ROW (
  EXCLUDED."role", EXCLUDED.elected_on, EXCLUDED.expires_on,
  EXCLUDED.is_active, EXCLUDED.fund_type,
  EXCLUDED.fund_id, EXCLUDED.panel_id, EXCLUDED.person_id)
EOF
