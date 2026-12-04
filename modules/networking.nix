# Networking: hostname, NetworkManager and firewall.
#
# Port 5432 (PostgreSQL) is opened ONLY on the tailscale0 interface, so it is
# reachable from the tailnet and never exposed to the LAN or the internet.
# The poker database listens behind it.

{ ... }:

{
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  # Wi-Fi power saving OFF. This is not a battery-vs-speed preference on a
  # desktop, it is a latency fix.
  #
  # The adapter (Realtek RTL8812AU, driver rtw88_8812au) was sleeping between
  # packets, which turned every round trip into a wait for the next wake-up.
  # Measured on 2026-12-04 with power save on, over an excellent -32 dBm link
  # with zero dropped packets and zero retries:
  #
  #   ping 192.168.1.1 (the router, one hop)  min 3.0  avg 61.9  max 150.9 ms
  #   ping 192.168.1.52 (the Pi, LAN)         min 4.7  avg 111.3 max 212.3 ms
  #   ping rpi via tailscale                  min 6.6  avg  87.0 max 175.8 ms
  #
  # A `min` of 3 ms against an average of 62 is the signature: the link is
  # fast when awake and asleep the rest of the time. It made PokerTracker
  # crawl, because its HUD issues many small queries per hand against the
  # database on `rpi` and each one paid that penalty.
  #
  # NetworkManager's default is `0 (default)`, which defers to the driver --
  # and rtw88 enables power save. Setting it false makes the choice explicit.
  networking.networkmanager.wifi.powersave = false;

  # Port 5432 (PostgreSQL) is opened ONLY on the tailscale0 interface, so it is
  # reachable from the tailnet and never exposed to the LAN or the internet.
  # The poker database listens behind it.
  networking.firewall.interfaces."tailscale0".allowedTCPPorts = [ 5432 ];
}
