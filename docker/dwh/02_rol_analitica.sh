# Rol de solo lectura para analitica-service de CineMax (modo CineMax).
# Sin ANALITICA_DWH_PASSWORD, como en el modo sintético, no hace nada.
# El entrypoint de Postgres puede ejecutar este archivo o leerlo con "source":
# por eso no usa exit ni cambia opciones del shell.
if [ -n "${ANALITICA_DWH_PASSWORD:-}" ]; then
    psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" \
        -v clave="$ANALITICA_DWH_PASSWORD" -v base="$POSTGRES_DB" -v duenio="$POSTGRES_USER" <<'EOSQL'
CREATE ROLE analitica LOGIN PASSWORD :'clave';
ALTER ROLE analitica SET statement_timeout = '10s';
ALTER ROLE analitica SET search_path = semantic;
GRANT CONNECT ON DATABASE :"base" TO analitica;
GRANT USAGE ON SCHEMA semantic TO analitica;
-- dbt crea las vistas después (con el usuario del warehouse): les llega el permiso solo.
ALTER DEFAULT PRIVILEGES FOR ROLE :"duenio" IN SCHEMA semantic GRANT SELECT ON TABLES TO analitica;
EOSQL
fi
