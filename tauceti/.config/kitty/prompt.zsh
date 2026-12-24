# Shell prompt of this rice: labels joined to their values, highlighted like the workspaces in the bar.
#   DIR [~/src/runner] GIT [main +1 ~2 ?1] ENV [venv] RUN [3s] ERR [1]
#   // command
# Lime is where you are, red a failed command. GIT: ahead/behind, + staged, ~ changed, ? new files.
# RUN shows from 3 s. kitty.conf passes this file to ~/.zshrc as $RICE_PROMPT.

zmodload zsh/datetime
autoload -Uz add-zsh-hook
setopt prompt_subst
VIRTUAL_ENV_DISABLE_PROMPT=1        # ENV shows it

typeset -g _rice_start= _rice_top= _rice_ink=

# light label on a grey just above the values', joined to its value: _rice_tag GIT '#2a2a30' '#ff6a13' main
_rice_tag() { _rice_top+="%K{#45454f}%F{#e6e6ea} $1 %K{$2}%F{$3} $4 %k%f " }

_rice_git() {
  local line branch= oid= extra=
  local -i staged=0 changed=0 new=0
  local -a ab
  for line in "${(@f)$(git --no-optional-locks status --porcelain=v2 --branch 2>/dev/null)}"; do
    case $line in
      '# branch.oid '*) oid=${${line#\# branch.oid }[1,7]} ;;
      '# branch.head '*) branch=${line#\# branch.head } ;;
      '# branch.ab '*) ab=(${=line}) ;;
      [12]' '*) [[ $line[3] != . ]] && (( ++staged )); [[ $line[4] != . ]] && (( ++changed )) ;;
      'u '*) (( ++changed )) ;;
      '? '*) (( ++new )) ;;
    esac
  done
  [[ -n $branch ]] || return
  [[ $branch == '(detached)' ]] && branch=@$oid
  [[ -n ${ab[3]#+} && $ab[3] != +0 ]] && extra+=" %F{#b4b8dc}↑${ab[3]#+}"
  [[ -n ${ab[4]#-} && $ab[4] != -0 ]] && extra+=" %F{#b4b8dc}↓${ab[4]#-}"
  (( staged )) && extra+=" %F{#12c832}+$staged"
  (( changed )) && extra+=" %F{#fc8afd}~$changed"
  (( new )) && extra+=" %F{#8b8ea6}?$new"
  _rice_tag GIT '#2a2a30' '#ff6a13' "${branch//\%/%%}$extra"
}

_rice_preexec() { _rice_start=$EPOCHREALTIME }

_rice_precmd() {
  local -i code=$? secs=0
  [[ -n $_rice_start ]] && secs=$(( EPOCHREALTIME - _rice_start ))
  _rice_start= _rice_top= _rice_ink='#c0fe04'
  _rice_tag DIR '#c0fe04' '#000000' '%B%(5~|…/%3~|%~)%b'
  _rice_git
  [[ -n $VIRTUAL_ENV ]] && _rice_tag ENV '#2a2a30' '#69eea6' "${${VIRTUAL_ENV:t}//\%/%%}"
  local took="$(( secs % 60 ))s"
  (( secs >= 60 )) && took="$(( secs / 60 ))m $took"
  (( secs >= 3 )) && _rice_tag RUN '#2a2a30' '#e6e6ea' "$took"
  (( code )) && { _rice_tag ERR '#ff3336' '#000000' "%B$code%b"; _rice_ink='#ff3336' }
  # by name, so that prompt_subst never runs what a branch or folder is called
  PROMPT='${_rice_top}'$'\n''%F{$_rice_ink}%B//%b%f '
  RPROMPT=
}

add-zsh-hook preexec _rice_preexec
add-zsh-hook precmd _rice_precmd
