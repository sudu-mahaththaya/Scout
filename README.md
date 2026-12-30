# Throne Scout

A Blood app that finds free proxy configs and a working **SNI** for them, then sends the best one to
[Throne for Blood](../throne-blood). Configs come from
[0xRadikal/Free-v2ray-Configs](https://github.com/0xRadikal/Free-v2ray-Configs).

- Built on `pkg/ui` from [anomalyco/blood](https://github.com/anomalyco/blood) (Blood 0.0.27).
- Same Obsidian Glass shell as Throne for Blood: sidebar, dark/light, six accents, cards, modal
  settings sheet, toasts, status bar.
- Needs `curl` on the PATH. Scout uses it to fetch lists and test TLS + SNI. It starts `curl`
  directly, without a shell.

## Run it

```bash
cd throne-scout
blood check
blood lint
blood test      # 24 tests: parser, SNI rewrite, candidates, test output, helpers
blood build     # writes ./scout
./scout
```

The toolchain setup (`BLOOD_CC` wrapper, Clang headers, `libwgpu_native.so` under `~/.local`) is the
same as for the Blood template. See [`../template-blood/README.md`](../template-blood/README.md).

## Platforms

| Platform | State | How |
|---|---|---|
| Linux x64 | Built and runs | `blood build --release -o dist/scout-linux-x64` (prebuilt in `dist/`) |
| Windows x64 | Source is ready; build on Windows | Calls `curl.exe` directly (no `sh`), writes to `NUL`, falls back to `USERPROFILE` for the home folder. Blood on Windows is experimental: install Blood on Windows, put `curl.exe` on PATH, then run `blood build --release -o dist/scout-windows-x64.exe`. |
| Linux arm64, macOS | Build on that system | `blood build --release` on that machine |
| Android, iOS | Not supported | `pkg/ui` mobile targets use a different app model, and phones do not let apps run `curl`. This needs a port, not only a build flag. |

A Windows or mobile build was not made or tested here (this machine is Linux x64 and has no Windows
cross-compiler or Android SDK).

## What it does

1. **SNI setup.** Pick your Sri Lanka ISP: Dialog, SLT-Mobitel, Hutch, or Airtel.
   - **Auto** mode tries your own SNI (optional), then the ISP preset domains, then common Sri Lanka
     services, then the config's own SNI.
   - **Fixed** mode tries only your SNI.
2. **Source.** Top 100, Iran, Verified, Fast, Secure, Light (plain or base64 lists from the
   repository), or a custom URL.
3. **Find working config.** Scout fetches the list if it is empty, then tests TLS configs one at a
   time with `curl`:
   `curl --insecure --resolve <sni>:<port>:<host> https://<sni>:<port>/`.
   The server gets a TLS handshake and HTTP request with the candidate SNI. The first domain that
   gives an HTTP reply wins. The link is rewritten with that SNI (`sni=` and `host=` for VLESS and
   Trojan; `sni` and `host` JSON fields for VMess).
4. **Import to Throne.** **Send to Throne** writes the rewritten link to
   `~/.config/throne-blood/inbox.txt`. On the next start, Throne for Blood adds it as a profile and
   clears the file. Scout replaces the file on each send, so send one config at a time.

Sri Lanka presets (`ISP_CANDIDATES` and `COMMON_CANDIDATES` in `src/model.blood`):

| ISP | Candidate domains |
|---|---|
| Dialog | dialog.lk, genie.lk, wow.lk, hitad.lk, dialogtv.lk |
| SLT-Mobitel | slt.lk, mobitel.lk, sltmobitel.lk, peotv.com, my.slt.lk |
| Hutch | hutch.lk |
| Airtel | airtel.lk |
| Common services | gov.lk, boc.lk, peoplesbank.lk, commercialbank.lk |

These are **candidates only**. Zero-rated domains depend on your package, and operators change or
block them. Edit the constants to match your package.

## Screens

| Page | What it shows |
|---|---|
| Finder | Free SNI card (mode, ISP chips, SNI input, try order), source card (Find working config / Fetch / Stop, progress, stop-at-first, test limit), working-config banner, config table, selected-config card with the link |
| Sources | Built-in lists with Use buttons and a custom URL card |
| Guide | How SNI free access works, steps, Sri Lanka presets, limits, fair-use note |
| Settings | Dark/light, six accents, about |

## What is real and what is not

Real:

- HTTPS fetch of the config lists with `curl` (15 s / 20 s limits).
- Parsing of plain and base64 lists, keeping VLESS, VMess, Trojan, and SS links. The table keeps the
  first 150 links; counts show the total.
- SNI rewrite of VLESS/Trojan query values and VMess JSON fields.
- TLS + SNI reachability test with `curl --resolve`: DNS name, TCP connect, TLS handshake with the
  chosen SNI, HTTP status, and TLS handshake time.
- Inbox write and the Throne import file.

Not real / not done:

- **No proxy protocol test.** Scout does not run VLESS, VMess, Trojan, or SS. A config can pass the
  TLS/SNI test and still fail to log in or carry traffic inside Throne. Start the engine in Throne to
  confirm.
- **No billing check.** Only your operator knows which domains are zero-rated for your package.
- Shadowsocks links have no SNI and are marked Skipped. REALITY links are skipped because they need
  a fixed SNI.
- Each test blocks the UI for up to about 3 s (one `curl` run). The scan goes one config at a time,
  so a large limit or many dead servers takes time. Stop cancels the scan.
- The list and settings are held in memory only; Scout starts empty on each run.

## Structure

```
throne-scout/
  package.blood        caps: Env, Fs, Process, Stdio
  src/
    main.blood         State, Msg, on(), fetch/test/inbox helpers, shell, scan flow
    model.blood        list parser, SNI rewrite, ISP presets, curl test parse (pure)
    theme.blood        Obsidian Glass tokens (from template-blood)
    widgets.blood      buttons, inputs, badges, toggles, progress (from template-blood)
    kit.blood          Scout widgets (chips, check row, dots, tones)
    views/finder.blood SNI card, source card, result banner, table, selected card
    views/sources.blood
    views/guide.blood
    views/settings.blood
    model_tests.blood  24 tests
```

## Credits

- Configs: [0xRadikal/Free-v2ray-Configs](https://github.com/0xRadikal/Free-v2ray-Configs).
- Design and shell: Obsidian Glass from this workspace's Blood template.
- Companion app: [Throne for Blood](../throne-blood) (UI rebuild of
  [throneproj/Throne](https://github.com/throneproj/Throne)).
