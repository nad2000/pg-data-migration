#!/usr/bin/env bash

DBUSER=rfda
if [ ! -S /run/postgresql/.s.PGSQL.5432 ] ; then
  export PGHOST=localhost
fi
export PGDATABASE="${2-rfda}"
export SCHEMA="${1-rfda}"
export PGUSER=$DBUSER
export APP=stage

psql -XSn10ztq -c "SELECT 1 FROM \"${SCHEMA}\".coor_roles LIMIT 0" >&/dev/null &&  psql <<EOF
INSERT INTO public.coordinator_role(
	id, code, description)
SELECT id, "role", description
        FROM "${SCHEMA}".coor_roles
ON CONFLICT (id) DO UPDATE
SET (code, description)
=
ROW (EXCLUDED.code, EXCLUDED.description);
EOF

psql  <<EOF
-- TODO
EOF
