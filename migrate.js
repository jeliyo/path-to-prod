// Runs as the preDeployCommand: creates the table and adds any missing sample rows. Safe to rerun.
require("./db").migrate().catch((e) => { console.error(e); process.exit(1); });
