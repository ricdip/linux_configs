{
  pkgs,
  lib,
  consts,
  ...
}:
let
  # Notifier executed by smartd when a SMART warning fires (`-M exec`).
  # The built-in x11 notifier does not work on Wayland (niri), so instead we:
  #   1. always record the warning in the journal (works even with nobody
  #      logged in, e.g. during the scheduled nightly self-tests);
  #   2. broadcast it to any open terminals with `wall`;
  #   3. push a desktop notification to every active graphical session.
  # smartd runs this as root, so we reach each user's session bus explicitly
  # (via runuser + DBUS_SESSION_BUS_ADDRESS), which is Wayland- and X11-friendly.
  # smartd exposes the warning details through SMARTD_* environment variables.
  smartdNotifier = pkgs.writeShellScript "smartd-notify" ''
    export PATH=${
      lib.makeBinPath [
        pkgs.systemd
        pkgs.libnotify
        pkgs.util-linux
        pkgs.coreutils
      ]
    }

    device="''${SMARTD_DEVICE:-unknown device}"
    summary="S.M.A.R.T. warning on $device"
    body="''${SMARTD_MESSAGE:-A SMART problem was detected.}"

    # 1. system journal (always, even with no graphical session)
    printf '%s: %s\n' "$summary" "$body" | systemd-cat -t smartd -p err

    # 2. broadcast to open terminals
    printf '%s: %s\n' "$summary" "$body" | wall 2>/dev/null || true

    # 3. desktop notification to every active (Wayland or X11) session
    loginctl list-users --no-legend | while read -r uid user _; do
      bus="/run/user/$uid/bus"
      [ -S "$bus" ] || continue
      runuser -u "$user" -- \
        env DBUS_SESSION_BUS_ADDRESS="unix:path=$bus" \
            XDG_RUNTIME_DIR="/run/user/$uid" \
        notify-send -a smartd -u critical "$summary" "$body" || true
    done
  '';
in
{
  services.smartd = {
    enable = consts.system.smartd.enable;
    autodetect = false;
    devices = [
      {
        device = consts.system.smartd.hdd;
        # -o enable/disable SMART automatic offline testing
        # -S enable/disable attribute autosave
        # -n standby,q: check device unless it is in sleep or standby mode, do not write log message
        # -s T/MM/DD/d/HH: run tests at scheduled times (S: short self test; L: long self test)
        # -m root -M exec <notifier>: on a warning, run our custom notifier instead of sending mail
        #   (append `-M test` here to also fire a test notification on every smartd startup)
        options = ''
          -o on -S on -n standby,q -s (S/../(08|22)/./22|L/../(01|15)/./18) -m root -M exec ${smartdNotifier}
        '';
      }
    ];
    # Built-in notifiers are disabled: the custom `-M exec` notifier above
    # handles journal + wall + Wayland/X11 desktop notifications instead.
    notifications = {
      x11.enable = false;
      wall.enable = false;
      mail.enable = false;
    };
  };
}
