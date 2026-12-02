@echo off
chcp 65001 >nul
rem Arrastra la carpeta de peliculas encima de este archivo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0convertir.ps1" %*
