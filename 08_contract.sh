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
INSERT INTO contract(
  "number", proposal_number, project, mf_round_yr,
  duration, notation, "year", completed, category,
  keyword_list,
  abstract, url, fin_received, fin_supp,
  fund_id, proposal_id, principal_id, coordinator_id)
SELECT
  contract, s.proposal, s.project,
  date_part('y', mfroundyr)::varchar,
  s.duration, s.notation, s."year", s.completed, s.category,
  keywords,
  s.abstract, s.url, finreceived, finsupp,
  f.id, p.id, pr.id, co.id
FROM "${SCHEMA}".contract AS s
LEFT JOIN proposal AS p ON p.number=s.proposal
LEFT JOIN person AS pr ON pr.person=s.principal
LEFT JOIN person AS co ON co.person=s.coordinator
LEFT JOIN fund AS f ON f.code=s.fund
/*
LEFT JOIN contract AS d
  ON (d.fund_id=f.id AND d.proposal_id=p.id
     AND d.principal_id=pr.id AND d.coordinator_id=co.id)
	 OR d.proposal_number=s.proposal
WHERE d.id IS NULL ;
*/
ON CONFLICT ("number") DO UPDATE
SET (
  proposal_number, project, mf_round_yr,
  duration, notation, "year", completed, category,
  keyword_list,
  abstract, url, fin_received, fin_supp,
  fund_id, proposal_id, principal_id, coordinator_id)
= ROW (
  EXCLUDED.proposal_number, EXCLUDED.project,
  EXCLUDED.mf_round_yr, EXCLUDED.duration, EXCLUDED.notation,
  EXCLUDED."year", EXCLUDED.completed, EXCLUDED.category,
  EXCLUDED.keyword_list, EXCLUDED.abstract, EXCLUDED.url,
  EXCLUDED.fin_received, EXCLUDED.fin_supp,
  EXCLUDED.fund_id, EXCLUDED.proposal_id,
  EXCLUDED.principal_id, EXCLUDED.coordinator_id
);
EOF

psql <<EOF
CREATE TABLE IF NOT EXISTS contract_keyword(
  contract_id bigint,
  name varchar(2000),
  slug varchar(2000));
EOF

psql  <<EOF
WITH r AS (
  SELECT unnest(string_to_array(replace(replace(keyword_list, ';', ','), '\r\n', ','), ',')) AS kw, id
  FROM contract
  WHERE keyword_list IS NOT NULL AND trim(keyword_list)!=''),
  k AS (SELECt DISTINCT id AS contract_id, trim(kw) AS kw FROM r EXCEPT SELECT contract_id, name FROM contract_keyword),
  ks AS (SELECT contract_id, kw, replace(kw, ' ', '-') slug FROM k)
INSERT INTO contract_keyword(contract_id, name, slug)
SELECT contract_id, kw, slug FROM ks;
-- WHERE length(kw)>100;
EOF

psql  <<EOF
INSERT INTO keyword(name, slug)
SELECT DISTINCT ck.name, ck.slug FROM contract_keyword AS ck
LEFT JOIN keyword AS k ON k.name=ck.name OR k.slug=ck.slug
WHERE k.id IS NULL AND length(ck.name) <= 100
ORDER BY ck.name, ck.slug;
EOF

psql  <<EOF
INSERT INTO keyworded_item(object_id, content_type_id, tag_id)
SELECT pk.contract_id, (SELECT id FROM  django_content_type WHERE app_label='${APP}' AND model='contract' LIMIT 1), k.id
FROM keyword AS k JOIN contract_keyword AS pk ON pk.name=k.name
EXCEPT SELECT object_id, content_type_id, tag_id FROM keyworded_item;
/*
LEFT JOIN keyworded_item AS ki
  ON ki.object_id=pk.contract_id
  AND ki.content_type_id=(SELECT id FROM  django_content_type WHERE app_label='${APP}' AND model='contract' LIMIT 1)
  AND ki.tag_id=k.id
WHERE ki.is IS NULL
*/
EOF
