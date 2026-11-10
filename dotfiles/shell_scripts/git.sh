# ---- Public Interface ----

# -- List Branches --
alias gbr="git branch"

# -- Change Branches --
alias co="git checkout" # Switch branches
alias col="git checkout -" # Switch to last branch
com() {
  git checkout $(main_branch)
}

# -- Create Branches --
alias cob="git checkout -b" # Create new branch

# -- Delete Branches --
alias cod="git branch -d" # Delete branch if merged
alias codd="git branch -D" # Force delete branch

# -- Push Branches --
alias push="git push" # Normal push
alias fpush="git push -f" # Push by force
npush() { # Push a new branch
  git push -u origin $(git rev-parse --abbrev-ref HEAD)
}

# -- Pull Branches --
alias gp="git pull" # Regular pull
gpm() { # Switch to the main/master branch and fetch the latest from upstream or origin.
  git checkout $(main_branch) && git fetch $(main_remote) && git rebase $(main_remote)/$(main_branch)
}

# -- Worktrees --

alias gwt="git worktree"
alias gwtls="git worktree list"
# Create a worktree
gwtc() {
    if [ -z "$1" ]; then
        echo "You must pass in the name of the new git worktree"
        return 1
    fi
    git worktree add worktrees/$*

    # Copy untracked files to the worktree.
    git ls-files --others --exclude-standard -z | while IFS= read -r -d '' filename; do
        final_path="worktrees/$*/$filename"
        final_dir=$(dirname $final_path)
        mkdir -p $final_dir
        cp -r $filename $final_path
    done

    cd worktrees/$*
}
# Switch to a worktree (requires fzf to be installed)
gwts() {
    worktree_names=$(git worktree list | awk -F'[][]' '{print $2}')
    chosen_worktree=$(echo -e "$worktree_names" | fzf)
    matching_line=$(git worktree list | grep "\[$chosen_worktree\]")
    filepath=$(echo $matching_line | awk '{print $1}')
    cd $filepath
}
# Delete a worktree (requires fzf to be installed)
gwtd() {
    worktree_names=$(git worktree list | awk -F'[][]' '{print $2}')
    chosen_worktree=$(echo -e "$worktree_names" | fzf)
    git worktree remove $chosen_worktree --force
    cod $chosen_worktree
}

# -- Viewing Changes --
alias gstat="git status"
alias gdiff="git diff"

# -- Commiting --
alias cmt="git commit -m"
alias cmta="git commit -am"
alias amend="git commit --amend"
alias rollup="git commit --amend --no-edit"
alias rollupa="git commit -a --amend --no-edit"
alias wip="git commit -am 'WIP'"
squash() {
  git reset --soft $(git merge-base $(main_branch) HEAD)
  git commit
}


# -- Log Commits --
glm() { # Log commits that are not on main, one line per commit
  git log --pretty=format:'%Cred%h%Creset - %s %Cgreen(%ci) %C(blue)<%an>%Creset' --abbrev-commit $(main_branch)..HEAD
}
glmv() { # Log commits that are not on main, full commit message.
  git log $(main_branch)..HEAD
}
alias gla="git log --pretty=format:'%Cred%h%Creset - %s %Cgreen(%ci) %C(blue)<%an>%Creset' --abbrev-commit" # Log all commits, one line per commit.
alias glav="git log" # Log all commits, full commit message.

# -- Rebasing --
rem() { # Rebase off the main/master branch.
  git rebase -i $(main_branch)
}
alias rec="git rebase --continue" # Continue a rebase.
alias reab="git rebase --abort" # Abort a rebase.
re() { # Rebase the last n commits.
  git rebase -i HEAD~${1-1}
}
# Commit all files that had diffs in them after rebasing, and continue the
# rebase.
recmc() {
  git add $(git --no-pager diff --name-only --diff-filter=U)
  git rebase --continue
}

# -- Undoing Changes --

# Set contents of file to that of origin.
mirrorf() {
  git_remote=$(select_git_remote)
  git restore -s $git_remote/$(main_branch) $*
}

# Set contents of repo to that of origin, overwriting any changes, with no chance of retrieval.
mirrorb() {
  branch=""
  if [ ! -z $1 ]
  then
    branch="$1"
  else
    branch="$(current_branch)"
  fi
  confirm_cmd "Are you sure you want to reset --hard to remote branch $branch" "git fetch; git reset --hard $(select_git_remote)/$branch"
}

mirrorm() {
  mirror $(main_branch)
}

undo() { # Remove last #{n} commit/s, with changes still present.
  git reset HEAD~${1-1} --mixed
}

# -- Stashing --
alias gs="git stash"
alias gsl="git stash list"
alias gsa="git stash apply"

gsd() {
  git stash drop stash@{$1}
}

# -- Cold/Warm Storage --
git_mv_cold_storage() {
  git update-ref refs/hidden/$1 $1
  echo "Moved branch $1 to cold storage."
  git branch -D $1
}

git_mv_warm_storage() {
  git checkout -b $1 refs/hidden/$1
}

git_list_cold_storage() {
  git show-ref | grep hidden | awk '{ print $2 }' | awk 'BEGIN { FS="refs/hidden/" } ; { print $2 }'
}

git_rm_cold_storage() {
  git update-ref -d refs/hidden/$1
}

# Bind ctrl-g to fuzzy-find over changed files in Git, and ctrl-b over Git branches.
# Chosen by the running shell, not the OS: either shell can run on either OS.
if [ -n "$ZSH_VERSION" ]; then
  # Bind in every keymap: the prompt later runs `bindkey -v`, which switches to viins.
  for keymap in emacs viins vicmd; do
    bindkey -M $keymap -s '^g' '$(fuzzy_find_changed_files)^M'
    bindkey -M $keymap -s '^b' '$(fuzzy_find_branches)^M'
  done
elif [[ $- == *i* ]]; then
  # Bind in every keymap: the prompt later runs `set -o vi`, which switches to vi-insert.
  for keymap in emacs-standard vi-insert vi-command; do
    bind -m $keymap '"\C-g":"$(fuzzy_find_changed_files)\015"'
    bind -m $keymap '"\C-b":"$(fuzzy_find_branches)\015"'
  done
fi

# ---- Private Helpers ----

is_win_dir() {
  case $PWD/ in
    /mnt/*) return $(true);; # In WSL partition, but in Windows folders.
    /c/*) return $(true);; # In Windows partition, and therefore Windows folders too.
    *) return $(false);; # In WSL partition, and in WSL folders.
  esac
}

# Removes asterisk from current branch.
# https://stackoverflow.com/a/51697007
list_git_branches() {
  git for-each-ref --format='%(refname:short)' refs/heads/
}

fuzzy_find_branches() {
  # For some reason, doing `list_git_branches | fzf` would occasionally hang on WSL,
  # but the more verbose approach does not.
  branches=$(list_git_branches)
  chosen_branch=$(echo -e "$branches" | fzf)
  echo $chosen_branch
}

# Return 'main' or 'master', depending on which branch name is the primary for
# this repo.
main_branch() {
  git branch -l main master --format '%(refname:short)'
}

# Return 'upstream' if exists, otherwise 'origin'.
main_remote() {
    if git remote | grep -q 'upstream'; then
      echo "upstream"
    else
        echo "origin"
    fi
}

current_branch() {
  echo "$(git branch 2>/dev/null| sed -n '/^\*/s/^\* //p')"
}

select_git_remote() {
  num_remotes=$(git remote | wc -l)

  if [[ "$num_remotes" -eq 1 ]]; then
    remote=$(git remote)
  else
    remote=$(git remote | fzf)
  fi

  echo $remote
}

# Helper
confirm_cmd() {
  echo -n "$1? [y/n]: "
  read answer

  if [ "$answer" = "y" ]
  then
    eval $2
  else
    echo "Aborting"
  fi
}

changed_files() {
  git --no-pager diff --name-only $(main_branch)
}

fuzzy_find_changed_files() {
  # For some reason, doing `changed_files | fzf` would occasionally hang on WSL,
  # but the more verbose approach does not.
  files=$(changed_files)
  chosen_file=$(echo -e "$files" | fzf)
  echo $chosen_file
}
