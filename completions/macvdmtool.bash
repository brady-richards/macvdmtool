# bash completion for macvdmtool

_macvdmtool() {
  local cur prev words cword
  _init_completion 2>/dev/null || {
    cur=${COMP_WORDS[COMP_CWORD]} prev=${COMP_WORDS[COMP_CWORD-1]}
    words=("${COMP_WORDS[@]}") cword=$COMP_CWORD
  }

  if [[ $prev == -p ]]; then
    COMPREPLY=($(compgen -W "$(ioreg -c AppleHPM -r -d1 2>/dev/null |
      sed -n 's/.*"RID" = \([0-9][0-9]*\).*/\1/p' | sort -un)" -- "$cur"))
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
