{-# LANGUAGE OverloadedStrings #-}

module Main (main) where

import API.Routes
import Network.Wai
import Network.Wai.Handler.Warp
import Network.Wai.Middleware.Cors
import Servant
import System.Environment (lookupEnv, setEnv)
import System.Directory (doesFileExist)
import Data.List ()
import Data.Maybe (fromMaybe)
import Control.Monad (when)

-- Función para cargar variables desde archivo .env
loadEnvFile :: IO ()
loadEnvFile = do
    exists <- doesFileExist ".env"
    when exists $ do
        contents <- readFile ".env"
        mapM_ setEnvVar (lines contents)
  where
    setEnvVar line =
        case break (== '=') line of
            (key, '=':value) -> setEnv key value
            _ -> return ()

-- Configuración de CORS
corsPolicy :: CorsResourcePolicy
corsPolicy = simpleCorsResourcePolicy
    { corsRequestHeaders = ["Content-Type"]
    , corsMethods = ["GET", "POST", "PUT", "DELETE", "OPTIONS"]
    }

-- Aplicación principal
app :: Application
app = cors (const $ Just corsPolicy) $ serve weatherAPI server

main :: IO ()
main = do
    -- Cargar variables desde .env
    loadEnvFile
    
    -- Verificar API key
    maybeApiKey <- lookupEnv "OPENWEATHER_API_KEY"
    case maybeApiKey of
        Nothing -> putStrLn "ADVERTENCIA: OPENWEATHER_API_KEY no esta configurada"
        Just _ -> putStrLn "API key configurada correctamente"
    
    -- Obtener puerto
    portStr <- lookupEnv "PORT"
    let port = read $ fromMaybe "8080" portStr :: Int
    
    putStrLn $ "Servidor iniciado en http://localhost:" ++ show port
    putStrLn "Endpoints disponibles:"
    putStrLn $ "  GET http://localhost:" ++ show port ++ "/weather/city/{ciudad}"
    putStrLn $ "  GET http://localhost:" ++ show port ++ "/weather/coordinates/{lat}/{lon}"
    putStrLn $ "  GET http://localhost:" ++ show port ++ "/health"
    
    run port app