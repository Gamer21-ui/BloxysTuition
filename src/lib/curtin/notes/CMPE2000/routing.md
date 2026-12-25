A **router** connects networks and forwards each packet one step closer to its destination, using its **routing table**.

## How a router decides

For each packet, it looks up the destination IP in its table and picks the entry with the **longest matching prefix** (the most specific route). If nothing else matches, it uses the **default route** (0.0.0.0/0). Run `ip route` on your PC: you'll see a default route via your home router.

At every hop the router lowers the packet's **TTL** (time to live) by 1. At 0 it drops the packet and sends back an ICMP *time exceeded* message. That stops packets looping forever.

## Static and dynamic routing

- **Static**: routes typed in by hand. Fine for a home or a tiny network.
- **Dynamic**: routers tell each other what they can reach.
  - **Distance vector** (RIP): share your table with neighbours; simple, slow to settle.
  - **Link state** (OSPF): every router learns the whole map and runs Dijkstra's shortest path (you met Dijkstra in DSA).
  - **BGP**: between the big networks that make up the internet.

## ICMP: the network's error and test messages

- `ping` sends ICMP *echo request* and waits for *echo reply*: is it up, and how long does it take?
- `traceroute` sends packets with TTL 1, 2, 3, ...; each router where TTL hits 0 replies, so you see every hop.

~~~
ping -c 4 8.8.8.8
traceroute google.com
~~~

## Check yourself

1. A table has routes for 10.0.0.0/8 and 10.1.0.0/16. Which one does a packet to 10.1.5.9 use, and why?
2. Why does each router lower the TTL?
3. How does traceroute find each hop?
