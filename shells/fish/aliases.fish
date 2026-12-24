# shells/fish/aliases.fish - the same shortcuts as zsh, in fish language.
# keep this in step with shells/zsh/aliases.zsh

alias q exit
alias c clear
alias cls clear
alias h 'cd ~'
alias .. 'cd ..'
alias ... 'cd ../..'
alias .... 'cd ../../..'
alias ..... 'cd ../../../..'
alias mkdir 'mkdir -p'
alias off 'myterm uninstall'

alias v $EDITOR
if command -q nvim
    alias vi nvim
    alias vim nvim
    alias n nvim
end

alias g git
alias ga 'git add .'
alias gc 'git commit -m'
alias gp 'git push'
alias gl 'git pull'
alias gs 'git status'
alias gd 'git diff'

command -q python3; and alias py python3

if command -q eza
    alias ls 'eza --icons=auto --group-directories-first'
    alias la 'eza --icons=auto -la --group-directories-first --git'
    alias l la
    alias lt 'eza --icons=auto --tree --level=2'
    alias lta 'eza --icons=auto --tree -a --level=3'
else
    alias la 'ls -lAh'
    alias l la
end

if command -q bat
    alias cat 'bat -pp'
else if command -q batcat
    alias cat 'batcat -pp'
    alias bat batcat
end
command -q fdfind; and not command -q fd; and alias fd fdfind

alias psg 'ps aux | grep -i'
alias ports 'command ss -tulpn 2>/dev/null; or command netstat -tulpn'
command -q fastfetch; and alias neofetch fastfetch
alias ft search

if test -d /data/data/com.termux
    alias sd 'cd /sdcard'
    alias dl 'cd /sdcard/Download'
    alias ds 'cd /sdcard/Documents'
    alias ss 'cd /sdcard/Pictures/Screenshots'
    alias ms 'cd /sdcard/Movies'
    alias pf 'cd $PREFIX'
    alias reload termux-reload-settings
    alias texpo 'mkdir -p /sdcard/Download/Tmux-expo; and cp -r -t /sdcard/Download/Tmux-expo'
end

# finding things
function f --description 'find files by name'
    find . 2>/dev/null | grep -i -- $argv[1]
end
alias preview files
function _myterm_find --argument-names t
    if command -q fd
        command fd --type $t
    else if command -q fdfind
        command fdfind --type $t
    else
        find . -type $t -not -path '*/.git/*' -not -path '*/node_modules/*' 2>/dev/null
    end
end
function fcd --description 'find a folder below this one and go there'
    set -l d (_myterm_find d | fzf --prompt='go to > '); and test -n "$d"; and builtin cd -- $d
end
function fvim --description 'pick files, then open them in your editor'
    set -l files (_myterm_find f | fzf --multi --prompt='edit > ' --preview='bat --color=always --style=numbers {} 2>/dev/null || batcat --color=always {} 2>/dev/null || cat {}')
    test (count $files) -gt 0; and eval $EDITOR (string escape -- $files)
end
alias fnvim fvim

# files
function bring --description 'copy something into this folder'
    test -n "$argv[1]"; or begin; echo "usage: bring <file or folder>"; return 1; end
    cp -rf $argv .
end
function xport --description 'copy something to your downloads folder'
    test -n "$argv[1]"; or begin; echo "usage: xport <file or folder>"; return 1; end
    set -l to $HOME/Downloads; test -d /sdcard/Download; and set to /sdcard/Download
    mkdir -p $to; and cp -rf $argv $to/; and echo "copied to $to"
end
alias cp2clip copyfile
alias ly la
alias rf 'rm -rf'
alias largefile 'du -h -x -s -- * | sort -r -h | head -20'

# processes and ssh
alias psu 'ps aux'
alias kill9 'kill -9'
alias startssh 'sshserver start'
alias stopssh 'sshserver stop'
alias ssh-start 'sshserver start'
alias ssh-stop 'sshserver stop'
command -q magick; and alias listfont "magick -list font | grep -iE 'font:.*'"
command -q speedtest-cli; and not command -q speedtest; and alias speedtest speedtest-cli
command -q delta; and alias diff 'delta --side-by-side'

alias gco 'git checkout'
alias gb 'git branch'
alias glog 'git log --oneline --graph --decorate -20'
alias gundo 'git reset --soft HEAD~1'
command -q lazygit; and alias lg lazygit

alias x extract
alias bk backup
alias serve share
alias ff fastfetch
alias path 'string split : $PATH'
alias dfh 'df -h'
alias now 'date "+%Y-%m-%d %H:%M:%S"'
alias weather 'curl -s "wttr.in?format=3"'
alias fishrc '$EDITOR ~/.config/fish/config.fish'
alias reload! 'exec fish -l'
command -q tmux; and alias t 'tmux new -A -s main'

function cheat --description 'cheat sheet for a command: cheat tar'
    curl -s "cheat.sh/$argv[1]"
end

function please --description 'run the last command again with sudo'
    set -l last $history[1]
    echo "sudo $last"
    eval sudo $last
end

function mkcd --description 'make a folder and go into it'
    mkdir -p $argv[1]; and cd $argv[1]
end
alias mkdirg mkcd

function cpg --description 'copy, then go to the destination folder'
    cp $argv; and test -d $argv[-1]; and cd $argv[-1]
end

function mvg --description 'move, then go to the destination folder'
    mv $argv; and test -d $argv[-1]; and cd $argv[-1]
end

# show the files when you enter a folder (skipped for huge folders)
function _myterm_autols --on-variable PWD
    set -q MYTERM_NO_AUTOLS; and return
    status is-command-substitution; and return
    set -l n (command ls -A 2>/dev/null | count)
    test $n -gt 0 -a $n -le 200; and ls
end

# old names from the first version still work (if a real tool has that name, the real one wins)
alias amv settings
alias beam webterm
alias copyclip copyfile
command -q dash; or alias dash welcome
command -q duf; or alias duf disk
alias findbig bigfiles
alias fkill killapp
alias freplace replace
alias ftext search
alias gfix gitsetup
command -q host; or alias host share
alias kawai art
alias ninja tools
alias peek files
alias rep pastefile
alias reveal myip
alias runclip runcopied
alias scrub cleanup
alias setbg wallpaper
alias setlook font
alias setname myname
alias setprompt style
alias setrepo mirror
alias setstyle theme
alias snatch getapk
alias tssh sshserver
alias up upgrade
alias warp phone
