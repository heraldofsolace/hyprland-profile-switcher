#!/usr/bin/env bash

confDir="${XDG_CONFIG_HOME:-$HOME/.config}"
hyprConfDir="$confDir/hypr"
# hyprConfDir="./"
profiles_dir="$hyprConfDir/profiles"
profile_conf_path="$hyprConfDir/profile.conf"

get_hypr_variable() {
  local var_name="$1"
  local config_file="$2"

  # Search for the variable definition ($<name> = <value>),
  # then use sed to extract only the value.
  local value
  value=$(grep "^\$${var_name}\s*=" "$config_file" | sed 's/^[^=]*= *//; s/#.*$//; s/ *$//')

  if [[ -n "$value" ]]; then
    echo "$value"
  else
    echo "Variable '$var_name' not found." >&2
    return 1
  fi
}

set_profile() {
  selected_profile="$1"
  ln -sf "$profiles_dir/${selected_profile}.conf" "$hyprConfDir/profile.conf"
  notify-send -i "preferences-desktop-display" "Profile Switched" "Switched to profile ${selected_profile}"
}

fn_select() {
  command="$1"
  # Find profiles and get icons in one pass
  profile_list=("default")
  while IFS= read -r profile_path; do
    # Sanitize profile name by removing any leading/trailing whitespace
    profile_name=$(basename "$profile_path" .conf | xargs)
    [ "$profile_name" = "default" ] && continue
    profile_list+=("${profile_name}")
  done < <(find -L "$profiles_dir" -type f -name "*.conf" 2>/dev/null)

  selected_profile=$(printf "%s\n" "${profile_list[@]}" | ${command} )
  set_profile "$selected_profile"
}

fn_get_current() {
  if [ ! -f "$hyprConfDir/profile.conf" ]; then
    printf "+++"
  fi

  current_profile=$(get_hypr_variable "PROFILE_NAME" "${hyprConfDir}/profile.conf")
  printf "%s\n" "$current_profile"
}

fn_set() {
  profile_name="$1"
  if [ ! -f "${profiles_dir}/${profile_name}.conf" ]; then
    notify-send -i "preferences-desktop-display" "Error" "${profiles_dir}/${profile_name}.conf does not exist"
    exit 1
  fi

  set_profile "${profile_name}"
}

fn_reset() {
  fn_set "default"
}

fn_help() {
  cat <<HELP
Usage: $0 [OPTIONS]

Options:
    --select        | -s       Select a profile from the available options
    --set           | -t       Set the given profile
    --get-current   | -g       Get current profile
    --reset         | -r       Revert to default profile
    --help          | -h       Show this help message
        
HELP
}

if [ ! -d "$profiles_dir" ]; then
  notify-send -i "preferences-desktop-display" "Error" "profiles directory does not exist at $profiles_dir"
  exit 1
fi

if [ ! -f "$profiles_dir/default.conf" ]; then
  notify-send -i "preferences-desktop-display" "Error" "Default profile does not exist"
  exit 1
fi

if [ ! -f "$profile_conf_path" ]; then
  set_profile "default"
fi


if ! VALID_ARGS=$(getopt -o s:gt:r --long select:,get-current,set:,reset -- "$@"); then
    exit 1;
fi

eval set -- "$VALID_ARGS"
while true; do
  case "$1" in
    -s|--select)
        fn_select "${2}"
        shift 2
        break
        ;;
    -g|--get-current)
        fn_get_current
        shift
        break
        ;;
    -t|--set)
        fn_set "$2"
        shift 2
        break
        ;;
    -r|--reset)
        fn_reset
        shift
        break
        ;;
    --) 
        fn_help
        shift
        break 
        ;;
  esac
done
