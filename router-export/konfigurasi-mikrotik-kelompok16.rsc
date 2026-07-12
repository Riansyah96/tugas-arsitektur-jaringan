# 2026-07-13 04:40:27 by RouterOS 7.21.4
# system id = hvJg/ddqXjC
#
/interface ethernet
set [ find default-name=ether1 ] disable-running-check=no name=ether1-WAN
set [ find default-name=ether2 ] disable-running-check=no name=ether2-DMZ
set [ find default-name=ether3 ] disable-running-check=no name=ether3-LAN
/ip address
add address=7.7.7.1/30 interface=ether2-DMZ network=7.7.7.0
add address=192.168.56.1/24 interface=ether3-LAN network=192.168.56.0
/ip dhcp-client
add interface=ether1-WAN
/ip firewall filter
add action=accept chain=forward comment=\
    "Izinkan Container DMZ ketuk MySQL LAN" dst-address=192.168.56.0/24 \
    dst-port=3306 protocol=tcp src-address=7.7.7.0/24
add action=accept chain=forward dst-port=22 protocol=tcp
add action=accept chain=forward out-interface=ether1-WAN src-address=\
    7.7.7.0/30
add action=accept chain=forward connection-state=established,related
add action=drop chain=forward connection-state=invalid
add action=accept chain=forward dst-address=192.168.56.2 dst-port=3306 \
    protocol=tcp src-address=7.7.7.2
add action=drop chain=forward dst-address=192.168.56.0/24 src-address=\
    7.7.7.0/30
add action=accept chain=forward dst-address=7.7.7.2 dst-port=80,443 protocol=\
    tcp src-address=0.0.0.0/0
add action=drop chain=forward dst-address=7.7.7.2 src-address=0.0.0.0/0
add action=accept chain=input protocol=icmp
add action=accept chain=input dst-port=22 protocol=tcp src-address=\
    192.168.1.0/24
add action=drop chain=input in-interface=ether1-WAN
add action=accept chain=forward dst-port=22 protocol=tcp
/ip firewall mangle
add action=change-mss chain=forward comment="Fix Docker Stuck Proyek" \
    new-mss=clamp-to-pmtu protocol=tcp tcp-flags=syn
add action=change-mss chain=forward comment=\
    "Fix TLS Handshake Timeout Proyek" new-mss=clamp-to-pmtu protocol=tcp \
    tcp-flags=syn
/ip firewall nat
add action=masquerade chain=srcnat out-interface=ether1-WAN
add action=masquerade chain=srcnat out-interface=ether1-WAN
add action=dst-nat chain=dstnat dst-port=80 in-interface=ether1-WAN protocol=\
    tcp to-addresses=7.7.7.2 to-ports=80
add action=dst-nat chain=dstnat dst-port=443 in-interface=ether1-WAN \
    protocol=tcp to-addresses=7.7.7.2 to-ports=443
add action=dst-nat chain=dstnat dst-port=2222 in-interface=ether1-WAN \
    protocol=tcp to-addresses=7.7.7.2 to-ports=22
add action=dst-nat chain=dstnat dst-port=3333 in-interface=ether1-WAN \
    protocol=tcp to-addresses=192.168.56.2 to-ports=22
add action=dst-nat chain=dstnat dst-port=2222 in-interface=ether1-WAN \
    protocol=tcp to-addresses=7.7.7.2 to-ports=22
add action=dst-nat chain=dstnat dst-port=3333 in-interface=ether1-WAN \
    protocol=tcp to-addresses=192.168.56.2 to-ports=22
add action=dst-nat chain=dstnat dst-address=192.168.1.9 dst-port=80 protocol=\
    tcp to-addresses=7.7.7.2 to-ports=80
#error exporting "/ip/ipsec/key/psk" (timeout)
