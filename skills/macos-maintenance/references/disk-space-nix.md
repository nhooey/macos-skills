# Nix

## Host store

`/nix/store` retains every path referenced by a system generation, profile, or GC root, so garbage collection only frees unreferenced paths.

- List nix-darwin generations: `ls -l /nix/var/nix/profiles/ | grep system-`.
- Read the scheduled `org.nixos.nix-gc` retention window: `plutil -p /Library/LaunchDaemons/org.nixos.nix-gc.plist`.
- A one-off `sudo nix-collect-garbage --delete-older-than <age>` frees only what older generations held; per-project GC roots and kept generations often retain most of the store.
- Ask before running it because rollback past that age is lost.

## Nix inside a VM

A NixOS VM in OrbStack or another hypervisor keeps its own store, often larger than the host's.

- After confirming no build is running inside the VM, run `orb -m <machine> -u root nix-collect-garbage -d`.
- `-d` deletes all old generations in that VM, preventing rollback.
- Measure both inside (`df -h /`) and on macOS (`df -k /System/Volumes/Data`) after the VM disk image shrinks.
