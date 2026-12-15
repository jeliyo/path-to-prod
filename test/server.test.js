const test = require("node:test");
const assert = require("node:assert");
const { server } = require("../server");

test("healthz and page respond", async () => {
  await new Promise((r) => server.listen(0, r));
  const base = `http://127.0.0.1:${server.address().port}`;
  try {
    const health = await fetch(`${base}/healthz`);
    assert.strictEqual(health.status, 200);
    const home = await fetch(base);
    assert.match(await home.text(), /Team requests/);
  } finally {
    server.close();
  }
});
