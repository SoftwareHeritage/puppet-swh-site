# FIXME: a priori unused now
# Proxmox APT repository configuration
class profile::proxmox::apt_config {
  include ::profile::proxmox::apt_keys

  $release_codename = $facts['os']['distro']['codename']

  $source_name = 'pve-install-repo'
  case $release_codename: {
    'trixie': {
      $previous_source_list_filepath = "/etc/apt/sources.list.d/${source_name}.list"
      file { $previous_source_list_filepath:
        ensure => absent,
      }

      ::apt::source {'proxmox':
        ensure        => 'present',
        source_format => 'sources'
        location      => 'http://download.proxmox.com/debian/pve',
        release       => $release_codename,
        keyring       => "/usr/share/keyrings/proxmox-archive-keyring.gpg",
        repos         => 'pve-no-subscription',
        tag           => 'proxmox',
        require       => File[$previous_source_list_filepath],
      }
    }
    'bookworm': {
      ::apt::source {$source_name:
        ensure   => 'present',
        location => 'http://download.proxmox.com/debian/pve',
        release  => $release_codename,
        repos    => 'pve-no-subscription',
        tag      => 'proxmox',
      }
    }
    default: {
      fail("unsupported os ${release_codename}")
    }
  }
}
