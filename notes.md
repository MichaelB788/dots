# notes

## tuigreet

first, enable the `greetd` service

```bash
sudo systemctl enable greetd
```

next, configure `/etc/greetd/config.toml` and set `command` to use `tuigreet`

```toml
[terminal]
vt = 1

[default_session]
command = "tuigreet --cmd sway"
user = "greeter"
```

## dark mode

execute this once after install. this only effects gtk4+ applications.

```bash
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark'
```

## virtualization

### fix external storage permissions

edit `/etc/libvirt/qemu.conf` and change the user

```bash
user = "$USER"
```

### network configuration

First, initialize the default NAT configuration using virsh

```bash
sudo virsh net-start default
```

Next, add this line to `/etc/libvirt/network.conf`

```bash
firewall_backend = "iptables"
```
