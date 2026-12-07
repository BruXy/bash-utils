#
# According to the Terraform template, the AWS account ID is stored in the
# config file. This script will read the config file and set the AWS
# environment variables accordingly. Must be sourced.
#

setenv() {
    local git_root cfg_dir env_list=() environ _name acct

    source ~/.bash_sources/aws_env.sh || {
        echo "Cannot source aws_env.sh" >&2
        return 1
    }

    git_root=$(git rev-parse --show-toplevel 2>/dev/null) || {
        echo "Not inside a git repository." >&2
        return 1
    }
    cfg_dir="$git_root/config"

    # Try 1: Check account_id in the config file
    mapfile -t env_list < <(
        grep -H -E '^account_id[[:space:]]*=' "$cfg_dir"/*.tfvars 2>/dev/null |
            sed -nE 's#.*/([^/]+)\.tfvars:.*=[[:space:]]*"([0-9]{12})".*#\1 \2#p'
    )

    # Try 2: Check Id in bucket name in the config file
    if (( ${#env_list[@]} == 0 )); then
        mapfile -t env_list < <(
            grep -H -E '^bucket[[:space:]]*=' "$cfg_dir"/*_backend.tfvars 2>/dev/null |
                sed -nE 's#.*/(.+)_backend\.tfvars:.*([0-9]{12}).*#\1 \2#p'
        )
    fi

    # Error if no environment found
    if (( ${#env_list[@]} == 0 )); then
        echo "No environment found in config files." >&2
        return 1
    fi

    printf 'Found environment(s):\n'
    printf -- '---------------------\n'
    PS3="Select environment: "
    select environ in "${env_list[@]}"; do
        [[ -n $environ ]] || return 1
        read -r _name acct <<< "$environ"
        aenv "$acct"
        break
    done
}
