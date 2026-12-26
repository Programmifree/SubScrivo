@echo off
rem ===========================================================================
rem  SubScrivo - scarica il modello opzionale "Alta qualita'"
rem  Cohere Transcribe 2.0 (GGUF Q8_0, 2,35 GB, licenza Apache-2.0)
rem  E' l'unica operazione di SubScrivo che usa Internet, e parte solo
rem  quando la avvii tu. Se si interrompe, rilancialo: riprende da dove era.
rem ===========================================================================
setlocal EnableExtensions
cd /d "%~dp0"
title SubScrivo - download modello Alta qualita'

if not exist "%~dp0scripts\download_hq_model.ps1" (
    echo ERRORE: manca scripts\download_hq_model.ps1.
    echo Il pacchetto sembra incompleto. Estrai di nuovo lo ZIP per intero.
    pause
    exit /b 1
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\download_hq_model.ps1" -Root "%~dp0."
set "EXITCODE=%ERRORLEVEL%"
echo.
pause
exit /b %EXITCODE%