#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/common.sh"

psql <<EOF
/*
    application_contact_email
    contact
    contact_phone
    contract_contact_email
    created_at
    email
    identifier
    identifier_type_id
    notify_ro_on_application_submission
    replaced_org_id
    reporting_contact_email
    ro_email
    signatory_id
    updated_at
*/

WITH s AS (
    SELECT s.*, p.person_id AS t_coordinator_id
    FROM stage.source AS s LEFT JOIN stage.person AS p ON p.id=s.coordinator_id
)
MERGE INTO organisation AS t
USING s ON s.code = t.code
WHEN NOT MATCHED THEN INSERT (
    name,
    address_id,
    alt_name,
    code,
    coordinator_id,
    grid,
    gst,
    is_active,
    legal_name,
    notes,
    nz_ris_type,
    nzbn,
    provider_type,
    ror,
    sector,
    website
)
VALUES (
    s.institution,
    s.address_id,
    s.alt_name,
    s.code,
    s.coordinator_id,
    s.grid,
    s.gst,
    s.is_active,
    s.legal_name,
    s.notes,
    s.nz_ris_type,
    s.nzbn,
    s.provider_type,
    s.ror,
    s.sector,
    s.website
)
WHEN MATCHED AND NOT (
	t.name IS DISTINCT FROM s.institution
	OR t.alt_name IS DISTINCT FROM s.alt_name
	OR t.legal_name IS DISTINCT FROM s.legal_name
) THEN UPDATE SET
    name=coalesce(t.name, s.institution),
    address_id=coalesce(t.address_id, s.address_id),
    alt_name=coalesce(t.alt_name, s.alt_name),
    code=coalesce(t.code, s.code),
    coordinator_id=coalesce(t.coordinator_id, s.t_coordinator_id),
    grid=coalesce(t.grid, s.grid),
    gst=coalesce(t.gst, s.gst),
    is_active=coalesce(t.is_active, s.is_active),
    legal_name=coalesce(t.legal_name, s.legal_name),
    notes=coalesce(t.notes, s.notes),
    nz_ris_type=coalesce(t.nz_ris_type, s.nz_ris_type),
    nzbn=coalesce(t.nzbn, s.nzbn),
    provider_type=coalesce(t.provider_type, s.provider_type),
    ror=coalesce(t.ror, s.ror),
    sector=coalesce(t.sector, s.sector),
    website=coalesce(t.website, s.website);
/*
	address,
	c_year,
	charities_registration,
	city,
	contract_no,
	coordinator_code,
	country,
	description,
	generate_from,
	generate_to,
	last_registration,
*/
UPDATE organisation SET is_active = false WHERE code LIKE 'X-%';
EOF

