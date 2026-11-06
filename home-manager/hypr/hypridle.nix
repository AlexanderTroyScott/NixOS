{pkgs, ...}: {
  home.packages = with pkgs; [
    hypridle
  ];

  xdg.configFile."hypr/hypridle.conf".text = ''
    listener {
      timeout = 300                           # 5min
      on-timeout = hyprlock                   # lock screen when timeout has passed
      on-resume = notify-send "Welcome back!" # notification activity is detected after timeout has fired.
    }

    # DISABLED: DPMS off/on transitions kill Hyprland 0.57.x (aquamarine
    # 0.15-0.16 regression) - the compositor hangs/dies silently and
    # start-hyprland restarts it in safe mode. No crash report or coredump.
    # Tracked upstream: hyprwm/Hyprland discussions #16840 and #16801.
    # Reproduces on both 0.57.0/aq 0.15.1 and 0.57.1/aq 0.16.0, so updating
    # won't help - re-enable this listener once upstream fixes it.
    # (Screen blanking is approximated by the backlight listener below.)
    # listener {
    #   timeout = 380                           # 5.5min
    #   on-timeout = hyprctl dispatch dpms off  # screen off when timeout has passed
    #   on-resume = hyprctl dispatch dpms on    # screen on when activity is detected after timeout has fired.
    # }

    # Turn the backlight off instead of using DPMS (safe from the regression
    # above). brightnessctl --save/--restore remembers the previous level in
    # $XDG_RUNTIME_DIR.
    listener {
      timeout = 300                                                      # 5min
      on-timeout = ${pkgs.brightnessctl}/bin/brightnessctl -c backlight --save set 0
      on-resume = ${pkgs.brightnessctl}/bin/brightnessctl -c backlight --restore
    }

    listener {
      timeout = 1800                          # 30min
      on-timeout = systemctl suspend          # suspend pc
    }
  '';
}
