#!/usr/bin/env bash

# install mdbtools first!
# mdbtools: https://github.com/brianb/mdbtools
# ref: https://wiki.postgresql.org/wiki/Converting_from_other_Databases_to_PostgreSQL

DBMS=postgres
DBUSER=rfda
if [ ! -f /run/postgresql/.s.PGSQL.5432 ] ; then
  export PGHOST=localhost
fi
export PGDATABASE=${2:-rfda}
export PGUSER=$DBUSER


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
psql -U $DBUSER -c "CREATE SCHEMA IF NOT EXISTS \"${SCHEMA}\";"
mdb-schema "${MDB}" ${DBMS} > "${SCHEMA}/db-schema.sql"
sed -i "/SET / a SET search_path=\"${SCHEMA}\",public;" "${SCHEMA}/db-schema.sql"
sed -i "s/CREATE TABLE IF NOT EXISTS /\0 \"${SCHEMA}\"./" "${SCHEMA}/db-schema.sql"
psql -U $DBUSER -f "${SCHEMA}/db-schema.sql"
psql -U postgres -d "${PGDATABASE}" <<END
UPDATE pg_cast SET castcontext = 'a' WHERE oid IN (
  SELECT c.oid
  FROM pg_cast c
  inner join pg_type src ON src.oid = c.castsource
  inner join pg_type tgt ON tgt.oid = c.casttarget
  WHERE (src.typname ILIKE '%int%' AND tgt.typname ILIKE 'bool%')
);
END


# import data
mdb-tables -1 "${MDB}" | while read T ; do
  echo "*** ${T}"
  mdb-export "${MDB}" "${T}" > "${SCHEMA}/${T}.csv"
  mdb-export -q "'" -I ${DBMS} "${MDB}" "${T}" | sed "s/'1900-01-00 00:00:00'/NULL/g" > "${SCHEMA}/${T}.data.sql"
  sed -i "1 i SET search_path=\"${SCHEMA}\",public;" "${SCHEMA}/${T}.data.sql"
  # mdb-export -q "'" -I ${DBMS} "${MDB}" ${T} | tr 'A-Z' 'a-z' | psql -U $DBUSER -d ${SCHEMA}
  # mdb-export -q "'" -I ${DBMS} "${MDB}" "${T}" | sed "s/'1900-01-00 00:00:00'/NULL/g" | psql -U $DBUSER -d ${SCHEMA}
  psql -U $DBUSER -f "${SCHEMA}/${T}.data.sql"
done
