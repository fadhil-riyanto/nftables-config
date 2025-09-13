echo -n "insert PID of PC 1 (): "
read pidof_pc1

echo -n "insert PID of PC 2: "
read pidof_pc2

echo -n "insert PID of PC 3: "
read pidof_routerpc


echo "DEBUG: pc1 is $pidof_pc1"
echo "DEBUG: pc2 is $pidof_pc2"
echo "DEBUD: router is $pidof_routerpc"


sudo ip link add br0 type bridge
sudo ip link add veth_pc1 type veth peer name veth_pc1_peer

