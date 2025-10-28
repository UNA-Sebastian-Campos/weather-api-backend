{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE OverloadedStrings #-}

module Models.Weather
    ( WeatherResponse(..)
    , WeatherMain(..)
    , WeatherInfo(..)
    , Coordinates(..)
    , Wind(..)
    , Clouds(..)
    , Sys(..)
    ) where

import Data.Aeson
import Data.Text (Text)
import GHC.Generics

-- Coordenadas geográficas
data Coordinates = Coordinates
    { coordLon :: Double
    , coordLat :: Double
    } deriving (Show, Generic)

instance FromJSON Coordinates where
    parseJSON = withObject "Coordinates" $ \v -> Coordinates
        <$> v .: "lon"
        <*> v .: "lat"

instance ToJSON Coordinates where
    toJSON (Coordinates lon lat) = object
        [ "lon" .= lon
        , "lat" .= lat
        ]

-- Información meteorológica principal
data WeatherMain = WeatherMain
    { mainTemp :: Double
    , mainFeelsLike :: Double
    , mainTempMin :: Double
    , mainTempMax :: Double
    , mainPressure :: Int
    , mainHumidity :: Int
    } deriving (Show, Generic)

instance FromJSON WeatherMain where
    parseJSON = withObject "WeatherMain" $ \v -> WeatherMain
        <$> v .: "temp"
        <*> v .: "feels_like"
        <*> v .: "temp_min"
        <*> v .: "temp_max"
        <*> v .: "pressure"
        <*> v .: "humidity"

instance ToJSON WeatherMain where
    toJSON (WeatherMain temp feelsLike tempMin tempMax pressure humidity) = object
        [ "temp" .= temp
        , "feels_like" .= feelsLike
        , "temp_min" .= tempMin
        , "temp_max" .= tempMax
        , "pressure" .= pressure
        , "humidity" .= humidity
        ]

-- Descripción del clima
data WeatherInfo = WeatherInfo
    { infoId :: Int
    , infoMain :: Text
    , infoDescription :: Text
    , infoIcon :: Text
    } deriving (Show, Generic)

instance FromJSON WeatherInfo where
    parseJSON = withObject "WeatherInfo" $ \v -> WeatherInfo
        <$> v .: "id"
        <*> v .: "main"
        <*> v .: "description"
        <*> v .: "icon"

instance ToJSON WeatherInfo where
    toJSON (WeatherInfo wId wMain wDesc wIcon) = object
        [ "id" .= wId
        , "main" .= wMain
        , "description" .= wDesc
        , "icon" .= wIcon
        ]

-- Información del viento
data Wind = Wind
    { windSpeed :: Double
    , windDeg :: Int
    } deriving (Show, Generic)

instance FromJSON Wind where
    parseJSON = withObject "Wind" $ \v -> Wind
        <$> v .: "speed"
        <*> v .: "deg"

instance ToJSON Wind where
    toJSON (Wind speed deg) = object
        [ "speed" .= speed
        , "deg" .= deg
        ]

-- Información de nubes
data Clouds = Clouds
    { cloudsAll :: Int
    } deriving (Show, Generic)

instance FromJSON Clouds where
    parseJSON = withObject "Clouds" $ \v -> Clouds
        <$> v .: "all"

instance ToJSON Clouds where
    toJSON (Clouds all') = object ["all" .= all']

-- Información del sistema
data Sys = Sys
    { sysCountry :: Text
    , sysSunrise :: Int
    , sysSunset :: Int
    } deriving (Show, Generic)

instance FromJSON Sys where
    parseJSON = withObject "Sys" $ \v -> Sys
        <$> v .: "country"
        <*> v .: "sunrise"
        <*> v .: "sunset"

instance ToJSON Sys where
    toJSON (Sys country sunrise sunset) = object
        [ "country" .= country
        , "sunrise" .= sunrise
        , "sunset" .= sunset
        ]

-- Respuesta completa del clima
data WeatherResponse = WeatherResponse
    { weatherCoord :: Coordinates
    , weather :: [WeatherInfo]
    , weatherBase :: Text
    , weatherMainData :: WeatherMain
    , weatherVisibility :: Int
    , weatherWind :: Wind
    , weatherClouds :: Clouds
    , weatherDt :: Int
    , weatherSys :: Sys
    , weatherTimezone :: Int
    , responseId :: Int          
    , weatherName :: Text
    , weatherCod :: Int
    } deriving (Show, Generic)

instance FromJSON WeatherResponse where
    parseJSON = withObject "WeatherResponse" $ \v -> WeatherResponse
        <$> v .: "coord"
        <*> v .: "weather"
        <*> v .: "base"
        <*> v .: "main"
        <*> v .: "visibility"
        <*> v .: "wind"
        <*> v .: "clouds"
        <*> v .: "dt"
        <*> v .: "sys"
        <*> v .: "timezone"
        <*> v .: "id"
        <*> v .: "name"
        <*> v .: "cod"

instance ToJSON WeatherResponse where
    toJSON (WeatherResponse coord w base mainData visibility wind clouds dt sys timezone respId name cod) = object
        [ "coord" .= coord
        , "weather" .= w
        , "base" .= base
        , "main" .= mainData
        , "visibility" .= visibility
        , "wind" .= wind
        , "clouds" .= clouds
        , "dt" .= dt
        , "sys" .= sys
        , "timezone" .= timezone
        , "id" .= respId
        , "name" .= name
        , "cod" .= cod
        ]