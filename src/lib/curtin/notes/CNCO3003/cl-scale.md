## Scaling up vs scaling out

- **Vertical (up)**: a bigger machine. Simple, but there's a limit and it usually means downtime.
- **Horizontal (out)**: more machines behind a **load balancer**. Needs the app to be **stateless** (no session data kept only in one server's memory), but it can grow almost without limit and survives a machine dying.

## Load balancers

Spread requests across servers: **round robin**, **least connections**, or by a hash of the client. They run **health checks** and stop sending traffic to a server that fails them.

## Auto-scaling

Rules like "add a server when CPU is over 70% for 5 minutes, remove one when under 30%". Exam results day at your tuition site would scale out, then back in to save money.

## Availability and regions

- Providers split the world into **regions**, and regions into **availability zones** (separate data centres). Spread servers over zones to survive one failing.
- An **SLA** promises an availability, like 99.9% (about 8.8 hours of downtime a year).

## Caching and CDNs

A **CDN** (content delivery network) keeps copies of static files (images, scripts) close to users. Vercel's edge network does this for your site, so a student in Mauritius gets files from a nearby server.

## Serverless

You upload functions; the provider runs them only when called and bills per call. No idle cost and automatic scaling, but **cold starts** (the first call is slower) and limits on run time.

## Cost

Cloud bills come from compute time, storage, and especially **data out** (egress). Always set a budget alert. Your Supabase and Vercel free tiers are generous but have limits worth knowing.

## Check yourself

1. Why must an app be stateless to scale out?
2. What does a health check let a load balancer do?
3. What is a cold start?
