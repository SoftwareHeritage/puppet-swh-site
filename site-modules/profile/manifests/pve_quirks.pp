# Quirks for Proxmox hypervisors
class profile::pve_quirks {
  # Work around https://bugs.debian.org/cgi-bin/bugreport.cgi?bug=1110985: Proxmox upgrades apparmor, so the profiles shipped by Debian packages for the older apparmor ABI don't always work.
  file {[
    '/etc/apparmor.d/usr.sbin.unbound',
    '/etc/apparmor.d/disable/unbound',
    '/etc/apparmor.d/disable/usr.sbin.unbound']:
    ensure => absent,
  }
}
