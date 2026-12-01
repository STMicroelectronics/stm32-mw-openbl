#!/bin/bash

: <<'END_COMMENT'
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
END_COMMENT

# ---------------------------------------------------------------------------
# Arguments
#   $1  gpdscTemplateName  - GPDSC template file name (relative to this script)
#   $2  generatorId        - Generator identifier
#   $3  generatorInputFile - Path to the generator input file (may contain spaces)
#   $4  dryRunFlag         - Optional: pass "--dry-run" to preview GPDSC without writing files
# ---------------------------------------------------------------------------

# export DEBUG=1 in your local env to enable debug console print
[ "$DEBUG" = "" ] || set -x

# Resolve the absolute path to the GPDSC template, relative to this script's location.
shell_script_abs_path=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )
gpdsctemplateName="$1"
generatorid="$2"
generatorinputfile="$3"
dryRunFlag="$4"
template_path="$shell_script_abs_path/$gpdsctemplateName"

echo "[INFO] Code generation script started."
echo "[INFO] Input file: $generatorinputfile"

# GPDSC Generation in stdout (if a generator is dry-run capable)
if [ "$dryRunFlag" = "--dry-run" ]; then
  echo "[STEP DRY-RUN] Generating GPDSC to stdout only."
    cube codegen generategpdsc --path "$generatorinputfile" --generatorId "$generatorid" --templatePath "$template_path" --dry-run
    exit $?
fi

# Try the unified path. If it succeeds, stop here.
# If it fails (including when generatecode is not supported by the installed MX2
# version), fall back to the legacy two-step flow.
echo "[STEP 1/3] Trying unified generatecode flow."
if cube codegen generatecode --generatorInput "$generatorinputfile" --gpdscTemplatePath "$template_path"; then
  echo "[INFO] Unified generatecode flow succeeded."
    exit 0
fi

echo "[WARN] Unified generatecode flow failed. Falling back to legacy flow."
echo "[STEP 2/3] Running legacy generatefromlockfile."
cube codegen generatefromlockfile --path "$generatorinputfile" --generatorId "$generatorid" || exit $?
echo "[STEP 3/3] Running legacy generategpdsc."
cube codegen generategpdsc --path "$generatorinputfile" --generatorId "$generatorid" --templatePath "$template_path"
exit $?
