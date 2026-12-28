{pkgs, ...}: {
  imports = [
    ./hardware-configuration.nix
    ./neovim.nix
  ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.supportedFilesystems.apfs = true;

  zramSwap.enable = true;

  programs.nix-ld.enable = true;

  programs.gnupg.agent = {
    enable = true;
    pinentryPackage = pkgs.pinentry-curses;
  };

  programs.nix-ld.libraries = with pkgs; [
    # Add any missing dynamic libraries for unpackaged programs
    # here, NOT in environment.systemPackages
    glib
    nspr
    nss
    dbus
    atk
    cups
    cairo
    gtk3
    pango
    libX11
    libXcomposite
    libXdamage
    libXext
    libXfixes
    libXrandr
    libxcb
    libXcursor
    libXi
    libXrender
    libXtst
    libXScrnSaver
    libgbm
    expat
    libxkbcommon
    alsa-lib
  ];

  networking.hostName = "nixos";
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

  # Give the active desktop user access to the TOTEM's Vial interface.
  services.udev.packages = [
    (pkgs.writeTextFile {
      name = "totem-vial-udev";
      destination = "/lib/udev/rules.d/70-totem-vial.rules";
      text = ''
        SUBSYSTEM=="hidraw", ATTRS{idVendor}=="3a3c", ATTRS{idProduct}=="0002", IMPORT{builtin}="usb_id", ENV{ID_USB_INTERFACE_NUM}=="01", TAG+="uaccess"
      '';
    })
  ];

  nix.settings.experimental-features = ["nix-command" "flakes"];

  # Fix blurring in electron apps on Wayland
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;
  programs.nm-applet.enable = true;

  # Set your time zone.
  time.timeZone = "Europe/Vienna";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_GB.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "de_AT.UTF-8";
    LC_IDENTIFICATION = "de_AT.UTF-8";
    LC_MEASUREMENT = "de_AT.UTF-8";
    LC_MONETARY = "de_AT.UTF-8";
    LC_NAME = "de_AT.UTF-8";
    LC_NUMERIC = "de_AT.UTF-8";
    LC_PAPER = "de_AT.UTF-8";
    LC_TELEPHONE = "de_AT.UTF-8";
    LC_TIME = "de_AT.UTF-8";
  };

  security.rtkit.enable = true;
  security.pam.services.sddm.enableGnomeKeyring = true;

  services = {
    # Enable the X11 windowing system.
    xserver.enable = true;

    mullvad-vpn.enable = true;
    tailscale.enable = true;

    displayManager = {
      sddm.enable = true;
      sddm.wayland.enable = true;
      defaultSession = "sway";
    };

    upower.enable = true;
    gnome.gnome-keyring.enable = true;

    # Enable CUPS to print documents.
    printing.enable = true;

    # Discover printers advertised on the local network.
    avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
    };

    # Enable sound with pipewire.
    pulseaudio.enable = false;
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      # If you want to use JACK applications, uncomment this
      #jack.enable = true;

      # use the example session manager (no others are packaged yet so this is enabled by default,
      # no need to redefine it in your config for now)
      #media-session.enable = true;
    };

    # Enable touchpad support (enabled default in most desktopManager).
    # services.xserver.libinput.enable = true;

    keyd = {
      enable = true;
      keyboards = {
        default = {
          ids = ["*"];
          settings = {
            main = {
              capslock = "escape";
            };
          };
        };
      };
    };
  };

  virtualisation.docker.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.felix = {
    isNormalUser = true;
    description = "felix";
    extraGroups = ["networkmanager" "wheel" "docker"];
    packages = with pkgs; [
      bitwarden-desktop
      thunderbird
      spotify
      discord
    ];
  };

  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
  };

  xdg.portal = {
    enable = true;
    wlr.enable = true;
    extraPortals = [pkgs.xdg-desktop-portal-gtk];
  };

  nixpkgs.config.allowUnfree = true;

  environment.etc."opt/chrome/policies/managed/extensions.json".text = builtins.toJSON {
    ExtensionInstallForcelist = [
      "dbepggeogbaibhgnhhndojpepiihcmeb;https://clients2.google.com/service/update2/crx"
    ];
  };

  environment.systemPackages = with pkgs; [
    vim
    vscode
    git
    lazygit
    ghostty
    bat
    tldr
    google-chrome
    kitty
    kdePackages.dolphin
    seahorse
    brightnessctl
    playerctl
    lsof
    gcc

    zoom-us

    wl-clipboard
    slurp
    grim

    libreoffice-qt-fresh

    codex
    code-cursor
    claude-code
    antigravity-cli
    t3code

    aws-cdk-cli
    awscli2

    cargo
    rustc
    rustup
    rustfmt

    age

    geteduroam
    openconnect
    wireguard-tools

    uv
    vscode
    bruno
    intellij-idea

    gnupg

    ollama
  ];

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];

  # Allow Expo Go / Metro from devices on the local network.
  networking.firewall.allowedTCPPorts = [3773 8081 19000 19001 19002];
  networking.firewall.allowedUDPPorts = [19000 19001 19002];

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.11"; # Did you read the comment?
}
