#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../guest-guard.sh"
guard
mountpoint=/mnt/lab3-raid
a=$(lab_disk LAB-RAID-A)
b=$(lab_disk LAB-RAID-B)
raid=/dev/md0
[[ $a != "$b" && ! -e $raid && ! -e $mountpoint ]] || fail 'Existing array or mount location.'
run lsblk -o PATH,SIZE,TYPE,SERIAL,FSTYPE
run mkdir "$mountpoint"
run modprobe raid0
run modprobe raid1
run mdadm --create "$raid" --run --level=0 --raid-devices=2 "$a" "$b"
run mdadm --detail "$raid"
run mkfs.ext4 -F -L LAB_RAID0 "$raid"
run mount "$raid" "$mountpoint"
run findmnt --mountpoint "$mountpoint" -o SOURCE,TARGET,FSTYPE
echo '# printf ... > /mnt/lab3-raid/raid0-test.txt'
printf 'RAID0 data\n' > "$mountpoint/raid0-test.txt"
run cat "$mountpoint/raid0-test.txt"
run umount "$mountpoint"
run mdadm --stop "$raid"
run mdadm --zero-superblock "$a" "$b"
run mdadm --create "$raid" --run --level=1 --raid-devices=2 "$a" "$b"
run mdadm --detail "$raid"
if [[ $(</sys/block/md0/md/sync_action) != idle ]]; then
  run mdadm --wait "$raid" || [[ $(</sys/block/md0/md/sync_action) == idle ]]
fi
run mkfs.ext4 -F -L LAB_RAID1 "$raid"
run mount "$raid" "$mountpoint"
run findmnt --mountpoint "$mountpoint" -o SOURCE,TARGET,FSTYPE
echo '# printf ... > /mnt/lab3-raid/raid1-test.txt'
testfile="$mountpoint/raid1-test.txt"
printf 'RAID1 data preserve across simulated failure\n' > "$testfile"
run sync
checksum_before=$(sha256sum "$testfile")
printf '%s\n' "$checksum_before"
run mdadm "$raid" --fail "$b"
run mdadm "$raid" --remove "$b"
run mdadm --detail "$raid"
run cat "$testfile"
checksum_after=$(sha256sum "$testfile")
printf '%s\n' "$checksum_after"
[[ $checksum_before == "$checksum_after" ]]
run mdadm --zero-superblock "$b"
sync_max=/sys/block/md0/md/sync_speed_max
if [[ -w $sync_max ]]; then printf '%s\n' 16000 > "$sync_max"; fi
run mdadm "$raid" --add "$b"
for ((i=0; i<60; i++)); do
  run cat /proc/mdstat
  [[ $(</sys/block/md0/md/degraded) == 0 ]] && break
  sleep 1
done
[[ $(</sys/block/md0/md/degraded) == 0 ]] || fail 'Mirror did not finish rebuilding.'
run mdadm --detail "$raid"
run sha256sum "$testfile"
[[ $(sha256sum "$testfile") == "$checksum_before" ]]
