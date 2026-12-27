import ceylon.http.common {
    contentType,
    get
}
import ceylon.http.server {
    newServer,
    Endpoint,
    Request,
    Response,
    startsWith,
    equals
}
import ceylon.io {
    SocketAddress
}

String renderPage(String title, String activePath, String bodyContent) {
    String navLink(String label, String path) {
        value activeStyle = activePath == path
            then "border-bottom: 1px solid #d4af37; color: #f5f2eb;"
            else "color: #a39e93;";
        return """<a href="``path``" style="``activeStyle`` text-decoration: none; font-size: 0.9rem; letter-spacing: 0.08em; text-transform: uppercase; padding-bottom: 4px;">``label``</a>""";
    }

    return """<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>``title`` — Ceylon Web</title>
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body {
            background-color: #111110;
            color: #f5f2eb;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Georgia, serif;
            line-height: 1.65;
            min-height: 100vh;
            display: flex;
            flex-direction: column;
        }
        header {
            max-width: 820px;
            width: 100%;
            margin: 0 auto;
            padding: 2rem 1.5rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 1px solid #262523;
        }
        .brand {
            font-size: 1.15rem;
            letter-spacing: 0.14em;
            text-transform: uppercase;
            color: #d4af37;
            font-weight: 600;
        }
        nav { display: flex; gap: 1.75rem; }
        main {
            max-width: 820px;
            width: 100%;
            margin: 0 auto;
            padding: 4rem 1.5rem;
            flex: 1;
        }
        h1 {
            font-size: 2.5rem;
            font-weight: 400;
            margin-bottom: 1.25rem;
            letter-spacing: -0.02em;
        }
        p {
            color: #b8b3a8;
            font-size: 1.05rem;
            margin-bottom: 1.5rem;
            max-width: 65ch;
        }
        .card {
            background: #1a1918;
            border: 1px solid #2b2926;
            border-radius: 6px;
            padding: 1.75rem;
            margin-top: 2rem;
        }
        button {
            background: #d4af37;
            color: #111110;
            border: none;
            padding: 0.65rem 1.25rem;
            font-size: 0.9rem;
            font-weight: 600;
            letter-spacing: 0.04em;
            border-radius: 4px;
            cursor: pointer;
            transition: opacity 0.2s;
        }
        button:hover { opacity: 0.88; }
        #api-output {
            margin-top: 1rem;
            font-family: ui-monospace, SFMono-Regular, Menlo, monospace;
            font-size: 0.88rem;
            color: #d4af37;
        }
        footer {
            max-width: 820px;
            width: 100%;
            margin: 0 auto;
            padding: 1.5rem;
            border-top: 1px solid #262523;
            color: #6b6760;
            font-size: 0.85rem;
        }
    </style>
</head>
<body>
    <header>
        <div class="brand">Ceylon Studio</div>
        <nav>
            ``navLink("Home", "/")``
            ``navLink("About", "/about")``
        </nav>
    </header>
    <main>
        ``bodyContent``
    </main>
    <footer>
        Served natively by Ceylon 1.3.3 HTTP Server on the JVM.
    </footer>
</body>
</html>""";
}

void sendHtml(Response response, String html) {
    response.addHeader(contentType("text/html; charset=UTF-8"));
    response.writeString(html);
}

shared void run() {
    value server = newServer {
        // Home Page
        Endpoint {
            path = equals("/");
            acceptMethod = { get };
            service = (Request req, Response res) {
                value body = """
                    <h1>Built entirely with Ceylon.</h1>
                    <p>This website is compiled, routed, and rendered using Ceylon's type-safe JVM backend and native HTTP server module.</p>
                    <div class="card">
                        <h3 style="margin-bottom: 0.75rem; font-weight: 500;">Live Backend Check</h3>
                        <p style="margin-bottom: 1rem; font-size: 0.95rem;">Click below to fetch a live JSON payload from the <code>/api/status</code> Ceylon endpoint.</p>
                        <button onclick="checkStatus()">Ping Ceylon API</button>
                        <div id="api-output"></div>
                    </div>
                    <script>
                        async function checkStatus() {
                            const out = document.getElementById('api-output');
                            out.textContent = 'Querying...';
                            try {
                                const res = await fetch('/api/status');
                                const data = await res.json();
                                out.textContent = JSON.stringify(data, null, 2);
                            } catch (err) {
                                out.textContent = 'Request failed: ' + err;
                            }
                        }
                    </script>
                """;
                sendHtml(res, renderPage("Home", "/", body));
            };
        },

        // About Page
        Endpoint {
            path = equals("/about");
            acceptMethod = { get };
            service = (Request req, Response res) {
                value body = """
                    <h1>About Ceylon</h1>
                    <p>Ceylon is a statically typed, object-oriented language created by Red Hat that targets both the JVM and JavaScript runtimes, emphasizing null safety, union/intersection types, and built-in modularity.</p>
                    <div class="card">
                        <p style="margin-bottom: 0; font-size: 0.95rem;">Every route, header, and HTML template on this site is verified by the Ceylon compiler before a single byte is served.</p>
                    </div>
                """;
                sendHtml(res, renderPage("About", "/about", body));
            };
        },

        // JSON API Endpoint
        Endpoint {
            path = startsWith("/api/status");
            acceptMethod = { get };
            service = (Request req, Response res) {
                res.addHeader(contentType("application/json; charset=UTF-8"));
                res.writeString("""{"status":"ok","language":"Ceylon","version":"1.3.3","message":"Hello from the JVM!"}""");
            };
        }
    };

    print("Starting Ceylon server at http://localhost:8080 ...");
    server.start(SocketAddress("127.0.0.1", 8080));
}
