#!/usr/bin/env node
/** node scripts/where-gate.mjs message.txt : stops a message that never says where it's coming from. */
import {readFileSync} from "node:fs";
import {unexplained} from "../play/src/place/place.mjs";
const z = unexplained(readFileSync(process.argv[2], "utf8"));
console.log(z.length ? `HOLD\n${z.join("\n")}` : "OPEN");
process.exit(z.length ? 1 : 0);
