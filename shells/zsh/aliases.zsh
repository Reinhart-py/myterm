# shells/zsh/aliases.zsh - short names for things you type all the time.
# zsh and bash both understand this file.
# (fish has its own copy in shells/fish/aliases.fish)

_has() { command -v "$1" >/dev/null 2>&1; }

# quick ones
alias q='exit'
alias c='clear'
alias cls='clear'
alias h='cd ~'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'
alias mkdir='mkdir -p'
alias off='myterm uninstall'

# editor: nvim if you have it, otherwise whatever $EDITOR is
alias v="$EDITOR"
_has nvim && alias vi='nvim' vim='nvim' n='nvim'

# git
alias g='git'
alias ga='git add .'
alias gc='git commit -m'
alias gp='git push'
alias gl='git pull'
alias gs='git status'
alias gd='git diff'

# python
_has python3 && alias py='python3'

# listing files. eza if installed (icons + colors), plain ls otherwise
if _has eza; then
  alias ls='eza --icons=auto --group-directories-first'
  alias la='eza --icons=auto -la --group-directories-first --git'
  alias l='la'
  alias lt='eza --icons=auto --tree --level=2'
  alias lta='eza --icons=auto --tree -a --level=3'
else
  alias ls='ls --color=auto'
  alias la='ls -lAh --color=auto'
  alias l='la'
fi

# cat with colors. debian calls bat "batcat"
if _has bat; then alias cat='bat -pp'
elif _has batcat; then alias cat='batcat -pp'; alias bat='batcat'
fi
_has fdfind && ! _has fd && alias fd='fdfind'

# processes and network
alias psg='ps aux | grep -i'
alias ports='command ss -tulpn 2>/dev/null || command netstat -tulpn'
_has fastfetch && alias neofetch='fastfetch'
alias ft='search'

# android / termux shortcuts
if [ -d /data/data/com.termux ]; then
  alias sd='cd /sdcard'
  alias dl='cd /sdcard/Download'
  alias ds='cd /sdcard/Documents'
  alias ss='cd /sdcard/Pictures/Screenshots'
  alias ms='cd /sdcard/Movies'
  alias pf='cd "$PREFIX"'
  alias reload='termux-reload-settings'
  alias texpo='mkdir -p /sdcard/Download/Tmux-expo && cp -r -t /sdcard/Download/Tmux-expo'
fi

# finding things
f() { find . 2>/dev/null | grep -i -- "$1"; }
alias preview='files'
_myterm_finddir() { if _has fd; then command fd --type d; elif _has fdfind; then command fdfind --type d; else find . -type d -not -path '*/.git/*' -not -path '*/node_modules/*' 2>/dev/null; fi; }
_myterm_findfile() { if _has fd; then command fd --type f; elif _has fdfind; then command fdfind --type f; else find . -type f -not -path '*/.git/*' -not -path '*/node_modules/*' 2>/dev/null; fi; }
# find a folder anywhere below this one and go there
fcd() { local d; d=$(_myterm_finddir | fzf --prompt='go to > ') && [ -n "$d" ] && builtin cd -- "$d"; }
# pick files (tab marks several), then open them in your editor
fvim() {
  local l files=()
  while IFS= read -r l; do files+=("$l"); done < <(_myterm_findfile | fzf --multi --prompt='edit > ' --preview='bat --color=always --style=numbers {} 2>/dev/null || batcat --color=always {} 2>/dev/null || cat {}')
  [ ${#files[@]} -gt 0 ] && eval "$EDITOR \"\${files[@]}\""
}
alias fnvim='fvim'

# files
bring() { [ -n "$1" ] || { echo "usage: bring <file or folder> - copy it into this folder"; return 1; }; cp -rf "$@" .; }
xport() {   # copy to your downloads folder
  [ -n "$1" ] || { echo "usage: xport <file or folder> - copy it to Downloads"; return 1; }
  local to="$HOME/Downloads"; [ -d /sdcard/Download ] && to=/sdcard/Download
  mkdir -p "$to" && cp -rf "$@" "$to/" && echo "copied to $to"
}
alias cp2clip='copyfile'
alias ly='la'
alias rf='rm -rf'
alias largefile='du -h -x -s -- * | sort -r -h | head -20'

# processes and ssh
alias psu='ps aux'
alias kill9='kill -9'
alias startssh='sshserver start'
alias stopssh='sshserver stop'
alias ssh-start='sshserver start'
alias ssh-stop='sshserver stop'
_has magick && alias listfont="magick -list font | grep -iE 'font:.*'"
_has speedtest-cli && ! _has speedtest && alias speedtest='speedtest-cli'
_has delta && alias diff='delta --side-by-side'

# more git
alias gco='git checkout'
alias gb='git branch'
alias glog='git log --oneline --graph --decorate -20'
alias gundo='git reset --soft HEAD~1'     # undo the last commit, keep the changes
_has lazygit && alias lg='lazygit'

# handy extras
alias x='extract'
alias bk='backup'
alias serve='share'
alias ff='fastfetch'
alias path='echo "$PATH" | tr ":" "\n"'
alias dfh='df -h'
alias now='date "+%Y-%m-%d %H:%M:%S"'
alias weather='curl -s "wttr.in?format=3"'
alias zshrc='$EDITOR ~/.zshrc.local'
alias reload!='exec $SHELL -l'
_has tmux && alias t='tmux new -A -s main'   # attach to "main", or create it

# cheat sheet for any command, straight from cheat.sh:  cheat tar
cheat() { curl -s "cheat.sh/$1"; }

# run the last command again with sudo (when you forgot it)
# (-2 because -1 is the "please" you just typed)
please() { local last; last=$(fc -ln -2 -2); echo "sudo $last"; eval "sudo $last"; }

# make a folder and go into it
mkcd() { mkdir -p "$1" && cd "$1"; }
alias mkdirg='mkcd'

# copy / move, then follow the file to its new folder
cpg() { cp "$@" && [ -d "${@: -1}" ] && cd "${@: -1}"; }
mvg() { mv "$@" && [ -d "${@: -1}" ] && cd "${@: -1}"; }

# show the files when you enter a folder (skipped for huge folders so it stays fast)
_myterm_autols() {
  [ -n "$MYTERM_NO_AUTOLS" ] && return
  local n; n=$(command ls -A 2>/dev/null | wc -l)
  [ "$n" -gt 0 ] && [ "$n" -le 200 ] && ls
}
if [ -n "$ZSH_VERSION" ]; then
  autoload -Uz add-zsh-hook && add-zsh-hook chpwd _myterm_autols
fi

# old names from the first version still work (if a real tool has that name, the real one wins)
alias amv='settings'
alias beam='webterm'
alias copyclip='copyfile'
(( $+commands[dash] )) || alias dash='welcome'
(( $+commands[duf] )) || alias duf='disk'
alias findbig='bigfiles'
alias fkill='killapp'
alias freplace='replace'
alias ftext='search'
alias gfix='gitsetup'
(( $+commands[host] )) || alias host='share'
alias kawai='art'
alias ninja='tools'
alias peek='files'
alias rep='pastefile'
alias reveal='myip'
alias runclip='runcopied'
alias scrub='cleanup'
alias setbg='wallpaper'
alias setlook='font'
alias setname='myname'
alias setprompt='style'
alias setrepo='mirror'
alias setstyle='theme'
alias snatch='getapk'
alias tssh='sshserver'
alias up='upgrade'
alias warp='phone'
