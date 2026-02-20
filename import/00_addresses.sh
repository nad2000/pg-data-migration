#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

psql <<EOF
-- remove duplicate email addresses:
DELETE FROM stage.person_email_address WHERE id NOT IN (SELECT max(id) FROM stage.person_email_address GROUP BY lower(trim(email)));
EOF

psql -c 'ALTER TABLE stage.person ALTER COLUMN email TYPE character varying (60) COLLATE ignore_accent_case;'
psql -c 'ALTER TABLE stage.person_email_address ALTER COLUMN email TYPE character varying (254) COLLATE ignore_accent_case;'
psql -c 'ALTER TABLE stage.contract_reporting ALTER COLUMN email_acknowledgement TYPE character varying (255) COLLATE ignore_accent_case;'
psql -c 'ALTER TABLE stage.proposal_person ALTER COLUMN email_address TYPE character varying (240) COLLATE ignore_accent_case;'

psql <<EOF
\echo ... UPDATE stage.source(address) ...
UPDATE stage.source
SET address=replace(address, E'\r','')
WHERE address IS NOT null AND address LIKE '%\r%';
--
\echo ... UPDATE stage.source(city, country) ...
WITH c AS (
	SELECT DISTINCT
		upper(a.city) AS city,
		upper(a.country) AS country_code,
		upper(cc.name) AS country_name
	FROM "address" AS a LEFT JOIN "country" AS c ON c.name ~* a.city
	  LEFT JOIN "country" AS cc ON cc.code=a.country
	WHERE c.code IS NULL AND a.city IS NOT NULL AND TRIM(a.city)!= ''
)
UPDATE stage.source AS s
SET city=c.city, country=coalesce(s.country, c.country_code)
FROM  c
WHERE (s.city IS NULL OR trim(c.city) = '')
	AND s.address ~* c.city
	AND s.address IS NOT NULL AND
	TRIM(s.address)!= '';
--
\echo ... UPDATE stage.source(country) ...
UPDATE stage.source AS s
SET country=c.code
FROM country AS c
WHERE s.country IS NULL
  AND s.address ~* c.name;
--
UPDATE stage.source
SET country='NZ'
WHERE country IS NULL
  AND address IS NOT NULL
  AND trim(address) != ''
  AND upper(trim(address)) = 'NZ';
--
UPDATE stage.source
SET country='US'
WHERE country IS NULL
  AND address IS NOT NULL
  AND trim(address) != ''
  AND upper(trim(address)) IN ('US', 'USA');
--
UPDATE stage.source
SET country='GB'
WHERE country IS NULL
  AND address IS NOT NULL
  AND trim(address) != ''
  AND upper(trim(address)) = 'UK';
--
UPDATE stage.source
SET country='NZ'
WHERE country IS NULL
  AND address IS NOT NULL
  AND trim(address) != ''
  AND upper(trim(address)) LIKE '%NZ';
--
\echo ... MERGE INTO address ... from ... stage.source ...
MERGE INTO address AS d
USING stage.source AS s ON
    s.address IS NOT DISTINCT FROM d.address
    -- AND s.postcode IS NOT DISTINCT FROM d.postcode
    AND s.country IS NOT DISTINCT FROM d.country
    AND s.city IS NOT DISTINCT FROM d.city
WHEN NOT MATCHED AND s.address IS NOT NULL AND length(trim(s.address)) > 4
THEN INSERT (address, city, country) VALUES (s.address, s.city, s.country)
WHEN MATCHED THEN DO NOTHING;
--
\echo ... UPDATE stage.person_address ...
UPDATE stage.person_address
SET lines=replace(lines, E'\r','')
WHERE lines IS NOT null AND lines LIKE '%\r%';
--
CREATE INDEX IF NOT EXISTS address_potstcode_idx ON address(postcode);
CREATE INDEX IF NOT EXISTS address_city_idx ON address(city);
--
\echo ... MERGE INTO address ...
MERGE INTO address AS d
USING stage.person_address AS s ON
	s.lines IS NOT DISTINCT FROM d.address
	AND s.postcode IS NOT DISTINCT FROM d.postcode
	AND s.country IS NOT DISTINCT FROM d.country
	AND s.city IS NOT DISTINCT FROM d.city
WHEN NOT MATCHED THEN INSERT (address, city, postcode, country)
	VALUES (s.lines, s.city, s.postcode, s.country)
WHEN MATCHED THEN DO NOTHING;
EOF

psql -c "ALTER TABLE stage.source ADD COLUMN IF NOT EXISTS address_id int NULL; ALTER TABLE stage.person_address ADD COLUMN IF NOT EXISTS address_id int NULL;"

psql <<EOF
\echo ... UPDATE stage.source ...
UPDATE stage.source AS s
SET address_id=a.id
FROM address AS a
WHERE address_id IS NULL
    AND s.address IS NOT DISTINCT FROM a.address
    -- AND s.postcode IS NOT DISTINCT FROM d.postcode
    AND s.country IS NOT DISTINCT FROM a.country
    AND s.city IS NOT DISTINCT FROM a.city;

\echo UPDATE stage.person_address ...
UPDATE stage.person_address AS s
SET address_id=a.id
FROM address AS a
WHERE address_id IS NULL
    AND s.lines IS NOT DISTINCT FROM a.address
    AND s.postcode IS NOT DISTINCT FROM a.postcode
    AND s.country IS NOT DISTINCT FROM a.country
    AND s.city IS NOT DISTINCT FROM a.city;
EOF
