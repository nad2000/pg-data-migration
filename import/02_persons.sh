#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

psql <<EOF
\echo ... UPDATE stage.person_address ...
UPDATE stage.person_address
SET lines=replace(lines,E'\r','')
WHERE lines IS NOT null AND lines LIKE '%\r%';
EOF

psql <<EOF
\echo ... MERGE INTO title ...
WITH s AS (
	SELECT DISTINCT title
	FROM stage.person
	WHERE title IS NOT NULL
)
MERGE INTO title AS t
USING s ON upper(t.name)=upper(s.title)
WHEN MATCHED THEN DO NOTHING
WHEN NOT MATCHED THEN INSERT (code, "name", name_en)
	VALUES (
		'I'||left(upper(trim(s.title)), 9) ,
		s.title, s.title);
EOF

psql <<EOF
\echo ... UPDATE person AS p (email) ...
UPDATE person AS p
SET	email=u.email
FROM users_user AS u WHERE u.id=p.user_id AND u.email IS DISTINCT FROM p.email;
EOF

psql <<EOF
\echo ... UPDATE person AS d SET code=s.code ...
UPDATE person AS d SET code=s.code
FROM stage.person AS s LEFT JOIN users_user AS u ON u.email=lower(s.email)
WHERE
    d.code IS NULL
    AND (u.id IS NOT NULL AND u.email=lower(s.email) OR d.email=lower(s.email))
    AND s.code NOT IN (SELECT code FROM person);
EOF

psql <<EOF
ALTER TABLE stage.person ADD COLUMN IF NOT EXISTS user_id int NULL;
ALTER TABLE stage.person ADD COLUMN IF NOT EXISTS person_id int NULL;
\echo ... UPDATE stage.person AS s ... user_id AND person_id
UPDATE stage.person AS s
SET person_id=p.id, user_id=p.user_id
FROM account_emailaddress AS ae JOIN "person" AS p ON p.user_id = ae.user_id
WHERE ae.email=s.email AND s.person_id IS NULL;
EOF

psql <<EOF
\echo ... MERGE INTO "person" ...
WITH
update_emails AS (
	UPDATE person AS p
	SET	email=u.email
	FROM users_user AS u
	WHERE
		u.id=p.user_id AND u.email IS DISTINCT FROM p.email
	RETURNING *
),
pp AS (
	SELECT email, max(id) AS last_person_id
	FROM stage.person
	GROUP BY email
),
s AS (
	SELECT DISTINCT ON (p.code)
		p.code,
		u.email AS user_email,
		t.email AS person_email,
		p.email,
		p.date_added AS created_at,
		p.date_changed AS updated_at,
		p.date_of_birth,
		-- p.education_level,
		-- p.employment_status,
		-- p.primary_language_spoken,
		-- p.is_accepted,
		-- p.has_protection_patterns,
		CASE
			WHEN pp.last_person_id IS NOT NULL
				AND p.email=u.email THEN p.user_id
		END AS user_id,
		p.person_id,
		p.activity,
		p.firstname AS first_name,
		p.lastname AS last_name,
		-- p.middle_names,
		p.friendly_name,
		p.initials,
		p.label_name,
		p.orcid,
		p.other_names,
		p.salutation,
		-- p.title,
		-- p.address_id,
		p.maori_descent AS is_maori_descendent,
		p.active AS is_active,
		title.code AS title
    FROM stage.person AS p LEFT JOIN pp ON p.id=pp.last_person_id
    LEFT JOIN "person" AS t ON t.user_id=p.user_id OR t.email=p.email OR t.code=p.code
	LEFT JOIN "title" ON upper(title.name)=upper(p.title)
	LEFT JOIN users_user AS u ON u.id=p.user_id
	--  WHERE NOT ((p.code IS NULL OR trim(p.code) = '') AND (p.email IS NULL OR trim(p.email) = ''))
),
up AS (
	UPDATE "person" AS p
	SET code=s.code
	FROM s WHERE s.person_id=p.id AND (p.code IS NULL OR p.code!=s.code) AND s.code NOT IN (SELECT code FROM "person")
	RETURNING *
)
MERGE INTO "person" AS t
USING s ON s.code = t.code OR s.user_id = t.user_id -- s.email=t.email AND t.user_id IS NOT DISTINCT FROM s.user_id
WHEN NOT MATCHED THEN INSERT (
	created_at, updated_at, date_of_birth, user_id, activity, code, email,
	first_name, friendly_name, initials, label_name, last_name, orcid, other_names,
	salutation, is_maori_descendent, is_active, title, is_accepted, has_protection_patterns)
VALUES (
	s.created_at, s.updated_at, s.date_of_birth, s.user_id, s.activity, s.code, s.email,
	s.first_name, s.friendly_name, s.initials, s.label_name, s.last_name, s.orcid,
	s.other_names, s.salutation, s.is_maori_descendent, s.is_active, s.title, true, false)
WHEN MATCHED THEN UPDATE SET
	email=COALESCE(t.email, s.email),
	created_at=COALESCE(t.created_at, s.created_at),
	updated_at=COALESCE(t.updated_at, s.updated_at),
	date_of_birth=COALESCE(t.date_of_birth, s.date_of_birth),
	user_id=COALESCE(t.user_id, s.user_id),
	activity=COALESCE(t.activity, s.activity),
	first_name=COALESCE(t.first_name, s.first_name),
	friendly_name=COALESCE(t.friendly_name, s.friendly_name),
	initials=COALESCE(t.initials, s.initials),
	label_name=COALESCE(t.label_name, s.label_name),
	last_name=COALESCE(t.last_name, s.last_name),
	orcid=COALESCE(t.orcid, s.orcid),
	other_names=COALESCE(t.other_names, s.other_names),
	salutation=COALESCE(t.salutation, s.salutation),
	title=COALESCE(t.title, s.title),
	is_maori_descendent=COALESCE(t.is_maori_descendent, s.is_maori_descendent),
	is_active=COALESCE(t.is_active, s.is_active);
EOF

psql <<EOF
UPDATE person AS t
SET email=s.email
FROM stage.person AS s
WHERE s.code=t.code AND s.email IS NOT NULL AND (t.email IS NULL OR trim(t.email) = '') AND t.user_id IS NULL;

UPDATE person AS t
SET
	email=coalesce(t.email, s.email),
	first_name=coalesce(t.first_name, s.first_name),
	last_name=coalesce(t.last_name, s.last_name),
	middle_names=coalesce(t.middle_names, s.middle_names)
FROM users_user AS s LEFT
WHERE s.id=t.user_id
	AND (
		s.email IS NOT NULL AND (t.email IS NULL OR trim(t.email) = '')
		OR s.first_name IS NOT NULL AND (t.first_name IS NULL OR trim(t.first_name) = '')
		OR s.last_name IS NOT NULL AND (t.last_name IS NULL OR trim(t.last_name) = '')
		OR s.middle_names IS NOT NULL AND (t.middle_names IS NULL OR trim(t.middle_names) = '')
	);
EOF

psql <<EOF
\echo ... UPDATE stage.person AS s (person_id SET NULL)...
UPDATE stage.person AS s
SET person_id=NULL
WHERE s.person_id NOT IN (SELECT id FROM person);

\echo ... UPDATE stage.person AS s (person_id)...
UPDATE stage.person AS s
SET person_id=t.id
FROM person AS t
WHERE (t.code=s.code OR t.email=s.email) AND (s.person_id IS NULL OR t.id!=s.person_id);

\echo ... UPDATE stage.person AS s (user_id)...
UPDATE stage.person AS s
SET user_id=t.user_id
FROM person AS t
WHERE (t.code=s.code OR t.email=s.email) AND (s.user_id IS NULL OR t.user_id!=s.user_id);
EOF

psql <<EOF
\echo set up the peson code conflicting entries... (by user_id)
UPDATE person AS t
SET code=s.code||'_'
FROM stage.person AS s JOIN users_user AS u ON u.id = s.user_id LEFT JOIN person AS p ON p.code=s.code
WHERE
	s.user_id=t.user_id AND
	p.code IS NOT NULL AND t.code IS NULL;

\echo set up the peson code conflicting entries... (by email)
UPDATE person AS t
SET code=s.code||'_'
FROM stage.person AS s LEFT JOIN person AS p ON p.code=s.code
WHERE
	s.email=t.email AND
	p.code IS NOT NULL AND t.code IS NULL;

\echo re-update the person names and email
UPDATE person AS t
SET
	email=coalesce(t.email, s.email),
	first_name=coalesce(t.first_name, s.firstname),
	last_name=coalesce(t.last_name, s.lastname)
FROM stage.person AS s
WHERE (s.code=t.code OR s.code=t.code||'_')
	AND (
		s.email IS NOT NULL AND (t.email IS NULL OR trim(t.email) = '')
		OR s.firstname IS NOT NULL AND (t.first_name IS NULL OR trim(t.first_name) = '')
		OR s.lastname IS NOT NULL AND (t.last_name IS NULL OR trim(t.last_name) = '')
	);

\echo store email addresses for "about to be merged" persons
WITH rd AS (
SELECT
	p.code, pp.code AS code2,
	p.email, pp.email AS email2,
	pp.id AS person_id
FROM person AS p JOIN person AS pp ON pp.code=p.code||'_'
), d AS (
	SELECT person_id, email FROM rd
	UNION
	SELECT person_id, email2 FROM rd
)
INSERT INTO person_email(person_id, email)
SELECT d.person_id, d.email FROM d LEFT JOIN person_email AS ea ON ea.email=d.email
WHERE ea.id IS NULL;

\echo missing codes matching persons by email....
WITH s0 AS (
	SELECT t.id,
	CASE
		WHEN p.code IS NULL THEN s.code
		WHEN p.code LIKE '%_' THEN s.code||'+'
		WHEN p.code LIKE '%+' THEN s.code||'*'
		WHEN p.code LIKE '%*' THEN s.code||':'
		WHEN p.code LIKE '%:' THEN s.code||'-'
		ELSE s.code||'_'
	END AS code

	FROM stage.person AS s
		JOIN account_emailaddress AS ea ON ea.email = s.email
		JOIN person AS t ON ea.user_id=t.user_id
		LEFT JOIN person AS p
                  ON p.code=s.code
                  OR p.code = s.code||'_'
                  OR p.code = s.code||'+'
                  OR p.code = s.code||'*'
                  OR p.code = s.code||':'
	WHERE t.code IS NULL
	UNION
	SELECT id, code FROM person WHERE code IS NOT NULL
), s AS (
	SELECT DISTINCT ON (code) id, code
	FROM s0
	ORDER BY code, id
)
UPDATE person AS t SET code=t.code
FROM s
WHERE t.id=s.id AND t.code IS NULL;
EOF

psql <<EOF
SELECT id AS person_type_id FROM django_content_type WHERE model='person' AND app_label='portal' \gset
\echo ... store the notes of the persons
WITH vars AS (
	SELECT id AS person_type_id FROM django_content_type WHERE model='person' AND app_label='portal' LIMIT 1
), pn AS (
	SELECT
		s.person_id AS object_id,
		s.notes AS "content",
		vars.person_type_id AS content_type_id
	FROM vars CROSS JOIN stage.person AS s LEFT JOIN "note" AS n
		ON n.object_id=s.person_id
			AND n.content_type_id=vars.person_type_id
			AND n.content=s.notes
 	WHERE s.notes IS NOT NULL AND s.person_id IS NOT NULL AND n.id IS NULL
)
INSERT INTO note(object_id, "content", content_type_id)
SELECT object_id, "content", content_type_id
FROM pn;
EOF
