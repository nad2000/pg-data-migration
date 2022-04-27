#!/usr/bin/env bash

DBUSER=rfda
if [ ! -S /run/postgresql/.s.PGSQL.5432 ] ; then
  export PGHOST=localhost
fi
export PGDATABASE="${2-rfda}"
export SCHEMA="${1-rfda}"
export PGUSER=$DBUSER

# psql -tq -c "SELECT 1 FROM person LIMIT 1" &>/dev/null || psql  <<EOF
# -- DROP TABLE IF EXISTS person;
# CREATE TABLE IF NOT EXISTS person
# (
#   id serial NOT NULL,
#   person character varying(7) COLLATE pg_catalog."default" NOT NULL,
#   orc_id character varying(20) COLLATE pg_catalog."default",
#   activity character varying(2) COLLATE pg_catalog."default",
#   title character varying(35) COLLATE pg_catalog."default",
#   initials character varying(15) COLLATE pg_catalog."default",
#   firstname character varying(30) COLLATE pg_catalog."default",
#   lastname character varying(50) COLLATE pg_catalog."default",
#   salutation character varying(100) COLLATE pg_catalog."default",
#   friendlyname character varying(50) COLLATE pg_catalog."default",
#   labelname character varying(120) COLLATE pg_catalog."default",
#   source character varying(3) COLLATE pg_catalog."default",
#   "position" character varying(80) COLLATE pg_catalog."default",
#   address text COLLATE pg_catalog."default",
#   delivery text COLLATE pg_catalog."default",
#   pocode character varying(8) COLLATE pg_catalog."default",
#   city character varying(25) COLLATE pg_catalog."default",
#   country character varying(30) COLLATE pg_catalog."default",
#   phone character varying(20) COLLATE pg_catalog."default",
#   extension character varying(5) COLLATE pg_catalog."default",
#   fax character varying(20) COLLATE pg_catalog."default",
#   phonepvt character varying(20) COLLATE pg_catalog."default",
#   email character varying(50) COLLATE pg_catalog."default",
#   institution character varying(120) COLLATE pg_catalog."default",
#   department character varying(120) COLLATE pg_catalog."default",
#   active boolean NOT NULL,
#   notation text COLLATE pg_catalog."default",
#   publish boolean NOT NULL,
#   rcccomment text COLLATE pg_catalog."default",
#   gender character varying(1) COLLATE pg_catalog."default",
#   maoridescent boolean NOT NULL,
#   yearhipd integer,
#   yearhipdsince integer,
#   marsdennewsletter boolean NOT NULL,
#   yearadded integer,
#   usewhen character varying(20) COLLATE pg_catalog."default",
#   url character varying(150) COLLATE pg_catalog."default",
#   date_added timestamp without time zone,
#   date_changed timestamp without time zone,
#   "ref update request" boolean NOT NULL,
#   "date update request" timestamp without time zone,
#   CONSTRAINT person_pkey PRIMARY KEY (id)
# )
# TABLESPACE pg_default;

# -- ALTER TABLE IF EXISTS person OWNER to rfda;

# COMMENT ON COLUMN person.person IS 'person ID';
# COMMENT ON COLUMN person.activity IS 'Primary Fund activity';
# COMMENT ON COLUMN person.title IS 'Title';
# COMMENT ON COLUMN person.initials IS 'Initials';
# COMMENT ON COLUMN person.firstname IS 'First Name';
# COMMENT ON COLUMN person.lastname IS 'Lastname';
# COMMENT ON COLUMN person.salutation IS 'Title + Lastname';
# COMMENT ON COLUMN person.friendlyname IS 'Friendly Name for Email and Letters';
# COMMENT ON COLUMN person.labelname IS 'Title + Initials + Lastname';
# COMMENT ON COLUMN person.source IS 'Research Office of employment';
# COMMENT ON COLUMN person."position" IS 'Position held in employment';
# COMMENT ON COLUMN person.address IS 'Postal address';
# COMMENT ON COLUMN person.delivery IS 'Delivery address';
# COMMENT ON COLUMN person.pocode IS 'Post Office Code';
# COMMENT ON COLUMN person.city IS 'City';
# COMMENT ON COLUMN person.country IS 'Country';
# COMMENT ON COLUMN person.phone IS 'Phone';
# COMMENT ON COLUMN person.extension IS 'Extension';
# COMMENT ON COLUMN person.fax IS 'Fax';
# COMMENT ON COLUMN person.phonepvt IS 'Private';
# COMMENT ON COLUMN person.email IS 'EMail address';
# COMMENT ON COLUMN person.institution IS 'Institution';
# COMMENT ON COLUMN person.department IS 'Department name';
# COMMENT ON COLUMN person.active IS 'Active Status';
# COMMENT ON COLUMN person.notation IS 'Misc Notes';
# COMMENT ON COLUMN person.publish IS 'Allow Name to be published to RSNZ';
# COMMENT ON COLUMN person.rcccomment IS 'Rcc Comments';
# COMMENT ON COLUMN person.gender IS 'M/F';
# COMMENT ON COLUMN person.yearhipd IS 'Year of Highest PD';
# COMMENT ON COLUMN person.yearhipdsince IS 'Years Since Highest PD';
# COMMENT ON COLUMN person."ref update request" IS 'Update of referee details requested';
# COMMENT ON COLUMN person."date update request" IS 'Date of request for updated referee details';
# EOF

psql  <<EOF
INSERT INTO person(
    person, orc_id, activity, title, initials, firstname, lastname, salutation, friendly_name,
    label_name, source, "position", address, delivery, pocode, city, country, phone, extension,
    fax, phone_pvt, email, institution, department, active, notation, publish, rcc_comment,
    gender, maori_descent, year_hipd, year_hipd_since, marsden_newsletter, year_added, use_when,
    url, date_added, date_changed, "ref_update_request", "date_update_request")
SELECT
    s.person, s.orc_id, s.activity, s.title, s.initials, s.firstname, s.surname, s.salutation, s.friendlyname,
    s.labelname, s.source, s."position", s.address, s.delivery, s.pocode, s.city, s.country, s.phone, s.extension,
    s.fax, s.phonepvt, s.email, s.institution, s.department, s.active, s.notation, s.publish, s.rcccomment,
    s.gender, s.maoridescent, s.yearhipd, s.yearhipdsince, s.marsdennewsletter, s.yearadded, s.usewhen,
    s.url, s.date_added, s.date_changed, s."ref update request", s."date update request"
FROM "${SCHEMA}".people AS s LEFT JOIN person AS p ON p.person=s.person
WHERE p.id IS NULL;
EOF

psql  <<EOF
INSERT INTO person(
  person, lastname, firstname, initials, active, publish, maori_descent, "marsden_newsletter", "ref_update_request")
SELECT DISTINCT ON (s.person) s.person, s.surname, s.firstname, s.initials, false, false, false, false, false
FROM "${SCHEMA}".author AS s LEFT JOIN person AS p ON p.person=s.person
WHERE p.id IS NULL
ORDER BY s.person, s.recno DESC, s.surname, s.firstname, s.initials;
EOF

psql  <<EOF
INSERT INTO person_email_address(person_id, email)
SELECT p.id, p.email
FROM person AS p LEFT JOIN person_email_address AS pea
  ON pea.person_id=p.id AND pea.email=p.email
WHERE pea.id IS NULL AND NOT (p.email IS NULL OR p.email='');
EOF

psql  <<EOF
INSERT INTO person_rcc(person_id, rcc_id)
SELECT p.id, r.id
FROM person AS p
  JOIN "${SCHEMA}".rcc_people  AS s ON s.person=p.person
  JOIN rcc AS r ON r.rcc=s.rcc
  LEFT JOIN person_rcc AS d ON d.person_id=p.id AND d.rcc_id=r.id
WHERE d.id IS NULL
ORDER BY 1, 2;
EOF

psql  <<EOF
INSERT INTO person_ethnicity(
  rank, last_change, who, ethnicity_id, person_id)
SELECT
  s.rank, s.date_lastchange, s.who, e.id, p.id
FROM person AS p
  JOIN "${SCHEMA}"."people-ethnicity" AS s ON s.person=p.person
  JOIN ethnicity AS e ON e.code=s.ethnicity
  LEFT JOIN person_ethnicity AS d ON d.person_id=p.id AND d.ethnicity_id=e.id
WHERE d.id IS NULL
ORDER BY p.id, e.id;
EOF

psql  <<EOF
INSERT INTO person_iwi(
  rank, last_change, who, iwi_id, person_id)
SELECT
  s.rank, s.date_lastchange, s.who, c.id, p.id
FROM person AS p
  JOIN "${SCHEMA}"."people-iwi" AS s ON s.person=p.person
  JOIN iwi AS c ON c.code=s.iwi
  LEFT JOIN person_iwi AS d ON d.person_id=p.id AND d.iwi_id=c.id
WHERE d.id IS NULL
ORDER BY p.id, c.id;
EOF
