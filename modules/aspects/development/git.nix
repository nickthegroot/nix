{
  den.aspects.development.git.homeManager =
    { pkgs, ... }:
    {
      programs = {
        git = {
          enable = true;
          lfs.enable = true;

          signing = {
            key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDQiodjunhvMZl0GRixXNkML0iFZsXgax3PjmVLV+0AJ";
            signByDefault = true;
          };

          settings = {
            init.defaultBranch = "main";
            push.autoSetupRemote = true;
            pull.rebase = true;
            rebase.updateRefs = true;

            gpg = {
              format = "ssh";
            };
          };
        };

        delta = {
          enable = true;
          enableGitIntegration = true;
          options = {
            line-numbers = true;
            side-by-side = true;
            true-color = "always";
          };
        };

        difftastic.enable = true;

        gh = {
          enable = true;

          settings.git_protocol = "ssh";
          gitCredentialHelper.enable = false; # just manage via ssh keys

          extensions = with pkgs; [
            gh-enhance
            gh-notify
            gh-stack
          ];
        };
        gh-dash = {
          enable = true;
          settings.defaults.prApproveComment = "";
        };

        lazygit = {
          enable = true;
          settings = {
            git = {
              autoFetch = false;
              diffRenderers = [
                {
                  type = "extDiff";
                  command = "difft --color=always";
                }
              ];
            };
            promptToReturnFromSubprocess = false;
          };
        };
      };

      home.packages = with pkgs; [
        ghav
        ghpr
        diffnav
      ];

      home.shellAliases = {
        gtop = "cd (git rev-parse --show-toplevel)";
        grec = ''git reflog | egrep -io "moving from ([^[:space:]]+)" | awk '{ print $3 }' | awk ' !x[$0]++' | egrep -v '^[a-f0-9]{40}$' | head -n10'';
        gbranch = "git branch --show-current";
        gstat = "git status";
        gl = "git log";
        gaa = "git add -A";
        gd = "git diff";
        gdc = "git diff --cached";

        # Checkout
        gco = "git checkout";
        gcor = ''gco (grec | fzf --preview="git log -p --color=always {} | head -n40 | bat --language=diff --color=always" --preview-window=down:70%)'';
        gcob = "git checkout -b";
        gcopr = "gh pr checkout";

        # Reset
        gr = "git reset --hard HEAD";
        gro = "git fetch origin && git reset --hard origin/(gbranch)";

        # Stash
        gs = "git stash save";
        gsl = ''git stash list | fzf --preview="git stash show -p (string split -f1 ':' {}) | bat --language=diff --color=always"'';

        # Commit
        gc = "git commit";
        gcm = "git commit -m";
        gctmp = ''gcm "tmp" --no-verify --no-gpg-sign'';
        amend = "git commit --amend --no-edit";
        amendp = "amend && git push --force-with-lease";

        # Push
        gp = "git push";
        gpf = "git push --force-with-lease";

        # Pull
        gpl = "git pull";

        # PR
        gpr = "gh pr create";

        # GitHub Actions
        gha = "gh workflow run --ref (gbranch)";

        # Lazygit
        lg = "lazygit";

        # Codebase diagnostics (https://piechowski.io/post/git-commands-before-reading-code/)
        git-churn = ''git log --format=format: --name-only --since="1 year ago" | sort | uniq -c | sort -nr | head -20'';
        git-bus-factor = "git shortlog -sn --no-merges";
        git-bug-clusters = "git log -i -E --grep=\"fix|bug|broken\" --name-only --format='' | sort | uniq -c | sort -nr | head -20";
        git-velocity = "git log --format='%ad' --date=format:'%Y-%m' | sort | uniq -c";
        git-firefighting = "git log --oneline --since=\"1 year ago\" | grep -iE 'revert|hotfix|emergency|rollback'";
      };
    };
}
