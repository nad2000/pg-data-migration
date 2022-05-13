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
INSERT INTO public.coordinator_role(code, description)
SELECT "role", description FROM "${SCHEMA}".coor_roles
ON CONFLICT (code) DO UPDATE SET description = EXCLUDED.description;
EOF

psql  <<EOF
WITH r AS (
SELECT CASE code
	WHEN 'MF' THEN 'MAR'
	WHEN 'RF' THEN 'RFT'
	WHEN 'RD' THEN 'RDF'
	END AS coordinatorrole_id, id AS fund_id
FROM fund)
INSERT INTO coordinator_role_fund(coordinatorrole_id, fund_id)
SELECT coordinatorrole_id, fund_id
FROM r
WHERE coordinatorrole_id IS NOT NULL
ON CONFLICT (coordinatorrole_id, fund_id) DO NOTHING;
EOF

psql  <<EOF
WITH c AS (
	SELECT DISTINCT ON (p.source_id, p.coordinator_id, p.fund_id)
		s.code AS source_code,
		true AS is_active,
		p.coordinator_id AS person_id,
		crf.coordinatorrole_id AS role_id,
		p.source_id
	FROM proposal AS p
	JOIN "source" AS s ON s.id=p.source_id
	JOIN coordinator_role_fund AS crf ON p.fund_id
	ORDER BY
		p.source_id, p.coordinator_id, p.fund_id, p.year DESC
)
INSERT INTO coordinator(
	source_code, is_active, person_id, role_id, source_id)
SELECT source_code, is_active, person_id, role_id, source_id
FROM c
ON CONFLICT (role_id, person_id, source_id) DO NOTHING;
EOF
