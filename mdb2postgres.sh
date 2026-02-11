#!/usr/bin/env bash

# install mdbtools first!
# mdbtools: https://github.com/brianb/mdbtools
# ref: https://wiki.postgresql.org/wiki/Converting_from_other_Databases_to_PostgreSQL

DBMS=postgres
DBUSER=rfda
PGPORT=${PGPORT:-5432}
if [ ! -S /run/postgresql/.s.PGSQL.${PGPORT} ] ; then
  export PGHOST=localhost
fi
# export PGDATABASE=${2:-rfda}
export PGDATABASE=${2:-pmspp}
export PGUSER=$DBUSER
export PGOPTIONS='--client-min-messages=warning'


MDB="${1:-TEST.mdb}"
EXT="${MDB##*.}"

# extract the mdb file basename, and substitute upcase letters to lowercase
MdbBASE=`basename "${MDB}" ".${EXT}"`
SCHEMA=`basename "${MDB}" ".${EXT}" | tr 'A-Z' 'a-z'`

echo "... Processing ${MdbBASE}"
# create mdb file basename and create directory for output
if [ ! -d ${SCHEMA} ]; then
    mkdir -p ${SCHEMA}
fi

# check if the target database exists or not
# if the database exists, back it up first
## checkdb=`psql -U postgres -qA -t postgres -c "SELECT datname FROM pg_database where datname='${SCHEMA}'"`
## if [[ ${checkdb} == ${SCHEMA} ]]; then
##     # backup existed database first
##     pg_dump -U postgres ${SCHEMA} | gzip > ${SCHEMA}.sql.gz
##     dropdb -U postgres ${SCHEMA}
    psql -U postgres -d "${PGDATABASE}" -c "DROP SCHEMA IF EXISTS \"${SCHEMA}\" CASCADE;"
## fi

# create database and import table schema
## createdb -U postgres -O $DBUSER ${SCHEMA}
# mdb-schema "${MDB}" ${DBMS} | tr 'A-Z' 'a-z' | psql -U $DBUSER -d ${SCHEMA}
psql -U postgres -c "CREATE SCHEMA IF NOT EXISTS \"${SCHEMA}\"; ALTER SCHEMA \"${SCHEMA}\" OWNER TO ${DBUSER};"
if [ ! -f "${SCHEMA}/db-schema.sql" ] ; then
    mdb-schema "${MDB}" -N "${SCHEMA}" ${DBMS} > "${SCHEMA}/db-schema.sql"
    # sed -i "/SET / a SET search_path=\"${SCHEMA}\",public;" "${SCHEMA}/db-schema.sql"
    sed -i "/SET / a SET search_path=\"${SCHEMA}\";" "${SCHEMA}/db-schema.sql"
fi
#" sed -i "s/CREATE TABLE IF NOT EXISTS /\0 \"${SCHEMA}\"./" "${SCHEMA}/db-schema.sql"
psql -f "${SCHEMA}/db-schema.sql"
psql -U postgres -d "${PGDATABASE}" <<END
UPDATE pg_cast SET castcontext = 'a' WHERE oid IN (
  SELECT c.oid
  FROM pg_cast c
  inner join pg_type src ON src.oid = c.castsource
  inner join pg_type tgt ON tgt.oid = c.casttarget
  WHERE (src.typname ILIKE '%int%' AND tgt.typname ILIKE 'bool%')
);
END

IGNORE="""00_kmt-panellists
00_kmt_unique_investigators
00_panellists
00_source_to_grid_clean
00_temp_people-ethnicity_2_del
00_unmatched_tidied
anzsrc2020_seo
applinks
ar_proposal_full old
ar_proposal_full_20130128
ar_proposal_preliminary_20130128
autfrom6904
contract-old
contract_partner
copy of ar_proposal_full
copy of contract 20200805
copy of contract-copy_20170629
copy of contract_20170629
copy of contract_allocations
copy of contract_allocations 20200805
copy of contract_team
copy of contract_team 20200805
copy of proposal_preliminary
copy of rcc_people
dp_contract_allocations
marsden update - schools & depts
newpeople
old_source
paste errors
proposal_abstract
proposal_full core
proposal_full_orig
proposal_full_partner
proposal_preliminary_backup_20190501
pubfrom6904
rcc_master with old codes
rcc_people with old and new codes
###refemail
###reportprecis
rpgroup
rptemplate
switchboard items
system
uacc
z_rcc_match
z_xlspubs
zrccdetail
zrccmaster
zrccrefs"""


# import data
if [ -f "${MDB}" ] ; then
    mdb-tables -1 "${MDB}" | while read T ; do
      if [[ "${T}" = "Copy Of *" ]] ; then echo "*** SKIPPING '${T}'"; continue; fi
      if [[ "${T}" = "~tmp*" ]] ; then echo "*** SKIPPING '${T}'"; continue; fi
      if [[ "${T}" = "~TMP*" ]] ; then echo "*** SKIPPING '${T}'"; continue; fi
      # if [[ ${IGNORE} = *\n${T,,}* ]] ; then echo "*** SKIPPING '${T}'"; continue; fi
      if grep -qE "^${T,,}$" <<<$IGNORE ; then echo "*** SKIPPING '${T}'"; continue; fi
      echo "*** '${T}'"
      if [ ! -f  "${SCHEMA}/${T}.data.sql" ] ; then
          mdb-export "${MDB}" "${T}" > "${SCHEMA}/${T}.csv"
          mdb-export -q "'" -I ${DBMS} "${MDB}" "${T}" | sed "s/'1900-01-00 00:00:00'/NULL/g" > "${SCHEMA}/${T}.data.sql"
          sed -i "1 i SET search_path=\"${SCHEMA}\",public;" "${SCHEMA}/${T}.data.sql"
          # mdb-export -q "'" -I ${DBMS} "${MDB}" ${T} | tr 'A-Z' 'a-z' | psql -U $DBUSER -d ${SCHEMA}
          # mdb-export -q "'" -I ${DBMS} "${MDB}" "${T}" | sed "s/'1900-01-00 00:00:00'/NULL/g" | psql -U $DBUSER -d ${SCHEMA}
      fi
      psql -U $DBUSER -f "${SCHEMA}/${T}.data.sql"
    done
else
    for f in ${SCHEMA}/*.data.sql ; do
        echo "*** '${f}'"
        psql -U $DBUSER -f "${f}"
    done
fi

while IFS= read -r T ; do
  if [ -z "${T}" ] ; then continue; fi
  # echo "*** ${T}"
  psql -U $DBUSER -c "DROP TABLE IF EXISTS \"${SCHEMA}\".\"${T}\";"
done <<<"$IGNORE"

psql -t0 -c "SELECT table_name FROM information_schema.tables WHERE table_name ~* '(^~tmp)|(copy of)|(_old$)' AND table_schema='${SCHEMA}'" | while read -r table
do
  [ -n "${table}" ] && psql -a <<EOF
DROP TABLE IF EXISTS "${SCHEMA}"."${table}"
EOF
done
