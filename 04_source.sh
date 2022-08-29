#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

if has_table source ; then
psql <<EOF
ALTER TABLE "${SCHEMA}".source
  ADD COLUMN IF NOT EXISTS notes text default null,
  ADD COLUMN IF NOT EXISTS address text default null,
  ADD COLUMN IF NOT EXISTS coordinator varchar(100) default null,
  ADD COLUMN IF NOT EXISTS altname varchar(100) default null,
  ADD COLUMN IF NOT EXISTS grid varchar(15) default null,
  ADD COLUMN IF NOT EXISTS isactive boolean default false;
EOF

psql <<EOF
INSERT INTO source(
	code, is_active, institution,
	legal_name, alt_name, grid, coordinator_code, address,
	notes, last_registration, generate_from, generate_to,
	contract_no, c_year, coordinator_id)
SELECT upper(source), isactive, s.institution,
	s.legalname, s.altname, s.grid, s.coordinator, s.address,
	s.notes, s.lastregistration, s.generatefrom, s.generateto,
	s.contractno, s.cyear, p.id
FROM fm.source AS s LEFT JOIN person AS p
	ON p.code=s.coordinator
ON CONFLICT (code) DO UPDATE SET
  (is_active, institution,
  legal_name, alt_name, grid, coordinator_code, address,
  notes, last_registration, generate_from, generate_to,
  contract_no, c_year, coordinator_id)
= ROW
  (EXCLUDED.is_active, EXCLUDED.institution,
  EXCLUDED.legal_name, EXCLUDED.alt_name, EXCLUDED.grid, EXCLUDED.coordinator_code, EXCLUDED.address,
  EXCLUDED.notes, EXCLUDED.last_registration, EXCLUDED.generate_from, EXCLUDED.generate_to,
  EXCLUDED.contract_no, EXCLUDED.c_year, EXCLUDED.coordinator_id);
EOF
fi

if has_table source_original ; then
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
SELECT upper(source), false, s.institution,
	s.institution, s.altname, s.grid, s.coordinator, s.address,
	s.notes, s.lastregistration, s.generatefrom, s.generateto,
	s.contractno, s.cyear, p.id
FROM "${SCHEMA}".source_original AS s LEFT JOIN person AS p
	ON p.code=s.coordinator
  LEFT JOIN source AS d ON d.code=s.source
WHERE d.id IS NULL
ON CONFLICT (code) DO UPDATE SET
	(is_active, institution,
	legal_name, coordinator_code,
	last_registration, generate_from, generate_to,
	contract_no, c_year, coordinator_id)
= ROW
	(EXCLUDED.is_active, EXCLUDED.institution,
	EXCLUDED.legal_name, EXCLUDED.coordinator_code,
	EXCLUDED.last_registration, EXCLUDED.generate_from, EXCLUDED.generate_to,
	EXCLUDED.contract_no, EXCLUDED.c_year, EXCLUDED.coordinator_id);
EOF
fi

if has_table rdf_source ; then
psql <<EOF
ALTER TABLE "${SCHEMA}".rdf_source
  ADD COLUMN IF NOT EXISTS notes text default null,
  ADD COLUMN IF NOT EXISTS address text default null,
  ADD COLUMN IF NOT EXISTS coordinator varchar(100) default null,
  ADD COLUMN IF NOT EXISTS altname varchar(100) default null,
  ADD COLUMN IF NOT EXISTS grid varchar(15) default null,
  ADD COLUMN IF NOT EXISTS isactive boolean default false;
EOF

psql <<EOF
INSERT INTO source(
	code, is_active, institution,
	legal_name, alt_name, grid, coordinator_code, address,
	notes, last_registration, generate_from, generate_to,
	contract_no, c_year, coordinator_id)
SELECT uppper(source), false, s.institution,
	s.institution, s.altname, s.grid, s.coordinator, s.address,
	s.notes, s.lastregistration, s.generatefrom, s.generateto,
	s.contractno, s.cyear, p.id
FROM "${SCHEMA}".rdf_source AS s LEFT JOIN person AS p
	ON p.code=s.coordinator
  LEFT JOIN source AS d ON d.code=s.source
WHERE d.id IS NULL
ON CONFLICT (code) DO
  (institution,
  legal_name, coordinator_code,
  last_registration, generate_from, generate_to,
  contract_no, c_year, coordinator_id)
= ROW
  (EXCLUDED.institution,
  EXCLUDED.legal_name, EXCLUDED.coordinator_code,
  EXCLUDED.last_registration, EXCLUDED.generate_from, EXCLUDED.generate_to,
  EXCLUDED.contract_no, EXCLUDED.c_year, EXCLUDED.coordinator_id);
EOF
fi

psql <<EOF
UPDATE person
SET source_id=s.id
FROM "source" AS s
WHERE s.code=person.source_code AND
(source_id!=s.id OR source_id IS NULL);
EOF

has_table "source type" && psql <<EOF
DELETE FROM "${SCHEMA}"."source type" WHERE source='LVL' AND institution='Lincoln Ventures Limited';

UPDATE source SET sector=s.sector, provider_type=s."provider type"
FROM "${SCHEMA}"."source type" AS s WHERE s.source=source.code;
EOF

has_table ar_persons && psql <<EOF
INSERT INTO source(code, institution, is_active)
SELECT DISTINCT left(institution, 3), institution, true FROM "${SCHEMA}".ar_persons
WHERE institution IS NOT NULL AND trim(institution) != '' AND
  institution NOT IN (SELECT institution FROM source)
ON CONFLICT (code) DO NOTHING;
EOF
