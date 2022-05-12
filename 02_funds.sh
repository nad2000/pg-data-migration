#!/usr/bin/env bash

DBUSER=rfda
if [ ! -S /run/postgresql/.s.PGSQL.5432 ] ; then
  export PGHOST=localhost
fi
export PGDATABASE="${2-rfda}"
export SCHEMA="${1-rfda}"
export PGUSER=$DBUSER

function has_table() {
  psql -XSn10ztq -c "SELECT 1 FROM \"${SCHEMA}\".\"$1\" LIMIT 0" >&/dev/null; return $?;
}

has_table fund_activity &&  psql <<EOF
INSERT INTO "fund"(id, code, code3, description, cost_centre, catalyst_cost_centre)
SELECT
  s."id",
  fund, fund_3code, funddescription, costcentre, catalyst_costcentre
FROM "${SCHEMA}".fund_activity AS s LEFT JOIN "fund" AS d ON d.code=s.fund
WHERE d.id IS NULL;
EOF
