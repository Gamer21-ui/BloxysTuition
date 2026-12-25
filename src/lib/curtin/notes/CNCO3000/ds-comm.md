## Sockets: the base of everything

A **socket** is an endpoint for network communication. A TCP server in C:

~~~c
#define _POSIX_C_SOURCE 200112L
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <sys/types.h>
#include <sys/socket.h>
#include <netinet/in.h>

/* A one-shot TCP echo server on port 5000: accepts one client, echoes one message. */
int main(void)
{
    int srv, cli, yes = 1;
    struct sockaddr_in addr;
    char buf[256];
    ssize_t n;

    srv = socket(AF_INET, SOCK_STREAM, 0);
    if (srv == -1) { perror("socket"); return 1; }
    setsockopt(srv, SOL_SOCKET, SO_REUSEADDR, &yes, sizeof yes);
    memset(&addr, 0, sizeof addr);
    addr.sin_family = AF_INET;
    addr.sin_addr.s_addr = htonl(INADDR_ANY);
    addr.sin_port = htons(5000);
    if (bind(srv, (struct sockaddr *) &addr, sizeof addr) == -1) { perror("bind"); return 1; }
    if (listen(srv, 5) == -1) { perror("listen"); return 1; }
    cli = accept(srv, NULL, NULL);
    if (cli == -1) { perror("accept"); return 1; }
    n = read(cli, buf, sizeof buf);
    if (n > 0) {
        write(cli, buf, (size_t) n);
    }
    close(cli);
    close(srv);
    return 0;
}
~~~

Test it with `nc localhost 5000` in another terminal. The order is always **socket, bind, listen, accept** for a server and **socket, connect** for a client. `htons` and `htonl` convert numbers to **network byte order** (big-endian).

## Remote procedure calls (RPC)

RPC makes a network call look like a normal function call: the client calls `get_marks(42)`, a **stub** packs the arguments (**marshalling**), sends them, and unpacks the reply. gRPC and JSON-over-HTTP APIs (like your Roblox game API) are modern forms. The catch: a network call can fail or time out in ways a local call never does.

## Delivery guarantees

- **At most once**: send, don't retry. Messages may be lost.
- **At least once**: retry until acknowledged. Messages may be duplicated, so the receiver must be **idempotent** (doing it twice = doing it once).
- **Exactly once**: very hard; usually at-least-once plus idempotency. That's what your `curtin_award` does with its unique key: a retried award pays nothing the second time.

## Message queues

A **queue** (RabbitMQ, Kafka) lets a sender drop a message and move on; the receiver processes it later. It smooths out bursts and keeps working when one side is down.

## Check yourself

1. In which order does a TCP server call socket, listen, bind and accept?
2. What does idempotent mean, and why does at-least-once delivery need it?
3. Why can't RPC hide the network completely?
