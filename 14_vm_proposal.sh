#!/usr/bin/env bash

DBUSER=rfda
if [ ! -S /run/postgresql/.s.PGSQL.5432 ] ; then
  export PGHOST=localhost
fi
export PGDATABASE="${2-rfda}"
export SCHEMA="${1-rfda}"
export PGUSER=$DBUSER
export APP=stage

function has_table() {
  psql -XSn10ztq -c "SELECT 1 FROM \"${SCHEMA}\".\"$1\" LIMIT 0" >&/dev/null; return $?;
}

has_table vm_preliminary && psql <<EOF
INSERT INTO proposal_vm(proposal_id, vision_matauranga_id, "degree")
SELECT p.id, vm.id, 100 FROM "${SCHEMA}".vm_preliminary AS s
JOIN vision_matauranga AS vm ON vm.code=s.vmcode
JOIN proposal AS p ON p."number"=s.proposal
ON CONFLICT (proposal_id, vision_matauranga_id) DO NOTHING;
EOF

has_table visionmatauranga && psql <<EOF
WITH s AS (
SELECT id AS proposal, 'ENS' AS vmcode
        FROM "${SCHEMA}".visionmatauranga
	WHERE taiao
UNION ALL
SELECT id, 'HSW'
	FROM "${SCHEMA}".visionmatauranga
	WHERE hauora
UNION ALL
SELECT id, 'INK'
	FROM "${SCHEMA}".visionmatauranga
	WHERE matauranga
UNION ALL
SELECT id, 'ECS'
	FROM "${SCHEMA}".visionmatauranga
	WHERE innovation
)
INSERT INTO proposal_vm(proposal_id, vision_matauranga_id, "degree")
SELECT p.id, vm.id, 100	FROM s
JOIN vision_matauranga AS vm ON vm.code=s.vmcode
JOIN proposal AS p ON p."number"=s.proposal
ON CONFLICT (proposal_id, vision_matauranga_id) DO NOTHING;
EOF
