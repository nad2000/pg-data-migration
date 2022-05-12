#!/usr/bin/env bash

DBUSER=rfda
if [ ! -S /run/postgresql/.s.PGSQL.5432 ] ; then
  export PGHOST=localhost
fi
export PGDATABASE="${2-rfda}"
export SCHEMA="${1-rfda}"
export PGUSER=$DBUSER

function has_table() {
  psql -XSn10ztq -c "SELECT 1 FROM \"${SCHEMA}\".\"$1\" LIMIT 0" >&/dev/null; return $?;
}

has_table people &&  psql <<EOF
INSERT INTO person(
  code, orcid, activity, title, initials, firstname, lastname, salutation, friendly_name,
  label_name, source_code, "position", address, delivery, pocode, city, country, phone, extension,
  fax, phone_pvt, email, institution, department, active, notation, publish, rcc_comment,
  gender, maori_descent, year_hipd, year_hipd_since, marsden_newsletter, year_added, use_when,
  url, date_added, date_changed, "ref_update_request", "date_update_request")
SELECT
  s.person, s.orc_id, s.activity, s.title, s.initials, s.firstname, s.surname, s.salutation, s.friendlyname,
  s.labelname, s.source, s."position", s.address, s.delivery, s.pocode, s.city, s.country, s.phone, s.extension,
  s.fax, s.phonepvt, s.email, s.institution, s.department, s.active, s.notation, s.publish, s.rcccomment,
  s.gender, s.maoridescent, s.yearhipd, s.yearhipdsince, s.marsdennewsletter, s.yearadded, s.usewhen,
  s.url, s.date_added, s.date_changed, s."ref update request", s."date update request"
FROM "${SCHEMA}".people AS s
ON CONFLICT (code) DO UPDATE
SET (orcid, activity, title, initials, firstname, lastname, salutation, friendly_name,
  label_name, source_code, "position", address, delivery, pocode, city, country, phone, extension,
  fax, phone_pvt, email, institution, department, active, notation, publish, rcc_comment,
  gender, maori_descent, year_hipd, year_hipd_since, marsden_newsletter, year_added, use_when,
  url, date_added, date_changed, "ref_update_request", "date_update_request")
= ROW (
  EXCLUDED.orcid, EXCLUDED.activity, EXCLUDED.title, EXCLUDED.initials,
  EXCLUDED.firstname, EXCLUDED.lastname, EXCLUDED.salutation, EXCLUDED.friendly_name,
  EXCLUDED.label_name, EXCLUDED.source_code, EXCLUDED."position", EXCLUDED.address,
  EXCLUDED.delivery, EXCLUDED.pocode, EXCLUDED.city, EXCLUDED.country, EXCLUDED.phone, EXCLUDED.extension,
  EXCLUDED.fax, EXCLUDED.phone_pvt, EXCLUDED.email, EXCLUDED.institution, EXCLUDED.department,
  EXCLUDED.active, EXCLUDED.notation, EXCLUDED.publish, EXCLUDED.rcc_comment,
  EXCLUDED.gender, EXCLUDED.maori_descent, EXCLUDED.year_hipd, EXCLUDED.year_hipd_since,
  EXCLUDED.marsden_newsletter, EXCLUDED.year_added, EXCLUDED.use_when,
  EXCLUDED.url, EXCLUDED.date_added, EXCLUDED.date_changed, EXCLUDED."ref_update_request",
  EXCLUDED."date_update_request");
EOF

has_table ar_people &&  psql <<EOF
INSERT INTO person(
  code, orcid, activity, title, initials, firstname, lastname, salutation, friendly_name,
  label_name, source_code, "position", address, delivery, pocode, city, country, phone, extension,
  fax, phone_pvt, email, institution, department, active, notation, publish, rcc_comment,
  gender, maori_descent, year_hipd, year_hipd_since, marsden_newsletter, year_added, use_when,
  url, date_added, date_changed, "ref_update_request", "date_update_request")
SELECT
  s.person, s.orc_id, s.activity, s.title, s.initials, s.firstname, s.surname, s.salutation, s.friendlyname,
  s.labelname, s.source, s."position", s.address, s.delivery, s.pocode, s.city, s.country, s.phone, s.extension,
  s.fax, s.phonepvt, s.email, s.institution, s.department, s.active, s.notation, s.publish, s.rcccomment,
  s.gender, s.maoridescent, s.yearhipd, s.yearhipdsince, s.marsdennewsletter, s.yearadded, s.usewhen,
  s.url, s.date_added, s.date_changed, s."ref update request", s."date update request"
FROM "${SCHEMA}".ar_people AS s
LEFT JOIN person AS d ON d.code=s.person AND d.date_changed>s.date_changed
ON CONFLICT (code) DO UPDATE
SET (orcid, activity, title, initials, firstname, lastname, salutation, friendly_name,
  label_name, source_code, "position", address, delivery, pocode, city, country, phone, extension,
  fax, phone_pvt, email, institution, department, active, notation, publish, rcc_comment,
  gender, maori_descent, year_hipd, year_hipd_since, marsden_newsletter, year_added, use_when,
  url, date_added, date_changed, "ref_update_request", "date_update_request")
= ROW (
  EXCLUDED.orcid, EXCLUDED.activity, EXCLUDED.title, EXCLUDED.initials,
  EXCLUDED.firstname, EXCLUDED.lastname, EXCLUDED.salutation, EXCLUDED.friendly_name,
  EXCLUDED.label_name, EXCLUDED.source_code, EXCLUDED."position", EXCLUDED.address,
  EXCLUDED.delivery, EXCLUDED.pocode, EXCLUDED.city, EXCLUDED.country, EXCLUDED.phone, EXCLUDED.extension,
  EXCLUDED.fax, EXCLUDED.phone_pvt, EXCLUDED.email, EXCLUDED.institution, EXCLUDED.department,
  EXCLUDED.active, EXCLUDED.notation, EXCLUDED.publish, EXCLUDED.rcc_comment,
  EXCLUDED.gender, EXCLUDED.maori_descent, EXCLUDED.year_hipd, EXCLUDED.year_hipd_since,
  EXCLUDED.marsden_newsletter, EXCLUDED.year_added, EXCLUDED.use_when,
  EXCLUDED.url, EXCLUDED.date_added, EXCLUDED.date_changed, EXCLUDED."ref_update_request",
  EXCLUDED."date_update_request");
EOF


has_table author &&  psql <<EOF
INSERT INTO person(
  code, lastname, firstname, initials, active, publish, maori_descent, "marsden_newsletter", "ref_update_request")
SELECT DISTINCT ON (s.person) s.person, s.surname, s.firstname, s.initials, false, false, false, false, false
FROM "${SCHEMA}".author AS s
-- LEFT JOIN person AS p ON p.person=s.person WHERE p.id IS NULL
ORDER BY s.person, s.recno DESC, s.surname, s.firstname, s.initials
ON CONFLICT (code) DO UPDATE
SET
  (lastname, firstname, initials, active, publish, maori_descent, "marsden_newsletter", "ref_update_request")
=
  (EXCLUDED.lastname, EXCLUDED.firstname, EXCLUDED.initials, EXCLUDED.active, EXCLUDED.publish,
  EXCLUDED.maori_descent, EXCLUDED."marsden_newsletter", EXCLUDED."ref_update_request")

;
EOF

psql  <<EOF
INSERT INTO person_email_address(person_id, email, "primary")
SELECT p.id, p.email, true
FROM person AS p LEFT JOIN person_email_address AS pea
  ON pea.person_id=p.id AND pea.email=p.email
WHERE pea.id IS NULL AND NOT (p.email IS NULL OR p.email='');
EOF

has_table rcc_people &&  psql <<EOF
INSERT INTO person_rcc(person_id, rcc_id)
SELECT p.id, r.id
FROM person AS p
  JOIN "${SCHEMA}".rcc_people  AS s ON s.person=p.code
  JOIN rcc AS r ON r.rcc=s.rcc
  LEFT JOIN person_rcc AS d ON d.person_id=p.id AND d.rcc_id=r.id
WHERE d.id IS NULL
ORDER BY 1, 2;
EOF

has_table people-ethnicity &&  psql <<EOF
INSERT INTO person_ethnicity(
  rank, last_change, who, ethnicity_id, person_id)
SELECT
  s.rank, s.date_lastchange, s.who, e.id, p.id
FROM person AS p
  JOIN "${SCHEMA}"."people-ethnicity" AS s ON s.person=p.code
  JOIN ethnicity AS e ON e.code=s.ethnicity
  LEFT JOIN person_ethnicity AS d ON d.person_id=p.id AND d.ethnicity_id=e.id
WHERE d.id IS NULL
ORDER BY p.id, e.id;
EOF

has_table people-iwi &&  psql <<EOF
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
