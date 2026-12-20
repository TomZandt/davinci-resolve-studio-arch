# DaVinci Resolve **Studio** on Arch Linux

*(For the paid **Studio** edition only, not the free version.)*

One command to install **DaVinci Resolve Studio** on Arch-based Linux: Arch, CachyOS, EndeavourOS, Garuda and [Omarchy](https://omarchy.org) (built and tested on Omarchy): it sets up the [`davinci-resolve-studio`](https://aur.archlinux.org/packages/davinci-resolve-studio) AUR package with the download automated.

> **Who this is for: DaVinci Resolve Studio users only.** Blackmagic's Studio download page has a **Download Only** button that needs no registration details, and that's what makes the automatic download possible. The free edition has no such button (only **Register & Download**), so it can't be automated and isn't covered. If you have a Studio licence (key, dongle or Blackmagic Cloud), this works for you.

```bash
git clone https://github.com/TomZandt/davinci-resolve-studio-arch
cd davinci-resolve-studio-arch
./install.sh --dry-run   # see what it will do
./install.sh
```

## How this relates to the AUR package

This repo does **not** contain or build DaVinci Resolve. It sits on top of the [`davinci-resolve-studio`](https://aur.archlinux.org/packages/davinci-resolve-studio) AUR package, maintained by Muflone and contributors, which does the actual packaging. I'm not affiliated with that package, and the maintainer deliberately keeps the download manual. The only things added here are the download step and two licence fixes, all in your own makepkg config.

**Problems with the package itself (build errors, Resolve not starting) belong on its AUR page. Problems with the automatic download or the install script belong here.**

## Why this exists

The `davinci-resolve-studio` AUR package can't download Resolve for you: Blackmagic's links are signed and short-lived, so the package expects you to fetch the zip by hand and drop it next to the PKGBUILD. With an AUR helper (`yay`, `paru`, `omarchy update`) that means every update fails with:

```
curl: (3) URL rejected: Bad file:// URL
```

This repo fixes that without touching the package.

## What it does

1. **Download agent.** A small [makepkg download agent](https://man.archlinux.org/man/makepkg.conf.5#OPTIONS) for `file://` sources. It does what Blackmagic's **Download Only** button does: asks their site for a fresh link, then downloads the zip. No name, email or other registration details are sent (see "Blackmagic's terms" below for exactly what is). It looks the version up each time, so there is nothing to bump. A zip already in `~/Downloads` is used instead. Every other source downloads exactly as before.
2. **OpenCL driver.** Installs `opencl-nvidia` on NVIDIA systems; tells you what to install on AMD.
3. **The package.** Builds and installs the standard `davinci-resolve-studio` from the AUR with your helper.
4. **Two licence fixes** Resolve needs on Arch, otherwise activation fails with "Cannot validate license key":
   - `/etc/pki/tls/certs/ca-bundle.crt` (the path Resolve expects) symlinked to `/etc/ssl/certs/ca-certificates.crt`
   - `/opt/resolve/.license` owned by your user

After install, `yay -Syu` / `omarchy update aur pkgs` update Resolve with no manual download.

## Requirements

An Arch-based system with `pacman`, an AUR helper (`yay` or `paru`), `base-devel` (for `makepkg`), `curl` and `python3`. The installer checks for `makepkg`, `curl`, `python3` and the helper, and says what's missing. Nothing in it is specific to Omarchy: the download agent only needs `curl` and `python3`, and the rest is plain pacman, makepkg and sudo. It has only been tested on Omarchy so far. Arch, CachyOS, EndeavourOS and Garuda should work the same way (they're all Arch with `pacman`, and CachyOS and EndeavourOS ship an AUR helper by default), but I haven't tried them yet. If you do, an issue saying what worked or didn't is very welcome. On Manjaro, AUR packages are riskier because its repos lag Arch's, so check the package's `depends` first.

## Things to know

- **Studio only, by design.** Blackmagic offers "Download Only" for Studio but not for the free edition, whose download requires the registration form. So the free edition isn't automated: the agent says so and tells you to download by hand. You still need a Studio licence (key, dongle or Blackmagic Cloud) to run Resolve Studio.
- **Unofficial.** Not affiliated with or endorsed by Blackmagic Design. DaVinci Resolve is their trademark and software. This repo contains none of it.
- **Blackmagic's terms.** The agent sends the same request their Download Only button sends: no registration details, but the body includes `"policy": true` (the button's acceptance of their policy), and it sets a browser-style User-Agent plus `Origin` and `Referer` headers because the API rejects requests without them. So it does tick that box on your behalf; read Blackmagic's policy yourself first. I couldn't find their website terms of use and can't promise that scripting it is within them, so use your own judgement. The AUR package maintainer has deliberately kept downloads manual; this repo respects that by living entirely in your own makepkg config.
- **Integrity.** The AUR package pins a sha256 for the Resolve zip, so a wrong or tampered download fails the build. The AUR package itself is third-party code: review its PKGBUILD when your helper offers to, as with any AUR package.
- **sudo.** `install.sh` uses sudo for `pacman` (opencl-nvidia on NVIDIA), creating the CA-bundle symlink, and `chown`ing `/opt/resolve/.license` to your user (that is the licence fix: it lets Resolve write its licence there, so that folder is user-writable). Use `--dry-run` to see each command first. If an update ever resets that folder's owner, re-run `./install.sh`.
- **Every makepkg build.** The agent handles every `file://` source for your user's makepkg runs, not only Resolve (anything else downloads exactly as stock). The config entry is skipped if the agent file is missing, so root or clean-chroot builds are unaffected.
- **It can break.** It depends on Blackmagic's download API, which they can change. If it does, the agent fails with a clear message and you download by hand into `~/Downloads`, exactly as before.
- **AAC audio** (phones, many cameras) doesn't decode in Resolve on Linux. The separate `davinci-resolve-studio-aacfix` AUR package addresses that; it conflicts with the standard one, so `install.sh` stops if it finds it.
- **Tested:** Omarchy (Arch), NVIDIA RTX 3070 Ti. Updated Resolve Studio 21.2 → 21.2.2 through `omarchy update aur pkgs` and it launches. The live download lookup was tested separately, and a clean first install with no zip on disk has not been run yet. Reports for AMD, plain Arch and other Arch-based distros welcome.

## Uninstall

```bash
./uninstall.sh                          # removes the agent and its makepkg block (keeps a timestamped .bak of the config)
sudo pacman -Rns davinci-resolve-studio # removes Resolve itself
```

## Contributing

Issues and pull requests welcome, especially AMD/Intel notes, other Arch derivatives, and fixes if Blackmagic changes their API. `BMD_DRY_RUN=1` makes the agent resolve the link and print it (without its signature) without downloading 11 GB, which is handy for testing.

---

Co-written with Claude (Anthropic) and reviewed and tested by a human.

## License

MIT, see [LICENSE](LICENSE).
