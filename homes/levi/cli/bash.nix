{ pkgs, ... }:

{
  programs.bash = {
    enable = true;
    historyControl = [ "ignoredups" ];
    shellOptions = [
      "checkjobs"
      "histappend"

      "dotglob"
      "extglob"
      "globstar"
      "failglob"
    ];

    shellAliases =
      let
        rebuild = "sudo nixos-rebuild";
      in
      {
        # These aliases rely on /etc/nixos/flake.nix being symlinked to the working
        # dir ouf our NixOS flake project, but the advantage is they're system wide.
        dots-switch = "${rebuild} switch";
        dots-boot = "${rebuild} boot";
        dots-test = "${rebuild} test";
        dots-dryb = "${rebuild} dry-build";
        dots-drya = "${rebuild} dry-activate";
        dots-repl = "${rebuild} repl";

        nixpkgs-repl = "nix repl --expr 'import <nixpkgs> {}'";

        ls = "ls --color=auto --hyperlink=auto";
        l = "ls -A";
        ll = "ls -Al";
        lh = "ls -Ah";
        llh = "ls -Ahl";

        # Copy the actual file tree, with default perms.
        cptree = "cp -rL --no-preserve=mode";

        zzz = "systemctl suspend";
      };

    # There is both initExtra and bashrcExtra. They do the same except
    # initExtra places its stuff after an interactive shell guard while
    # bashrcExtra runs uncoditionally. Eventhough .bashrc is usually
    # not automtically sourced by non-interactive shells, there are some weird
    # edge cases where it does like remote shells.
    initExtra = /* bash */ ''
      VISUAL='nvim +norm!G$' # Make ctrl-x+ctrl-e start at the end (DON'T EXPORT)
      nixpkgs=${pkgs.path}

      # Given a path, print its full symlink chain. Not safe against cycles
      linkchain() {
        local p t
        for p in "$@"; do
          while [[ -L "$p" ]]; do
            printf '%s\n-> ' "$p"
            t=$(readlink -- "$p")
            # Relative link targets are relative to the link's directory, not the cwd
            [[ $t == /* ]] || t=$(dirname -- "$p")/$t
            p=$t
          done
          printf '%s\n' "$p"
        done
      }

      # Given paths in the nix-store, print their top-level dir in the store
      storedirname() {
        local storeDir storePath
        storeDir=$(nix eval --raw --expr 'builtins.storeDir') || return
        for storePath in "$@"; do
          local storeRelative="''${storePath#"$storeDir"/}"
          local storeBase="''${storeRelative%%/*}"
          if [[ -z $storeBase ]]; then
            echo ERROR: "$storePath" is not a store path for "$storeDir"! 1>&2
            return 1
          fi
          echo "$storeDir"/"$storeBase"
        done
      }

      # Move sources to backup, then copy their filetrees to their original location.
      # If source's backup already exists, move it back instead.
      # Useful for quicly modifying Home-Manager files for testing purposes.
      bakcp() {
        local s
        for s in "$@"; do
          # Strip all trailing slashes (a lone "/" is kept), else we'd get "dir/.bak"
          while [[ $s == ?*/ ]]; do s=''${s%/}; done
          if [[ -e "$s.bak" ]]; then
            rm -r -- "$s" && mv -- "$s.bak" "$s" || return
          else
            mv -- "$s" "$s.bak" && cptree -- "$s.bak" "$s" || return
          fi
        done
      }

      # Run a command detached from the calling terminal and process session
      launch() { setsid "$@" < /dev/null &> /dev/null; }

      # Various variants of `which`
      whichd() { local p; for p in "$@"; do p=$(type -P -- "$p") || return; dirname -- "$p"; done; } # Get the directory of a binary
      whichr() { local p; for p in "$@"; do p=$(type -P -- "$p") || return; realpath -- "$p"; done; } # Get the resolved path to binaries
      whichrd() { local p; for p in "$@"; do p=$(whichr "$p") || return; dirname -- "$p"; done; } # Get the resolved directory of a binary
      whichn() { local p; for p in "$@"; do p=$(whichr "$p") || return; storedirname "$p"; done; } # Get the Nix store path in which a binary resides
    '';
  };
}


