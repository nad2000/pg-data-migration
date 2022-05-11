#!/usr/bin/env bash

DBUSER=rfda
if [ ! -S /run/postgresql/.s.PGSQL.5432 ] ; then
  export PGHOST=localhost
fi
export PGDATABASE="${2-rfda}"
export SCHEMA="${1-rfda}"
export PGUSER=$DBUSER
export APP=stage

psql -XSn10ztq -c "SELECT 1 FROM \"${SCHEMA}\".publication_type LIMIT 0" >&/dev/null &&  psql <<EOF
INSERT INTO publication_type(code, description)
SELECT ptype, description
FROM "${SCHEMA}".publication_type
ON CONFLICT (code) DO UPDATE
SET description=EXCLUDED.description;
EOF

psql -XSn10ztq -c "SELECT 1 FROM \"${SCHEMA}\".publication_status LIMIT 0" >&/dev/null &&  psql <<EOF
INSERT INTO public.publication_status(
	code, description, type_id)
SELECT pstatus, s.description, t.id
FROM "${SCHEMA}".publication_status AS s LEFT JOIN publication_type AS t
ON t.code=s.ptype
ON CONFLICT (type_id, code) DO UPDATE
SET description=EXCLUDED.description;
EOF

psql  <<EOF
INSERT INTO "publication"(
  id, rsnz_ref, contract_number, status_date,
  title, title2, host, journal, publisher, editor, "location",
  url, volume, year_ref, page_ref, host_ref, citations,
  citations_date, abstract, uid, updated_at, impact_factor,
  impact_year, xcr, isi_loc, contract_id, status_id, type_id)
SELECT
  pid, rsnzref, contract, pstatus_date,
  s.title, s.title2, s.host, s.journal, s.publisher, s.editor, s."location",
  s.url, s.volume, yearref, pageref, hostref, s.citations,
  citationsdate, s.abstract, s.uid, lastupdate, impactfactor,
  impactyear, s.xcr, s.isi_loc, c.id, ps.id, pt.id
FROM "${SCHEMA}".publication AS s
LEFT JOIN contract AS c ON c.number=s.contract
LEFT JOIN publication_type AS pt
  ON pt.code=s.ptype
LEFT JOIN publication_status AS ps
  ON ps.type_id=pt.id AND ps.code=s.pstatus
LEFT JOIN "publication" AS d ON d.contract_number=s.contract
  AND s.title=d.title
  AND d.type_id=pt.id
  AND (d.status_date>s.pstatus_date)
WHERE d.id IS NULL
ON CONFLICT (id) DO UPDATE
SET (rsnz_ref, contract_number, status_date,
  title, title2, host, journal, publisher, editor, "location",
  url, volume, year_ref, page_ref, host_ref, citations,
  citations_date, abstract, uid, updated_at, impact_factor,
  impact_year, xcr, isi_loc, contract_id, status_id)
= ROW (
  EXCLUDED.rsnz_ref, EXCLUDED.contract_number, EXCLUDED.status_date,
  EXCLUDED.title, EXCLUDED.title2, EXCLUDED.host, EXCLUDED.journal, EXCLUDED.publisher, EXCLUDED.editor, EXCLUDED."location",
  EXCLUDED.url, EXCLUDED.volume, EXCLUDED.year_ref, EXCLUDED.page_ref, EXCLUDED.host_ref, EXCLUDED.citations,
  EXCLUDED.citations_date, EXCLUDED.abstract, EXCLUDED.uid, EXCLUDED.updated_at, EXCLUDED.impact_factor,
  EXCLUDED.impact_year, EXCLUDED.xcr, EXCLUDED.isi_loc, EXCLUDED.contract_id, EXCLUDED.status_id);
EOF
