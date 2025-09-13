echo -n "insert PID of PC 1: "
read pidof_pc1

echo -n "insert PID of PC 2: "
read pidof_pc2

echo -n "insert PID of ROUTER PC: "
read pidof_routerpc


echo "DEBUG: pc1 is $pidof_pc1"
echo "DEBUG: pc2 is $pidof_pc2"
echo "DEBUD: router is $pidof_routerpc"

# setup pc 1
sudo ip link add veth_pc1 type veth peer name veth_pc
sudo ip link set veth_pc netns $pidof_pc1
sudo ip link set veth_pc1 netns $pidof_routerpc

# setup pc 2
sudo ip link add veth_pc2 type veth peer name veth_pc
sudo ip link set veth_pc netns $pidof_pc2
sudo ip link set veth_pc2 netns $pidof_routerpc

sudo mkdir -p /var/run/netns

sudo rm -f /var/run/netns/vpc1
sudo rm -f /var/run/netns/vpc2
sudo rm -f /var/run/netns/vrouterpc

sudo ln -s /proc/$pidof_pc1/ns/net /var/run/netns/vpc1
sudo ln -s /proc/$pidof_pc2/ns/net /var/run/netns/vpc2
sudo ln -s /proc/$pidof_routerpc/ns/net /var/run/netns/vrouterpc

# vpc1 to vpc2 gateway 
sudo ip netns exec vpc1 ip addr add 10.0.80.2/24 dev veth_pc
sudo ip netns exec vpc1 ip link set veth_pc up
sudo ip netns exec vpc1 ip route add default via 10.0.80.1
sudo ip netns exec vpc1 ip link set lo up

sudo ip netns exec vpc2 ip addr add 10.0.200.2/24 dev veth_pc
sudo ip netns exec vpc2 ip link set veth_pc up
sudo ip netns exec vpc2 ip route add default via 10.0.200.1
sudo ip netns exec vpc2 ip link set lo up

sudo ip netns exec vrouterpc ip addr add 10.0.80.1/24 dev veth_pc1
sudo ip netns exec vrouterpc ip addr add 10.0.200.1/24 dev veth_pc2
sudo ip netns exec vrouterpc ip link set veth_pc1 up
sudo ip netns exec vrouterpc ip link set veth_pc2 up
sudo ip netns exec vrouterpc sysctl -w net.ipv4.ip_forward=1
sudo ip netns exec vrouterpc ip r
sudo ip netns exec vrouterpc ip link set lo up

# setup host2router 
sudo ip link add venp2s0_host type veth peer name venp2s0_peer
sudo ip link set venp2s0_peer netns $pidof_routerpc
sudo ip netns exec vrouterpc ip link set venp2s0_peer up
sudo ip netns exec vrouterpc ip addr add 10.0.100.2/24 dev venp2s0_peer
sudo ip addr add 10.0.100.1/24 dev venp2s0_host
sudo ip link set venp2s0_host up
sudo ip netns exec vrouterpc ip route add default via 10.0.100.1
