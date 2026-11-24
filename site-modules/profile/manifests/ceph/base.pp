# Base configuration for Ceph
class profile::ceph::base {
  $ceph_release = lookup('ceph::release')

  $ceph_fsid = lookup('ceph::fsid')
  $ceph_mon_initial_members = join(lookup('ceph::mon_initial_members'), ',')
  $ceph_mon_host = join(lookup('ceph::mon_host'), ',')

  $ceph_keys = lookup('ceph::keys')

  $ceph_client_keyrings = lookup({
    name       => 'ceph::client_keyrings',
    value_type => Hash,
    merge      => {
      strategy        => 'deep',
      knockout_prefix => '--',
    }
  })

  include ::profile::proxmox::apt_keys

  # Manage apt source list depending on the debian distribution
  $release_codename = $facts['os']['distro']['codename']
  $source_name = 'ceph'

  case $release_codename: {
    'trixie': {
      $previous_source_list_filepath = "/etc/apt/sources.list.d/${source_name}.list"
      file { $previous_source_list_filepath:
        ensure => absent,
      }

      ::apt::source { $source_name:
        ensure        => 'present',
        source_format => 'sources'
        location      => "http://download.proxmox.com/debian/ceph-${ceph_release}",
        release       => $release_codename,
        keyring       => "/usr/share/keyrings/proxmox-archive-keyring.gpg",
        repos         => 'no-subscription',
        tag           => ['ceph', 'proxmox'],
        require       => File[$previous_source_list_filepath],
      }
    }

    'bookworm': {
      ::apt::source {$source_name:
        ensure   => 'present',
        location => "http://download.proxmox.com/debian/ceph-${ceph_release}",
        release  => $release_codename,
        tag      => ['ceph', 'proxmox'],
      }
    }
    default: {
      fail("unsupported os ${release_codename}")
    }
  }

  Apt::Source<| tag == 'ceph' |> -> Package<| tag == 'ceph' |>

  class {'::ceph':
    fsid                => $ceph_fsid,
    mon_initial_members => $ceph_mon_initial_members,
    mon_host            => $ceph_mon_host,
  }

  each($ceph_client_keyrings) |$file, $data| {
    ::concat {$file:
      ensure => present,
      owner  => $data['owner'],
      group  => $data['group'],
      mode   => $data['mode'],
    }
    each($data['keys']) |$name| {
      $secret = $ceph_keys[$name]['secret']
      ::concat::fragment {"${file}/client.${name}":
        target  => $file,
        content => "[client.${name}]\n\tkey = ${secret}\n",
      }
    }
  }
}
