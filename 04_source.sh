#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

# for t in $(psql -Xnz0t -U  pmspp pmspp -c "SELECT table_name FROM information_schema.columns WHERE table_schema='${SCHEMA}' AND column_name='source'") ;
# psql -t0 -c "SELECT table_name FROM information_schema.columns WHERE column_name='app_id' AND table_schema='${SCHEMA}'"
psql -Xnz0t -U  pmspp pmspp -c "SELECT table_name FROM information_schema.columns WHERE table_schema='${SCHEMA}' AND column_name='source'" | while read -r table
do
  if [ -n "${table}" ]; then
      echo --- UPDATE "${SCHEMA}"."${table}" ...
        psql <<EOF
    SET search_path TO stage,"${SCHEMA}","\$user",public;
    \echo ... UPDATE "${SCHEMA}"."${table}" ...
    UPDATE "${SCHEMA}"."${table}"
    SET source=upper(source)
    WHERE source!=upper(source);
EOF
  fi
done

if has_table source ; then
psql <<EOF
SET search_path TO stage,"\$user",public;
ALTER TABLE "${SCHEMA}".source
  ADD COLUMN IF NOT EXISTS notes text default null,
  ADD COLUMN IF NOT EXISTS address text default null,
  ADD COLUMN IF NOT EXISTS ror varchar(100) default null,
  ADD COLUMN IF NOT EXISTS coordinator varchar(100) default null,
  ADD COLUMN IF NOT EXISTS altname varchar(100) default null,
  ADD COLUMN IF NOT EXISTS grid varchar(15) default null,
  ADD COLUMN IF NOT EXISTS isactive boolean default false;
EOF

psql <<EOF
SET search_path TO stage,"${SCHEMA}","\$user",public;
\echo ... INSERT INTO source ...
INSERT INTO source(
  code, is_active, institution,
  legal_name, alt_name, grid, coordinator_code, address,
  notes, last_registration, generate_from, generate_to,
  contract_no, c_year, ror, coordinator_id)
SELECT upper(source), isactive, s.institution,
  s.legalname, s.altname, s.grid, s.coordinator, s.address,
  s.notes, s.lastregistration, s.generatefrom, s.generateto,
  s.contractno, s.cyear, s.ror, p.id
FROM "${SCHEMA}".source AS s LEFT JOIN person AS p
	ON p.code=s.coordinator
ON CONFLICT (code) DO UPDATE SET
  (is_active, institution,
  legal_name, alt_name, grid, ror, coordinator_code, address,
  notes, last_registration, generate_from, generate_to,
  contract_no, c_year, coordinator_id)
= ROW (
  source.is_active OR EXCLUDED.is_active,
  COALESCE(source.institution, EXCLUDED.institution),
  COALESCE(source.legal_name, EXCLUDED.legal_name),
  COALESCE(source.alt_name, EXCLUDED.alt_name),
  COALESCE(source.grid, EXCLUDED.grid),
  COALESCE(source.ror, EXCLUDED.ror),
  COALESCE(source.coordinator_code, EXCLUDED.coordinator_code),
  COALESCE(source.address, EXCLUDED.address),
  COALESCE(source.notes, EXCLUDED.notes),
  COALESCE(source.last_registration, EXCLUDED.last_registration),
  COALESCE(source.generate_from, EXCLUDED.generate_from),
  COALESCE(source.generate_to, EXCLUDED.generate_to),
  COALESCE(source.contract_no, EXCLUDED.contract_no),
  COALESCE(source.c_year, EXCLUDED.c_year),
  COALESCE(source.coordinator_id, EXCLUDED.coordinator_id)
);
EOF
fi

has_table source_ror && psql <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO source(
  code, is_active, institution,
  legal_name, alt_name,
  ror, gst, nzbn, charities_registration,
  coordinator_code, address, nz_ris_type,
  city, country,
  description, website,
  notes,
  coordinator_id)
SELECT upper(source), isactive, s.institution,
  s.legalname, s.altname,
  s.ror, s.gst, s.nzbn, s.charitiesregistration,
  s.coordinator, s.address, s.nzristype,
  s.city, s.countryiso,
  s.description, s.website,
  s.notes,
  p.id
FROM "${SCHEMA}".source_ror AS s LEFT JOIN person AS p
	ON p.code=s.coordinator
ON CONFLICT (code) DO UPDATE SET (
  is_active,
  institution,
  legal_name,
  alt_name,
  coordinator_code,
  ror,
  gst,
  nzbn,
  charities_registration,
  address,
  nz_ris_type,
  city,
  country,
  description,
  website,
  notes,
  coordinator_id)
= ROW (
  source.is_active OR EXCLUDED.is_active,
  COALESCE(source.institution, EXCLUDED.institution),
  COALESCE(source.legal_name, EXCLUDED.legal_name),
  COALESCE(source.alt_name, EXCLUDED.alt_name),
  COALESCE(source.coordinator_code, EXCLUDED.coordinator_code),
  COALESCE(source.ror, EXCLUDED.ror),
  COALESCE(source.gst, EXCLUDED.gst),
  COALESCE(source.nzbn, EXCLUDED.nzbn),
  COALESCE(source.charities_registration, EXCLUDED.charities_registration),
  COALESCE(source.address, EXCLUDED.address),
  COALESCE(source.nz_ris_type, EXCLUDED.nz_ris_type),
  COALESCE(source.city, EXCLUDED.city),
  COALESCE(source.country, EXCLUDED.country),
  COALESCE(source.description, EXCLUDED.description),
  COALESCE(source.website, EXCLUDED.website),
  COALESCE(source.notes, EXCLUDED.notes),
  COALESCE(source.coordinator_id, EXCLUDED.coordinator_id)
);
EOF

if has_table source_original ; then
psql <<EOF
SET search_path TO stage,"\$user",public;
ALTER TABLE "${SCHEMA}".source_original
  ADD COLUMN IF NOT EXISTS notes text default null,
  ADD COLUMN IF NOT EXISTS address text default null,
  ADD COLUMN IF NOT EXISTS coordinator varchar(100) default null,
  ADD COLUMN IF NOT EXISTS altname varchar(100) default null,
  ADD COLUMN IF NOT EXISTS grid varchar(15) default null,
  ADD COLUMN IF NOT EXISTS isactive boolean default null;
EOF

psql <<EOF
SET search_path TO stage,"\$user",public;
SET search_path TO stage,"\$user",public;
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
= ROW (
  source.is_active OR EXCLUDED.is_active,
  COALESCE(source.institution, EXCLUDED.institution),
  COALESCE(source.legal_name, EXCLUDED.legal_name),
  COALESCE(source.coordinator_code, EXCLUDED.coordinator_code),
  COALESCE(source.last_registration, EXCLUDED.last_registration),
  COALESCE(source.generate_from, EXCLUDED.generate_from),
  COALESCE(source.generate_to, EXCLUDED.generate_to),
  COALESCE(source.contract_no, EXCLUDED.contract_no),
  COALESCE(source.c_year, EXCLUDED.c_year),
  COALESCE(source.coordinator_id, EXCLUDED.coordinator_id)
);
EOF
fi

if has_table rdf_source ; then
psql <<EOF
SET search_path TO stage,"\$user",public;
ALTER TABLE "${SCHEMA}".rdf_source
  ADD COLUMN IF NOT EXISTS notes text default null,
  ADD COLUMN IF NOT EXISTS address text default null,
  ADD COLUMN IF NOT EXISTS coordinator varchar(100) default null,
  ADD COLUMN IF NOT EXISTS altname varchar(100) default null,
  ADD COLUMN IF NOT EXISTS grid varchar(15) default null,
  ADD COLUMN IF NOT EXISTS isactive boolean default false;
EOF

psql <<EOF
SET search_path TO stage,"\$user",public;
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
SET search_path TO stage,"\$user",public;
UPDATE person
SET source_id=s.id
FROM "source" AS s
WHERE s.code=person.source_code AND
(source_id!=s.id OR source_id IS NULL);
EOF

has_table "source type" && psql <<EOF
SET search_path TO stage,"\$user",public;
DELETE FROM "${SCHEMA}"."source type" WHERE source='LVL' AND institution='Lincoln Ventures Limited';

UPDATE source SET sector=s.sector, provider_type=s."provider type"
FROM "${SCHEMA}"."source type" AS s WHERE s.source=source.code;
EOF

has_table ar_persons && psql <<EOF
SET search_path TO stage,"\$user",public;
INSERT INTO source(code, institution, is_active)
SELECT DISTINCT left(institution, 3), institution, true FROM "${SCHEMA}".ar_persons
WHERE institution IS NOT NULL AND trim(institution) != '' AND
  institution NOT IN (SELECT institution FROM source)
ON CONFLICT (code) DO NOTHING;
EOF
