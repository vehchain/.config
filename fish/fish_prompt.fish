# function fish_prompt
#     set -l last_status $status
#
#     set -l dir (basename $PWD)
#     if test "$PWD" = "$HOME"
#         set dir '~'
#     end
#
#     set_color cyan
#     echo -n $dir
#     set_color normal
#
#     set -l branch (git branch --show-current 2>/dev/null)
#     if test -n "$branch"
#         echo -n ' '
#         set_color blue
#         echo -n 'git:('
#         set_color red
#         echo -n $branch
#         set_color blue
#         echo -n ')'
#         set_color normal
#     end
#
#     echo
#
#     if test $last_status -eq 0
#         set_color green
#     else
#         set_color red
#     end
#     echo -n 'λ '
#     set_color normal
# end
