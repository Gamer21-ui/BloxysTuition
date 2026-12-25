Network management is keeping a network **up, fast and secure**, and knowing quickly when it isn't.

## What gets managed (FCAPS)

| Area | Question |
|---|---|
| **Fault** | what's broken, and where? |
| **Configuration** | what's set on each device, and what changed? |
| **Accounting** | who uses how much? |
| **Performance** | is it fast enough? where are the bottlenecks? |
| **Security** | who can get in, and who tried? |

## SNMP

The **Simple Network Management Protocol** lets a manager read (and set) values on devices:

- each device runs an **agent**;
- values live in a **MIB** (management information base), each with an **OID** (a dotted number like 1.3.6.1.2.1.1.3 for uptime);
- the manager **polls** with GET requests; devices can also send **traps** when something happens;
- SNMPv3 adds authentication and encryption (v1/v2c use a plain-text "community string").

## Everyday tools

| Tool | Shows |
|---|---|
| `ping` | is it reachable, and the round-trip time |
| `traceroute` | the path |
| `ip addr`, `ip route` | your addresses and routes |
| `ss -tunap` | open connections and listening ports |
| `dig` | DNS answers |
| Wireshark / `tcpdump` | every packet |

## Monitoring

Real networks use tools (like Zabbix, Prometheus with Grafana, or Uptime Kuma at home) that poll devices on a schedule, keep history and alert when a value crosses a limit. Your home lab milestone 4 is a tiny version of this.

## Check yourself

1. What is the difference between an SNMP poll and a trap?
2. Which FCAPS area does an uptime alert belong to?
3. Why is SNMPv1's community string a security risk?
