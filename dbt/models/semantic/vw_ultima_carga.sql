-- Hasta cuándo llegan los datos: la última extracción de las fuentes.
select
    max(corrida) as ultima_carga,
    count(distinct corrida) as cargas
from {{ source('extraccion', 'cargas') }}
