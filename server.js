// Hello-world internal app. No dependencies, so builds take seconds.
const http = require("node:http");

const APP_ENV = process.env.APP_ENV || "local";
const PORT = process.env.PORT || 3000;

const { listRequests, usingDb } = require("./db");

function page(requests) {
  const rows = requests
    .map((r) => `<tr><td>${r.id}</td><td>${r.title}</td><td>${r.owner}</td><td>${r.status}</td></tr>`)
    .join("");
  return `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Team requests</title>
<style>
  body { font-family: system-ui, sans-serif; margin: 0; color: #111; }
  .env { padding: 8px 24px; font-size: 14px; font-weight: 600; color: #fff; background: ${APP_ENV === "production" ? "#1a7f37" : "#9a6700"}; }
  main { padding: 24px; max-width: 880px; }
  table { border-collapse: collapse; width: 100%; }
  th, td { text-align: left; padding: 10px 12px; border-bottom: 1px solid #ddd; }
  th { background: #f6f8fa; }
</style>
</head>
<body>
<div class="env">Environment: ${APP_ENV} &middot; data: ${usingDb() ? "private Postgres" : "sample"}</div>
<main>
  <h1>Team requests</h1>
  <p>Requests the team is working on as of Dec 15, 2026.</p>
  <table>
    <thead><tr><th>#</th><th>Request</th><th>Owner</th><th>Status</th></tr></thead>
    <tbody>${rows}</tbody>
  </table>
</main>
</body>
</html>`;
}

const server = http.createServer(async (req, res) => {
  if (req.url === "/healthz") {
    res.writeHead(200, { "content-type": "text/plain" });
    return res.end("ok");
  }
  try {
    const requests = await listRequests();
    if (req.url === "/api/requests") {
      res.writeHead(200, { "content-type": "application/json" });
      return res.end(JSON.stringify(requests));
    }
    res.writeHead(200, { "content-type": "text/html; charset=utf-8" });
    res.end(page(requests));
  } catch (e) {
    console.error(e);
    res.writeHead(500, { "content-type": "text/plain" });
    res.end("database error");
  }
});

if (require.main === module) {
  server.listen(PORT, () => console.log(`listening on ${PORT} (${APP_ENV})`));
}

module.exports = { server };
