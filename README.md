# Weather API - Backend

API REST desarrollada en Haskell usando Servant para obtener datos climáticos de OpenWeatherMap.

## Tecnologías
- Haskell
- Servant (Framework web)
- Stack (Build tool)
- OpenWeatherMap API

## Instalación

1. Instalar Stack
2. Configurar API key en variable de entorno
3. Ejecutar `stack build`
4. Ejecutar `stack exec weather-api-exe`

## Endpoints

- `GET /weather/city/{ciudad}` - Obtener clima por nombre de ciudad
- `GET /weather/coordinates/{lat}/{lon}` - Obtener clima por coordenadas
- `GET /health` - Verificar estado del servidor