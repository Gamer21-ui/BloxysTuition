A good **addressing plan** makes a network easy to grow, route and secure.

## VLSM: right-sized subnets

**Variable Length Subnet Masking** gives each subnet just enough addresses.

Method:

1. List subnets from **largest to smallest** need.
2. For each, find the smallest block that fits hosts + 2 (network and broadcast): 50 hosts needs 64 addresses, a **/26**.
3. Allocate them one after another from your range, largest first, so blocks stay aligned.

Example from 10.10.0.0/24: Students 100 hosts (/25: .0 to .127), Staff 50 (/26: .128 to .191), Servers 20 (/27: .192 to .223), router links 2 each (/30s from .224).

## Route summarisation

Advertise many subnets as one bigger prefix to keep routing tables small. 192.168.0.0/24, .1.0/24, .2.0/24 and .3.0/24 share their first 22 bits, so they summarise to **192.168.0.0/22**. This only works when the plan gives each site a **contiguous** block, which is the main reason to plan addresses carefully.

## Conventions that help people

- Gateway is always the first usable address (.1) or always the last.
- VLAN number matches part of the subnet (VLAN 20 is 10.10.20.0/24).
- Keep a spreadsheet (IP address management, IPAM): subnet, VLAN, purpose, gateway, DHCP range.

## IPv6 in one paragraph

128-bit addresses written in hex (2001:db8::1). Sites usually get a /48 and use /64 for every subnet, so there's no host counting at all. NAT isn't needed; security comes from firewalls instead.

## Check yourself

1. What prefix fits 30 hosts?
2. Summarise 172.16.8.0/24 to 172.16.11.0/24.
3. Why allocate the largest subnets first?
