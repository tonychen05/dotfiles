# System configuration

This package contains system-wide configuration that cannot be installed by the
home-targeted Stow installer.

Install the Hyprland lid policy with sudo:

```sh
sudo install -Dm644 \
  /home/tony/dotfiles/systemd/etc/systemd/logind.conf.d/hyprland-lid.conf \
  /etc/systemd/logind.conf.d/hyprland-lid.conf
```

Reboot to apply the policy. Do not restart `systemd-logind` from the graphical
session, because it can terminate the session.
