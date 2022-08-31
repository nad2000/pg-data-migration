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
SELECT CASE code WHEN 'NZPI' THEN 'NP' ELSE code END AS code, "role", description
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

has_table fund_type &&  psql <<EOF
INSERT INTO fund_type(id, category, "grant")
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
WHERE d.code IS NULL;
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

psql <<EOF
SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

INSERT INTO country (code, code3, name, num, itu, fips, ioc, fifa, ds, wmo, gaul, marc, dial, independent) VALUES
  ('AF', 'AFG', 'Afghanistan', 4, 'AFG', 'AF', 'AFG', 'AFG', 'AFG', 'AF', 1, 'af', '93', 'Yes'),
  ('AX', 'ALA', 'Åland', 248, ' ', ' ', ' ', 'ALD', 'FIN', ' ', 1242, ' ', '358', 'Part of FI'),
  ('AL', 'ALB', 'Albania', 8, 'ALB', 'AL', 'ALB', 'ALB', 'AL', 'AB', 3, 'aa', '355', 'Yes'),
  ('DZ', 'DZA', 'Algeria', 12, 'ALG', 'AG', 'ALG', 'ALG', 'DZ', 'AL', 4, 'ae', '213', 'Yes'),
  ('AS', 'ASM', 'American Samoa', 16, 'SMA', 'AQ', 'ASA', 'ASA', 'USA', ' ', 5, 'as', '1-684', 'Territory of US'),
  ('AD', 'AND', 'Andorra', 20, 'AND', 'AN', 'AND', 'AND', 'AND', ' ', 7, 'an', '376', 'Yes'),
  ('AO', 'AGO', 'Angola', 24, 'AGL', 'AO', 'ANG', 'ANG', ' ', 'AN', 8, 'ao', '244', 'Yes'),
  ('AI', 'AIA', 'Anguilla', 660, 'AIA', 'AV', 'AIA', 'AIA', ' ', ' ', 9, 'am', '1-264', 'Territory of GB'),
  ('AQ', 'ATA', 'Antarctica', 10, ' ', 'AY', ' ', 'ROS3', ' ', 'AA', 10, 'ay', '672', 'International'),
  ('AG', 'ATG', 'Antigua and Barbuda', 28, 'ATG', 'AC', 'ANT', 'ATG', ' ', 'AT', 11, 'aq', '1-268', 'Yes'),
  ('AR', 'ARG', 'Argentina', 32, 'ARG', 'AR', 'ARG', 'ARG', 'RA', 'AG', 12, 'ag', '54', 'Yes'),
  ('AM', 'ARM', 'Armenia', 51, 'ARM', 'AM', 'ARM', 'ARM', 'AM', 'AY', 13, 'ai', '374', 'Yes'),
  ('AW', 'ABW', 'Aruba', 533, 'ABW', 'AA', 'ARU', 'ARU', ' ', 'NU', 14, 'aw', '297', 'Part of NL'),
  ('AU', 'AUS', 'Australia', 36, 'AUS', 'AS', 'AUS', 'AUS', 'AUS', 'AU', 17, 'at', '61', 'Yes'),
  ('AT', 'AUT', 'Austria', 40, 'AUT', 'AU', 'AUT', 'AUT', 'A', 'OS', 18, 'au', '43', 'Yes'),
  ('AZ', 'AZE', 'Azerbaijan', 31, 'AZE', 'AJ', 'AZE', 'AZE', 'AZ', 'AJ', 19, 'aj', '994', 'Yes'),
  ('BS', 'BHS', 'Bahamas', 44, 'BAH', 'BF', 'BAH', 'BAH', 'BS', 'BA', 20, 'bf', '1-242', 'Yes'),
  ('BH', 'BHR', 'Bahrain', 48, 'BHR', 'BA', 'BRN', 'BHR', 'BRN', 'BN', 21, 'ba', '973', 'Yes'),
  ('BD', 'BGD', 'Bangladesh', 50, 'BGD', 'BG', 'BAN', 'BAN', 'BD', 'BW', 23, 'bg', '880', 'Yes'),
  ('BB', 'BRB', 'Barbados', 52, 'BRB', 'BB', 'BAR', 'BRB', 'BDS', 'BR', 24, 'bb', '1-246', 'Yes'),
  ('BY', 'BLR', 'Belarus', 112, 'BLR', 'BO', 'BLR', 'BLR', 'BY', 'BY', 26, 'bw', '375', 'Yes'),
  ('BE', 'BEL', 'Belgium', 56, 'BEL', 'BE', 'BEL', 'BEL', 'B', 'BX', 27, 'be', '32', 'Yes'),
  ('BZ', 'BLZ', 'Belize', 84, 'BLZ', 'BH', 'BIZ', 'BLZ', 'BZ', 'BH', 28, 'bh', '501', 'Yes'),
  ('BJ', 'BEN', 'Benin', 204, 'BEN', 'BN', 'BEN', 'BEN', 'DY', 'BJ', 29, 'dm', '229', 'Yes'),
  ('BM', 'BMU', 'Bermuda', 60, 'BER', 'BD', 'BER', 'BER', ' ', 'BE', 30, 'bm', '1-441', 'Territory of GB'),
  ('BT', 'BTN', 'Bhutan', 64, 'BTN', 'BT', 'BHU', 'BHU', ' ', ' ', 31, 'bt', '975', 'Yes'),
  ('BO', 'BOL', 'Bolivia', 68, 'BOL', 'BL', 'BOL', 'BOL', 'BOL', 'BO', 33, 'bo', '591', 'Yes'),
  ('BQ', 'BES', 'Bonaire, Sint Eustatius and Saba', 535, 'ATN', 'NL', 'AHO', 'ANT', 'NA', 'NU', 176, 'ca', '599', 'Part of NL'),
  ('BA', 'BIH', 'Bosnia and Herzegovina', 70, 'BIH', 'BK', 'BIH', 'BIH', 'BIH', 'BG', 34, 'bn', '387', 'Yes'),
  ('BW', 'BWA', 'Botswana', 72, 'BOT', 'BC', 'BOT', 'BOT', 'BW', 'BC', 35, 'bs', '267', 'Yes'),
  ('BV', 'BVT', 'Bouvet Island', 74, ' ', 'BV', ' ', NULL, ' ', 'BV', 36, 'bv', '47', 'Territory of NO'),
  ('BR', 'BRA', 'Brazil', 76, 'B', 'BR', 'BRA', 'BRA', 'BR', 'BZ', 37, 'bl', '55', 'Yes'),
  ('IO', 'IOT', 'British Indian Ocean Territory', 86, 'BIO', 'IO', ' ', NULL, ' ', ' ', 38, 'bi', '246', 'Territory of GB'),
  ('BN', 'BRN', 'Brunei Darussalam', 96, 'BRU', 'BX', 'BRU', 'BRU', 'BRU', 'BD', 40, 'bx', '673', 'Yes'),
  ('BG', 'BGR', 'Bulgaria', 100, 'BUL', 'BU', 'BUL', 'BUL', 'BG', 'BU', 41, 'bu', '359', 'Yes'),
  ('BF', 'BFA', 'Burkina Faso', 854, 'BFA', 'UV', 'BUR', 'BFA', 'BF', 'HV', 42, 'uv', '226', 'Yes'),
  ('BI', 'BDI', 'Burundi', 108, 'BDI', 'BY', 'BDI', 'BDI', 'RU', 'BI', 43, 'bd', '257', 'Yes'),
  ('KH', 'KHM', 'Cambodia', 116, 'CBG', 'CB', 'CAM', 'CAM', 'K', 'KP', 44, 'cb', '855', 'Yes'),
  ('CM', 'CMR', 'Cameroon', 120, 'CME', 'CM', 'CMR', 'CMR', 'CAM', 'CM', 45, 'cm', '237', 'Yes'),
  ('CA', 'CAN', 'Canada', 124, 'CAN', 'CA', 'CAN', 'CAN', 'CDN', 'CN', 46, 'xxc', '1', 'Yes'),
  ('CV', 'CPV', 'Cape Verde', 132, 'CPV', 'CV', 'CPV', 'CPV', ' ', 'CV', 47, 'cv', '238', 'Yes'),
  ('KY', 'CYM', 'Cayman Islands', 136, 'CYM', 'CJ', 'CAY', 'CAY', ' ', 'GC', 48, 'cj', '1-345', 'Territory of GB'),
  ('CF', 'CAF', 'Central African Republic', 140, 'CAF', 'CT', 'CAF', 'CTA', 'RCA', 'CE', 49, 'cx', '236', 'Yes'),
  ('TD', 'TCD', 'Chad', 148, 'TCD', 'CD', 'CHA', 'CHA', 'TCH', 'CD', 50, 'cd', '235', 'Yes'),
  ('CL', 'CHL', 'Chile', 152, 'CHL', 'CI', 'CHI', 'CHI', 'RCH', 'CH', 51, 'cl', '56', 'Yes'),
  ('CN', 'CHN', 'China', 156, 'CHN', 'CH', 'CHN', 'CHN', ' ', 'CI', 53, 'cc', '86', 'Yes'),
  ('CX', 'CXR', 'Christmas Island', 162, 'CHR', 'KT', ' ', 'CXR', 'AUS', 'KI', 54, 'xa', '61', 'Territory of AU'),
  ('CC', 'CCK', 'Cocos (Keeling) Islands', 166, 'ICO', 'CK', ' ', 'CCK', 'AUS', 'KK', 56, 'xb', '61', 'Territory of AU'),
  ('CO', 'COL', 'Colombia', 170, 'CLM', 'CO', 'COL', 'COL', 'CO', 'CO', 57, 'ck', '57', 'Yes'),
  ('KM', 'COM', 'Comoros', 174, 'COM', 'CN', 'COM', 'COM', ' ', 'IC', 58, 'cq', '269', 'Yes'),
  ('CG', 'COG', 'Congo (Brazzaville)', 178, 'COG', 'CF', 'CGO', 'CGO', 'RCB', 'CG', 59, 'cf', '242', 'Yes'),
  ('CD', 'COD', 'Congo (Kinshasa)', 180, 'COD', 'CG', 'COD', 'COD', 'ZRE', 'ZR', 68, 'cg', '243', 'Yes'),
  ('CK', 'COK', 'Cook Islands', 184, 'CKH', 'CW', 'COK', 'COK', 'NZ', 'KU', 60, 'cw', '682', 'Associated with NZ'),
  ('CR', 'CRI', 'Costa Rica', 188, 'CTR', 'CS', 'CRC', 'CRC', 'CR', 'CS', 61, 'cr', '506', 'Yes'),
  ('CI', 'CIV', 'Côte d''Ivoire', 384, 'CTI', 'IV', 'CIV', 'CIV', 'CI', 'IV', 66, 'iv', '225', 'Yes'),
  ('HR', 'HRV', 'Croatia', 191, 'HRV', 'HR', 'CRO', 'CRO', 'HR', 'RH', 62, 'ci', '385', 'Yes'),
  ('CU', 'CUB', 'Cuba', 192, 'CUB', 'CU', 'CUB', 'CUB', 'C', 'CU', 63, 'cu', '53', 'Yes'),
  ('CW', 'CUW', 'Curaçao', 531, NULL, 'UC', NULL, NULL, NULL, NULL, NULL, 'co', NULL, 'Part of NL'),
  ('CY', 'CYP', 'Cyprus', 196, 'CYP', 'CY', 'CYP', 'CYP', 'CY', 'CY', 64, 'cy', '357', 'Yes'),
  ('CZ', 'CZE', 'Czech Republic', 203, 'CZE', 'EZ', 'CZE', 'CZE', 'CZ', 'CZ', 65, 'xr', '420', 'Yes'),
  ('DK', 'DNK', 'Denmark', 208, 'DNK', 'DA', 'DEN', 'DEN', 'DK', 'DN', 69, 'dk', '45', 'Yes'),
  ('DJ', 'DJI', 'Djibouti', 262, 'DJI', 'DJ', 'DJI', 'DJI', ' ', 'DJ', 70, 'ft', '253', 'Yes'),
  ('DM', 'DMA', 'Dominica', 212, 'DMA', 'DO', 'DMA', 'DMA', 'WD', 'DO', 71, 'dq', '1-767', 'Yes'),
  ('DO', 'DOM', 'Dominican Republic', 214, 'DOM', 'DR', 'DOM', 'DOM', 'DOM', 'DR', 72, 'dr', '1-809; 1-829; 1-849', 'Yes'),
  ('EC', 'ECU', 'Ecuador', 218, 'EQA', 'EC', 'ECU', 'ECU', 'EC', 'EQ', 73, 'ec', '593', 'Yes'),
  ('EG', 'EGY', 'Egypt', 818, 'EGY', 'EG', 'EGY', 'EGY', 'ET', 'EG', 40765, 'ua', '20', 'Yes'),
  ('SV', 'SLV', 'El Salvador', 222, 'SLV', 'ES', 'ESA', 'SLV', 'ES', 'ES', 75, 'es', '503', 'Yes'),
  ('GQ', 'GNQ', 'Equatorial Guinea', 226, 'GNE', 'EK', 'GEQ', 'EQG', ' ', 'GQ', 76, 'eg', '240', 'Yes'),
  ('ER', 'ERI', 'Eritrea', 232, 'ERI', 'ER', 'ERI', 'ERI', ' ', ' ', 77, 'ea', '291', 'Yes'),
  ('EE', 'EST', 'Estonia', 233, 'EST', 'EN', 'EST', 'EST', 'EST', 'EO', 78, 'er', '372', 'Yes'),
  ('ET', 'ETH', 'Ethiopia', 231, 'ETH', 'ET', 'ETH', 'ETH', 'ETH', 'ET', 79, 'et', '251', 'Yes'),
  ('FK', 'FLK', 'Falkland Islands', 238, 'FLK', 'FK', 'FLK', 'FLK', ' ', 'FK', 81, 'fk', '500', 'Territory of GB'),
  ('FO', 'FRO', 'Faroe Islands', 234, 'FRO', 'FO', 'FAR', 'FRO', 'FO', 'FA', 82, 'fa', '298', 'Part of DK'),
  ('FJ', 'FJI', 'Fiji', 242, 'FJI', 'FJ', 'FIJ', 'FIJ', 'FJI', 'FJ', 83, 'fj', '679', 'Yes'),
  ('FI', 'FIN', 'Finland', 246, 'FIN', 'FI', 'FIN', 'FIN', 'FIN', 'FI', 84, 'fi', '358', 'Yes'),
  ('FR', 'FRA', 'France', 250, 'F', 'FR', 'FRA', 'FRA', 'F', 'FR', 85, 'fr', '33', 'Yes'),
  ('GF', 'GUF', 'French Guiana', 254, 'GUF', 'FG', 'FGU', 'GUF', 'F', 'FG', 86, 'fg', '594', 'Part of FR'),
  ('PF', 'PYF', 'French Polynesia', 258, 'OCE', 'FP', 'FPO', 'TAH2', 'F', 'PF', 87, 'fp', '689', 'Territory of FR'),
  ('TF', 'ATF', 'French Southern Lands', 260, ' ', 'FS', ' ', NULL, 'F', ' ', 88, 'fs', '262', 'Territory of FR'),
  ('GA', 'GAB', 'Gabon', 266, 'GAB', 'GB', 'GAB', 'GAB', 'G', 'GO', 89, 'go', '241', 'Yes'),
  ('GM', 'GMB', 'Gambia', 270, 'GMB', 'GA', 'GAM', 'GAM', 'WAG', 'GB', 90, 'gm', '220', 'Yes'),
  ('GE', 'GEO', 'Georgia', 268, 'GEO', 'GG', 'GEO', 'GEO', 'GE', 'GG', 92, 'gs', '995', 'Yes'),
  ('DE', 'DEU', 'Germany', 276, 'D', 'GM', 'GER', 'GER', 'D', 'DL', 93, 'gw', '49', 'Yes'),
  ('GH', 'GHA', 'Ghana', 288, 'GHA', 'GH', 'GHA', 'GHA', 'GH', 'GH', 94, 'gh', '233', 'Yes'),
  ('GI', 'GIB', 'Gibraltar', 292, 'GIB', 'GI', 'GIB', 'GBZ', 'GBZ', 'GI', 95, 'gi', '350', 'Territory of GB'),
  ('GR', 'GRC', 'Greece', 300, 'GRC', 'GR', 'GRE', 'GRE', 'GR', 'GR', 97, 'gr', '30', 'Yes'),
  ('GL', 'GRL', 'Greenland', 304, 'GRL', 'GL', 'GRL', 'GRL', 'DK', 'GL', 98, 'gl', '299', 'Part of DK'),
  ('GD', 'GRD', 'Grenada', 308, 'GRD', 'GJ', 'GRN', 'GRN', 'WG', 'GD', 99, 'gd', '1-473', 'Yes'),
  ('GP', 'GLP', 'Guadeloupe', 312, 'GDL', 'GP', 'GUD', 'GLP', 'F', 'MF', 100, 'gp', '590', 'Part of FR'),
  ('GU', 'GUM', 'Guam', 316, 'GUM', 'GQ', 'GUM', 'GUM', 'USA', 'GM', 101, 'gu', '1-671', 'Territory of US'),
  ('GT', 'GTM', 'Guatemala', 320, 'GTM', 'GT', 'GUA', 'GUA', 'GCA', 'GU', 103, 'gt', '502', 'Yes'),
  ('GG', 'GGY', 'Guernsey', 831, ' ', 'GK', ' ', 'GBG', 'GBG', ' ', 104, 'uik', '44', 'Crown dependency of GB'),
  ('GN', 'GIN', 'Guinea', 324, 'GUI', 'GV', 'GUI', 'GUI', 'RG', 'GN', 106, 'gv', '224', 'Yes'),
  ('GW', 'GNB', 'Guinea-Bissau', 624, 'GNB', 'PU', 'GBS', 'GNB', ' ', 'GW', 105, 'pg', '245', 'Yes'),
  ('GY', 'GUY', 'Guyana', 328, 'GUY', 'GY', 'GUY', 'GUY', 'GUY', 'GY', 107, 'gy', '592', 'Yes'),
  ('HT', 'HTI', 'Haiti', 332, 'HTI', 'HA', 'HAI', 'HAI', 'RH', 'HA', 108, 'ht', '509', 'Yes'),
  ('HM', 'HMD', 'Heard and McDonald Islands', 334, ' ', 'HM', ' ', NULL, 'AUS', ' ', 109, 'hm', '672', 'Territory of AU'),
  ('HN', 'HND', 'Honduras', 340, 'HND', 'HO', 'HON', 'HON', ' ', 'HO', 111, 'ho', '504', 'Yes'),
  ('HK', 'HKG', 'Hong Kong', 344, 'HKG', 'HK', 'HKG', 'HKG', 'HK', 'HK', 33364, ' ', '852', 'Part of CN'),
  ('HU', 'HUN', 'Hungary', 348, 'HNG', 'HU', 'HUN', 'HUN', 'H', 'HU', 113, 'hu', '36', 'Yes'),
  ('IS', 'ISL', 'Iceland', 352, 'ISL', 'IC', 'ISL', 'ISL', 'IS', 'IL', 114, 'ic', '354', 'Yes'),
  ('IN', 'IND', 'India', 356, 'IND', 'IN', 'IND', 'IND', 'IND', 'IN', 115, 'ii', '91', 'Yes'),
  ('ID', 'IDN', 'Indonesia', 360, 'INS', 'ID', 'INA', 'IDN', 'RI', 'ID', 116, 'io', '62', 'Yes'),
  ('IR', 'IRN', 'Iran', 364, 'IRN', 'IR', 'IRI', 'IRN', 'IR', 'IR', 117, 'ir', '98', 'Yes'),
  ('IQ', 'IRQ', 'Iraq', 368, 'IRQ', 'IZ', 'IRQ', 'IRQ', 'IRQ', 'IQ', 118, 'iq', '964', 'Yes'),
  ('IE', 'IRL', 'Ireland', 372, 'IRL', 'EI', 'IRL', 'IRL', 'IRL', 'IE', 119, 'ie', '353', 'Yes'),
  ('IM', 'IMN', 'Isle of Man', 833, ' ', 'IM', ' ', 'GBM', 'GBM', ' ', 120, 'uik', '44', 'Crown dependency of GB'),
  ('IL', 'ISR', 'Israel', 376, 'ISR', 'IS', 'ISR', 'ISR', 'IL', 'IS', 121, 'is', '972', 'Yes'),
  ('IT', 'ITA', 'Italy', 380, 'I', 'IT', 'ITA', 'ITA', 'I', 'IY', 122, 'it', '39', 'Yes'),
  ('JM', 'JAM', 'Jamaica', 388, 'JMC', 'JM', 'JAM', 'JAM', 'JA', 'JM', 123, 'jm', '1-876', 'Yes'),
  ('JP', 'JPN', 'Japan', 392, 'J', 'JA', 'JPN', 'JPN', 'J', 'JP', 126, 'ja', '81', 'Yes'),
  ('JE', 'JEY', 'Jersey', 832, ' ', 'JE', ' ', 'GBJ', 'GBJ', ' ', 128, 'uik', '44', 'Crown dependency of GB'),
  ('JO', 'JOR', 'Jordan', 400, 'JOR', 'JO', 'JOR', 'JOR', 'HKJ', 'JD', 130, 'jo', '962', 'Yes'),
  ('KZ', 'KAZ', 'Kazakhstan', 398, 'KAZ', 'KZ', 'KAZ', 'KAZ', 'KZ', 'KZ', 132, 'kz', '7', 'Yes'),
  ('KE', 'KEN', 'Kenya', 404, 'KEN', 'KE', 'KEN', 'KEN', 'EAK', 'KN', 133, 'ke', '254', 'Yes'),
  ('KI', 'KIR', 'Kiribati', 296, 'KIR', 'KR', 'KIR', 'KIR', ' ', 'KB', 135, 'gb', '686', 'Yes'),
  ('KP', 'PRK', 'Korea, North', 408, 'KRE', 'KN', 'PRK', 'PRK', ' ', 'KR', 67, 'kn', '850', 'Yes'),
  ('KR', 'KOR', 'Korea, South', 410, 'KOR', 'KS', 'KOR', 'KOR', 'ROK', 'KO', 202, 'ko', '82', 'Yes'),
  ('KW', 'KWT', 'Kuwait', 414, 'KWT', 'KU', 'KUW', 'KUW', 'KWT', 'KW', 137, 'ku', '965', 'Yes'),
  ('KG', 'KGZ', 'Kyrgyzstan', 417, 'KGZ', 'KG', 'KGZ', 'KGZ', 'KS', 'KG', 138, 'kg', '996', 'Yes'),
  ('LA', 'LAO', 'Laos', 418, 'LAO', 'LA', 'LAO', 'LAO', 'LAO', 'LA', 139, 'ls', '856', 'Yes'),
  ('LV', 'LVA', 'Latvia', 428, 'LVA', 'LG', 'LAT', 'LVA', 'LV', 'LV', 140, 'lv', '371', 'Yes'),
  ('LB', 'LBN', 'Lebanon', 422, 'LBN', 'LE', 'LIB', 'LIB', 'RL', 'LB', 141, 'le', '961', 'Yes'),
  ('LS', 'LSO', 'Lesotho', 426, 'LSO', 'LT', 'LES', 'LES', 'LS', 'LS', 142, 'lo', '266', 'Yes'),
  ('LR', 'LBR', 'Liberia', 430, 'LBR', 'LI', 'LBR', 'LBR', 'LB', 'LI', 144, 'lb', '231', 'Yes'),
  ('LY', 'LBY', 'Libya', 434, 'LBY', 'LY', 'LBA', 'LBY', 'LAR', 'LY', 145, 'ly', '218', 'Yes'),
  ('LI', 'LIE', 'Liechtenstein', 438, 'LIE', 'LS', 'LIE', 'LIE', 'FL', ' ', 146, 'lh', '423', 'Yes'),
  ('LT', 'LTU', 'Lithuania', 440, 'LTU', 'LH', 'LTU', 'LTU', 'LT', 'LT', 147, 'li', '370', 'Yes'),
  ('LU', 'LUX', 'Luxembourg', 442, 'LUX', 'LU', 'LUX', 'LUX', 'L', 'BX', 148, 'lu', '352', 'Yes'),
  ('MO', 'MAC', 'Macau', 446, 'MAC', 'MC', 'MAC', 'MAC', ' ', 'MU', 149, ' ', '853', 'Part of CN'),
  ('MK', 'MKD', 'Macedonia', 807, 'MKD', 'MK', 'MKD', 'MKD', 'MK', 'MJ', 241, 'xn', '389', 'Yes'),
  ('MG', 'MDG', 'Madagascar', 450, 'MDG', 'MA', 'MAD', 'MAD', 'RM', 'MG', 150, 'mg', '261', 'Yes'),
  ('MW', 'MWI', 'Malawi', 454, 'MWI', 'MI', 'MAW', 'MWI', 'MW', 'MW', 152, 'mw', '265', 'Yes'),
  ('MY', 'MYS', 'Malaysia', 458, 'MLA', 'MY', 'MAS', 'MAS', 'MAL', 'MS', 153, 'my', '60', 'Yes'),
  ('MV', 'MDV', 'Maldives', 462, 'MLD', 'MV', 'MDV', 'MDV', ' ', 'MV', 154, 'xc', '960', 'Yes'),
  ('ML', 'MLI', 'Mali', 466, 'MLI', 'ML', 'MLI', 'MLI', 'RMM', 'MI', 155, 'ml', '223', 'Yes'),
  ('MT', 'MLT', 'Malta', 470, 'MLT', 'MT', 'MLT', 'MLT', 'M', 'ML', 156, 'mm', '356', 'Yes'),
  ('MH', 'MHL', 'Marshall Islands', 584, 'MHL', 'RM', 'MSH', 'MHL', ' ', 'MH', 157, 'xe', '692', 'Yes'),
  ('MQ', 'MTQ', 'Martinique', 474, 'MRT', 'MB', 'MRT', 'MTQ', 'F', 'MR', 158, 'mq', '596', 'Part of FR'),
  ('MR', 'MRT', 'Mauritania', 478, 'MTN', 'MR', 'MTN', 'MTN', 'RIM', 'MT', 159, 'mu', '222', 'Yes'),
  ('MU', 'MUS', 'Mauritius', 480, 'MAU', 'MP', 'MRI', 'MRI', 'MS', 'MA', 160, 'mf', '230', 'Yes'),
  ('YT', 'MYT', 'Mayotte', 175, 'MYT', 'MF', 'MAY', 'MYT', ' ', ' ', 161, 'ot', '262', 'Part of FR'),
  ('MX', 'MEX', 'Mexico', 484, 'MEX', 'MX', 'MEX', 'MEX', 'MEX', 'MX', 162, 'mx', '52', 'Yes'),
  ('FM', 'FSM', 'Micronesia', 583, 'FSM', 'FM', 'FSM', 'FSM', ' ', ' ', 163, 'fm', '691', 'Yes'),
  ('MD', 'MDA', 'Moldova', 498, 'MDA', 'MD', 'MDA', 'MDA', 'MD', 'RM', 165, 'mv', '373', 'Yes'),
  ('MC', 'MCO', 'Monaco', 492, 'MCO', 'MN', 'MON', 'MON', 'MC', ' ', 166, 'mc', '377', 'Yes'),
  ('MN', 'MNG', 'Mongolia', 496, 'MNG', 'MG', 'MGL', 'MNG', 'MGL', 'MO', 167, 'mp', '976', 'Yes'),
  ('ME', 'MNE', 'Montenegro', 499, 'MNE', 'MJ', 'MGO', 'MNE', '(See Serbia)', NULL, 2647, 'mo', '382', 'Yes'),
  ('MS', 'MSR', 'Montserrat', 500, 'MSR', 'MH', 'MNT', 'MSR', ' ', ' ', 168, 'mj', '1-664', 'Territory of GB'),
  ('MA', 'MAR', 'Morocco', 504, 'MRC', 'MO', 'MAR', 'MAR', 'MA', 'MC', 169, 'mr', '212', 'Yes'),
  ('MZ', 'MOZ', 'Mozambique', 508, 'MOZ', 'MZ', 'MOZ', 'MOZ', 'MOC', 'MZ', 170, 'mz', '258', 'Yes'),
  ('MM', 'MMR', 'Myanmar', 104, 'MYA', 'BM', 'MYA', 'MYA', 'BUR', 'BM', 171, 'br', '95', 'Yes'),
  ('NA', 'NAM', 'Namibia', 516, 'NMB', 'WA', 'NAM', 'NAM', 'NAM', 'NM', 172, 'sx', '264', 'Yes'),
  ('NR', 'NRU', 'Nauru', 520, 'NRU', 'NR', 'NRU', 'NRU', 'NAU', 'NW', 173, 'nu', '674', 'Yes'),
  ('NP', 'NPL', 'Nepal', 524, 'NPL', 'NP', 'NEP', 'NEP', 'NEP', 'NP', 175, 'np', '977', 'Yes'),
  ('NL', 'NLD', 'Netherlands', 528, 'HOL', 'NL', 'NED', 'NED', 'NL', 'NL', 177, 'ne', '31', 'Yes'),
  ('NC', 'NCL', 'New Caledonia', 540, 'NCL', 'NC', 'NCD', 'NCL', 'F', 'NC', 178, 'nl', '687', 'Territory of FR'),
  ('NZ', 'NZL', 'New Zealand', 554, 'NZL', 'NZ', 'NZL', 'NZL', 'NZ', 'NZ', 179, 'nz', '64', 'Yes'),
  ('NI', 'NIC', 'Nicaragua', 558, 'NCG', 'NU', 'NCA', 'NCA', 'NIC', 'NK', 180, 'nq', '505', 'Yes'),
  ('NE', 'NER', 'Niger', 562, 'NGR', 'NG', 'NIG', 'NIG', 'RN', 'NR', 181, 'ng', '227', 'Yes'),
  ('NG', 'NGA', 'Nigeria', 566, 'NIG', 'NI', 'NGR', 'NGA', 'NGR', 'NI', 182, 'nr', '234', 'Yes'),
  ('NU', 'NIU', 'Niue', 570, 'NIU', 'NE', 'NIU', 'NIU', 'NZ', ' ', 183, 'xh', '683', 'Associated with NZ'),
  ('NF', 'NFK', 'Norfolk Island', 574, 'NFK', 'NF', 'NFI', 'NFK', 'AUS', 'NF', 184, 'nx', '672', 'Territory of AU'),
  ('MP', 'MNP', 'Northern Mariana Islands', 580, 'MRA', 'CQ', 'NMA', 'NMI', 'USA', 'MY', 185, 'nw', '1-670', 'Commonwealth of US'),
  ('NO', 'NOR', 'Norway', 578, 'NOR', 'NO', 'NOR', 'NOR', 'N', 'NO', 186, 'no', '47', 'Yes'),
  ('OM', 'OMN', 'Oman', 512, 'OMA', 'MU', 'OMA', 'OMA', ' ', 'OM', 187, 'mk', '968', 'Yes'),
  ('PK', 'PAK', 'Pakistan', 586, 'PAK', 'PK', 'PAK', 'PAK', 'PK', 'PK', 188, 'pk', '92', 'Yes'),
  ('PW', 'PLW', 'Palau', 585, 'PLW', 'PS', 'PLW', 'PLW', ' ', ' ', 189, 'pw', '680', 'Yes'),
  ('PS', 'PSE', 'Palestine', 275, ' ', 'GZ; WE', 'PLE', 'PLE', ' ', ' ', NULL, 'gz;wj', '970', 'In contention'),
  ('PA', 'PAN', 'Panama', 591, 'PNR', 'PM', 'PAN', 'PAN', 'PA', 'PM', 191, 'pn', '507', 'Yes'),
  ('PG', 'PNG', 'Papua New Guinea', 598, 'PNG', 'PP', 'PNG', 'PNG', 'PNG', 'NG', 192, 'pp', '675', 'Yes'),
  ('PY', 'PRY', 'Paraguay', 600, 'PRG', 'PA', 'PAR', 'PAR', 'PY', 'PY', 194, 'py', '595', 'Yes'),
  ('PE', 'PER', 'Peru', 604, 'PRU', 'PE', 'PER', 'PER', 'PE', 'PR', 195, 'pe', '51', 'Yes'),
  ('PH', 'PHL', 'Philippines', 608, 'PHL', 'RP', 'PHI', 'PHI', 'RP', 'PH', 196, 'ph', '63', 'Yes'),
  ('PN', 'PCN', 'Pitcairn', 612, 'PTC', 'PC', ' ', 'PCN', ' ', 'PT', 197, 'pc', '870', 'Territory of GB'),
  ('PL', 'POL', 'Poland', 616, 'POL', 'PL', 'POL', 'POL', 'PL', 'PL', 198, 'pl', '48', 'Yes'),
  ('PT', 'PRT', 'Portugal', 620, 'POR', 'PO', 'POR', 'POR', 'P', 'PO', 199, 'po', '351', 'Yes'),
  ('PR', 'PRI', 'Puerto Rico', 630, 'PTR', 'RQ', 'PUR', 'PUR', 'USA', 'PU', 200, 'pr', '1', 'Commonwealth of US'),
  ('QA', 'QAT', 'Qatar', 634, 'QAT', 'QA', 'QAT', 'QAT', 'Q', 'QT', 201, 'qa', '974', 'Yes'),
  ('RE', 'REU', 'Reunion', 638, 'REU', 'RE', 'REU', 'REU', 'F', 'RE', 206, 're', '262', 'Part of FR'),
  ('RO', 'ROU', 'Romania', 642, 'ROU', 'RO', 'ROU', 'ROU', 'RO', 'RO', 203, 'rm', '40', 'Yes'),
  ('RU', 'RUS', 'Russian Federation', 643, 'RUS', 'RS', 'RUS', 'RUS', 'RUS', 'RS', 204, 'ru', '7', 'Yes'),
  ('RW', 'RWA', 'Rwanda', 646, 'RRW', 'RW', 'RWA', 'RWA', 'RWA', 'RW', 205, 'rw', '250', 'Yes'),
  ('BL', 'BLM', 'Saint Barthélemy', 652, ' ', 'TB', ' ', ' ', ' ', ' ', NULL, 'sc', '590', 'Part of FR'),
  ('SH', 'SHN', 'Saint Helena', 654, 'SHN', 'SH', 'HEL', 'SHN', ' ', 'HE', 207, 'xj', '290', 'Territory of GB'),
  ('KN', 'KNA', 'Saint Kitts and Nevis', 659, 'KNA', 'SC', 'SKN', 'SKN', ' ', 'AT', 208, 'xd', '1-869', 'Yes'),
  ('LC', 'LCA', 'Saint Lucia', 662, 'LCA', 'ST', 'LCA', 'LCA', 'WL', 'LC', 209, 'xk', '1-758', 'Yes'),
  ('MF', 'MAF', 'Saint Martin (French part)', 663, ' ', 'RN', ' ', ' ', ' ', ' ', NULL, 'st', '590', 'Part of FR'),
  ('PM', 'SPM', 'Saint Pierre and Miquelon', 666, 'SPM', 'SB', 'SPM', 'SPM', 'F', 'FP', 210, 'xl', '508', 'Part of FR'),
  ('VC', 'VCT', 'Saint Vincent and the Grenadines', 670, 'VCT', 'VC', 'VIN', 'VIN', 'WV', 'VG', 211, 'xm', '1-784', 'Yes'),
  ('WS', 'WSM', 'Samoa', 882, 'SMO', 'WS', 'SAM', 'SAM', 'WS', 'ZM', 212, 'ws', '685', 'Yes'),
  ('SM', 'SMR', 'San Marino', 674, 'SMR', 'SM', 'SMR', 'SMR', 'RSM', ' ', 213, 'sm', '378', 'Yes'),
  ('ST', 'STP', 'Sao Tome and Principe', 678, 'STP', 'TP', 'STP', 'STP', ' ', 'TP', 214, 'sf', '239', 'Yes'),
  ('SA', 'SAU', 'Saudi Arabia', 682, 'ARS', 'SA', 'KSA', 'KSA', 'SA', 'SD', 215, 'su', '966', 'Yes'),
  ('SN', 'SEN', 'Senegal', 686, 'SEN', 'SG', 'SEN', 'SEN', 'SN', 'SG', 217, 'sg', '221', 'Yes'),
  ('RS', 'SRB', 'Serbia', 688, 'SRB', 'RI;KV', 'SRB', 'SRB', 'SCG', 'YG', 2648, 'rb', '381', 'Yes'),
  ('SC', 'SYC', 'Seychelles', 690, 'SEY', 'SE', 'SEY', 'SEY', 'SY', 'SC', 220, 'se', '248', 'Yes'),
  ('SL', 'SLE', 'Sierra Leone', 694, 'SRL', 'SL', 'SLE', 'SLE', 'WAL', 'SL', 221, 'sl', '232', 'Yes'),
  ('SG', 'SGP', 'Singapore', 702, 'SNG', 'SN', 'SIN', 'SIN', 'SGP', 'SR', 222, 'si', '65', 'Yes'),
  ('SX', 'SXM', 'Sint Maarten', 534, NULL, 'NN', NULL, NULL, NULL, NULL, NULL, 'sn', NULL, 'Part of NL'),
  ('SK', 'SVK', 'Slovakia', 703, 'SVK', 'LO', 'SVK', 'SVK', 'SK', 'SQ', 223, 'xo', '421', 'Yes'),
  ('SI', 'SVN', 'Slovenia', 705, 'SVN', 'SI', 'SLO', 'SVN', 'SLO', 'LJ', 224, 'xv', '386', 'Yes'),
  ('SB', 'SLB', 'Solomon Islands', 90, 'SLM', 'BP', 'SOL', 'SOL', ' ', 'SO', 225, 'bp', '677', 'Yes'),
  ('SO', 'SOM', 'Somalia', 706, 'SOM', 'SO', 'SOM', 'SOM', 'SO', 'SI', 226, 'so', '252', 'Yes'),
  ('ZA', 'ZAF', 'South Africa', 710, 'AFS', 'SF', 'RSA', 'RSA', 'ZA', 'ZA', 227, 'sa', '27', 'Yes'),
  ('GS', 'SGS', 'South Georgia and South Sandwich Islands', 239, ' ', 'SX', ' ', NULL, ' ', ' ', 228, 'xs', '500', 'Territory of GB'),
  ('SS', 'SSD', 'South Sudan', 728, 'SSD', 'OD', NULL, NULL, NULL, NULL, NULL, 'sd', '211', 'Yes'),
  ('ES', 'ESP', 'Spain', 724, 'E', 'SP', 'ESP', 'ESP', 'E', 'SP', 229, 'sp', '34', 'Yes'),
  ('LK', 'LKA', 'Sri Lanka', 144, 'CLN', 'CE', 'SRI', 'SRI', 'CL', 'SB', 231, 'ce', '94', 'Yes'),
  ('SD', 'SDN', 'Sudan', 729, 'SDN', 'SU', 'SUD', 'SUD', 'SUD', 'SU', 40764, 'sj', '249', 'Yes'),
  ('SR', 'SUR', 'Suriname', 740, 'SUR', 'NS', 'SUR', 'SUR', 'SME', 'SM', 233, 'sr', '597', 'Yes'),
  ('SJ', 'SJM', 'Svalbard and Jan Mayen Islands', 744, 'NOR', 'SV;JN', NULL, NULL, NULL, 'SZ', 234, ' ', '47', 'Territory of NO'),
  ('SZ', 'SWZ', 'Swaziland', 748, 'SWZ', 'WZ', 'SWZ', 'SWZ', 'SD', 'SV', 235, 'sq', '268', 'Yes'),
  ('SE', 'SWE', 'Sweden', 752, 'S', 'SW', 'SWE', 'SWE', 'S', 'SN', 236, 'sw', '46', 'Yes'),
  ('CH', 'CHE', 'Switzerland', 756, 'SUI', 'SZ', 'SUI', 'SUI', 'CH', 'SW', 237, 'sz', '41', 'Yes'),
  ('SY', 'SYR', 'Syria', 760, 'SYR', 'SY', 'SYR', 'SYR', 'SYR', 'SY', 238, 'sy', '963', 'Yes'),
  ('TW', 'TWN', 'Taiwan', 158, ' ', 'TW', 'TPE', 'TPE', 'RC', ' ', 925, 'ch', '886', 'Yes'),
  ('TJ', 'TJK', 'Tajikistan', 762, 'TJK', 'TI', 'TJK', 'TJK', 'TJ', 'TA', 239, 'ta', '992', 'Yes'),
  ('TZ', 'TZA', 'Tanzania', 834, 'TZA', 'TZ', 'TAN', 'TAN', 'EAT', 'TN', 257, 'tz', '255', 'Yes'),
  ('TH', 'THA', 'Thailand', 764, 'THA', 'TH', 'THA', 'THA', 'T', 'TH', 240, 'th', '66', 'Yes'),
  ('TL', 'TLS', 'Timor-Leste', 626, 'TLS', 'TT', 'TLS', 'TLS', ' ', 'TM', 242, 'em', '670', 'Yes'),
  ('TG', 'TGO', 'Togo', 768, 'TGO', 'TO', 'TOG', 'TOG', 'TG', 'TG', 243, 'tg', '228', 'Yes'),
  ('TK', 'TKL', 'Tokelau', 772, 'TKL', 'TL', ' ', 'TKL', 'NZ', 'TK', 244, 'tl', '690', 'Territory of NZ'),
  ('TO', 'TON', 'Tonga', 776, 'TON', 'TN', 'TGA', 'TGA', ' ', 'TO', 245, 'to', '676', 'Yes'),
  ('TT', 'TTO', 'Trinidad and Tobago', 780, 'TRD', 'TD', 'TRI', 'TRI', 'TT', 'TD', 246, 'tr', '1-868', 'Yes'),
  ('TN', 'TUN', 'Tunisia', 788, 'TUN', 'TS', 'TUN', 'TUN', 'TN', 'TS', 248, 'ti', '216', 'Yes'),
  ('TR', 'TUR', 'Turkey', 792, 'TUR', 'TU', 'TUR', 'TUR', 'TR', 'TU', 249, 'tu', '90', 'Yes'),
  ('TM', 'TKM', 'Turkmenistan', 795, 'TKM', 'TX', 'TKM', 'TKM', 'TM', 'TR', 250, 'tk', '993', 'Yes'),
  ('TC', 'TCA', 'Turks and Caicos Islands', 796, 'TCA', 'TK', 'TKS', 'TCA', ' ', 'TI', 251, 'tc', '1-649', 'Territory of GB'),
  ('TV', 'TUV', 'Tuvalu', 798, 'TUV', 'TV', 'TUV', 'TUV', ' ', 'TV', 252, 'tv', '688', 'Yes'),
  ('UG', 'UGA', 'Uganda', 800, 'UGA', 'UG', 'UGA', 'UGA', 'EAU', 'UG', 253, 'ug', '256', 'Yes'),
  ('UA', 'UKR', 'Ukraine', 804, 'UKR', 'UP', 'UKR', 'UKR', 'UA', 'UR', 254, 'un', '380', 'Yes'),
  ('AE', 'ARE', 'United Arab Emirates', 784, 'UAE', 'AE', 'UAE', 'UAE', ' ', 'ER', 255, 'ts', '971', 'Yes'),
  ('GB', 'GBR', 'United Kingdom', 826, 'G', 'UK', 'GBR', '1', 'GB', 'UK', 256, 'xxk', '44', 'Yes'),
  ('UM', 'UMI', 'United States Minor Outlying Islands', 581, ' ', NULL, ' ', NULL, 'USA', ' ', NULL, NULL, ' ', 'Territories of US'),
  ('US', 'USA', 'United States of America', 840, 'USA', 'US', 'USA', 'USA', 'USA', 'US', 259, 'xxu', '1', 'Yes'),
  ('UY', 'URY', 'Uruguay', 858, 'URG', 'UY', 'URU', 'URU', 'ROU', 'UY', 260, 'uy', '598', 'Yes'),
  ('UZ', 'UZB', 'Uzbekistan', 860, 'UZB', 'UZ', 'UZB', 'UZB', 'UZ', 'UZ', 261, 'uz', '998', 'Yes'),
  ('VU', 'VUT', 'Vanuatu', 548, 'VUT', 'NH', 'VAN', 'VAN', ' ', 'NV', 262, 'nn', '678', 'Yes'),
  ('VA', 'VAT', 'Vatican City', 336, 'CVA', 'VT', ' ', 'VAT', 'V', ' ', 110, 'vc', '39-06', 'Yes'),
  ('VE', 'VEN', 'Venezuela', 862, 'VEN', 'VE', 'VEN', 'VEN', 'YV', 'VN', 263, 've', '58', 'Yes'),
  ('VN', 'VNM', 'Vietnam', 704, 'VTN', 'VM', 'VIE', 'VIE', 'VN', 'VS', 264, 'vm', '84', 'Yes'),
  ('VG', 'VGB', 'Virgin Islands, British', 92, 'VRG', 'VI', 'IVB', 'VGB', 'BVI', 'VI', 39, 'vb', '1-284', 'Territory of GB'),
  ('VI', 'VIR', 'Virgin Islands, U.S.', 850, 'VIR', 'VQ', 'ISV', 'VIR', 'USA', 'VI', 258, 'vi', '1-340', 'Territory of US'),
  ('WF', 'WLF', 'Wallis and Futuna Islands', 876, 'WAL', 'WF', 'WAF', 'WLF', 'F', 'FW', 266, 'wf', '681', 'Territory of FR'),
  ('EH', 'ESH', 'Western Sahara', 732, 'AOE', 'WI', ' ', 'SAH', ' ', ' ', 268, 'ss', '212', 'In contention'),
  ('YE', 'YEM', 'Yemen', 887, 'YEM', 'YM', 'YEM', 'YEM', 'YAR', 'YE', 269, 'ye', '967', 'Yes'),
  ('ZM', 'ZMB', 'Zambia', 894, 'ZMB', 'ZA', 'ZAM', 'ZAM', 'Z', 'ZB', 270, 'za', '260', 'Yes'),
  ('ZW', 'ZWE', 'Zimbabwe', 716, 'ZWE', 'ZI', 'ZIM', 'ZIM', 'ZW', 'ZW', 271, 'rh', '263', 'Yes')
ON CONFLICT (code) DO NOTHING;

INSERT INTO contract_status (code, description) VALUES
  ('CXL', NULL),
  ('ASD', 'Awaiting start date'),
  ('COM', 'Completed'),
  ('CUR', 'Current '),
  ('DCL', 'Declined'),
  ('SUS', 'Suspended'),
  ('TER', 'Terminated'),
  ('TRN', 'Transferred'),
  ('WTH', 'Withdrawn')
ON CONFLICT (code) DO NOTHING;

INSERT INTO role_type(code, name, description) VALUES
  ('AC', 'Added collaborator', 'For collaborators added during the course of the contract (not part of original proposal)'),
  ('CC', 'Cost Chair', NULL),
  ('CO', 'Collaborator', 'Collaborator which is part of original application'),
  ('CR', 'Coordinator', NULL),
  ('DE', 'Delegate', NULL),
  ('NP', 'New Zealand PI', 'For New Zealand PI, if contract PI is an internation person'),
  ('PD', 'Postdoc', NULL),
  ('PG', 'Postgraduate Student', NULL),
  ('PI', 'Principal Investigator', NULL),
  ('SP', 'Sponsor', NULL),
  ('SU', 'Supervisor', NULL),
  ('WP', 'Workshop Participant', NULL),
  ('AI', 'Associate investigator', NULL),
  ('MT', 'Mentor', NULL),
  ('OT', 'Other', NULL),
  ('RA', 'Research assistant', NULL),
  ('SC', 'Subcontractor', NULL)
ON CONFLICT (code) DO NOTHING;

INSERT INTO vision_matauranga (code, framework, description) VALUES
  ('ECS', 'Indigenous Innovation', 'Contributing to Economic Growth through Distinctive R&D.  New Zealand needs its businesses and for-profit enterprises to perform at an optimum level and contribute to economic growth. This theme concerns the development of distinctive products, processes, systems and services from Māori knowledge, resources and people. Of particular interest are products that may be distinctive in the international marketplace.'),
  ('ENS', 'Taiao', 'Achieving Environmental Sustainability through Iwi and Hapū relationships with land and sea.  Like all communities, Māori communities aspire to live in sustainable communities dwelling in healthy environments. Much general environmental research is relevant to Māori. Distinctive environmental research arising in Māori communities relates to the expression of iwi and hapū knowledge, culture and experience – including Kaitiakitanga - in New Zealand land and seascapes.'),
  ('HSW', 'Hauora/Oranga', 'Improving Māori Health and Social Well-being.  Distinctive challenges to Māori health and social well-being continue to arise within Māori communities disadvantaging them in relation to the general population. Research is needed to meet these ongoing needs.'),
  ('INK', 'Mātauranga', 'Exploring Indigenous Knowledge and RS&T.  This exploratory theme aims to develop a body of knowledge, as a contribution to RS&T, at the interface between indigenous knowledge including mātauranga Māori – and research, science and technology.'),
  ('NA', 'Not Applicable', NULL),
  ('000', 'Did Not Answer', NULL)
ON CONFLICT (code) DO NOTHING;

INSERT INTO category (code, description) VALUES
  ('M&R', 'Manufacturing and Resources'),
  ('BIO', 'Biological Industries'),
  ('E&S', 'Environment and Society'),
  ('HEA', 'Health'),
  ('OTH', 'Other')
ON CONFLICT (code) DO NOTHING;
EOF

psql <<EOF
WITH pit(code, description, definition) AS (VALUES
  ('05', 'ResearcherID', 'ResearcherID individual identifier'),
  ('99', 'Other Identifier', 'An identifier not otherwise identified'),
  ('04', 'Scopus Author ID', 'SCOPUS individual identifier'),
  ('06', 'Teacher Registration Number', 'Teaching Council New Zealand / Matatū Aotearoa registration number'),
  ('02', 'ORCID iD', 'Open Researcher and Contributor ID'),
  (NULL, 'Loop profile', NULL),
  (NULL, 'Web of Science', NULL),
  (NULL, 'Google Scholar', NULL),
  (NULL, 'none of these', NULL),
  (NULL, 'Scopus ID', NULL),
  (NULL, 'Not Applicable', NULL))
INSERT INTO person_identifier_type (code, description, definition)
SELECT pit.code, pit.description, pit.definition
FROM pit LEFT JOIN person_identifier_type AS d
  ON (pit.code = d.code OR (pit.code IS NULL AND d.code IS NULL))
    AND pit.description = d.description
WHERE d.id IS NULL
ON CONFLICT (code, description) DO NOTHING;

INSERT INTO career_stage (code, description, definition) VALUES
  ('R1', 'First Stage Researcher', 'A First Stage Researcher conducts research under supervision. This may include PhD and research masters students'),
  ('R2', 'Emerging Researcher', 'An Emerging Researcher has made a contribution through original research by developing a substantial body of work, innovation or application which may merit national or internationally refereed publications, patents, and papers at conferences and congresses'),
  ('R3', 'Established Researcher', 'An Established Researcher identifies research problems and opportunities within their area of expertise, conducts research independently which advances a research agenda, can form research consortia, and secure research funding/budgets from funding agencies or industry, publishes papers as lead author, acts as a mentor for other researchers'),
  ('R4', 'Leading Researcher', 'A Leading Researcher has an international reputation based on research excellence in their field and a proven record of securing significant research funding.  This researcher is a professional development role model for others. They focus on long term team planning and career paths for researchers, securing funding for team positions'),
  ('R9', 'Not Applicable', 'Non-Researchers')
ON CONFLICT (code) DO NOTHING;
EOF
