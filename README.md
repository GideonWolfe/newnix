
# Repo Architecture

- **system/** – operating-system side configuration (modules → roles → profiles).
- **packages/** – reusable package sets grouped by purpose; consumed by system modules/roles.
- **home/** – Home Manager layer (apps/sessions modules aggregated by roles).
- **users/** – per-user definitions (each imports the desired home roles).

# Creating a new host

If I need to get hyper specific, I could add modules individually to build a system

```nix
imports = [
    # This host uses my default user configuration
    ../../users/gideon/default.nix

    ../../system/modules/hardware/bluetooth.nix
    ../../system/modules/hardware/power.nix
    # and so on
];
```

Or, I combine a couple roles that describe the system

```nix
imports = [
    # This host uses my default user configuration
    ../../users/gideon/default.nix

    # This host is a qemu VM (could be changed to hardware.nix if running on bare metal)
    ../../system/roles/vm-qemu.nix

    # This host uses the base configuration
    ../../system/roles/base.nix
    # This host has a desktop environment and UI
    ../../system/roles/desktop.nix
];
```

Or, if we have a commonly reused set of roles such as "full workstation" or "headless server", we can use them directly

```nix
imports = [
    # This host uses my default user configuration
    ../../users/gideon/default.nix

    # Apply a profile that encompasses the above setup
    ../../system/profiles/minimal-desktop.nix
];
```

Once our desired system is designed, we add the appropriate Home Manager roles. In our new host's `default.nix`, we can also have

```nix
# Here we could add our full HM configuration (core is automatically imported)
home-manager.users.gideon.imports = [
    ../../home/roles/desktop.nix
];
```

Now all the heavy HM configs such as GUI app themes will be generated as well.

# Audio production (UMC204HD)

The full-workstation profile imports the reusable
[audio-production role](system/roles/audio-production.nix). Other hosts can
import this role directly to get PipeWire's ALSA/PulseAudio/JACK support,
audio routing tools, and [music-production.nix](packages/music/music-production.nix)
(REAPER, Zrythm, instruments, and effects). The shared PipeWire module enables
RTKit for realtime scheduling.

The role also includes a [REAPER Home Manager module](home/apps/reaper/reaper.nix)
that sets its LV2 search paths to the standard Linux locations plus
`/run/current-system/sw/lib/lv2`. Other preferences remain writable and unchanged.
Close REAPER before rebuilding so it cannot overwrite the updated setting on exit;
rescan LV2 plugins after installing new plugins if they do not appear automatically.

The role requests a 512-frame JACK buffer at 48 kHz (about 10.7 ms per buffer,
not total round-trip latency) and holds the graph quantum at 512 while JACK
clients are running. At 256 frames, UMC playback underruns silenced both REAPER
and desktop audio; switching the running graph to 512 restored playback.
The role also imports the
[UMC204HD hardware module](system/modules/hardware/umc204hd.nix), which disables
WirePlumber idle suspension and USB autosuspend only for this interface.
These device-specific rules have no effect when the interface is absent.
Neither module changes default devices or forces a different interface profile:
the existing **Direct** profile exposes all two inputs and four outputs.

After rebuilding Hades, reboot to start the audio services with the new settings.
In REAPER, select **JACK** as the audio system (launch with `pw-jack reaper` if
needed). Use `qpwgraph` to connect the desired UMC204HD input to a mono recording
track and the DAW's stereo output to the interface's first output pair.
Use headphones connected to the interface for recording; the motherboard-connected
Logitech speakers remain the desktop playback default.

For direct monitoring, use the interface's MIX control toward IN and disable
DAW input monitoring to avoid hearing the signal twice. To hear software guitar
effects, use DAW monitoring and turn MIX toward PB instead.
Start with headphone/monitor levels low. The interface uses the kernel's existing
`snd_usb_audio` driver; no vendor driver or separate JACK server is needed.

If you hear dropouts, watch `pw-top` for increasing ERR counters. To test a larger
buffer live, run `pw-metadata -n settings 0 clock.force-quantum 1024`; restore the
configured JACK policy with `pw-metadata -n settings 0 clock.force-quantum 0`.
This temporarily affects the entire audio graph. Verify realtime scheduling
with `ps -T -C pipewire -o comm,cls,rtprio` (the audio data thread should use FF
with a realtime priority). Test a short recording and playback before a session;
latency and dropout-free operation must be checked under your actual plugin load.
