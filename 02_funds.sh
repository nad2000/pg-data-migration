#!/usr/bin/env bash

DBUSER=rfda
if [ ! -f /run/postgresql/.s.PGSQL.5432 ] ; then
  export PGHOST=localhost
fi
export PGDATABASE="${2-rfda}"
export SCHEMA="${1-rfda}"
export PGUSER=$DBUSER

psql  <<EOF
INSERT INTO "fund"(id, code, code3, description, cost_centre, catalyst_cost_centre)
SELECT
  s."id",
  fund, fund_3code, funddescription, costcentre, catalyst_costcentre
FROM "${SCHEMA}".fund_activity AS s LEFT JOIN "fund" AS d ON d.code=s.fund
WHERE d.id IS NULL;
EOF
