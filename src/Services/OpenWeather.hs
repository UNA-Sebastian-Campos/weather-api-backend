{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Services.OpenWeather
    ( getWeatherByCity
    , getWeatherByCoordinates
    ) where

import Models.Weather
import Control.Exception (try, SomeException)
import Data.Aeson (eitherDecode)
import Data.Text (Text)
import qualified Data.Text as T
import Network.HTTP.Simple
import System.Environment (lookupEnv)

-- Función pura para construir la URL
buildWeatherUrl :: Text -> Text -> Text -> Text
buildWeatherUrl baseUrl query apiKey =
    baseUrl <> "?" <> query <> "&appid=" <> apiKey <> "&units=metric&lang=es"

-- Función pura para construir query de ciudad
buildCityQuery :: Text -> Text
buildCityQuery city = "q=" <> city

-- Función pura para construir query de coordenadas
buildCoordQuery :: Double -> Double -> Text
buildCoordQuery lat lon = 
    "lat=" <> T.pack (show lat) <> "&lon=" <> T.pack (show lon)

-- Obtener la API key del entorno
getApiKey :: IO (Maybe String)
getApiKey = lookupEnv "OPENWEATHER_API_KEY"

-- Función para obtener clima por ciudad
getWeatherByCity :: Text -> IO (Either String WeatherResponse)
getWeatherByCity city = do
    maybeApiKey <- getApiKey
    case maybeApiKey of
        Nothing -> return $ Left "API key no configurada. Por favor, establece OPENWEATHER_API_KEY"
        Just apiKey -> fetchWeather (buildCityQuery city) (T.pack apiKey)

-- Función para obtener clima por coordenadas
getWeatherByCoordinates :: Double -> Double -> IO (Either String WeatherResponse)
getWeatherByCoordinates lat lon = do
    maybeApiKey <- getApiKey
    case maybeApiKey of
        Nothing -> return $ Left "API key no configurada"
        Just apiKey -> fetchWeather (buildCoordQuery lat lon) (T.pack apiKey)

-- Función genérica para hacer fetch 
fetchWeather :: Text -> Text -> IO (Either String WeatherResponse)
fetchWeather query apiKey = do
    let baseUrl = "https://api.openweathermap.org/data/2.5/weather"
    let url = buildWeatherUrl baseUrl query apiKey
    
    result <- try $ httpLBS (parseRequest_ $ T.unpack url)
    case result of
        Left (e :: SomeException) -> 
            return $ Left $ "Error de conexión: " ++ show e
        Right response -> 
            case eitherDecode (getResponseBody response) of
                Left err -> return $ Left $ "Error al parsear JSON: " ++ err
                Right weatherData -> return $ Right weatherData