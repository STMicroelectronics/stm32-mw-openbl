@echo off
setlocal
GOTO :END_COMMENT
/**
  * @file Script called for the code generation
  * @license
  * @attention
  *
  * Copyright (c) 2026 STMicroelectronics.
  * All rights reserved.
  *
  * This software is licensed under terms that can be found in the LICENSE file
  * in the root directory of this software component.
  * If no LICENSE file comes with this software, it is provided AS-IS.
  *
  */
:END_COMMENT

:: ---------------------------------------------------------------------------
:: Arguments
::   %1  gpdscTemplateName  - GPDSC template file name (relative to this script)
::   %2  generatorId        - Generator identifier
::   %3  generatorInputFile - Path to the generator input file (may contain spaces)
::   %4  dryRunFlag         - Optional: pass "--dry-run" to preview GPDSC without writing files
:: ---------------------------------------------------------------------------

:: Resolve the absolute path to the GPDSC template, relative to this script's location.
:: %~dp0 expands to the drive + directory of the running script (always ends with \).
set "script_path=%~dp0"
set "gpdsctemplateName=%1"
set "generatorid=%2"
set "generatorinputfile=%3"
set "dryRunFlag=%4"
set "template_path=%script_path%%gpdsctemplateName%"

echo [INFO] Code generation script started.
echo [INFO] Input file: "%generatorinputfile%"

:: If dry-run is requested, run the :dryrun subroutine and exit.
if "%dryRunFlag%"=="--dry-run" (
    echo [STEP DRY-RUN] Generating GPDSC to stdout only.
    call :dryrun
    goto :EOF
)

:: Try the unified path. If it succeeds, stop here.
:: If it fails (including when generatecode is not supported by the installed MX2
:: version), fall back to the legacy two-step flow.
echo [STEP 1/3] Trying unified generatecode flow.
cube codegen generatecode --generatorInput "%generatorinputfile%" --gpdscTemplatePath "%template_path%"
if not errorlevel 1 (
    echo [INFO] Unified generatecode flow succeeded.
    exit /b 0
)

echo [WARN] Unified generatecode flow failed. Falling back to legacy flow.

:: Legacy two-step fallback: generate from lock file first, then produce the GPDSC.
echo [STEP 2/3] Running legacy generatefromlockfile.
cube codegen generatefromlockfile --path "%generatorinputfile%" --generatorId "%generatorid%"
if errorlevel 1 exit /b %errorlevel%

echo [STEP 3/3] Running legacy generategpdsc.
cube codegen generategpdsc --path "%generatorinputfile%" --generatorId "%generatorid%" --templatePath "%template_path%"
exit /b %errorlevel%

:: Dry-run subroutine: generates GPDSC output to stdout only, no files are written.
:: Safe to place anywhere in the file — called via "call :dryrun", not "goto".
:dryrun
cube codegen generategpdsc --path "%generatorinputfile%" --generatorId "%generatorid%" --templatePath "%template_path%" --dry-run
exit /b %errorlevel%
