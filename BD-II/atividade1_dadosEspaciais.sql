/* ATIVIDADE - DADOS ESPACIAIS
Retornar a distancia em quilometros entre todos os aeroportos localizados no
BRAZIL, ordenando pela distancia, sem repetir origem/destino invertidos.
*/

SELECT
    COALESCE(a1.iata, a1.icao) AS origem,
    COALESCE(a2.iata, a2.icao) AS destino,
    ag1.name AS aeroporto_origem,
    ag2.name AS aeroporto_destino,
    ag1.city AS cidade_origem,
    ag2.city AS cidade_destino,
    ROUND(ST_Distance_Sphere(ag1.geolocation, ag2.geolocation) / 1000, 2) AS distancia_km
FROM airport_geo AS ag1
JOIN airport AS a1
    ON a1.airport_id = ag1.airport_id
JOIN airport_geo AS ag2
    ON ag1.airport_id < ag2.airport_id
JOIN airport AS a2
    ON a2.airport_id = ag2.airport_id
WHERE ag1.country = 'BRAZIL'
  AND ag2.country = 'BRAZIL'
ORDER BY distancia_km, origem, destino;

// para testar

