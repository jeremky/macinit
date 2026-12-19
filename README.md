# macinit

This script automates setting up macOS: it installs [Homebrew](https://brew.sh/)
along with the CLI and macOS apps listed in dedicated files, and applies a few
system settings.

## Features

| Function          | Description                                                  |
| ----------------- | ------------------------------------------------------------ |
| `disable_dsstore` | disables the creation of `.DS_Store` files on network shares |
| `configure_sshd`  | hardens the OpenSSH server                                   |
| `install_brew`    | installs Homebrew if it is missing                           |
| `install_cli`     | installs the CLI apps listed in `cli.cfg`                    |
| `install_cask`    | installs the macOS apps listed in `apps.cfg` (casks)         |

> [!IMPORTANT]
> `disable_store` and `configure_sshd` call `sudo` and will ask for your password.
>
> `configure_sshd` writes its config to `/etc/ssh/sshd_config.d/000-sshd.conf`
> and disables password login: import your ed25519 key before enabling sshd
> in macOS System Settings.
>
> `install_cli` and `install_cask` need `brew` in your `PATH`: keep
> `install_brew` before them in `config.cfg`.

## Configuration

```txt
config/
├── config.cfg   functions to run, in order
├── cli.cfg      CLI apps
└── apps.cfg     macOS apps (casks)
```

Comment out the functions you don't want to use in `config.cfg`, and edit
`cli.cfg` and `apps.cfg` to suit your needs.

> Lines starting with `#` are ignored

## Usage

1. Download or clone this repository

   ```bash
   git clone https://github.com/jeremky/macinit.git
   cd macinit
   ```

2. Edit the files in `config` (see above)

3. Run the script as a regular user

   ```bash
   ./macinit.sh                  # runs config/config.cfg
   ./macinit.sh install_cli      # runs a single function
   ```
