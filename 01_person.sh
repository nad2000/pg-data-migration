#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

psql <<EOF
SET search_path TO stage,"\$user",public;
CREATE OR REPLACE FUNCTION person_code(
  firstname varchar, lastname varchar, initials varchar
) RETURNS varchar AS \$$
DECLARE
  v_code varchar(10);
BEGIN
  v_code := upper(left(
      trim(translate(lastname, ' ''
', '')), 4)
                ||left(coalesce(trim(
                  translate(initials, ' ''.
', '')), trim(
                  translate(firstname, ' ''
', ''))),3));
  IF NOT EXISTS(SELECT 1 FROM person WHERE code=v_code) THEN
    RETURN v_code;
  END IF;
  FOR i IN 0..9 LOOP
    IF NOT EXISTS(SELECT 1 FROM person WHERE code=v_code||i::varchar) THEN
      RETURN v_code||i::varchar;
    END IF;
  END LOOP;
END;\$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION new_postcode(pc1 varchar, pc2 varchar) RETURNS varchar AS \$$
SELECT COALESCE(NULLIF(TRIM(pc1), ''), NULLIF(TRIM(pc2), ''));
\$$ LANGUAGE sql;
EOF

has_column ar_collaborationpartners person_id && psql <<EOF
ALTER TABLE "${SCHEMA}".ar_collaborationpartners ALTER COLUMN person_id TYPE varchar(10);
EOF

has_table ar_collaborationpartners && psql <<EOF
SET search_path TO stage,"${SCHEMA}","\$user",public;
\echo UPDATE "${SCHEMA}".ar_collaborationpartners...
UPDATE "${SCHEMA}".ar_collaborationpartners
SET person_id=person_code(firstname, lastname, initials)
WHERE (person_id IS NULL OR trim(person_id)='');

INSERT INTO person(
  code, title, initials, firstname, lastname,
  label_name, country_name, country,
  email, institution, department, active, publish, source_db)
SELECT
  s.person_id, trim(s.title), s.initials, s.firstname, s.lastname,
  s.labelname, s.country, c.code,
  s.email, s.institution, s.department, false, false, '${SCHEMA}'
FROM "${SCHEMA}".ar_collaborationpartners AS s
LEFT JOIN country AS c ON upper(c.name)=upper(trim(s.country))
ON CONFLICT (code) DO NOTHING;
EOF

for t in people ar_people ; do

  # has_column ${t} person && psql <<EOF
# ALTER TABLE "${SCHEMA}"."${t}" RENAME COLUMN person TO code;
# EOF

  has_table ${t} && psql <<EOF
SET search_path TO stage,"${SCHEMA}","\$user",public;
UPDATE "${SCHEMA}"."${t}" SET person=upper(person) WHERE person != upper(person);
WITH s AS (
  SELECT s.*, c.code AS country_code
  FROM "${SCHEMA}"."${t}" AS s
  LEFT JOIN country AS c
    ON upper(c.name)=upper(trim(s.country))
)
MERGE INTO person AS d
USING s ON s.person=d.code
WHEN NOT MATCHED THEN INSERT (
  code, orcid, activity, title, initials, firstname, lastname, salutation, friendly_name,
  label_name, source_code, "position", address, delivery, postcode, city, country_name, country, phone, extension,
  fax, phone_pvt, email, institution, department, active, notes, publish, rcc_comment,
  gender, maori_descent, year_hipd, year_hipd_since, marsden_newsletter, year_added, use_when,
  url, date_added, date_changed, "ref_update_request", "date_update_request", source_db)
VALUES (
  s.person, s.orc_id, s.activity, trim(s.title), s.initials, s.firstname, s.surname, s.salutation, s.friendlyname,
  s.labelname, upper(s.source), s."position", s.address, s.delivery, s.pocode, s.city, s.country, s.country_code, s.phone, s.extension,
  s.fax, s.phonepvt, s.email, s.institution, s.department, s.active, s.notation, s.publish, s.rcccomment,
  nullif(upper(trim(s.gender)), ''), s.maoridescent, s.yearhipd, s.yearhipdsince, s.marsdennewsletter, s.yearadded, s.usewhen,
  s.url, s.date_added, s.date_changed, s."ref update request", s."date update request", '${SCHEMA}')
WHEN MATCHED THEN UPDATE SET
  orcid=coalesce(d.orcid, s.orc_id),
  activity=coalesce(d.activity, s.activity),
  title=coalesce(d.title, trim(s.title)),
  initials=coalesce(d.initials, trim(s.initials)),
  firstname=coalesce(d.firstname, s.firstname),
  lastname=coalesce(d.lastname, s.surname),
  salutation=coalesce(d.salutation, s.salutation),
  friendly_name=coalesce(d.friendly_name, s.friendlyname),
  label_name=coalesce(d.label_name, s.labelname),
  source_code=coalesce(d.source_code, trim(s.source)),
  "position"=coalesce(d."position", s."position"),
  address=coalesce(d.address, s.address),
  delivery=coalesce(d.delivery, s.delivery),
  postcode=coalesce(d.postcode, s.pocode),
  city=coalesce(d.city, s.city),
  country_name=coalesce(d.country_name, s.country),
  country=coalesce(d.country, s.country_code),
  phone=coalesce(d.phone, s.phone),
  extension=coalesce(d.extension, s.extension),
  fax=coalesce(d.fax, s.fax),
  phone_pvt=coalesce(d.phone_pvt, s.phonepvt),
  email=coalesce(d.email, s.email),
  institution=coalesce(d.institution, s.institution),
  department=coalesce(d.department, s.department),
  active=coalesce(d.active, s.active),
  notes=coalesce(d.notes, s.notation),
  publish=coalesce(d.publish, s.publish),
  rcc_comment=coalesce(d.rcc_comment, s.rcccomment),
  ---
  gender=coalesce(d.gender, s.gender),
  maori_descent=coalesce(d.maori_descent, s.maoridescent),
  year_hipd=coalesce(d.year_hipd, s.yearhipd),
  year_hipd_since=coalesce(d.year_hipd_since, s.yearhipdsince),
  marsden_newsletter=coalesce(d.marsden_newsletter, s.marsdennewsletter),
  year_added=coalesce(d.year_added, s.yearadded),
  use_when=coalesce(d.use_when, s.usewhen),
  --
  url=coalesce(d.url, s.url),
  date_added=coalesce(d.date_added, s.date_added),
  date_changed=coalesce(d.date_changed, s.date_changed),
  "ref_update_request"=coalesce(d."ref_update_request", s."ref update request"),
  "date_update_request"=coalesce(d."date_update_request", s."date update request"),
  source_db=coalesce(d.source_db, '${SCHEMA}');

\echo UPDATE emails... assign temporary email addresses to records with missing emails to allow deduplication of records with the same email address but different codes.
UPDATE stage.person SET email='P/'||code||'@portals.royalsociety.org.nz' WHERE email IS NULL;

\echo deduplicate emails...
WITH s AS (
	SELECT code, email, lag(email) OVER (PARTITION BY email) AS email0
	FROM stage.person)
UPDATE stage.person AS p
SET email=REPLACE(s.email, '@', '+'||s.code||'@')
FROM s WHERE email0 IS NOT NULL AND p.code=s.code;

/*
INSERT INTO person(
  code, orcid, activity, title, initials, firstname, lastname, salutation, friendly_name,
  label_name, source_code, "position", address, delivery, postcode, city, country_name, country, phone, extension,
  fax, phone_pvt, email, institution, department, active, notes, publish, rcc_comment,
  gender, maori_descent, year_hipd, year_hipd_since, marsden_newsletter, year_added, use_when,
  url, date_added, date_changed, "ref_update_request", "date_update_request", source_db)
SELECT
  s.person, s.orc_id, s.activity, trim(s.title), s.initials, s.firstname, s.surname, s.salutation, s.friendlyname,
  s.labelname, upper(s.source), s."position", s.address, s.delivery, s.pocode, s.city, s.country, c.code, s.phone, s.extension,
  s.fax, s.phonepvt, s.email, s.institution, s.department, s.active, s.notation, s.publish, s.rcccomment,
  nullif(upper(trim(s.gender)), ''), s.maoridescent, s.yearhipd, s.yearhipdsince, s.marsdennewsletter, s.yearadded, s.usewhen,
  s.url, s.date_added, s.date_changed, s."ref update request", s."date update request", '${SCHEMA}'
FROM "${SCHEMA}".people AS s
LEFT JOIN country AS c ON upper(c.name)=upper(trim(s.country))
ON CONFLICT (code) DO UPDATE
SET (orcid, activity, title, initials, firstname, lastname, salutation, friendly_name,
  label_name, source_code, "position", address, delivery, postcode, city, country_name, country, phone, extension,
  fax, phone_pvt, email, institution, department, active, notes, publish, rcc_comment,
  gender, maori_descent, year_hipd, year_hipd_since, marsden_newsletter, year_added, use_when,
  url, date_added, date_changed, "ref_update_request", "date_update_request", source_db)
= ROW (
  EXCLUDED.orcid, EXCLUDED.activity, EXCLUDED.title, EXCLUDED.initials,
  EXCLUDED.firstname, EXCLUDED.lastname, EXCLUDED.salutation, EXCLUDED.friendly_name,
  EXCLUDED.label_name, EXCLUDED.source_code, EXCLUDED."position", EXCLUDED.address,
  EXCLUDED.delivery, new_postcode(person.postcode, EXCLUDED.postcode), EXCLUDED.city, EXCLUDED.country_name, EXCLUDED.country,
  EXCLUDED.phone, EXCLUDED.extension,
  EXCLUDED.fax, EXCLUDED.phone_pvt, EXCLUDED.email, EXCLUDED.institution, EXCLUDED.department,
  EXCLUDED.active, EXCLUDED.notes, EXCLUDED.publish, EXCLUDED.rcc_comment,
  EXCLUDED.gender, EXCLUDED.maori_descent, EXCLUDED.year_hipd, EXCLUDED.year_hipd_since,
  EXCLUDED.marsden_newsletter, EXCLUDED.year_added, EXCLUDED.use_when,
  EXCLUDED.url, EXCLUDED.date_added, EXCLUDED.date_changed, EXCLUDED."ref_update_request",
  EXCLUDED."date_update_request", '${SCHEMA}');
*/
EOF

done

# has_table ar_people &&  psql <<EOF
# SET search_path TO stage,"\$user",public;
# INSERT INTO person(
#   code, orcid, activity, title, initials, firstname, lastname, salutation, friendly_name,
#   label_name, source_code, "position", address, delivery, postcode, city, country_name, country, phone, extension,
#   fax, phone_pvt, email, institution, department, active, notes, publish, rcc_comment,
#   gender, maori_descent, year_hipd, year_hipd_since, marsden_newsletter, year_added, use_when,
#   url, date_added, date_changed, "ref_update_request", "date_update_request")
# SELECT
#   s.person, s.orc_id, s.activity, trim(s.title), s.initials, s.firstname, s.surname, s.salutation, s.friendlyname,
#   s.labelname, upper(s.source), s."position", s.address, s.delivery, s.pocode, s.city, s.country, c.code, s.phone, s.extension,
#   s.fax, s.phonepvt, s.email, s.institution, s.department, s.active, s.notation, s.publish, s.rcccomment,:
#   nullif(upper(trim(s.gender)),''), s.maoridescent, s.yearhipd, s.yearhipdsince, s.marsdennewsletter, s.yearadded, s.usewhen,
#   s.url, s.date_added, s.date_changed, s."ref update request", s."date update request"
# FROM "${SCHEMA}".ar_people AS s
# LEFT JOIN country AS c ON upper(c.name)=upper(trim(s.country))
# LEFT JOIN person AS d ON d.code=s.person AND d.date_changed>s.date_changed
# ON CONFLICT (code) DO UPDATE
# SET (orcid, activity, title, initials, firstname, lastname, salutation, friendly_name,
#   label_name, source_code, "position", address, delivery, postcode, city,
#   country_name, country, phone, extension,
#   fax, phone_pvt, email, institution, department, active, notes, publish, rcc_comment,
#   gender, maori_descent, year_hipd, year_hipd_since, marsden_newsletter, year_added, use_when,
#   url, date_added, date_changed, "ref_update_request", "date_update_request")
# = ROW (
#   EXCLUDED.orcid, EXCLUDED.activity, EXCLUDED.title, EXCLUDED.initials,
#   EXCLUDED.firstname, EXCLUDED.lastname, EXCLUDED.salutation, EXCLUDED.friendly_name,
#   EXCLUDED.label_name, EXCLUDED.source_code, EXCLUDED."position", EXCLUDED.address,
#   EXCLUDED.delivery, new_postcode(person.postcode, EXCLUDED.postcode), EXCLUDED.city,
#   EXCLUDED.country_name, EXCLUDED.country, EXCLUDED.phone, EXCLUDED.extension,
#   EXCLUDED.fax, EXCLUDED.phone_pvt, EXCLUDED.email, EXCLUDED.institution, EXCLUDED.department,
#   EXCLUDED.active, EXCLUDED.notes, EXCLUDED.publish, EXCLUDED.rcc_comment,
#   EXCLUDED.gender, EXCLUDED.maori_descent, EXCLUDED.year_hipd, EXCLUDED.year_hipd_since,
#   EXCLUDED.marsden_newsletter, EXCLUDED.year_added, EXCLUDED.use_when,
#   EXCLUDED.url, EXCLUDED.date_added, EXCLUDED.date_changed, EXCLUDED."ref_update_request",
#   EXCLUDED."date_update_request");
# EOF

has_table author &&  psql <<EOF
SET search_path TO stage,"${SCHEMA}","\$user",public;
INSERT INTO author(
  id, person_code, lastname, firstname, initials, name,
  isi_loc, seq, pid)
SELECT s.recno, s.person, s.surname, s.firstname, s.initials, s.name,
  s.isi_loc, s.seq, s.pid
FROM "${SCHEMA}".author AS s
-- LEFT JOIN person AS p ON p.person=s.person WHERE p.id IS NULL
ORDER BY s.person, s.recno DESC, s.surname, s.firstname, s.initials
ON CONFLICT (id) DO UPDATE
SET (person_code, lastname, firstname, initials, name,
  isi_loc, seq, pid)
= ROW (EXCLUDED.person_code, EXCLUDED.lastname, EXCLUDED.firstname, EXCLUDED.initials, EXCLUDED.name,
  EXCLUDED.isi_loc, EXCLUDED.seq, EXCLUDED.pid);
EOF

has_table ar_persons && psql <<EOF
SET search_path TO stage,"${SCHEMA}","\$user",public;
ALTER TABLE IF EXISTS "${SCHEMA}".ar_persons
  ADD COLUMN IF NOT EXISTS portal_app_id varchar(40),
  ADD COLUMN IF NOT EXISTS phd_exemption_requested  boolean,
  ADD COLUMN IF NOT EXISTS phd_exemption_granted boolean,
  ADD COLUMN IF NOT EXISTS phd_exemption_reason text;

UPDATE "${SCHEMA}".ar_persons
SET person_id=p.code
FROM person AS p
WHERE (person_id IS NULL OR trim(person_id)='')
  AND upper(trim(p.firstname))=upper(trim(first_name))
  AND upper(trim(p.lastname))=upper(trim(family_name))
  AND upper(trim(p.initials))=upper(trim(ar_persons.initials));

UPDATE "${SCHEMA}".ar_persons
SET person_id=person_code(first_name, family_name, initials)
WHERE (person_id IS NULL OR trim(person_id)='');

INSERT INTO person AS d (
  code, title, initials, firstname, lastname, other_names,
  label_name, gender, maori_descent,
  date_of_birth,
  work_phone, home_phone, mobile_phone,
  postal_address, city, postcode, country_name, country, home_address,
  phd_date, phd_years_since, phd_exemption_requested, phd_exemption_granted, phd_exemption_reason,
  residency_status, residency_years, degree_year,
  active, publish, "marsden_newsletter", "ref_update_request", source_db
)
SELECT DISTINCT ON (s.person_id)
  s.person_id, trim(s.person_title), s.initials, s.first_name, s.family_name, s.other_names,
  s.label_name, nullif(upper(trim(s.gender)), ''), s.maori,
  s.dobirth, s.work_phone, s.home_phone, s.mobile_phone,
  s.postal_address, s.city, s.postcode, s.country, c.code, s.home_address,
  CASE
    WHEN s.phd_date IS NULL OR trim(s.phd_date::varchar)='' THEN NULL::date
    WHEN pg_typeof(s.phd_date)='character varying'::regtype THEN to_date(s.phd_date::varchar, 'DD/MM/YYYY')
    ELSE s.phd_date::date
  END AS phd_date,
  s.phd_years_since, s.phd_exemption_requested, s.phd_exemption_granted, s.phd_exemption_reason,
  s.residency_status, s.residency_years, s.degree_year,
  true, true, false, false, '${SCHEMA}'
FROM "${SCHEMA}".ar_persons AS s
LEFT JOIN country AS c ON upper(c.name)=upper(trim(s.country))
WHERE s.person_id IS NOT NULL AND trim(s.person_id) != ''
ORDER BY s.person_id, s.phd_date DESC
ON CONFLICT (code) DO UPDATE
SET (
  title, initials, firstname, lastname, other_names,
  label_name, gender, maori_descent,
  date_of_birth,
  work_phone, home_phone, mobile_phone,
  postal_address, city, postcode,
  country_name, country, home_address,
  phd_date, phd_years_since, phd_exemption_requested, phd_exemption_granted, phd_exemption_reason,
  residency_status, residency_years, degree_year, source_db
) = ROW (
  EXCLUDED.title, EXCLUDED.initials, EXCLUDED.firstname, EXCLUDED.lastname, EXCLUDED.other_names,
  EXCLUDED.label_name, EXCLUDED.gender, EXCLUDED.maori_descent,
  EXCLUDED.date_of_birth,
  EXCLUDED.work_phone, EXCLUDED.home_phone, EXCLUDED.mobile_phone,
  EXCLUDED.postal_address, EXCLUDED.city, new_postcode(d.postcode, EXCLUDED.postcode),
  EXCLUDED.country_name, EXCLUDED.country, EXCLUDED.home_address,
  EXCLUDED.phd_date, EXCLUDED.phd_years_since, EXCLUDED.phd_exemption_requested, EXCLUDED.phd_exemption_granted, EXCLUDED.phd_exemption_reason,
  EXCLUDED.residency_status, EXCLUDED.residency_years, EXCLUDED.degree_year,
  coalesce(d.source_db, EXCLUDED.source_db)
);

INSERT INTO person_email_address(person_id, email, "primary", source_id)
SELECT DISTINCT ON (s.email_address) p.id, s.email_address, true, p.source_id
FROM "${SCHEMA}".ar_persons AS s JOIN person AS p ON p.code=s.person_id
WHERE s.email_address IS NOT NULL AND s.email_address != ''
ORDER BY s.email_address,  p.id, p.source_id DESC
ON CONFLICT (email) DO NOTHING;

WITH s AS (
  SELECT 1 AS rank, person_id, ethnicity1 AS ethnicity FROM "${SCHEMA}".ar_persons WHERE ethnicity1 IS NOT NULL AND ethnicity1 != 0
  UNION
  SELECT 2, person_id, ethnicity2 FROM "${SCHEMA}".ar_persons WHERE ethnicity2 IS NOT NULL AND ethnicity2 != 0
  UNION
  SELECT 3, person_id, ethnicity3 FROM "${SCHEMA}".ar_persons WHERE ethnicity3 IS NOT NULL AND ethnicity3 != 0
)
INSERT INTO person_ethnicity(
  rank, ethnicity, person_id)
SELECT
  s.rank, s.ethnicity, p.id
FROM person AS p
  JOIN s ON s.person_id=p.code
ON CONFLICT (person_id, ethnicity) DO NOTHING;
EOF

psql  <<EOF
SET search_path TO stage,"${SCHEMA}","\$user",public;
INSERT INTO person_email_address(person_id, email, "primary", source_id)
SELECT DISTINCT ON (p.email) p.id, p.email, true, p.source_id
FROM person AS p LEFT JOIN person_email_address AS pea
  ON pea.person_id=p.id AND pea.email=p.email AND pea.source_id=p.source_id
WHERE pea.id IS NULL AND NOT (p.email IS NULL OR p.email='')
ORDER BY p.email, p.id, p.source_id DESC
ON CONFLICT (email) DO NOTHING;
EOF

has_table rcc_people &&  psql <<EOF
SET search_path TO stage,"${SCHEMA}","\$user",public;
INSERT INTO person_rcc(person_id, rcc_id)
SELECT DISTINCT p.id, r.id
FROM person AS p
  JOIN "${SCHEMA}".rcc_people  AS s ON s.person=p.code
  JOIN rcc AS r ON r.rcc=s.rcc
  LEFT JOIN person_rcc AS d ON d.person_id=p.id AND d.rcc_id=r.id
WHERE d.id IS NULL
ORDER BY 1, 2;

INSERT INTO person_for(person_id, code)
SELECT s.person_id, r.code FROM person_rcc AS s JOIN rcc AS r ON  r.id=s.rcc_id
ON CONFLICT DO NOTHING;
EOF

has_table people-ethnicity &&  psql <<EOF
SET search_path TO stage,"${SCHEMA}","\$user",public;
\echo MERGE INTO person_ethnicity...
WITH s AS (
    SELECT DISTINCT ON (p.id, left(s.ethnicity, 2))
      s.rank, s.date_lastchange, s.who, left(s.ethnicity, 2) AS ethnicity, p.id AS person_id
    FROM person AS p
      JOIN "${SCHEMA}"."people-ethnicity" AS s ON s.person=p.code
)
MERGE INTO person_ethnicity  AS t
USING s ON s.person_id=t.person_id AND s.ethnicity=t.ethnicity
WHEN MATCHED AND s.date_lastchange>t.last_change
THEN UPDATE SET
    last_change=s.date_lastchange,
    "who"=s."who"
WHEN NOT MATCHED THEN INSERT (
  rank, last_change, who, ethnicity, person_id)
VALUES (s.rank, s.date_lastchange, s.who, s.ethnicity, s.person_id);
EOF

has_table people-iwi &&  psql <<EOF
SET search_path TO stage,"${SCHEMA}","\$user",public;
\echo INSERT INTO person_iwi...
INSERT INTO person_iwi(
  rank, last_change, who, iwi_id, person_id)
SELECT
  s.rank, s.date_lastchange, s.who, c.id, p.id
FROM person AS p
  JOIN "${SCHEMA}"."people-iwi" AS s ON s.person=p.code
  JOIN iwi AS c ON c.code=s.iwi
  LEFT JOIN person_iwi AS d ON d.person_id=p.id AND d.iwi_id=c.id
WHERE d.id IS NULL
ORDER BY p.id, c.id;
EOF

psql <<EOF
SET search_path TO stage,"${SCHEMA}","\$user",public;
\echo INSERT INTO person_contact_number...
WITH s AS (
    SELECT 'primary'::varchar AS type, phone AS "number", NULL::varchar AS "extension", id AS person_id FROM person
    WHERE phone IS NOT NULL AND trim(phone)!=''
    UNION ALL
    SELECT 'fax', fax, NULL, id FROM person
    WHERE fax IS NOT NULL AND trim(fax)!=''
    UNION ALL
    SELECT 'private', phone_pvt, NULL, id FROM person
    WHERE phone_pvt IS NOT NULL AND trim(phone_pvt)!=''
    UNION ALL
    SELECT 'work', work_phone, "extension", id FROM person
    WHERE work_phone IS NOT NULL AND trim(work_phone)!=''
    UNION ALL
    SELECT 'home', home_phone, NULL, id FROM person
    WHERE home_phone IS NOT NULL AND trim(home_phone)!=''
    UNION ALL
    SELECT 'mobile', mobile_phone, NULL, id FROM person
    WHERE mobile_phone IS NOT NULL AND trim(mobile_phone)!=''
)
INSERT INTO person_contact_number(
    type, "number", extension, person_id)
SELECT s."type", s."number", s."extension", s.person_id
FROM s LEFT JOIN person_contact_number AS pcn
  ON pcn."type"=s."type" AND pcn."number"=s."number"
  AND pcn.person_id=s.person_id AND (pcn."extension"=s."extension" OR (pcn."extension" IS NULL AND s."extension" IS NULL))
WHERE pcn.id IS NULL
ON CONFLICT (type, "number", extension, person_id
) DO NOTHING;
EOF

psql <<EOF
SET search_path TO stage,"${SCHEMA}","\$user",public;
WITH s AS (
    SELECT id AS person_id, 'primary'::varchar AS type, address AS "lines",
    postcode, city, country, country_name
    FROM person
    WHERE address IS NOT NULL AND trim(address)!=''
    UNION ALL
    SELECT id, 'delivery', delivery, NULL, NULL, NULL, NULL FROM person
    WHERE delivery IS NOT NULL AND trim(delivery)!=''
    UNION ALL
    SELECT id, 'postal', postal_address, NULL, NULL, NULL, NULL FROM person
    WHERE postal_address IS NOT NULL AND trim(postal_address)!=''
    UNION ALL
    SELECT id, 'home', home_address, NULL, NULL, NULL, NULL FROM person
    WHERE home_address IS NOT NULL AND trim(home_address)!=''
)
INSERT INTO person_address(person_id, type, lines, postcode, city, country, country_name)
SELECT s.person_id, s.type, s.lines, s.postcode, s.city, s.country, s.country_name
FROM s LEFT JOIN person_address AS d
ON s.person_id=d.person_id AND s.type=d.type
WHERE d.id IS NULL;
EOF

psql <<EOF
SET search_path TO stage,"${SCHEMA}","\$user",public;
INSERT INTO person_identifier(value, code_id, person_id)
SELECT p.orcid, (SELECT id FROM person_identifier_type WHERE code='02' LIMIT 1), p.id
FROM person AS p LEFT JOIN person_identifier AS pi
  ON pi.value=p.orcid AND pi.code_id=(SELECT id FROM person_identifier_type WHERE code='02' LIMIT 1) AND pi.person_id=p.id
WHERE pi.id IS NULL AND p.orcid IS NOT NULL AND trim(p.orcid)!='';
EOF
