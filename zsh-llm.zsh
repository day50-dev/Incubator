
_this_file="$0"
_this_path="$(dirname "$_this_file")/llc-"
_secrets="${_this_path}secrets"
_extra="${_this_path}extra"
[[ -e "$_extra" ]] || { echo "{}" > "$_extra" }

if [[ ! -e "$_secrets" ]]; then
  cat > "$_secrets" << ENDL
LLC_MODEL=
LLC_SERVER=
LLC_KEY=any
LLC_TIMEOUT=10
LLC_EXTRA=
ENDL
fi

LLC_TIMEOUT=20
source "$_secrets"

function show-llm {
  if [[ "$1" == "push" ]]; then
    echo "pushing to $2"
    set -x
    scp "$_secrets" "$2:$_secrets"
    ssh "$2" "mkdir -p $(dirname "$LLC_KEY")"
    scp "$LLC_KEY" "$2:$LLC_KEY"
    set +x
  elif [[ "$1" == "pull" ]]; then
    echo "pulling from $2"
    scp "$2:$_secrets" "$_secrets"
  fi
  
  local eb=()
  local to=()
  local sk=()

  [[ -n "$LLC_EXTRA" ]]   && eb=( "-eb" "$LLC_EXTRA" " ")
  [[ -n "$LLC_TIMEOUT" ]] && to=( "-to" "$LLC_TIMEOUT" " ")
  [[ -n "$LLC_KEY" ]]     && sk=( "-sk" "$LLC_KEY" " ")

  {
    cat<<ENDL
    * Model: \`$LLC_MODEL\`
    * Server: \`$LLC_SERVER\`
    * Key: \`$LLC_KEY\`
    * Timeout: \`$LLC_TIMEOUT\`
    * Extra: \`$LLC_EXTRA\`
\`\`\`shell
llcat ${eb[@]}${to[@]}${sk[@]}-m "$LLC_MODEL" -u "$LLC_SERVER"
\`\`\`
ENDL
  } | sd -cs "Style.PrettyPad=false:Style.PrettyBroken=false"

cat <<ENDL
ENDL
}

function change-extra {
  local tmp="$(mktemp)"

  $EDITOR "$_extra"
  {
    grep -v LLC_EXTRA "$_secrets"
    echo "LLC_EXTRA='@$_extra'"
  } > "$tmp"

  mv "$tmp" "$_secrets"
  echo "Setting extra to $_extra"
}

function change-timeout {
  chosen=$1
  sed -i 's|^LLC_TIMEOUT=[^ ]*$|LLC_TIMEOUT="'$chosen'"|g' "$_secrets"
  echo "Setting timeout to $chosen"
  export LLC_TIMEOUT="$chosen"
}

function change-server {
  local sfile="${_this_path}servers"
  local chosen

  if [[ -n "$1" ]]; then
    chosen="$1"
  elif [[ ! -e "$sfile" ]]; then
    read "?Server > " chosen
  else
    chosen="$(echo $(cat "$sfile" | fzf) | cut -d ' ' -f 1)"
  fi

  if [[ -n "$chosen" ]]; then
    if [[ "$chosen" != "$LLC_SERVER" ]]; then
      echo "Resetting Key File\n"
      change-key "" ""
      touch "$sfile"
      { 
          echo "$chosen"; 
          cat "$sfile"; 
      } | sort | uniq > "${sfile}.tmp"
      mv "${sfile}.tmp" "$sfile"
      export LLC_SERVER="$chosen"
      sed -i 's|^LLC_SERVER=[^ ]*$|LLC_SERVER="'$chosen'"|g' "$_secrets"
    fi
  else
    echo "Fine! Server unchanged!\n"
  fi
  show-llm
}

function change-model {
  local chosen

  [[ -n "$1" ]] && chosen="$1" || chosen="$(llcat -u $LLC_SERVER -m | sort | fzf)"

  if [[ -n "$chosen" ]]; then
    export LLC_MODEL="$chosen"
    sed -i 's|^LLC_MODEL=[^ ]*$|LLC_MODEL="'$chosen'"|g' "$_secrets"
  else
    echo "Fine! Model unchanged!\n"
  fi
  show-llm
}

function change-key {
  local chosen

  [[ $# -gt 0 ]] && chosen="${1:-/dev/null}" || read "?Key (use @for file) > " chosen

  if [[ -n "$chosen" ]]; then
    export LLC_KEY="$chosen"
    export LLC_KEY="$(< $LLC_KEY )"
    sed -i 's|^LLC_KEY=[^ ]*$|LLC_KEY="'$chosen'"|g' "$_secrets"
  else
    echo "Fine! Key unchanged!\n"
  fi
  [[ $# -lt 2 ]] && show-llm
}

function llm() {
  local eb=()
  local to=()
  local sk=()

  [[ -n "$LLC_EXTRA" ]]   && eb=( "-eb" "$LLC_EXTRA" )
  [[ -n "$LLC_TIMEOUT" ]] && to=( "-to" "$LLC_TIMEOUT" )
  [[ -n "$LLC_KEY" ]]     && sk=( "-sk" "$LLC_KEY" )

  llcat "${eb[@]}" "${to[@]}" "${sk[@]}" -m "$LLC_MODEL" -u "$LLC_SERVER" "$@"
}

function llc() {
  [[ -n "$LLC_KEY" ]] && LLC_KEY="$LLC_KEY" || LLC_KEY="any"
  if [[ -r "$1" ]]; then
    CONV="$1" ursh gh:day50-dev/llcat/examples/conversation.sh -u "$LLC_SERVER" -m "$LLC_MODEL" -k "$LLC_KEY"
    exit
  fi

  local convo="$(mktemp)"
  echo "Conversation: $convo" > /dev/stderr
  llcat -eb "$LLC_EXTRA" -to "$LLC_TIMEOUT" -c "$convo" -k "$LLC_KEY" -m "$LLC_MODEL" -u "$LLC_SERVER" "$@" 2> >(jq '.' >&2) | sd
}
