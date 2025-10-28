{-# LANGUAGE DataKinds #-}
{-# LANGUAGE TypeOperators #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE DeriveGeneric #-}

module API.Routes
    ( WeatherAPI
    , weatherAPI
    , server
    ) where

import Models.Weather
import Services.OpenWeather
import Servant
import Data.Text (Text)
import qualified Data.Text as T
import qualified Data.Text.Encoding as TE
import qualified Data.ByteString.Lazy as LBS
import Data.Aeson (ToJSON(..), object, (.=))
import GHC.Generics
import Control.Monad.IO.Class (liftIO)

-- Definición de la API usando Servant
type WeatherAPI = 
         "weather" :> "city" :> Capture "city" Text :> Get '[JSON] WeatherResponse
    :<|> "weather" :> "coordinates" :> Capture "lat" Double :> Capture "lon" Double :> Get '[JSON] WeatherResponse
    :<|> "health" :> Get '[JSON] HealthResponse

data HealthResponse = HealthResponse
    { status :: Text
    , message :: Text
    } deriving (Show, Generic)

instance ToJSON HealthResponse where
    toJSON (HealthResponse s m) = object
        [ "status" .= s
        , "message" .= m
        ]

weatherAPI :: Proxy WeatherAPI
weatherAPI = Proxy

-- Función auxiliar para convertir String a ByteString lazy
stringToLBS :: String -> LBS.ByteString
stringToLBS = LBS.fromStrict . TE.encodeUtf8 . T.pack

-- Implementación de los handlers
server :: Server WeatherAPI
server = weatherByCityHandler
    :<|> weatherByCoordinatesHandler
    :<|> healthHandler

weatherByCityHandler :: Text -> Handler WeatherResponse
weatherByCityHandler city = do
    result <- liftIO $ getWeatherByCity city
    case result of
        Left err -> throwError err404 { errBody = stringToLBS $ "Ciudad no encontrada o error: " ++ err }
        Right weatherData -> return weatherData

weatherByCoordinatesHandler :: Double -> Double -> Handler WeatherResponse
weatherByCoordinatesHandler lat lon = do
    result <- liftIO $ getWeatherByCoordinates lat lon
    case result of
        Left err -> throwError err404 { errBody = stringToLBS $ "Error al obtener clima: " ++ err }
        Right weatherData -> return weatherData

healthHandler :: Handler HealthResponse
healthHandler = return $ HealthResponse "ok" "API funcionando correctamente"