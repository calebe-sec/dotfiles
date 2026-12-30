# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{config, pkgs, ... }:

let
  # Tema próprio do SDDM (pasta ./sddm-nixhud ao lado deste arquivo)
  sddm-nixhud = pkgs.stdenvNoCC.mkDerivation {
    pname = "sddm-nixhud";
    version = "1.0";
    src = ./sddm-nixhud;
    installPhase = ''
      mkdir -p $out/share/sddm/themes/nixhud
      cp -r . $out/share/sddm/themes/nixhud/
      ln -s /var/lib/nixhud/theme.conf.user $out/share/sddm/themes/nixhud/theme.conf.user
    '';
  };
in
{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  
  boot.kernelParams = [
   "video.use_native_backlight=1"
  ];

  boot.kernel.sysctl = {

   # Proteção spoofing
   "net.ipv4.conf.all.rp_filter" = 1;
   "net.ipv4.conf.default.rp_filter" = 1;

   # Não aceitar redirects ICMP
   "net.ipv4.conf.all.accept_redirects" = 0;
   "net.ipv6.conf.all.accept_redirects" = 0;

   # Não enviar redirects
   "net.ipv4.conf.all.send_redirects" = 0;

   # Proteção SYN flood
   "net.ipv4.tcp_syncookies" = 1;

   # Ignorar source routing
   "net.ipv4.conf.all.accept_source_route" = 0;
   "net.ipv6.conf.all.accept_source_route" = 0;

   # Log de pacotes suspeitos
   "net.ipv4.conf.all.log_martians" = 1;

   # Randomização
   "kernel.randomize_va_space" = 2;
  };
  
  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.
  
  hardware.graphics = {
   enable = true;
  };
  services.xserver.videoDrivers = [ "amdgpu" ];

  services.pipewire = {
    enable = true;
    pulse.enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
  };

  security.sudo.extraConfig = ''
    Defaults timestamp_timeout=30
  '';

  security.rtkit.enable = true;
  
  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  networking.firewall = {
   enable = true;

   # Bloqueia tudo por padrão
   allowedTCPPorts = [ ];
   allowedUDPPorts = [ ];

   # Discord, browsers e apps comuns funcionam sem abrir portas
   allowPing = false;

   # Logs moderados
   logRefusedConnections = true;
   logRefusedPackets = false;
   logRefusedUnicastsOnly = true;

   # Proteções extras
   checkReversePath = "strict";

   # Steam/serviços de descoberta desligados
   allowedTCPPortRanges = [ ];
   allowedUDPPortRanges = [ ];
  };

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "America/Recife";

  # Select internationalisation properties.
  i18n.defaultLocale = "pt_BR.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "pt_BR.UTF-8";
    LC_IDENTIFICATION = "pt_BR.UTF-8";
    LC_MEASUREMENT = "pt_BR.UTF-8";
    LC_MONETARY = "pt_BR.UTF-8";
    LC_NAME = "pt_BR.UTF-8";
    LC_NUMERIC = "pt_BR.UTF-8";
    LC_PAPER = "pt_BR.UTF-8";
    LC_TELEPHONE = "pt_BR.UTF-8";
    LC_TIME = "pt_BR.UTF-8";
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "altgr-intl";
  };

  # Configure console keymap
  console.keyMap = "dvorak";

  
  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.catombo = {
    isNormalUser = true;
    description = "Calebe";
    extraGroups = [ "networkmanager" "wheel" "wireshark" "docker" ];
    packages = with pkgs; [];
  };
  
  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  #flake
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  
  #Docker
  virtualisation.docker.enable = true;
  environment.etc."hypr-plugins/libhyprscrolling.so".source = "${pkgs.hyprlandPlugins.hyprscrolling}/lib/libhyprscrolling.so";
  systemd.tmpfiles.rules = [ "d /var/lib/nixhud 0755 catombo users -" ];
  #users.extraGroups.vboxusers.members = [ "catombo" ];
  
  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [

  
  # =========================
  # 🖥️ TERMINAL / DEV
  # =========================
  kitty
  git
  neovim
  wget

  # =========================
  # 🌐 BROWSERS
  # =========================
  brave
  firefox

  # =========================
  # 🪟 WAYLAND / HYPRLAND
  # =========================
  rofi
  libnotify
  eww
  quickshell

  hyprpaper
  hyprlock
  hypridle
  grim
  slurp
  wl-clipboard
  cliphist

  # =========================
  # 📁 FILE MANAGER
  # =========================
  kdePackages.dolphin

  # =========================
  # 🎵 MEDIA
  # =========================
  mpv
  vlc
  imv
  feh
  mpvpaper
  obs-studio
  playerctl
  cava

  # =========================
  # 🎨 UI / THEMING
  # =========================
  bibata-cursors
  sddm-nixhud

  # =========================
  # 🔊 AUDIO / SYSTEM
  # =========================
  pavucontrol
  networkmanagerapplet # nm-connection-editor (clique na rede)
  brightnessctl

  # =========================
  # 🧰 UTILIDADES
  # =========================
  fastfetch
  imagemagick
  swww
  matugen

  # =========================
  # 🐍 PYTHON (scripts)
  # =========================
  (python3.withPackages (ps: with ps; [
    psutil
    requests
    pip
  ]))

  # =========================
  # 📝 APPS GERAIS
  # =========================
  gedit
  discord
  vscode-fhs
  p7zip
  unrar
  git
  gh
    

  # =========================
  # 🛡️ CYBERSEC / PENTEST
  # =========================
  nmap
  metasploit
  wireshark
  john
  metasploit
  netcat
  thc-hydra
  traceroute
  net-tools
  curl
  wget  
  pdfid
  pdf-parser
  burpsuite

  # =========================
  # 🌐 VPN / PRIVACIDADE
  # =========================
  openvpn

  # =========================
  # 🎭 TERMINAL FUN
  # =========================
  unimatrix
  hollywood
  tty-clock

  # =========================
  # 📝 OFFICE / DOCUMENTOS
  # =========================
  onlyoffice-desktopeditors

  # =========================
  # 🔤 FONTES MICROSOFT
  # =========================
  corefonts
  vista-fonts

  # =========================
  # 📄 PDF TOOLS
  # =========================
  kdePackages.okular
  pdfarranger

  # =========================
  # 📚 NOTAS / ORGANIZAÇÃO
  # =========================
  obsidian

  # =========================
  # 🌐 IA
  # =========================
  antigravity-fhs
  ollama
  
  ];

  fonts.packages = with pkgs; [

    # =========================
    # 🔤 FONTES DO SISTEMA
    # =========================
    corefonts
    vista-fonts
    inter
    nerd-fonts.fira-code
    font-awesome
 ];
 
  #syncthing for obsidian conect in my phone
  
  services.syncthing = {
    enable = true;
    user = "catombo";
    dataDir = "/home/catombo";
    configDir = "/home/catombo/.config/syncthing";
    openDefaultPorts = true;
  };
  
  services.hardware.openrgb = {
   enable = true;
   motherboard = "amd";
  };

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.11"; # Did you read the comment?
  
  #wireshark:
  programs.wireshark.enable = true;
  

  #colocando o hypland
  programs.hyprland.enable = true;
 
  #graphic login
  services.xserver.enable = true;
   services.displayManager = {
    sddm = {
      enable = true;
      wayland.enable = true;
      package = pkgs.kdePackages.sddm; # greeter em Qt6
      theme = "nixhud";
    };

    defaultSession = "hyprland";
  };
  services.dbus.enable = true;

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
   };   

  xdg.portal = {
   enable = true;
   wlr.enable = true;
   extraPortals = with pkgs; [
     xdg-desktop-portal-hyprland
     xdg-desktop-portal-gtk
    ];
   }; 
 
  # Ollama AI
  services.ollama = {
    enable = true;
  };
}
 
