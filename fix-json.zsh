# fix-json.zsh — repair the quoted JSON region around the cursor via jsonrepair.
#
# Install:
#   npm i -g jsonrepair
#   source ~/.zsh/fix-json.zsh
#
# Key:
#   ^Xj   repair the quoted region around the cursor
#
# Region rule:
#   - race back from the cursor for the nearest unescaped ' (preferred —
#     it's the shell wrapper), else the nearest unescaped "  → start
#   - race forward from the cursor for the matching unescaped quote
#     (or end-of-line if there isn't one — the "forgot the closing quote" case)
#   - repair the inside, keep the quotes

fix_json() {
  local i start=-1 end c q
  local len=${#BUFFER}

  # --- cursor just past a quote: treat it as the closing quote and race
  # back for its matching opener ---
  if (( CURSOR >= 2 )); then
    c=${BUFFER:$((CURSOR-1)):1}
    if [[ $c == [\'\"] ]] && [[ ${BUFFER:$((CURSOR-2)):1} != \\ ]]; then
      for (( i = CURSOR - 2; i >= 0; i-- )); do
        if [[ ${BUFFER:$i:1} == $c ]]; then
          if (( i == 0 )) || [[ ${BUFFER:$((i-1)):1} != \\ ]]; then
            start=$i
            end=$(( CURSOR - 1 ))
            q=$c
            break
          fi
        fi
      done
    fi
  fi

  if (( start < 0 )); then
    # --- race back: nearest unescaped ' (preferred, it's the shell wrapper),
    # else nearest unescaped " ---
    local sq=-1 dq=-1
    for (( i = CURSOR; i >= 0; i-- )); do
      c=${BUFFER:$i:1}
      if [[ $c == \' ]] && (( sq < 0 )); then
        if (( i == 0 )) || [[ ${BUFFER:$((i-1)):1} != \\ ]]; then
          sq=$i
        fi
      elif [[ $c == \" ]] && (( dq < 0 )); then
        if (( i == 0 )) || [[ ${BUFFER:$((i-1)):1} != \\ ]]; then
          dq=$i
        fi
      fi
      (( sq >= 0 && dq >= 0 )) && break
    done
    if (( sq >= 0 )); then
      start=$sq
      q="'"
    elif (( dq >= 0 )); then
      start=$dq
      q='"'
    else
      zle -M "fix-json: no opening quote before cursor"
      return
    fi

    # --- race forward: matching unescaped quote, or end of line ---
    end=$len
    for (( i = CURSOR; i < len; i++ )); do
      c=${BUFFER:$i:1}
      if [[ $c == $q ]]; then
        if (( i == 0 )) || [[ ${BUFFER:$((i-1)):1} != \\ ]]; then
          end=$i
          break
        fi
      fi
    done
  fi

  # --- repair the inside, keep the quotes ---
  local region=${BUFFER:$((start+1)):$((end-start-1))}
  local repaired
  repaired=$(printf '%s' "$region" | jsonrepair 2>/dev/null)
  if [[ -n $repaired ]]; then
    BUFFER="${BUFFER:0:$((start+1))}${repaired}${q}${BUFFER:$((end+1))}"
    CURSOR=$(( start + 1 + ${#repaired} ))
  else
    zle -M "fix-json: jsonrepair failed"
  fi
  zle reset-prompt
}

zle -N fix_json
bindkey '^Xj' fix_json
