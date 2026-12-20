# bash completion for macvdmtool

_macvdmtool() {
  local cur prev words cword
  _init_completion 2>/dev/null || {
    cur=${COMP_WORDS[COMP_CWORD]} prev=${COMP_WORDS[COMP_CWORD-1]}
    words=("${COMP_WORDS[@]}") cword=$COMP_CWORD
  }

  if [[ $prev == -p ]]; then
    # USB-C ports only: MagSafe and other port types carry no VDM transport.
    # A word that isn't a number is matched against each port's description
    # (its position on models in the table, and "connected"), ignoring case
    # and spaces, and replaced by the RID. The
    # awk matches _macvdmtool_ports() in the zsh completion, _macvdmtool.
    local rids rid desc word
    word=$(tr "[:upper:]" "[:lower:]" <<<"$cur")
    rids=$(ioreg -c AppleHPM -r -d3 -l 2>/dev/null |
      awk -v model="$(sysctl -n hw.model 2>/dev/null)" '
        BEGIN {
          if (model == "Mac15,8") { loc[1] = "back left"; loc[2] = "front left"; loc[3] = "right" }
        }
        /"RID" = /                 { rid = $NF }
        /"PortTypeDescription" = / { type[rid] = $NF }
        /"PortNumber" = /          { num[rid] = $NF }
        /"ConnectionActive" = /    { act[rid] = $NF }
        END { for (r in type) if (type[r] == "\"USB-C\"") {
                d = loc[num[r]] (act[r] == "Yes" ? "connected" : "")
                gsub(/ /, "", d); print r ":" d } }' | sort -n)
    COMPREPLY=()
    while IFS=: read -r rid desc; do
      if [[ -z $cur || $cur =~ ^[0-9]+$ ]]; then
        [[ $rid == "$cur"* ]] && COMPREPLY+=("$rid")
      elif [[ $desc == *"${word// /}"* ]]; then
        COMPREPLY+=("$rid")
      fi
    done <<<"$rids"
    return
  fi

  # Skip past `-p <rid>` to find where the command sits.
  local base=1
  [[ ${words[1]} == -p ]] && base=3

  if (( cword == base )); then
    local opts="serial debugusb reboot dfu nop actions action"
    (( base == 1 )) && opts+=" -p"
    COMPREPLY=($(compgen -W "$opts" -- "$cur"))
  elif (( cword == base + 1 )) && [[ ${words[base]} == reboot ]]; then
    COMPREPLY=($(compgen -W "serial debugusb" -- "$cur"))
  fi
}

complete -F _macvdmtool macvdmtool
