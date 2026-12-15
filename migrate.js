// Runs as the preDeployCommand: creates the table and seeds 2 rows if empty. Safe to rerun.
require("./db").migrate().catch((e) => { console.error(e); process.exit(1); });
