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
ALTER TABLE "${SCHEMA}".source
  ADD COLUMN IF NOT EXISTS notes text default null,
  ADD COLUMN IF NOT EXISTS address text default null,
  ADD COLUMN IF NOT EXISTS coordinator varchar(100) default null,
  ADD COLUMN IF NOT EXISTS altname varchar(100) default null,
  ADD COLUMN IF NOT EXISTS grid varchar(15) default null,
  ADD COLUMN IF NOT EXISTS isactive boolean default false;
EOF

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
	ON p.code=s.coordinator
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

if psql -XSn10ztq -c "SELECT 1 FROM \"${SCHEMA}\".source_original LIMIT 0" >&/dev/null; then
psql <<EOF
ALTER TABLE "${SCHEMA}".source_original
  ADD COLUMN IF NOT EXISTS notes text default null,
  ADD COLUMN IF NOT EXISTS address text default null,
  ADD COLUMN IF NOT EXISTS coordinator varchar(100) default null,
  ADD COLUMN IF NOT EXISTS altname varchar(100) default null,
  ADD COLUMN IF NOT EXISTS grid varchar(15) default null,
  ADD COLUMN IF NOT EXISTS isactive boolean default null;
EOF

psql <<EOF
INSERT INTO source(
	code, is_active, institution,
	legal_name, alt_name, grid, coordinator_code, address,
	notes, last_registration, generate_from, generate_to,
	contract_no, c_year, coordinator_id)
SELECT source, false, s.institution,
	s.institution, s.altname, s.grid, s.coordinator, s.address,
	s.notes, s.lastregistration, s.generatefrom, s.generateto,
	s.contractno, s.cyear, p.id
FROM "${SCHEMA}".source_original AS s LEFT JOIN person AS p
	ON p.code=s.coordinator
  LEFT JOIN source AS d ON d.code=s.source
WHERE d.id IS NULL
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
fi

psql  <<EOF
UPDATE person
SET source_id=s.id
FROM "source" AS s
WHERE s.code=person.source_code AND
(source_id!=s.id OR source_id IS NULL);
EOF
