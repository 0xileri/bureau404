// wallet.js talks to Adena, the gno.land browser wallet. The site never sees
// a key: Adena shows every transaction and the player approves it there.

import { CHAIN_ID, NETWORK, parseResults } from "./chain.js";

export class WalletError extends Error {
  constructor(code, message) {
    super(message);
    this.code = code;
  }
}

const ok = (res) => res?.status === "success";
const pause = (ms) => new Promise((r) => setTimeout(r, ms));

// Extensions add their API shortly after the page starts.
export async function findWallet() {
  for (let i = 0; i < 12 && !window.adena; i++) await pause(125);
  return window.adena || null;
}

export async function connect() {
  const adena = await findWallet();
  if (!adena) throw new WalletError("missing", "Adena is not installed in this browser.");

  const joined = await adena.AddEstablish("Bureau 404");
  if (!ok(joined) && joined?.type !== "ALREADY_CONNECTED") {
    throw new WalletError("refused", "Adena did not connect. Open it, unlock it, and try again.");
  }
  await useNetwork(adena);

  const account = await adena.GetAccount();
  if (!ok(account) || !account.data?.address) {
    throw new WalletError("locked", "Adena is connected but locked. Unlock it and try again.");
  }
  return account.data.address;
}

async function useNetwork(adena) {
  const network = await adena.GetNetwork?.().catch(() => null);
  if (network?.data?.chainId === CHAIN_ID) return;
  const switched = await adena.SwitchNetwork(CHAIN_ID);
  if (!ok(switched) && switched?.type !== "REDUNDANT_CHANGE_REQUEST") {
    throw new WalletError("network", `Adena is on another network. Switch it to ${NETWORK.name} (${CHAIN_ID}) and try again.`);
  }
}

export function onAccountChange(callback) {
  window.adena?.On?.("changedAccount", callback);
}

// call asks Adena to sign one contract call and returns the contract's reply
// (for example "WELCOME"), or "" if the wallet did not pass it on.
export async function call(address, pkgPath, func, args) {
  const adena = await findWallet();
  if (!adena) throw new WalletError("missing", "Adena is not installed in this browser.");
  await useNetwork(adena);
  const res = await adena.DoContract(
    { messages: [{ type: "/vm.m_call", value: { caller: address, send: "", pkg_path: pkgPath, func, args } }] },
    { withNotification: false, isVisibleResult: false },
  );
  if (!ok(res)) {
    if (/REJECT/.test(res?.type || "")) throw new WalletError("cancelled", "You closed the request. Nothing was sent.");
    throw new WalletError("failed", res?.message || "The transaction did not go through.");
  }
  return readReply(res.data);
}

function readReply(data) {
  const found = [];
  const walk = (v, depth) => {
    if (!v || typeof v !== "object" || depth > 5) return;
    for (const [key, value] of Object.entries(v)) {
      if (key.toLowerCase() === "data" && typeof value === "string") found.push(value);
      else walk(value, depth + 1);
    }
  };
  walk(data, 0);
  for (const encoded of found) {
    try {
      const [reply] = parseResults(atob(encoded).trim());
      if (typeof reply === "string" && /^[A-Z_]+/.test(reply)) return reply;
    } catch {
      // Not a reply; keep looking.
    }
  }
  return "";
}
