#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

psql <<EOF
ALTER TABLE stage.proposal ADD COLUMN IF NOT EXISTS round_id int NULL;
WITH s AS (
	SELECT
	  s.code, extract(year from r.opens_on)::varchar AS "year", r.id AS round_id
	FROM "round" AS r JOIN scheme AS s ON s.id=r.scheme_id
	-- WHERE r.site_id=0
)
UPDATE stage.proposal AS p
SET round_id=s.round_id
FROM s WHERE p.round_id IS NULL AND p.number ILIKE s.code||'%' AND p.year=s.year;
EOF

psql <<EOF
\echo ... INSERT INTO "scheme"(code, title, title_en, site_id) ...
WITH s AS (
  SELECT DISTINCT f.code3, f.description
  FROM stage.proposal AS p LEFT JOIN stage.fund AS f
    ON p.number ILIKE f.code3||'%'
)
INSERT INTO "scheme"(code, title, title_en, site_id)
SELECT code3, description, description, 0 FROM s
WHERE code3 NOT IN (SELECT code FROM "scheme");
EOF

psql <<EOF
\echo ... INSERT INTO "round" ...
WITH s AS (
  SELECT DISTINCT f.code3, f.description, p.year
  FROM stage.proposal AS p LEFT JOIN stage.fund AS f
    ON p.number ILIKE f.code3||'%'
)
INSERT INTO "round" (
	scheme_id, opens_on, closes_at, title, title_en,
	site_id, has_online_scoring, applicant_cv_required,
	can_nominate, direct_application_allowed, ethics_statement_required,
	nominator_cv_required, pid_required, presentation_required, referee_cv_required,
	research_summary_required, team_can_apply, has_referees, letter_of_support_required, has_title,
	notify_nominator, has_fors, has_keywords, has_seos, has_toas, has_vmts,
	is_flexible_number_of_referees, research_experience_in_years_required,
	has_three_parties, required_submitted_testimonials, can_specify_panel,
	nomination_form_required, testimonials_required, is_partial_profile_allowed, has_ftes,
	member_letter_of_support_required, member_research_experience_in_years_required,
	"ordering"
)
SELECT
	scheme.id,
	(s.year||'-03-01')::date,
	(s.year||'-12-01')::date,
	s.description||' - '||s.year,
	s.description||' - '||s.year,
	0, false, false, false, false, false, false,
	false, false, false, false, false, false, false, false,
	false, false, false, false, false, false, false, false,
	false, false, false, false, false, false, false,
	false, false,
	0
FROM s JOIN scheme ON scheme.code=s.code3
LEFT JOIN "round" AS r
  ON r.scheme_id=scheme.id AND r.title=s.description||' - '||s.year
WHERE r.id IS NULL;

EOF


psql <<EOF
WITH s AS (
	SELECT DISTINCT ON (s."number", s.is_preliminary)
		s.id,
		 s."number",
		 s."state",
		 -- address_id,
		 -- application_title,
		 -- awarded_amount,
		 -- budget,
		 -- city,
		 -- created_at,
		 EXTRACT(YEAR FROM s.duration) AS duration_in_years,
		 EXTRACT(MONTH FROM s.duration) AS duration_in_months,
		 EXTRACT(DAY FROM s.duration) AS duration_in_days,
		 coalesce(pp.email, 'N/A') AS email,
		 coalesce(pp.first_name, 'N/A') AS first_name, pp.middle_names, coalesce(pp.last_name, 'N/A') AS last_name,
		 s.is_team_application,
		 p.mobile_phone,
		 s.org_id,
		 coalesce(o.name, 'N/A') AS organisation,
		 coalesce(source.address,'N/A') AS postal_address,
		 coalesce(a.city, 'N/A') AS city,
		 coalesce(a.postcode, 'N/A') AS postcode,
		 -- panel_id,
		 -- photo_identity,
		 'N/A' AS position,
		 -- preliminary_id,
		 s.duration AS proposed_duration,
		 s.start_date AS proposed_start_date,
		 -- requested_amount,
		 -- research_experience_in_years,
		 s.round_id,
		 -- 0 AS site_id,
		 -- state_changed_at,
		 -- submitted_by_id,
		 -- summary_en,
		 -- summary_mi,
		 -- tac_accepted_at,
		 -- team_name,
		 -- title,
		 /* toa_applied,
		 toa_basic,
		 toa_experimental,
		 toa_strategic, */
		 -- updated_at,
		 -- vm_ecs, vm_ens, vm_hsw, vm_ink, vm_rationale,
		 s.is_preliminary,
		 coalesce(
		 	CASE WHEN NOT s.is_preliminary THEN s.abstract ELSE s.summary END,
		 	CASE WHEN s.is_preliminary THEN s.abstract ELSE s.summary END
		 ) AS summary
	FROM stage.proposal AS s
	LEFT JOIN stage.proposal_team AS pt ON pt.proposal_id=s.id
	LEFT JOIN stage.person AS p ON p.id = s.principal_id OR (pt.person_id=p.id AND pt."role"='PI')
	LEFT JOIN person AS pp ON pp.id=p.person_id
	LEFT JOIN stage.person AS co ON co.id = s.coordinator_id
	LEFT JOIN organisation AS o ON s.org_id=o.id
	LEFT JOIN stage.source ON source.id=s.source_id
	LEFT JOIN address AS a ON a.id=source.address_id
)
MERGE INTO "application" AS t
USING s ON s.number=t.number AND s.is_preliminary=t.is_preliminary
WHEN NOT MATCHED THEN INSERT (
	 "number", "state",
	 duration_in_years, duration_in_months, duration_in_days,
	 email, first_name, middle_names, last_name,
	 is_team_application,
	 mobile_phone,
	 org_id,
	 organisation,
	 postal_address, city, postcode,
	 position,
	 -- proposed_duration,
	 proposed_start_date,
	 round_id,
	 is_preliminary,
	 summary,
	 site_id, is_tac_accepted, is_bilingual, is_vm_na)
VALUES (
	 s."number", s."state",
	 s.duration_in_years, s.duration_in_months, s.duration_in_days,
	 s.email, s.first_name, s.middle_names, s.last_name,
	 s.is_team_application,
	 s.mobile_phone,
	 s.org_id,
	 s.organisation,
	 s.postal_address, s.city, s.postcode,
	 s.position,
	 -- s.proposed_duration,
	 s.proposed_start_date,
	 s.round_id,
	 s.is_preliminary,
	 s.summary,
	 0, false, false, true)
WHEN MATCHED THEN DO NOTHING;
EOF

psql <<EOF
ALTER TABLE stage.proposal_team ADD COLUMN IF NOT EXISTS is_funded boolean;
WITH s0 AS (SELECT member_id, sum(fte) AS fte FROM stage.proposal_effort GROUP BY member_id),
s AS (
  SELECT pt.id, s0.fte
  FROM stage.proposal_team AS pt LEFT JOIN s0 ON s0.member_id=pt.id
)
UPDATE stage.proposal_team AS pt
SET is_funded=(s.fte IS NOT NULL AND s.fte>0.0)
FROM s WHERE s.id=pt.id AND pt.is_funded IS NULL;
EOF

psql <<EOF
WITH s0 AS (
	SELECT
		a.id AS application_id,
		p.id AS person_id,
		coalesce(p.email, u.email,
			'P/'||s.person_code||'@portals.royalsociety.org.nz',
			'P/NA@portals.royalsociety.org.nz'
			) AS email,
		p.user_id,
		coalesce(u.first_name, p.first_name, sp.firstname) AS first_name,
		coalesce(u.last_name, p.last_name, sp.lastname) AS last_name,
		s.role,
		s.is_funded,
		s.is_postdoc,
		s.person_code
	FROM stage.proposal_team AS s
	JOIN stage.proposal AS pr ON pr.id=s.proposal_id
	LEFT JOIN stage.person AS sp ON s.person_id=sp.id AND s.person_code=sp.code
	LEFT JOIN person AS p ON p.id=sp.person_id AND s.person_code=p.code
	LEFT JOIN users_user AS u ON u.id=p.user_id
	JOIN application AS a ON a.number=pr.number AND a.site_id=0
		AND a.is_preliminary IS NOT DISTINCT FROM pr.is_preliminary
	-- LEFT JOIN "member" AS m ON
), s AS (
	SELECT DISTINCT ON (application_id, email) s0.*
	FROM s0
	ORDER BY application_id, email
)
MERGE INTO "member" AS t
USING s ON s.application_id=t.application_id AND s.email=t.email
WHEN NOT MATCHED THEN INSERT (
		application_id, person_id, email, user_id, "role", is_funded, is_postdoc, first_name, last_name)
	VALUES(s.application_id, s.person_id, s.email, s.user_id, s.role, s.is_funded, s.is_postdoc, s.first_name, s.last_name)
WHEN MATCHED
	AND (
		s.person_id IS DISTINCT FROM t.person_id
		OR s.user_id IS DISTINCT FROM t.user_id
		OR s.role IS DISTINCT FROM t.role
		OR s.is_funded IS DISTINCT FROM t.is_funded
		OR s.is_postdoc IS DISTINCT FROM t.is_postdoc
		OR s.first_name IS DISTINCT FROM t.first_name
		OR s.last_name IS DISTINCT FROM t.last_name
	)
THEN UPDATE SET
	 person_id=coalesce(s.person_id, t.person_id),
 	 first_name=coalesce(s.first_name, t.first_name),
 	 last_name=coalesce(s.last_name, t.last_name),
	 user_id=coalesce(s.user_id, t.user_id),
	 "role"=coalesce(s.role, t.role),
	 is_funded=coalesce(s.is_funded, t.is_funded),
	 is_postdoc=coalesce(s.is_postdoc, t.is_postdoc);
EOF

psql <<EOF
WITH s AS (
	SELECT DISTINCT ON (m.id, s.period)
		m.id AS member_id,
		-- s.member_id,
		s.period,
		s.fte
	FROM stage.proposal_effort AS s
	JOIN stage.proposal_team AS pt ON pt.id=s.member_id
	JOIN stage.proposal AS sp ON sp.id=pt.proposal_id
	JOIN person AS p ON pt.person_code=p.code
	JOIN application AS a ON a.number=pt.proposal_number AND a.site_id=0
		AND a.is_preliminary IS NOT DISTINCT FROM sp.is_preliminary
	JOIN "member" AS m ON m.application_id=a.id AND m.person_id=p.id
	WHERE s.fte>0.0
	ORDER BY m.id, s.period
)
MERGE INTO member_effort AS t
USING s ON s.member_id=t.member_id AND s.period=t.period
WHEN NOT MATCHED THEN INSERT (member_id, "period", fte)
	VALUES(s.member_id, s."period", s.fte)
WHEN MATCHED AND t.fte IS DISTINCT FROM s.fte THEN UPDATE SET
	 fte=coalesce(s.fte, t.fte)
EOF
