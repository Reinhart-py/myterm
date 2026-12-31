# shells/zsh/suggest.zsh - a light list of suggestions under what you type.
#
# phones use this one. the big plugin (zsh-autocomplete) starts a new process every time you stop
# typing, and on a phone that makes the keys show up late. this one only looks at things zsh
# already has in memory, and skips its turn when you are still typing.
# down/up pick from the list, enter runs it, or just keep typing.

typeset -ga _ms_items=() _ms_hist=() _ms_cmds=() _ms_files=()
typeset -g _ms_last='' _ms_typed='' _ms_dir='' _ms_shown='' _ms_n=0
typeset -gi _ms_i=0

# your last 2000 different commands, newest first. read once, then we add new ones ourselves
_ms_load() {
  _ms_hist=("${(@u)${(@v)history}[1,3000]}")
  _ms_hist=("${(@)_ms_hist[1,2000]:#*$'\n'*}")
}
_ms_add() { [[ -n $1 && $1 != *$'\n'* && $1 != ' '* ]] && _ms_hist=("$1" "${(@)_ms_hist:#${(b)1}}"); _ms_dir=''; }

_ms_find() { # fills _ms_items for what is typed now
  setopt local_options extended_glob no_nomatch
  local w base d p x f
  local -a got=() more=()
  (( $#_ms_hist )) || _ms_load
  got=("${(@)${(M@)_ms_hist:#${(b)BUFFER}?*}[1,3]}")
  if [[ $BUFFER != *' '* ]]; then
    # a command name
    if (( _ms_n != $#commands + $#aliases )); then
      _ms_n=$(( $#commands + $#aliases )); _ms_cmds=(${(ou)${(k)aliases}} ${(ok)commands})
    fi
    more=("${(@)${(M@)_ms_cmds:#${(b)BUFFER}?*}[1,5]}")
  else
    # a file or folder
    w=${BUFFER##* }; base=${BUFFER[1,$#BUFFER-$#w]}
    [[ $w == *[\'\"\`\$\\]* || $w == -* ]] && { _ms_items=("${(@)got:#}"); return; }
    if [[ $w == */* ]]; then
      d=${w%/*}/ p=${w##*/} x=${d/#\~\//$HOME/}
    else d='' p=$w x=./; fi
    # one look per folder and prompt. names only, so big folders and /sdcard stay fast
    if [[ $_ms_dir != "$PWD:$x" ]]; then _ms_dir="$PWD:$x"; _ms_files=(${x}*(N:t)); fi
    if [[ -n $p || $BUFFER == *' ' || $w == */ ]]; then
      for f in "${(@)${(M@)_ms_files:#${(b)p}*}[1,30]}"; do
        [[ -n $f ]] || continue
        if [[ -d $x$f ]]; then f=${(q)f}/; elif [[ $BUFFER == (cd|z|mkcd)\ * ]]; then continue; else f=${(q)f}; fi
        [[ $base$d$f == "$BUFFER" ]] || more+=("$base$d$f")
        (( $#more >= 5 )) && break
      done
    fi
  fi
  got+=("${(@)more}"); got=("${(@u)got:#}")
  _ms_items=("${(@)got[1,5]:#}")
}

_ms_show() {
  local i s out='' W=$(( COLUMNS - 4 ))
  for (( i = 1; i <= $#_ms_items; i++ )); do
    s=${_ms_items[i]}; (( $#s > W )) && s="${s[1,W-2]}.."
    out+=${out:+$'\n'}
    if (( i == _ms_i )); then out+="> $s"; else out+="  $s"; fi
  done
  [[ $out == "$_ms_shown" ]] && return
  _ms_shown=$out; zle -M -- "$out"
}

_ms_redraw() { # runs after every key
  [[ $BUFFER == "$_ms_last" ]] && return
  (( PENDING || KEYS_QUEUED_COUNT )) && return     # still typing? let the keys through first
  [[ $WIDGET == *(search|menu|complete)* ]] && return
  _ms_last=$BUFFER _ms_i=0 _ms_typed=$BUFFER _ms_items=()
  [[ -n $BUFFER && $BUFFER != *$'\n'* && $CONTEXT == start && $CURSOR == $#BUFFER ]] && _ms_find
  _ms_show
}

_ms_move() { # _ms_move 1 = down, -1 = up
  _ms_i=$(( _ms_i + $1 ))
  (( _ms_i > $#_ms_items )) && _ms_i=0
  (( _ms_i )) && BUFFER=${_ms_items[_ms_i]} || BUFFER=$_ms_typed
  CURSOR=$#BUFFER _ms_last=$BUFFER POSTDISPLAY=''
  _ms_show
}
_ms_up() {
  if (( _ms_i )); then _ms_move -1; else zle ${_ms_up_was:-up-line-or-history}; fi
}
zle -N _ms_up; zle -N _ms_redraw
_ms_done() { _ms_last='' _ms_shown='' _ms_i=0; _ms_items=(); }   # zsh wipes the list by itself on enter
zle -N _ms_done

_ms_start() { # after the plugins, because they set the arrow keys too
  local was=${"$(bindkey '^[[A')"##* }
  [[ $was != _ms_up && $was != undefined-key ]] && typeset -g _ms_up_was=$was
  bindkey '^[[A' _ms_up; bindkey '^[OA' _ms_up
  autoload -Uz add-zle-hook-widget add-zsh-hook
  add-zle-hook-widget line-pre-redraw _ms_redraw
  add-zle-hook-widget line-finish _ms_done
  add-zsh-hook preexec _ms_add
}
