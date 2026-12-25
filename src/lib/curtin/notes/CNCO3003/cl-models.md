[!] Built from standard cloud computing material; Curtin's outline may focus on one provider (AWS, Azure or Google Cloud). Check it when it's released.

**Cloud computing** means renting computing (servers, storage, databases, whole apps) over the internet, paying for what you use, and getting more in minutes instead of buying hardware.

## The five essential traits (NIST)

1. **On-demand self-service**: you click or call an API, no human needed.
2. **Broad network access**: reachable over the network from anywhere.
3. **Resource pooling**: many customers share the provider's hardware.
4. **Rapid elasticity**: scale up and down quickly.
5. **Measured service**: you're billed by use.

## Service models

| Model | You manage | Provider manages | Example you know |
|---|---|---|---|
| **IaaS** (infrastructure) | OS, runtime, app, data | hardware, network, virtualisation | a VM on AWS EC2 |
| **PaaS** (platform) | your app and data | everything under it | **Vercel** (runs your Next.js site) |
| **SaaS** (software) | your data and settings | everything | Gmail, Discord |
| **BaaS / DBaaS** | your schema and data | the database servers | **Supabase** |
| **FaaS** (serverless functions) | a function | servers, scaling | Vercel serverless functions |

Your Bloxy site is already a cloud app: PaaS for the web part, a managed database for data.

## Deployment models

Public cloud (shared provider), private cloud (one organisation's own), hybrid (both, connected), community (shared by similar organisations).

## The shared responsibility model

The provider secures the cloud itself (data centres, hardware, hypervisor); **you** secure what you put in it (your code, your settings, who can log in, your data). Most cloud breaches are customer misconfigurations, like a storage bucket left public.

## Check yourself

1. Which service model is Vercel, and which is Supabase?
2. Who is responsible if you leave a database open to the internet with no password?
3. What does "rapid elasticity" let a site do on exam results day?
