# bash completion for macvdmtool

_macvdmtool() {
  local cur prev words cword
  _init_completion 2>/dev/null || {
    cur=${COMP_WORDS[COMP_CWORD]} prev=${COMP_WORDS[COMP_CWORD-1]}
    words=("${COMP_WORDS[@]}") cword=$COMP_CWORD
  }

  if [[ $prev == -p ]]; then
    # USB-C ports only: MagSafe and other port types carry no VDM transport.
    COMPREPLY=($(compgen -W "$(ioreg -c AppleHPM -r -d3 -l 2>/dev/null | awk '
      /"RID" = /                 { rid = $NF }
      /"PortTypeDescription" = / { type[rid] = $NF }
      END { for (r in type) if (type[r] == "\"USB-C\"") print r }' | sort -n)" -- "$cur"))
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
