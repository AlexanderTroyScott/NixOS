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
    # (Screen now stays on until the suspend below; its timeout was shortened
    # to 5min to compensate for the lost DPMS blanking.)
    # listener {
    #   timeout = 380                           # 5.5min
    #   on-timeout = hyprctl dispatch dpms off  # screen off when timeout has passed
    #   on-resume = hyprctl dispatch dpms on    # screen on when activity is detected after timeout has fired.
    # }

    listener {
      timeout = 300                           # 5min
      on-timeout = systemctl suspend          # suspend pc
    }
  '';
}
