#!/usr/bin/env bash

DBUSER=rfda
if [ ! -f /run/postgresql/.s.PGSQL.5432 ] ; then
  export PGHOST=localhost
fi
export PGDATABASE="${2-rfda}"
export SCHEMA="${1-rfda}"
export PGUSER=$DBUSER

psql -tq -c "SELECT 1 FROM rcc_master LIMIT 1" &>/dev/null || psql  <<EOF
-- DROP TABLE IF EXISTS rcc_master;

CREATE TABLE IF NOT EXISTS rcc_master
(
    id serial NOT NULL,
    rcc character varying(7) COLLATE pg_catalog."default" NOT NULL,
    description character varying(80) COLLATE pg_catalog."default",
    source character varying(255) COLLATE pg_catalog."default",
    code character varying(255) COLLATE pg_catalog."default",
    CONSTRAINT rcc_master_pkey PRIMARY KEY (id)
)
TABLESPACE pg_default;

-- ALTER TABLE IF EXISTS rcc_master OWNER to rfda;

-- DROP INDEX IF EXISTS rcc_master_code_idx;
CREATE INDEX IF NOT EXISTS rcc_master_code_idx
    ON rcc_master USING btree
    (code COLLATE pg_catalog."default" ASC NULLS LAST)
    TABLESPACE pg_default;
EOF

psql  <<EOF
INSERT INTO rcc_master(rcc, description, source, code)
SELECT s.rcc, s.description, s.source, s.code
FROM "${SCHEMA}".rcc_master AS s LEFT JOIN rcc_master AS d ON d.rcc=d.rcc
WHERE d.id IS NULL;
EOF

psql -tq -c "SELECT 1 FROM ethnicity LIMIT 1" &>/dev/null || psql  <<EOF
CREATE TABLE IF NOT EXISTS ethnicity
(
    id serial NOT NULL,
    code character varying(255) COLLATE pg_catalog."default" NOT NULL,
    "group" character varying(50) COLLATE pg_catalog."default",
    CONSTRAINT ethnicity_pkey PRIMARY KEY (id)
);
EOF

psql  <<EOF
INSERT INTO ethnicity(code, "group")
SELECT s.ethniccode, s.ethnicgroup
FROM "${SCHEMA}".ethnicity_master AS s LEFT JOIN ethnicity AS d ON d.code=s.ethniccode
WHERE d.id IS NULL;
EOF

psql  <<EOF
INSERT INTO iwi(code, description)
SELECT s.iwi, s.iwi_desc
FROM "${SCHEMA}".iwi_master AS s LEFT JOIN iwi AS d ON d.code=s.iwi
WHERE d.id IS NULL;
EOF
