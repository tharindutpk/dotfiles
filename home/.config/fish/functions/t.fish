function t --description "Open or switch to a tmux session for a project"
    # t        pick a project: git repos under ~/Code, its top-level folders, dotfiles
    # t .      the current directory
    # t DIR    any directory
    set -l dir $argv[1]
    if test -z "$dir"
        set -l home_re '^'(string escape --style=regex -- $HOME)
        set dir (begin
                find ~/Code -maxdepth 4 -name .git -prune 2>/dev/null | string replace -r '/\.git$' ''
                find ~/Code -mindepth 1 -maxdepth 1 -type d -not -name '.*' 2>/dev/null
                echo ~/.dotfiles
            end | sort -u | string replace -r $home_re '~' | fzf --prompt 'project> ' --scheme=path --reverse)
        or return
        set dir (string replace -r '^~' $HOME $dir)
    end
    set dir (path resolve $dir)
    if not test -d $dir
        echo "t: not a directory: $dir" >&2
        return 1
    end

    # tmux does not allow . or : in session names.
    set -l name (path basename $dir | string replace -ar '[.:]' _)
    tmux has-session -t "=$name" 2>/dev/null
    or tmux new-session -ds $name -c $dir

    if set -q TMUX
        tmux switch-client -t "=$name"
    else
        tmux attach-session -t "=$name"
    end
end
