# MTP is the Media Transfer Protocol and is how many mobile devices (e.g. any
# semi-modern Android) conventionally allow you to transfer files between the
# computer and the device. It also sucks major ass and is very flakey, so
# you just gotta hope that configing stuff here will actually work.

# NOTE: The usual approach for interacting with MTP on Linux is through a FUSE
# mount, and by default there can only be one program "holding" the mount, so
# then other programs can't interact.

{ pkgs, ... }:

{
  # Add libmtp's udev rules so that software using libmtp (e.g. Dolphin) can
  # (hopefully) find and interact with it.
  # libmtp is multi-output and the default (bin) output lacks the udev rules.
  services.udev.packages = with pkgs; [ libmtp.out ];
}
