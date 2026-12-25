## Infrastructure as code (IaC)

Instead of clicking around a console, you describe servers, networks and databases in files and let a tool create them:

~~~
resource "aws_instance" "web" {
  ami           = "ami-0abc123"
  instance_type = "t3.micro"
  tags = { Name = "bloxy-test" }
}
~~~

(That's **Terraform**.) Benefits: the setup is in git, reviewed like code, and can be rebuilt identically. Your `supabase/migrations` folder is IaC for your database.

## CI/CD

- **Continuous integration**: every push builds and tests the code automatically (GitHub Actions).
- **Continuous delivery/deployment**: passing builds are deployed automatically. Vercel does this for your site: push to main, it builds and deploys.

## Monitoring and logging

You can't fix what you can't see: collect **metrics** (CPU, requests per second, error rate), **logs**, and **traces** (one request's path through several services). Alert on symptoms users feel (errors, slow pages), not on every CPU spike.

## Cloud security basics

- **IAM** (identity and access management): give every person and service the least privilege it needs.
- Keep secrets (API keys) in a secret manager or environment variables, never in git. (Your site keeps the Supabase service key in Vercel's environment settings for this reason.)
- Encrypt data at rest and in transit.
- Turn on logging of who changed what.

## Check yourself

1. Why is your migrations folder a kind of infrastructure as code?
2. What's the difference between continuous integration and continuous deployment?
3. Where should an API key live, and where must it never be?
