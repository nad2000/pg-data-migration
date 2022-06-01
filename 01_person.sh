#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

psql <<EOF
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
EOF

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

has_table ar_persons &&  psql <<EOF
ALTER TABLE "${SCHEMA}".ar_persons ADD COLUMN IF NOT EXISTS portal_app_id varchar(40);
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

INSERT INTO person(
  code, title, initials, firstname, lastname, other_names,
  label_name, gender, maori_descent,
  date_of_birth,
  work_phone, home_phone, mobile_phone,
  postal_address, city, postcode, country, home_address,
  phd_date, phd_years_since, phd_exemption_requested, phd_exemption_granted, phd_exemption_reason,
  residency_status, residency_years, degree_year,
  active, publish, "marsden_newsletter", "ref_update_request"
)
SELECT DISTINCT ON (s.person_id)
  s.person_id, s.person_title, s.initials, s.first_name, s.family_name, s.other_names,
  s.label_name, s.gender, s.maori,
  s.dobirth, s.work_phone, s.home_phone, s.mobile_phone,
  s.postal_address, s.city, s.postcode, s.country, s.home_address,
  s.phd_date, s.phd_years_since, s.phd_exemption_requested, s.phd_exemption_granted, s.phd_exemption_reason,
  s.residency_status, s.residency_years, s.degree_year,
  true, true, false, false
FROM "${SCHEMA}".ar_persons AS s
WHERE s.person_id IS NOT NULL AND trim(s.person_id) != ''
ORDER BY s.person_id, s.phd_date DESC
ON CONFLICT (code) DO UPDATE
SET (
  title, initials, firstname, lastname, other_names,
  label_name, gender, maori_descent,
  date_of_birth,
  work_phone, home_phone, mobile_phone,
  postal_address, city, postcode, country, home_address,
  phd_date, phd_years_since, phd_exemption_requested, phd_exemption_granted, phd_exemption_reason,
  residency_status, residency_years, degree_year
) = ROW (
  EXCLUDED.title, EXCLUDED.initials, EXCLUDED.firstname, EXCLUDED.lastname, EXCLUDED.other_names,
  EXCLUDED.label_name, EXCLUDED.gender, EXCLUDED.maori_descent,
  EXCLUDED.date_of_birth,
  EXCLUDED.work_phone, EXCLUDED.home_phone, EXCLUDED.mobile_phone,
  EXCLUDED.postal_address, EXCLUDED.city, EXCLUDED.postcode, EXCLUDED.country, EXCLUDED.home_address,
  EXCLUDED.phd_date, EXCLUDED.phd_years_since, EXCLUDED.phd_exemption_requested, EXCLUDED.phd_exemption_granted, EXCLUDED.phd_exemption_reason,
  EXCLUDED.residency_status, EXCLUDED.residency_years, EXCLUDED.degree_year
);

INSERT INTO person_email_address(person_id, email, "primary")
SELECT p.id, s.email_address, true
FROM "${SCHEMA}".ar_persons AS s JOIN person AS p ON p.code=s.person_id
WHERE s.email_address IS NOT NULL AND s.email_address != ''
ON CONFLICT (person_id, email) DO NOTHING;

INSERT INTO source(institution)
SELECT DISTINCT institution FROM "${SCHEMA}".ar_persons
WHERE institution IS NOT NULL AND trim(institution) != '' AND
  institution NOT IN (SELECT institution FROM source);

INSERT INTO affiliation(
  person_id, source_id, role_code, job_title, department)
SELECT
  p.id, s.id, pp.role_code, pp.job_title, pp.department
SELECT
FROM "${SCHEMA}".ar_persons pp
JOIN person AS p ON p.code=pp.person_id
JOIN source AS s ON s.institution=pp.institution;

INSERT INTO proposal_person(
  person_code, proposal_number, portal_app_id, role_code, person_title,
  first_name, initials, other_names, family_name, label_name, job_title,
  department, institution, postal_address, city, postcode, country, work_phone,
  home_address, home_phone, mobile_phone, email_address, phd_date, phd_years_since,
  phd_exemption_requested, phd_exemption_granted, phd_exemption_reason,
  proposed_institution, proposed_department, proposed_college, proposed_supervisor,
  proposed_supervisor_email, postdoc_positions, residency_status, residency_years,
  gender, dobirth, degree_year, maori,
  ethnicity1, ethnicity2, ethnicity3,
  person_id, proposal_id, source_id)
SELECT
  s.person_id, s.proposal, s.portal_app_id, s.role_code, s.person_title,
  s.first_name, s.initials, s.other_names, s.family_name, s.label_name, s.job_title,
  s.department, s.institution, s.postal_address, s.city, s.postcode, s.country, s.work_phone,
  s.home_address, s.home_phone, s.mobile_phone, s.email_address, s.phd_date, s.phd_years_since,
  s.phd_exemption_requested, s.phd_exemption_granted, s.phd_exemption_reason,
  s.proposed_institution, s.proposed_department, s.proposed_college, s.proposed_supervisor,
  s.proposed_supervisor_email, s.postdoc_positions, s.residency_status, s.residency_years,
  s.gender, s.dobirth, s.degree_year, s.maori,
  s.ethnicity1, s.ethnicity2, s.ethnicity3,
  person.id, proposal.id, "source".id
FROM "${SCHEMA}".ar_persons AS s
LEFT JOIN person ON person.code=s.person_id
LEFT JOIN proposal ON proposal."number"=s.proposal
LEFT JOIN "source" ON "source".institution=s.institution
ON CONFLICT (
  person_id, proposal_id, source_id, first_name, family_name) DO NOTHING;

INSERT INTO proposal_team(
  proposal_id,
  proposal_number,
  person_id,
  person_code)
SELECT DISTINCT p.id, s.proposal, pp.id, s.person_id
FROM "${SCHEMA}".ar_persons AS s
  LEFT JOIN person AS p ON p.code=s.person_id
  LEFT JOIN proposal AS pp ON pp."number"=s.proposal
WHERE s.role_code=0
ON CONFLICT(proposal_id, person_id, "role") DO NOTHING;

INSERT INTO referee(
  proposal_id,
  proposal_number,
  person_id,
  person_code)
SELECT DISTINCT p.id, s.proposal, pp.id, s.person_id
FROM "${SCHEMA}".ar_persons AS s
  LEFT JOIN person AS p ON p.code=s.person_id
  LEFT JOIN proposal AS pp ON pp."number"=s.proposal
WHERE s.role_code=10
ON CONFLICT(proposal_id, person_id) DO NOTHING;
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
SELECT DISTINCT p.id, r.id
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
