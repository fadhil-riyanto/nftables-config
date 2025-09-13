flush ruleset

table ip systemd_nspawn {
	chain systemd_nspawn_fw_ {
		type filter hook forward priority 0; policy accept;

		# DEBUG
		iifname "ve-server@if2" meta nftrace set 1 accept;
		
		# handle wlan0 frame
		iifname "ve-server@if2" oifname "wlan0" counter accept;
		iifname "wlan0" oifname "ve-server@if2" ct state established,related counter accept;

		# handle ethernet frame
		iifname "ve-server@if2" oifname "enp2s0" counter accept;
		iifname "enp2s0" oifname "ve-server@if2" ct state established,related counter accept;
	}

	chain systemd_nspawn_nat_ {
		type nat hook postrouting priority 100; policy accept;

		oifname "wlan0" counter masquerade;
		oifname "enp2s0" counter masquerade;
	}
}
