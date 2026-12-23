# wd-1T is the home of ~/Dropbox and ~/endeavors. nofail: machines boot without it.
# To prevent writes from landing on the NVMe when wd-1T is unplugged, make the three
# empty underlying mountpoint directories immutable once per machine (via a temporary
# non-recursive bind mount of / so wd-1T doesn't need to be unmounted):
#   sudo mkdir -p /mnt/root-check && sudo mount --bind / /mnt/root-check
#   sudo chattr +i /mnt/root-check/media/wd-1T /mnt/root-check/home/jessenieboer/endeavors /mnt/root-check/home/jessenieboer/Dropbox
#   sudo umount /mnt/root-check && sudo rmdir /mnt/root-check
{ pkgs, ... }:
let
  drive = "/media/wd-1T";
  uuid = "83f6ba14-4954-4b83-a927-15dcc581d6bb";
  device = "/dev/disk/by-uuid/${uuid}";
  home = "/home/jessenieboer";
  binds = [
    "${home}/Dropbox"
    "${home}/endeavors"
  ];
  bind = dir: {
    device = "${drive}/${dir}";
    fsType = "none";
    options = [ "bind" "nofail" "x-systemd.requires-mounts-for=${drive}" ];
  };

  wdMount = pkgs.writeShellApplication {
    name = "wd-mount";
    runtimeInputs = [ pkgs.util-linux ];
    text = ''
      if [[ ! -e "${device}" ]]; then
        printf 'wd-1T not found (%s) — is the drive plugged in?\n' "${device}" >&2
        exit 1
      fi
      if ! mountpoint -q "${drive}"; then
        sudo mount "${drive}"
      fi
      for target in ${pkgs.lib.escapeShellArgs binds}; do
        if ! mountpoint -q "$target"; then
          sudo mount "$target"
        fi
      done
      printf 'wd-1T mounted at %s (~/Dropbox, ~/endeavors)\n' "${drive}"
    '';
  };

  wdUmount = pkgs.writeShellApplication {
    name = "wd-umount";
    runtimeInputs = [ pkgs.util-linux ];
    text = ''
      for target in ${pkgs.lib.escapeShellArgs binds} "${drive}"; do
        if mountpoint -q "$target"; then
          sudo umount "$target"
        fi
      done
      printf 'wd-1T unmounted — safe to unplug\n'
    '';
  };
in
{
  fileSystems.${drive} = {
    inherit device;
    fsType = "ext4";
    options = [ "defaults" "noatime" "nofail" ];
  };
  fileSystems."${home}/Dropbox" = bind "Dropbox";
  fileSystems."${home}/endeavors" = bind "endeavors";

  environment.systemPackages = [
    wdMount
    wdUmount
  ];
}
