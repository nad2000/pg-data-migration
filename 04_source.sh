#!/usr/bin/env bash

DBUSER=rfda
if [ ! -S /run/postgresql/.s.PGSQL.5432 ] ; then
  export PGHOST=localhost
fi
export PGDATABASE="${2-rfda}"
export SCHEMA="${1-rfda}"
export PGUSER=$DBUSER
export APP=stage

psql  <<EOF
INSERT INTO source(
	code, is_active, institution,
	legal_name, alt_name, grid, coordinator_code, address,
	notes, last_registration, generate_from, generate_to,
	contract_no, c_year, coordinator_id)
SELECT source, isactive, s.institution,
	s.legalname, s.altname, s.grid, s.coordinator, s.address,
	s.notes, s.lastregistration, s.generatefrom, s.generateto,
	s.contractno, s.cyear, p.id
FROM fm.source AS s LEFT JOIN person AS p
	ON p.person=s.coordinator
ON CONFLICT (code) DO UPDATE SET
	(code, is_active, institution,
	legal_name, alt_name, grid, coordinator_code, address,
	notes, last_registration, generate_from, generate_to,
	contract_no, c_year, coordinator_id)
= ROW
	(EXCLUDED.code, EXCLUDED.is_active, EXCLUDED.institution,
	EXCLUDED.legal_name, EXCLUDED.alt_name, EXCLUDED.grid, EXCLUDED.coordinator_code, EXCLUDED.address,
	EXCLUDED.notes, EXCLUDED.last_registration, EXCLUDED.generate_from, EXCLUDED.generate_to,
	EXCLUDED.contract_no, EXCLUDED.c_year, EXCLUDED.coordinator_id);
EOF

psql  <<EOF
UPDATE person
SET source_id=s.id
FROM "source" AS s
WHERE s.code=person.source_code AND
(source_id!=s.id OR source_id IS NULL);
EOF
