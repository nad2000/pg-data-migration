#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

# psql -tq -c "SELECT 1 FROM rcc LIMIT 1" &>/dev/null || psql  <<EOF
# -- DROP TABLE IF EXISTS rcc;

# CREATE TABLE IF NOT EXISTS rcc
# (
#     id serial NOT NULL,
#     rcc character varying(7) COLLATE pg_catalog."default" NOT NULL,
#     description character varying(80) COLLATE pg_catalog."default",
#     source character varying(255) COLLATE pg_catalog."default",
#     code character varying(255) COLLATE pg_catalog."default",
#     CONSTRAINT rccpkey PRIMARY KEY (id)
# )
# TABLESPACE pg_default;

# -- ALTER TABLE IF EXISTS rcc OWNER to rfda;

# -- DROP INDEX IF EXISTS rcccode_idx;
# CREATE INDEX IF NOT EXISTS rcccode_idx
#     ON rcc USING btree
#     (code COLLATE pg_catalog."default" ASC NULLS LAST)
#     TABLESPACE pg_default;
# EOF

# psql -XSn10ztq -c "\dt \"${SCHEMA}\".rcc_master" >&/dev/null &&  psql  <<EOF
# psql  <<EOF
# DO \$$
# BEGIN
#   IF EXISTS(SELECT 1  FROM information_schema.tables WHERE table_name='rcc_master' AND table_schema='fm') THEN
#     INSERT INTO rcc(rcc, description, source, code)
#     SELECT s.rcc, s.description, s.source, s.code
#     FROM "${SCHEMA}".rcc_master AS s LEFT JOIN rcc AS d ON d.rcc=d.rcc
#     WHERE d.id IS NULL;
#   END IF;
# END;
# \$$;
# EOF

psql <<EOF
CREATE OR REPLACE FUNCTION count_substr(value varchar, sub_str varchar) RETURNS int AS $\$
SELECT ((CHAR_LENGTH(\$1) - CHAR_LENGTH(REPLACE(\$1, \$2, ''))) / CHAR_LENGTH(\$2))::integer;
$\$ LANGUAGE sql;
EOF

has_table contract_status && psql <<EOF
INSERT INTO contract_status(code, description)
SELECT abrstatus, status
FROM "${SCHEMA}".contract_status
ON CONFLICT (code) DO UPDATE SET description=EXCLUDED.description;
EOF

has_table report_type && psql <<EOF
INSERT INTO report_type(code, description)
SELECT reptype, reporttype
FROM "${SCHEMA}".report_type
ON CONFLICT (code) DO UPDATE SET description=EXCLUDED.description;
EOF

has_table role_type && psql <<EOF
INSERT INTO role_type(code, name, description)
SELECT code, "role", description
FROM "${SCHEMA}".role_type
ON CONFLICT (code) DO UPDATE
SET (name, description)=ROW (EXCLUDED.name, EXCLUDED.description);
EOF

psql <<EOF
WITH s(code, description) AS (VALUES
            ('ASD', 'Awaiting start date'),
            ('COM', 'Completed'),
            ('CUR', 'Current '),
            ('DCL', 'Declined'),
            ('SUS', 'Suspended'),
            ('TER', 'Terminated'),
            ('TRN', 'Transferred'),
            ('WTH', 'Withdrawn')
        )
INSERT INTO contract_status(code, description)
SELECT s.code, s.description
FROM s
ON CONFLICT (code) DO UPDATE SET description=EXCLUDED.description;
EOF

has_column contract status && psql <<EOF
INSERT INTO contract_status(code)
SELECT DISTINCT status
FROM "${SCHEMA}".contract
WHERE status IS NOT NULL
ON CONFLICT (code) DO NOTHING
EOF

has_table rcc_master &&  psql <<EOF
INSERT INTO rcc(rcc, description, source, code)
SELECT s.rcc, s.description, s.source, s.code
FROM "${SCHEMA}".rcc_master AS s LEFT JOIN rcc AS d ON d.rcc=d.rcc
WHERE d.id IS NULL;
EOF

has_table rcc_master &&  psql <<EOF
INSERT INTO public.fund_type(id, category, "grant")
SELECT id, category, "grant" FROM "${SCHEMA}".fund_type
ON CONFLICT (id) DO UPDATE
SET (category, "grant") = ROW (EXCLUDED.category, EXCLUDED."grant");
EOF

has_table categories_master &&  psql <<EOF
INSERT INTO category(code, description)
SELECT category, description FROM "${SCHEMA}".categories_master
ON CONFLICT (code) DO UPDATE
SET description = EXCLUDED.description;
EOF

has_table event_type &&  psql <<EOF
INSERT INTO event_type(code, description)
SELECT "code", "type" FROM "${SCHEMA}".event_type
ON CONFLICT (code) DO UPDATE
SET description = EXCLUDED.description;
EOF

# psql -tq -c "SELECT 1 FROM ethnicity LIMIT 1" &>/dev/null || psql  <<EOF
# CREATE TABLE IF NOT EXISTS ethnicity
# (
#     id serial NOT NULL,
#     code character varying(255) COLLATE pg_catalog."default" NOT NULL,
#     "group" character varying(50) COLLATE pg_catalog."default",
#     CONSTRAINT ethnicity_pkey PRIMARY KEY (id)
# );
# EOF

has_table ethnicity_master &&  psql <<EOF
INSERT INTO ethnicity(code, "group")
SELECT s.ethniccode, s.ethnicgroup
FROM "${SCHEMA}".ethnicity_master AS s LEFT JOIN ethnicity AS d ON d.code=s.ethniccode
WHERE d.id IS NULL;
EOF

has_table iwi_master &&  psql <<EOF
INSERT INTO iwi(code, description)
SELECT s.iwi, s.iwi_desc
FROM "${SCHEMA}".iwi_master AS s LEFT JOIN iwi AS d ON d.code=s.iwi
WHERE d.id IS NULL;
EOF

has_table seo_master &&  psql <<EOF
INSERT INTO socio_economic_objective(
	code, description, source)
SELECT seo, description, source
	FROM "${SCHEMA}".seo_master
ON CONFLICT (code) DO UPDATE
SET (description, source)
=
(EXCLUDED.description, EXCLUDED.source);
EOF

has_table toa_master &&  psql <<EOF
INSERT INTO type_of_activity(
  code, description, source)
SELECT toa, description, source
  FROM "${SCHEMA}".toa_master
ON CONFLICT (code) DO UPDATE
SET (description, source)
=
(EXCLUDED.description, EXCLUDED.source);
EOF

has_table vm_master &&  psql <<EOF
INSERT INTO vision_matauranga(code, framework, description)
SELECT code, framework, description FROM "${SCHEMA}".vm_master
ON CONFLICT (code) DO UPDATE SET (framework, description)
= ROW (EXCLUDED.framework, EXCLUDED.description);
EOF

has_table countrycodes && psql <<EOF
INSERT INTO country(
	code, code3, name, num, itu, fips, ioc, fifa, ds, wmo, gaul, marc, dial, independent)
SELECT "a-2", "a-3", countryname, num, itu, fips, ioc, fifa, ds, wmo, gaul, marc, dial, independent
	FROM "${SCHEMA}".countrycodes
ON CONFLICT (code) DO UPDATE
SET (code3, name, num, itu, fips, ioc, fifa, ds, wmo, gaul, marc, dial, independent)
= ROW (
    EXCLUDED.code3, EXCLUDED.name, EXCLUDED.num, EXCLUDED.itu, EXCLUDED.fips, EXCLUDED.ioc,
    EXCLUDED.fifa, EXCLUDED.ds, EXCLUDED.wmo, EXCLUDED.gaul, EXCLUDED.marc, EXCLUDED.dial, EXCLUDED.independent);
EOF
