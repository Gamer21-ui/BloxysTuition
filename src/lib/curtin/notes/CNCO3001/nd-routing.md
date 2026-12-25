## Choosing a routing approach

| Approach | Good for |
|---|---|
| Static routes | small, stable networks; a default route to the internet |
| **OSPF** (link state) | most organisations; fast to converge, standard on every vendor |
| **EIGRP** | Cisco-heavy networks |
| **BGP** | connecting to internet providers or between big organisations |

## OSPF design

- Every router in an **area** knows the full map of that area and runs Dijkstra.
- **Area 0** (backbone) connects all other areas; other areas must touch area 0.
- Splitting into areas keeps each router's map small and lets **area border routers** summarise routes.
- The **cost** of a link is based on bandwidth; OSPF picks the lowest total cost path.

## Security in the design

- **ACLs** (access control lists) on distribution switches or routers: allow or deny traffic by address, protocol and port. Rules are checked top to bottom, first match wins, and there's an invisible "deny everything else" at the end.
- Put servers that the internet must reach in a **DMZ**, a separate subnet between two firewalls.
- Guest Wi-Fi on its own VLAN that can only reach the internet.
- Turn off unused switch ports; use port security.

## Quality of service (QoS)

When a link is full, **QoS** decides what goes first: mark voice and video traffic as high priority so calls stay clear while backups wait.

## Check yourself

1. Why must every OSPF area connect to area 0?
2. An ACL has "permit tcp any any eq 443" and nothing else. What happens to SSH traffic?
3. Why put a public web server in a DMZ?
