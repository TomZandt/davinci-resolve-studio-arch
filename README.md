# davinci-resolve-arch

One command to install **DaVinci Resolve Studio** on Arch-based Linux (built and tested on [Omarchy](https://omarchy.org)).

> **Who this is for: Studio users.** Blackmagic's Studio download page has a **Download Only** button that needs no registration details, and that's what makes the automatic download possible. The free edition has no such button (only **Register & Download**), so it can't be automated and isn't covered. If you have a Studio licence (key, dongle or Blackmagic Cloud), this works for you.

```bash
git clone https://github.com/TomZandt/davinci-resolve-arch
cd davinci-resolve-arch
./install.sh --dry-run   # see what it will do
./install.sh
```

## Why this exists

The `davinci-resolve-studio` AUR package can't download Resolve for you: Blackmagic's links are signed and short-lived, so the package expects you to fetch the zip by hand and drop it next to the PKGBUILD. With an AUR helper (`yay`, `paru`, `omarchy update`) that means every update fails with:

```
curl: (3) URL rejected: Bad file:// URL
```

This repo fixes that without touching the package.

## What it does

1. **Download agent.** A small [makepkg download agent](https://man.archlinux.org/man/makepkg.conf.5#OPTIONS) for `file://` sources. It does what Blackmagic's **Download Only** button does: asks their site for a fresh link, then downloads the zip. No registration details are sent. It looks the version up each time, so there is nothing to bump. A zip already in `~/Downloads` is used instead. Every other source downloads exactly as before.
2. **OpenCL driver.** Installs `opencl-nvidia` on NVIDIA systems; tells you what to install on AMD.
3. **The package.** Builds and installs the standard `davinci-resolve-studio` from the AUR with your helper.
4. **Two licence fixes** Resolve needs on Arch, otherwise activation fails with "Cannot validate license key":
   - `/etc/pki/tls/certs/ca-bundle.crt` (the path Resolve expects) symlinked to `/etc/ssl/certs/ca-certificates.crt`
   - `/opt/resolve/.license` owned by your user

After install, `yay -Syu` / `omarchy update aur pkgs` update Resolve with no manual download.

## Things to know

- **Studio only, by design.** Blackmagic offers "Download Only" for Studio but not for the free edition, whose download requires the registration form. So the free edition isn't automated: the agent says so and tells you to download by hand. You still need a Studio licence (key, dongle or Blackmagic Cloud) to run Resolve Studio.
- **Unofficial.** Not affiliated with or endorsed by Blackmagic Design. DaVinci Resolve is their trademark and software. This repo contains none of it.
- **Blackmagic's terms.** The agent sends the same no-details request their Download Only button sends. I couldn't find their website terms of use and can't promise that scripting it is within them, so use your own judgement. The AUR package maintainer has deliberately kept downloads manual; this repo respects that by living entirely in your own makepkg config.
- **It can break.** It depends on Blackmagic's download API, which they can change. If it does, the agent fails with a clear message and you download by hand into `~/Downloads`, exactly as before.
- **AAC audio** (phones, many cameras) doesn't decode in Resolve on Linux. The separate `davinci-resolve-studio-aacfix` AUR package addresses that; it conflicts with the standard one, so `install.sh` stops if it finds it.
- **Tested:** Omarchy (Arch), NVIDIA RTX 3070 Ti, Resolve Studio 21.2.2. Reports for AMD and other distros welcome.

## Uninstall

```bash
./uninstall.sh                          # removes the agent and its makepkg config
sudo pacman -Rns davinci-resolve-studio # removes Resolve itself
```

## Contributing

Issues and pull requests welcome, especially AMD/Intel notes, other Arch derivatives, and fixes if Blackmagic changes their API. `BMD_DRY_RUN=1` makes the agent resolve the link and print it (without its signature) without downloading 11 GB, which is handy for testing.

---

Co-written with Claude (Anthropic) and reviewed and tested by a human.

## License

MIT, see [LICENSE](LICENSE).
