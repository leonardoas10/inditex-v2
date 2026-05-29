#!/usr/bin/env bash
# Verify Terraform for all NewsNow environments: init, validate, plan.
#
# Usage:
#   ./scripts/terraform-verify.sh              # dev, staging, prod
#   ./scripts/terraform-verify.sh dev            # single environment
#   ./scripts/terraform-verify.sh --validate-only
#
# Requirements:
#   - Terraform >= 1.5 (use tfenv; repo includes .terraform-version)
#   - For plan: AWS credentials (aws configure or env vars)

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TERRAFORM_DIR="${ROOT_DIR}/terraform"
ENVIRONMENTS=(dev staging prod)

MIN_TF_VERSION="1.5.0"
RUN_PLAN=true

if [[ "${1:-}" == "--validate-only" ]]; then
  RUN_PLAN=false
  shift
fi

selected_envs=()
if [[ $# -gt 0 ]]; then
  selected_envs=("$1")
fi

if [[ ${#selected_envs[@]} -eq 0 ]]; then
  selected_envs=("${ENVIRONMENTS[@]}")
fi

require_terraform() {
  if ! command -v terraform >/dev/null 2>&1; then
    echo "Error: terraform not found. Install >= ${MIN_TF_VERSION} (e.g. tfenv install 1.9.8)." >&2
    exit 1
  fi

  if command -v tfenv >/dev/null 2>&1 && [[ -f "${ROOT_DIR}/.terraform-version" ]]; then
    (cd "${ROOT_DIR}" && tfenv install >/dev/null 2>&1 || true)
  fi

  current_version="$(terraform version -json | python3 -c 'import json,sys; print(json.load(sys.stdin)["terraform_version"])')"
  if ! printf '%s\n%s\n' "${MIN_TF_VERSION}" "${current_version}" | sort -V -C; then
    echo "Error: Terraform ${current_version} found; need >= ${MIN_TF_VERSION}." >&2
    exit 1
  fi
}

ensure_tfvars() {
  local env_dir="$1"
  local example_file="${env_dir}/terraform.tfvars.example"
  local tfvars_file="${env_dir}/terraform.tfvars"

  if [[ ! -f "${tfvars_file}" ]]; then
    cp "${example_file}" "${tfvars_file}"
    echo "Created ${tfvars_file} from example."
  fi
}

aws_credentials_available() {
  if command -v aws >/dev/null 2>&1; then
    aws sts get-caller-identity >/dev/null 2>&1 && return 0
  fi
  [[ -n "${AWS_ACCESS_KEY_ID:-}" && -n "${AWS_SECRET_ACCESS_KEY:-}" ]]
}

run_for_env() {
  local env="$1"
  local env_dir="${TERRAFORM_DIR}/environments/${env}"

  if [[ ! -d "${env_dir}" ]]; then
    echo "Error: unknown environment '${env}'." >&2
    exit 1
  fi

  echo ""
  echo "=========================================="
  echo " Environment: ${env}"
  echo "=========================================="

  ensure_tfvars "${env_dir}"

  echo "→ terraform init"
  terraform -chdir="${env_dir}" init -backend=false -input=false

  echo "→ terraform validate"
  terraform -chdir="${env_dir}" validate

  if [[ "${RUN_PLAN}" == true ]]; then
    if ! aws_credentials_available; then
      echo "→ terraform plan skipped (AWS credentials not available)"
      return 0
    fi

    echo "→ terraform plan"
    terraform -chdir="${env_dir}" plan -input=false -var-file=terraform.tfvars
  fi
}

require_terraform

if [[ "${RUN_PLAN}" == true ]] && ! aws_credentials_available; then
  echo "Note: AWS credentials not detected — plan will be skipped. Configure aws CLI or set AWS_* env vars."
fi

echo "NewsNow Terraform verification (AWS)"
echo "Root: ${ROOT_DIR}"

for env in "${selected_envs[@]}"; do
  run_for_env "${env}"
done

if [[ "${RUN_PLAN}" == true ]]; then
  echo ""
  if aws_credentials_available; then
    echo "Done: init + validate + plan completed for: ${selected_envs[*]}"
  else
    echo "Done: init + validate completed for: ${selected_envs[*]} (plan skipped — no AWS credentials)"
  fi
else
  echo ""
  echo "Done: init + validate completed for: ${selected_envs[*]}"
fi
