// chain.js reads Bureau 404 from gno.land. Everything here is a read-only
// query (no signature, no fee). The rules, lists and records shown on the site
// come from the contract's own pages, so the site holds no copy of the game's
// logic.
//
// The same v2 contracts run on two networks, at the same paths: gno.land
// mainnet (the default) and the Onyx test network (free test coins). The
// network is chosen once when the page loads; switching reloads the page.

export const NS = "g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6";

export const NETWORKS = {
  mainnet: {
    id: "mainnet",
    name: "gno.land mainnet",
    short: "Mainnet",
    chainId: "gnoland-1",
    rpc: "https://rpc.gno.land",
    web: "https://gno.land",
    free: false,
  },
  onyx: {
    id: "onyx",
    name: "the Onyx test network",
    short: "Onyx (free)",
    chainId: "onyx-1",
    rpc: "https://rpc.onyx.testnets.gno.land",
    web: "https://onyx.testnets.gno.land",
    free: true,
  },
};

const STORE = "bureau404-network";

function chooseNetwork() {
  const asked = new URLSearchParams(location.search).get("net");
  if (asked && NETWORKS[asked]) return NETWORKS[asked];
  try {
    const saved = localStorage.getItem(STORE);
    if (saved && NETWORKS[saved]) return NETWORKS[saved];
  } catch {
    // Storage can be blocked; the default is fine.
  }
  return NETWORKS.mainnet;
}

export const NETWORK = chooseNetwork();

// switchNetwork remembers the choice and reloads the page on that network.
export function switchNetwork(id) {
  if (!NETWORKS[id] || id === NETWORK.id) return;
  try {
    localStorage.setItem(STORE, id);
  } catch {
    // The address below still carries the choice.
  }
  const url = new URL(location.href);
  url.searchParams.set("net", id);
  location.assign(url);
}

export const CHAIN_ID = NETWORK.chainId;
export const RPC = NETWORK.rpc;
export const BUREAU = `gno.land/r/${NS}/bureau404/v2`;
export const CLUB = `gno.land/r/${NS}/grassclub/v2`;
export const WEB = NETWORK.web;
export const BUREAU_WEB = `${WEB}/r/${NS}/bureau404/v2`;
export const CLUB_WEB = `${WEB}/r/${NS}/grassclub/v2`;

const ADDRESS = /^g1[0-9a-z]{38}$/;
export const isAddress = (s) => ADDRESS.test(s);
export const shortAddress = (a) => `${a.slice(0, 8)}…${a.slice(-4)}`;

const toBase64 = (s) => btoa(String.fromCharCode(...new TextEncoder().encode(s)));
const fromBase64 = (s) => new TextDecoder().decode(Uint8Array.from(atob(s), (c) => c.charCodeAt(0)));
const pause = (ms) => new Promise((r) => setTimeout(r, ms));

// query sends one abci_query. The public RPC sometimes answers without data,
// so reads are tried up to three times.
async function query(path, data) {
  let last;
  for (let attempt = 0; attempt < 3; attempt++) {
    if (attempt) await pause(500 * attempt);
    try {
      const res = await fetch(RPC, {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify({ jsonrpc: "2.0", id: 1, method: "abci_query", params: [path, toBase64(data), "0", false] }),
        signal: AbortSignal.timeout(12000),
      });
      const base = (await res.json())?.result?.response?.ResponseBase;
      if (base?.Error) throw new Error(`the network refused the query ${path}`);
      if (base?.Data) return fromBase64(base.Data);
      last = new Error("the network answered without data");
    } catch (err) {
      last = err;
    }
  }
  throw last;
}

// evaluate calls a read-only function and returns its results as JS values,
// for example `(14 int)` becomes [14].
export async function evaluate(pkg, expression) {
  return parseResults(await query("vm/qeval", `${pkg}.${expression}`));
}

export function parseResults(text) {
  return text.split("\n").filter(Boolean).map((line) => {
    const m = line.match(/^\((.*) (string|int|bool)\)$/);
    if (!m) return line;
    if (m[2] === "int") return Number(m[1]);
    if (m[2] === "bool") return m[1] === "true";
    return JSON.parse(m[1]);
  });
}

const page = (pkg, route) => query("vm/qrender", `${pkg}:${route}`);

// Markdown helpers for the contract's pages.
const plain = (cell) => cell.replace(/\[([^\]]*)\]\([^)]*\)/g, "$1").replace(/[*`]/g, "").trim();
const cells = (row) => row.split("|").slice(1, -1).map((c) => c.trim());
const tableRows = (text) =>
  text.split("\n").filter((l) => l.startsWith("|") && !/^\|[\s:|-]+\|$/.test(l)).slice(1).map(cells);

export async function getStats() {
  const [applications, citizens, notices, rejections, approvals] = await evaluate(BUREAU, "Stats()");
  return { applications, citizens, notices, rejections, approvals };
}

// getNotices returns the newest notices, as published in the archive.
export async function getNotices() {
  return tableRows(await page(BUREAU, "archive")).map((c) => ({
    number: plain(c[0]).replace("#", ""),
    permit: plain(c[1]),
    citizen: plain(c[2]),
    action: plain(c[3]),
    approved: plain(c[4]).startsWith("APPROVED"),
    result: plain(c[4]).split(" ")[0],
    reason: plain(c[5]),
    law: plain(c[6]),
  }));
}

// getGrassLaws returns the official text of the laws of grass and the three
// lists (the law calls them schedules) printed with them.
export async function getGrassLaws() {
  const text = await page(BUREAU, "laws/grass");
  const laws = [...text.matchAll(/^\*\*(G-\d+)\.\*\* (.*)$/gm)].map((m) => ({ id: m[1], text: m[2] }));
  const lists = {};
  for (const part of text.split(/^\*\*Schedule /m).slice(1)) {
    lists[part[0]] = tableRows(part).map(([row, entry]) => ({ row: Number(plain(row)), entry: plain(entry) }));
  }
  if (!lists.A?.length || !lists.B?.length || !lists.L?.length) throw new Error("the lists could not be read");
  return { laws, lists };
}

// getDepartments returns the six permits with their opening dates.
export async function getDepartments() {
  const text = await page(BUREAU, "departments");
  return text.split(/^## /m).slice(1).map((part) => {
    const issues = part.match(/Issues the \*\*(.+?)\*\* \(`(\w+)`\)/);
    const opens = part.match(/Opens at (\d{4}-\d{2}-\d{2}) (\d{2}:\d{2}) UTC/);
    return issues && {
      department: part.split("\n")[0].trim(),
      motto: (part.match(/^\*(.+)\*$/m) || [])[1] || "",
      title: issues[1],
      id: issues[2],
      opens: opens ? new Date(`${opens[1]}T${opens[2]}:00Z`) : null,
    };
  }).filter(Boolean);
}

export async function getBalance(address) {
  const m = (await query(`bank/balances/${address}`, "").catch(() => "")).match(/(\d+)ugnot/);
  return m ? Number(m[1]) / 1e6 : 0;
}

// getFile returns everything the site needs to know about one player.
export async function getFile(address) {
  if (!isAddress(address)) throw new Error("not a gno.land address");
  const ask = async (pkg, fn, ...args) =>
    (await evaluate(pkg, `${fn}(${args.map((a) => JSON.stringify(a)).join(",")})`))[0];
  const [status, caseRef, appealsLeft, credential, member, pool, balance, citizen] = await Promise.all([
    ask(BUREAU, "GetApplicationStatus", address, "grass"),
    ask(BUREAU, "GetCaseRef", address, "grass"),
    ask(BUREAU, "GetAppealsRemaining", address, "grass"),
    ask(BUREAU, "GetCredentialID", address, "grass"),
    // null when the club cannot be reached (for example before its package is live).
    ask(CLUB, "IsMember", address).catch(() => null),
    ask(BUREAU, "PoolSize", "grass"),
    getBalance(address),
    page(BUREAU, `citizen/${address}`),
  ]);
  const section = (citizen.split("## Notices")[1] || "").split("\n## ")[0];
  const notices = tableRows(section).map((c) => ({
    number: plain(c[0]).replace("#", ""),
    permit: plain(c[1]).toLowerCase(),
    action: plain(c[2]),
    result: plain(c[3]),
    reason: plain(c[4]),
    law: plain(c[5]),
  })).filter((n) => n.permit === "grass");
  return { address, status, caseRef, appealsLeft, credential, member, pool, balance, notices, last: notices[0] || null };
}

// previewAppeal asks whether an appeal can be filed now. It never says
// whether the answers are right: the contract does not grade in advance.
export async function previewAppeal(address, form, place) {
  const args = [address, "grass", form, place, "POOL"].map((a) => JSON.stringify(a)).join(",");
  return (await evaluate(BUREAU, `PreviewAppeal(${args})`))[0];
}
