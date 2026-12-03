#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../guest-guard.sh"
guard
target=/mnt/lab3-ext4
state=/var/lib/lab3-ext4-boot
case ${1-} in
prepare)
  [[ ! -e $state ]] || fail 'Previous run already found.'
  run cat /etc/fstab
  run lsblk -o PATH,SIZE,TYPE,SERIAL,FSTYPE,MOUNTPOINTS
  disk=$(lab_disk LAB-FSTAB)
  part="${disk}1"
  printf '# printf "label: gpt\\n, , L\\n" | sfdisk %q\n' "$disk"
  printf 'label: gpt\n, , L\n' | sfdisk "$disk"
  udevadm settle
  run sfdisk -d "$disk"
  run mkfs.ext4 -L LAB3_EXT4 "$part"
  run mkdir "$target"
  run mount "$part" "$target"
  run findmnt --mountpoint "$target" -o SOURCE,TARGET,FSTYPE
  echo '# printf ... > /mnt/lab3-ext4/first.txt; printf ... > /mnt/lab3-ext4/second.txt'
  printf 'Persistent test 1\n' > "$target/first.txt"
  printf 'Persistent test 2\n' > "$target/second.txt"
  run ls -la "$target"
  run umount "$target"
  run ls -la "$target"
  [[ ! -e $target/first.txt && ! -e $target/second.txt ]]
  run blkid "$part"
  uuid=$(blkid -s UUID -o value "$part")
  [[ $uuid =~ ^[0-9a-f-]+$ ]]
  run cp -p /etc/fstab /etc/fstab.pre-lab3
  printf 'UUID=%s %s ext4 defaults 0 2\n' "$uuid" "$target" >> /etc/fstab
  run grep "$uuid" /etc/fstab
  run findmnt --verify --verbose --tab-file /etc/fstab
  run cat /proc/sys/kernel/random/boot_id
  cat /proc/sys/kernel/random/boot_id > "$state"
  ;;
verify)
  [[ -s $state ]] || fail 'Preparation not found.'
  before=$(<"$state"); after=$(</proc/sys/kernel/random/boot_id)
  printf 'Boot ID before: %s\nBoot ID after:  %s\n' "$before" "$after"
  [[ $before != "$after" ]] || fail 'Guest has not rebooted.'
  run findmnt --mountpoint "$target" -o SOURCE,TARGET,FSTYPE,OPTIONS
  run ls -la "$target"
  run cat "$target/first.txt" "$target/second.txt"
  ;;
*) fail 'Usage: check.sh prepare|verify';;
esac
