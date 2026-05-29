#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

psql <<EOF
\echo ... ALTER TABLE stage.contract ADD COLUMN org_id ...
ALTER TABLE stage. contract ADD COLUMN IF NOT EXISTS
org_id integer NULL REFERENCES organisation(id) ON DELETE SET NULL;

\echo ... link staged contracts to organisations ...
UPDATE stage.contract AS c
SET org_id=o.id
FROM stage."source" AS s JOIN organisation AS o
	ON o.code=s.code AND o.name=s.institution
WHERE s.code=c.source_code AND c.org_id IS NULL;

\echo ... merge contracts from stage to main table ...
WITH s AS (SELECT DISTINCT ON (c.number, a.number)
	a.id AS application_id,
	-- a.number,
	c.number,
	c.refcode,
	coalesce(c.year, c.mf_round_yr) as "year",
	c.project_title,
	c.start_date,
	c.end_date,
	c.duration,
	CASE WHEN c.completed_on IS NOT NULL THEN 'archived' ELSE 'current' END "state",
	true AS is_vm_na,
	0 AS site_id
FROM stage.contract AS c JOIN application AS a
	ON a.number=c.proposal_number
		AND (a.is_preliminary IS NULL OR NOT a.is_preliminary)
  JOIN organisation AS o ON (o.code=c.source_code AND o.id=c.org_id)
  JOIN person AS p ON p.code=c.principal_code
  LEFT JOIN users_user AS u ON u.id=p.user_id
 ORDER BY c.number, a.number, a.id)
 MERGE INTO contract AS t
 USING s ON s.number=t.number
 WHEN MATCHED THEN DO NOTHING
 WHEN NOT MATCHED THEN INSERT (
	"number",
	application_id,
	requires_approval,
	is_variation,
	refcode,
	"year",
	project_title,
	start_date,
	end_date,
	duration,
	"state",
	is_vm_na,
	site_id
 ) VALUES (
	s.number,
	s.application_id,
	false,
	false,
	s.refcode,
	s."year",
	s.project_title,
	s.start_date,
	s.end_date,
	s.duration,
	s."state",
	true,
	0
 );
EOF

psql <<EOF
\echo ... merge contract allocations from stage to main table ...
WITH s AS (
	SELECT
		c.id AS contract_id,
		-- contract_number,
		period,
		allocation,
		contract_yr,
		financial_yr
		-- ,duration,
		-- contract_id
	FROM stage.contract_allocation AS s
	  JOIN contract AS c ON c.number=s.contract_number
)
MERGE INTO allocation AS t
USING s ON s.contract_id=t.contract_id AND s.period=t.period
WHEN MATCHED AND (
	s.allocation IS DISTINCT FROM t.allocation OR
	s.contract_yr IS DISTINCT FROM t.contract_yr OR
	s.financial_yr IS DISTINCT FROM t.financial_yr) THEN
	UPDATE SET
		allocation=coalesce(t.allocation, s.allocation),
		contract_yr=coalesce(t.contract_yr, s.contract_yr),
		financial_yr=coalesce(t.financial_yr, s.financial_yr)
WHEN NOT MATCHED THEN INSERT
	(contract_id, period, allocation, contract_yr, financial_yr)
	VALUES
	(s.contract_id, s.period, s.allocation, s.contract_yr, s.financial_yr);

-- stage.contract_amount  -- NO DATA
-- stage.contract_event -- NO DATA
-- stage.contract_exchange -- NO DATA
-- stage.contract_host -- not clear what it is (only 16 records)
-- stage.contract_panel_allocation -- not clear what it is (only 10 records)
-- stage.contract_seo_keyword -- NO DATA
/*
Not clear how to deal with keword lists containg both ',' and ';' as separators:
SELECT
-- number,
keyword_list
-- unnest(string_to_array(keyword_list, ';'))
FROM stage.contract
WHERE keyword_list IS NOT NULL AND trim(keyword_list)!=''
AND keyword_list ~ '\;' AND keyword_list ~ '\,';
*/

EOF

psql <<EOF
\echo ... merge contract FORs from stage to main table ...

WITH s AS (
  SELECT
	c.id AS contract_id,
	s.code,
	s.share
FROM stage.contract_for AS s
  JOIN stage.contract AS sc ON sc.id=s.contract_id
  JOIN contract AS c ON c.number=sc.number)
MERGE INTO contract_for AS t
USING s
ON t.contract_id=s.contract_id AND t.code=s.code
WHEN MATCHED AND t.share IS DISTINCT FROM s.share THEN UPDATE
	SET share=coalesce(t.share, s.share)
WHEN NOT MATCHED THEN INSERT (contract_id, code, "share")
	VALUES(s.contract_id, s.code, s.share);
EOF

psql <<EOF
\echo ... merge contract logs from stage to main table ...
WITH s AS (
	SELECT
		(SELECT id FROM django_content_type WHERE app_label='portal' AND model='contract' LIMIT 1) AS content_type_id,
		c.id AS object_id,
		logged_on AS created_at,
		note AS "content"
	FROM stage.contract_log AS s JOIN contract AS c ON c.number=s.contract_number)
MERGE INTO "note" AS t
USING s ON
	s.object_id=t.object_id
	AND s.content_type_id=t.content_type_id
	AND t.created_at=s.created_at
	AND t.content=s.content
WHEN NOT MATCHED THEN INSERT (created_at, content, object_id, content_type_id)
	VALUES (created_at, content, object_id, content_type_id)
WHEN MATCHED THEN DO NOTHING;
EOF

psql <<EOF
\echo ... merge RCCs from stage to main table ...
MERGE INTO rcc AS t
USING stage.rcc AS s
ON s.rcc=t.rcc
WHEN NOT MATCHED THEN INSERT
	(id, rcc, description, source, code)
	VALUES (s.id, s.rcc, s.description, s.source, s.code);
SELECT setval(pg_get_serial_sequence('rcc', 'id')
            , COALESCE(max(id) + 1, 1)
            , false)
FROM rcc;

\echo ... merge contract RCCs from stage to main table ...
MERGE INTO contract_rcc AS t
USING stage.contract_rcc AS s
	JOIN stage.contract AS sc ON sc.id=s.contract_id
	JOIN contract AS c ON c.number=sc.number
ON s.rcc_id=t.rcc_id AND c.id=t.contract_id
WHEN NOT MATCHED THEN INSERT (share, contract_id, rcc_id)
VALUES (s.share, c.id, s.rcc_id);
EOF

psql <<EOF
MERGE INTO contract_seo AS t
USING stage.contract_seo AS s JOIN stage.contract AS sc ON sc.id=s.contract_id
  JOIN contract AS c ON c.number=sc.number
  JOIN stage.socio_economic_objective AS seo ON seo.id=s.seo_id
ON t.contract_id=c.id AND t.code=seo.code
WHEN MATCHED AND s.share IS DISTINCT FROM t.share THEN
  UPDATE SET share=coalesce(t.share, s.share)
WHEN NOT MATCHED THEN INSERT  ("share", contract_id, code)
VALUES (s.share, c.id, seo.code);
EOF

psql <<EOF
\echo .. org_map ...
CREATE TEMPORARY TABLE org_map AS
SELECT upper(trim(name)) AS "name", id AS org_id FROM organisation
UNION
SELECT upper(trim(name)), org_id FROM org_name;
CREATE INDEX idx_org_map ON org_map(name);

\echo ... merge contract members from stage to main table ...
WITH ff AS (
	SELECT
	  contract_number, person_code, "role",
	  CASE WHEN sum(fte) > 0.0001 THEN true ELSE false END AS is_funded
	FROM stage.contract_team WHERE contract_number IS NOT NULL
	GROUP BY contract_number, person_code, "role"
),
s AS (
	SELECT DISTINCT ON (s.id)
		p.user_id,
		om.org_id AS org_id,
		s.contract_number,
		-- period,
		-- contract_date,
		-- code,
		s.person_name AS "name",
		s.person_code,
		-- institution,
		s.is_postdoc,
		-- fte,
		country_name,
		-- contract_id,
		s.country,
		s."role",
		coalesce(p.email, u.email) AS "email",
		p.id AS person_id,
		coalesce(ff.is_funded, false) AS is_funded
	FROM stage.contract_team AS s LEFT JOIN person AS p ON p.code=s.person_code
	LEFT JOIN org_map AS om ON om.name=upper(trim(s.institution))
	LEFT JOIN users_user AS u ON p.user_id=u.id
	LEFT JOIN ff ON ff.contract_number=s.contract_number AND ff.person_code=s.person_code AND ff."role"=s."role"
)
MERGE INTO contract_member AS t
USING s JOIN contract AS c ON c.number=s.contract_number
ON t.contract_id=c.id AND t."role"=s."role" AND (
	t.user_id=s.user_id
	OR s.user_id IS NULL AND t.person_id=s.person_id
	OR s.user_id IS NULL AND s.person_id IS NOT NULL AND t.name=s.name
)
WHEN NOT MATCHED THEN INSERT (email, contract_id, user_id, role, is_postdoc, person_id, name, org_id, is_funded)
VALUES  (s.email, c.id, s.user_id, s."role", s.is_postdoc, s.person_id, s.name, s.org_id, s.is_funded);
-- TODO: Update!

EOF
