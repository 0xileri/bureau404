// app.js draws the page: the live letter and register, and the desk, where a
// player goes through Apply, Appeal and Enter the club. Text from the network
// is always added as text, never as HTML.

import * as chain from "./chain.js";
import * as wallet from "./wallet.js";

const $ = (id) => document.getElementById(id);

function h(tag, props = {}, ...children) {
  const el = document.createElement(tag);
  for (const [key, value] of Object.entries(props)) {
    if (value == null || value === false) continue;
    if (key === "class") el.className = value;
    else if (key.startsWith("on")) el.addEventListener(key.slice(2), value);
    else el.setAttribute(key, value === true ? "" : value);
  }
  el.append(...children.flat().filter((c) => c != null && c !== false));
  return el;
}

function mark() {
  const svg = document.createElementNS("http://www.w3.org/2000/svg", "svg");
  const use = document.createElementNS("http://www.w3.org/2000/svg", "use");
  use.setAttribute("href", "#mark");
  svg.setAttribute("aria-hidden", "true");
  svg.append(use);
  return svg;
}

// ---- Plain words ----------------------------------------------------------

const PERMIT_NAMES = {
  grass: "Touch Grass", opinion: "Have an Opinion", busy: "Unemployed but Busy",
  forms: "Fill Out Forms", procrastinate: "Procrastinate", exit: "Exit Visa",
};

const REASONS = {
  PRIOR_REJECTION_REQUIRED: "Had never been rejected before",
  WRONG_FORM: "Wrong form",
  WRONG_DECLARATION: "Wrong declaration",
  SUPERSEDED_FORM: "Used a form that a later rule replaced",
  BORROWED_PAPERWORK: "Used another citizen's answers",
  UNCORRECTED_TEXT: "Missed a correction to the rules",
  PERSONAL_CHOICE: "Made a personal choice",
  STALE_SHIFT: "Declared an old shift",
  SELF_DOUBT: "The form got its own length wrong",
  OFF_BY_ONE: "Miscounted the appeal",
  MISSING_WITNESS: "No witness",
  SELF_WITNESS: "Tried to be their own witness",
  WITNESS_NOT_REJECTED: "The witness had never been rejected",
  NO_WITNESS_CONSENT: "The witness had not agreed",
  WITNESS_CONSENT_REVOKED: "The witness changed their mind",
  APPROVED: "Found the loophole",
  REOPENED: "File reopened",
};
const reason = (code) => REASONS[code] || code;

const ADVICE = {
  WRONG_FORM: "That is not your form. Check which list applies today, then find the row for your 1st digit.",
  SUPERSEDED_FORM: "So close. That form was right until a later rule replaced it. Look for another rule about forms.",
  WRONG_DECLARATION: "Your form was right, but the place was not. Check the row for your 2nd digit.",
  BORROWED_PAPERWORK: "That form belongs to a citizen with another case number. Check which list applies today, then use the row whose number is your own 1st digit (rows start at 0).",
};

const ERRORS = {
  POOL_OFFER_LIMIT: "You already have offers waiting. Each player can have five open at a time.",
  POOL_FULL: "There are enough witnesses for now. Thank you for offering.",
  POOL_EMPTY: "No witnesses are waiting right now. Try again once another player has offered to help.",
  ATTEMPT_LIMIT: "You have used all 8 appeals on this file.",
  COOLING_OFF: "Your file cannot be reopened yet. The Bureau makes you wait 1,000 blocks after your last appeal.",
};

// The rules of the grass permit in plain words. The official text is read
// from the contract and shown under them.
const PLAIN_RULES = [
  ["G-02", "Find your form in List A, in the row of your 1st digit."],
  ["G-03", "Find your place in List L, in the row of your 2nd digit."],
  ["G-04", "You need a witness. We use a stranger who has already agreed to help."],
  ["G-06", "In December, January and February, find your form in List B instead, in the row of your 1st digit."],
  ["§4", "If two rules disagree, the one with the higher number wins."],
];

const HINTS = [
  "Two of the rules tell you where to find your form. They cannot both be right.",
  "Look at today's date, then at rule G-06.",
  "Once you know the list, use the row with the same number as your 1st digit. Rows start at 0.",
];

// ---- The live parts of the page -------------------------------------------

async function showRegister() {
  const fail = (el, columns) => {
    const text = "The network did not answer. Reload the page to try again.";
    el.replaceChildren(columns ? h("tr", {}, h("td", { colspan: columns, class: "quiet" }, text)) : h("li", { class: "quiet" }, text));
  };

  chain.getStats().then((stats) => {
    for (const el of document.querySelectorAll("[data-count]")) el.textContent = stats[el.dataset.count].toLocaleString("en");
  }).catch(() => {});

  chain.getNotices().then((notices) => {
    if (!notices.length) {
      $("notices").replaceChildren(h("tr", {}, h("td", { colspan: "5", class: "quiet" },
        `No decisions yet on ${chain.NETWORK.name}. Be the first citizen to be rejected.`)));
      return;
    }
    $("notices").replaceChildren(...notices.slice(0, 8).map((n) => h("tr", {},
      h("td", { class: "mono" }, h("a", { href: `${chain.BUREAU_WEB}:notice/${Number(n.number)}` }, n.number)),
      h("td", { class: "mono" }, n.citizen),
      h("td", {}, PERMIT_NAMES[n.permit] || n.permit),
      h("td", {}, h("span", { class: n.approved ? "tag tag-yes" : "tag" }, n.approved ? "Approved" : n.result === "REJECTED" ? "Rejected" : "Reopened")),
      h("td", {}, reason(n.reason)),
    )));
    if (notices[0]) showLetter(notices[0]);
  }).catch(() => fail($("notices"), 5));

  chain.getDepartments().then((list) => {
    if (!list.length) throw new Error("no departments");
    $("permit-list").replaceChildren(...list.map(permitRow));
  }).catch(() => fail($("permit-list")));
}

function showLetter(n) {
  $("letter-number").textContent = `No. ${n.number}`;
  $("letter-to").textContent = n.citizen;
  $("letter-subject").textContent = PERMIT_NAMES[n.permit] || n.permit;
  $("letter-body").textContent = n.approved
    ? "Dear citizen, you found the loophole. We have no choice but to approve you. Please do not tell the others."
    : n.reason === "PRIOR_REJECTION_REQUIRED"
      ? "Dear citizen, we cannot approve anyone who has never been rejected. You have now been rejected. Congratulations."
      : `Dear citizen, your appeal was read with care and rejected. Reason: ${reason(n.reason).toLowerCase()}.`;
  $("letter-stamp").textContent = n.approved ? "Approved" : "Rejected";
  $("letter-stamp").classList.toggle("stamp-solid", n.approved);
  $("letter-caption").textContent = "The Bureau's latest decision, live from the network";
}

function permitRow(p) {
  const open = !p.opens || p.opens <= new Date();
  const date = p.opens?.toLocaleDateString("en-GB", { day: "numeric", month: "long", timeZone: "UTC" });
  return h("li", {},
    h("h3", {}, p.title),
    h("p", { class: "motto" }, p.motto),
    p.id === "grass"
      ? h("a", { class: "btn btn-small btn-black", href: "#play" }, "Play here")
      : open
        ? h("a", { class: "btn btn-small btn-line", href: `${chain.BUREAU_WEB}:permit/${p.id}` }, "Open on gno.land")
        : h("span", { class: "closed" }, `Opens ${date}`),
  );
}

// ---- The desk -------------------------------------------------------------

const state = { address: "", file: null, laws: null, busy: "", problem: null, hints: 0, form: "", place: "" };

const button = (text, onclick, props = {}) =>
  h("button", { class: "btn btn-black", type: "button", onclick, disabled: !!state.busy, ...props }, state.busy || text);

function alertBox(title, text) {
  return h("div", { class: "alert", role: "status" }, h("strong", {}, title), text);
}

function draw() {
  const { address, file } = state;
  $("connect").textContent = address ? chain.shortAddress(address) : "Connect wallet";

  const step = !file ? 1 : file.member ? 4 : file.status === "APPROVED" ? 3 : file.status === "REJECTED" ? 2 : 1;
  for (const li of $("progress").children) {
    const n = Number(li.dataset.step);
    li.dataset.state = n < step ? "done" : n === step ? "now" : "next";
    if (n === step) li.setAttribute("aria-current", "step");
    else li.removeAttribute("aria-current");
  }

  const view = !address ? welcomeView() : !file ? loadingView()
    : step === 4 ? memberView() : step === 3 ? clubView() : step === 2 ? appealView() : applyView();
  $("desk").replaceChildren(...[state.problem && alertBox(state.problem.title, state.problem.text), ...view].filter(Boolean));
}

const otherNetwork = () => (chain.NETWORK.free ? chain.NETWORKS.mainnet : chain.NETWORKS.onyx);

function welcomeView() {
  const net = chain.NETWORK;
  return [
    h("h3", {}, "Connect your wallet to begin"),
    h("p", { class: "say" }, `You are playing on ${net.name}. Your wallet is your identity here. There is no sign-up and no password for this site.`),
    h("ol", { class: "ready" },
      h("li", {}, "Add ", h("a", { href: "https://adena.app" }, "Adena"), ", a free wallet, to your browser on a computer."),
      net.free
        ? h("li", {}, "Get free test coins from the ", h("a", { href: "https://faucet.gno.land" }, "faucet"), " (pick Onyx). One GNOT is plenty.")
        : h("li", {}, "Have about 1 GNOT in that wallet. Each move costs a small fee and a little storage, paid to the network, not to us."),
      h("li", {}, "Press Connect. The site asks Adena to switch to ", h("span", { class: "mono" }, net.chainId), "."),
    ),
    h("div", { class: "actions" }, button("Connect wallet", connect)),
    h("p", { class: "small" },
      net.free ? "This is the free practice copy. " : "No GNOT? ",
      h("a", { href: "#", onclick: (e) => { e.preventDefault(); chain.switchNetwork(otherNetwork().id); } },
        net.free ? "Play on mainnet instead" : "Play for free on the Onyx test network"),
      "."),
  ];
}

const loadingView = () => [
  h("h3", {}, "Fetching your file"),
  h("p", { class: "say" }, state.problem ? "" : "The Bureau is looking for it. This takes a few seconds."),
  state.problem && h("div", { class: "actions" }, button("Try again", () => refresh())),
];

function applyView() {
  if (state.file.balance < 0.5) {
    if (!chain.NETWORK.free) {
      return [
        h("h3", {}, "You need a little GNOT"),
        h("p", { class: "say" }, `Your wallet has ${state.file.balance} GNOT on gno.land mainnet. Playing uses about 1. You can also play the same game for free on the Onyx test network.`),
        h("div", { class: "actions" },
          button("Play for free on Onyx", () => chain.switchNetwork("onyx")),
          button("I have them now", () => refresh(), { class: "btn btn-line" })),
      ];
    }
    return [
      h("h3", {}, "You need a few test coins"),
      h("p", { class: "say" }, `Your wallet has ${state.file.balance} GNOT on Onyx. Playing uses less than 1. They are free and have no value.`),
      h("div", { class: "actions" },
        h("a", { class: "btn btn-black", href: "https://faucet.gno.land", target: "_blank", rel: "noopener" }, "Open the faucet"),
        button("I have them now", () => refresh(), { class: "btn btn-line" })),
    ];
  }
  return [
    h("h3", {}, "Ask for permission to touch grass"),
    h("p", { class: "say" }, "You will be rejected. That is how it starts. Your rejection comes with the case number you need to win."),
    h("div", { class: "actions" }, button("Apply for the permit", apply)),
    h("p", { class: "small" }, "Adena will open and ask you to approve."),
  ];
}

function appealView() {
  const { file, laws } = state;
  const digits = file.caseRef.replace(/\D/g, "");
  const advice = file.last?.action === "APPEAL" && file.last.result === "REJECTED";

  if (file.appealsLeft === 0) {
    return [
      h("h3", {}, "You are out of appeals"),
      h("p", { class: "say" }, "The Bureau lets you reopen your file after a wait of 1,000 blocks. You get a new case number and 8 new appeals."),
      h("div", { class: "actions" }, button("Reopen my file", reopen)),
    ];
  }
  return [
    !state.problem && advice && alertBox("Rejected again", ADVICE[file.last.reason] || reason(file.last.reason)),
    h("h3", {}, advice ? "Try another appeal" : "Rejected. Now find the loophole."),
    h("div", { class: "case" },
      h("div", { class: "case-ref", role: "img", "aria-label": `Case number ${file.caseRef}. First digit ${digits[0]}, second digit ${digits[1]}.` },
        h("span", { class: "rest" }, file.caseRef.slice(0, 2)),
        h("span", { class: "digit" }, h("small", {}, "1st digit"), h("b", {}, digits[0])),
        h("span", { class: "digit" }, h("small", {}, "2nd digit"), h("b", {}, digits[1])),
        h("span", { class: "rest" }, file.caseRef.slice(4))),
      h("p", {}, "This is your case number. For this permit only the first two digits matter. The rules tell you what to do with them."),
    ),
    laws ? puzzle(laws) : h("p", { class: "say" }, state.problem ? "" : "Fetching the rules…"),
  ];
}

function puzzle({ laws, lists }) {
  const { file } = state;
  const pick = (name, letter, title, note) => h("fieldset", {},
    h("legend", {}, title, h("span", {}, note)),
    lists[letter].map(({ row, entry }) => h("label", { class: "pick" },
      h("input", {
        type: "radio", name, value: entry, checked: state[name] === entry, disabled: !!state.busy,
        onchange: () => { state[name] = entry; updateAnswer(); },
      }),
      h("b", {}, String(row)), entry)));

  return h("div", { class: "puzzle" },
    h("div", {},
      h("h4", {}, "The rules"),
      h("ul", { class: "rules" }, PLAIN_RULES.map(([id, text]) => h("li", {}, h("span", { class: "mono" }, id), h("span", {}, text)))),
      h("details", {}, h("summary", {}, "Read the official text"),
        h("div", { class: "official" },
          laws.map((l) => h("p", {}, h("strong", {}, `${l.id} `), l.text)),
          h("p", {}, "The law calls the lists \"schedules\". ", h("a", { href: `${chain.BUREAU_WEB}:laws` }, "Read the general rules, including §4"), "."))),
      h("div", { class: "hints" },
        HINTS.slice(0, state.hints).map((t) => h("p", {}, t)),
        state.hints < HINTS.length && h("button", { class: "text-btn", type: "button", onclick: () => { state.hints++; render(); } },
          state.hints ? "Another hint" : "Give me a hint")),
    ),
    h("div", {},
      h("h4", {}, "Choose one form and one place"),
      h("div", { class: "lists" },
        pick("form", "A", "List A", "Forms"),
        pick("form", "B", "List B", "Winter forms"),
        pick("place", "L", "List L", "Places")),
      h("div", { class: "answer" },
        h("dl", {},
          h("div", {}, h("dt", {}, "Form"), h("dd", { id: "answer-form" })),
          h("div", {}, h("dt", {}, "Place"), h("dd", { id: "answer-place" })),
          h("div", {}, h("dt", {}, "Witness"), h("dd", { class: "words" }, file.pool ? `A stranger (${file.pool} waiting)` : "Nobody is waiting"))),
        h("div", { class: "actions" },
          button("Send my appeal", appeal, { id: "send-appeal" }),
          h("span", {}, `${file.appealsLeft} ${file.appealsLeft === 1 ? "appeal" : "appeals"} left`))),
    ));
}

function updateAnswer() {
  for (const name of ["form", "place"]) {
    const el = $(`answer-${name}`);
    if (!el) return;
    el.textContent = state[name] || "Not chosen yet";
    el.classList.toggle("empty", !state[name]);
  }
  $("send-appeal").disabled = !!state.busy || !state.form || !state.place || !state.file.pool;
}

const certificate = () => h("div", { class: "certificate" },
  h("div", {}, mark(), h("h3", {}, "Permit to Touch Grass"),
    h("dl", {},
      h("div", {}, h("dt", {}, "Number"), h("dd", { class: "mono" }, state.file.credential)),
      h("div", {}, h("dt", {}, "Holder"), h("dd", { class: "mono" }, state.file.address)))),
  h("span", { class: "stamp stamp-solid" }, "Approved"));

function clubView() {
  if (state.file.member === null) {
    return [
      certificate(),
      h("h3", {}, "You found the loophole. You hold the permit."),
      h("p", { class: "say" }, `The Grass Club, the app that checks this permit at its door, is not open yet on ${chain.NETWORK.name}. Your permit is on record and stays valid; come back later to enter.`),
      h("div", { class: "actions" }, button("Check again", () => refresh())),
    ];
  }
  return [
    certificate(),
    h("h3", {}, "You found the loophole. Now use it."),
    h("p", { class: "say" }, "The Grass Club is a separate app. At the door it asks the Bureau whether you hold this permit. You do."),
    h("div", { class: "actions" }, button("Enter the Grass Club", enterClub)),
  ];
}

function memberView() {
  const { credential } = state.file;
  const proof = `${chain.BUREAU_WEB}:verify/${credential}`;
  const post = `https://x.com/intent/post?text=${encodeURIComponent(`I was rejected by Bureau 404 and found the loophole. Check my permit: ${proof}`)}`;
  return [
    certificate(),
    h("h3", {}, "Welcome to the Grass Club"),
    h("p", { class: "say" }, "You may now touch grass. New players need witnesses too, and you can vouch for five of them."),
    h("div", { class: "actions" },
      button("Help five strangers", offer),
      h("a", { class: "btn btn-line", href: post, target: "_blank", rel: "noopener" }, "Share on X"),
      h("a", { class: "btn btn-line", href: proof, target: "_blank", rel: "noopener" }, "See the proof")),
    h("p", { class: "small" }, h("a", { href: chain.CLUB_WEB }, "See the member list"), " or ", h("a", { href: "#permits" }, "try a harder permit"), "."),
  ];
}

// ---- Actions --------------------------------------------------------------

function render() {
  draw();
  updateAnswer();
}

async function connect() {
  state.problem = null;
  state.busy = "Waiting for Adena…";
  render();
  try {
    state.address = await wallet.connect();
    sessionStorage.setItem("bureau404-connected", "1");
  } catch (err) {
    state.problem = {
      title: err.code === "missing" ? "Adena was not found" : "Could not connect",
      text: err.code === "missing" ? "Adena is an add-on for browsers on a computer. Install it, then reload this page." : err.message,
    };
  }
  state.busy = "";
  render();
  if (state.address) await refresh();
}

async function refresh() {
  const { address } = state;
  if (!address) return;
  try {
    const [file, laws] = await Promise.all([chain.getFile(address), state.laws || chain.getGrassLaws()]);
    if (address !== state.address) return;
    Object.assign(state, { file, laws });
    if (state.problem?.network) state.problem = null;
  } catch {
    state.problem = { title: "The network did not answer", text: "Nothing is lost. Try again in a moment.", network: true };
  }
  render();
}

// act signs one call, then waits until the network shows its effect.
async function act(pkg, func, args, changed) {
  state.problem = null;
  state.busy = "Approve it in Adena…";
  render();
  const before = state.file;
  let reply = "";
  try {
    reply = await wallet.call(state.address, pkg, func, args);
    state.busy = "The Bureau is deciding…";
    render();
    for (let i = 0; i < 10; i++) {
      const file = await chain.getFile(state.address).catch(() => null);
      if (file) state.file = file;
      if (file && changed(before, file)) break;
      if (reply.startsWith("ERROR")) break;
      await new Promise((r) => setTimeout(r, 1500));
    }
    if (reply.startsWith("ERROR")) explain(reply);
  } catch (err) {
    state.problem = { title: err.code === "cancelled" ? "Cancelled" : "That did not work", text: err.message };
  }
  state.busy = "";
  render();
  showRegister();
  return reply;
}

function explain(token) {
  const code = token.replace("ERROR:", "").split(" ")[0];
  state.problem = { title: "Nothing was recorded", text: ERRORS[code] || `The Bureau answered ${code} and changed nothing.` };
}

const newNotice = (a, b) => b.last?.number !== a.last?.number;

const apply = () => act(chain.BUREAU, "Apply", ["grass"], newNotice);
const reopen = () => act(chain.BUREAU, "ReopenFile", ["grass"], (a, b) => b.caseRef !== a.caseRef);
const enterClub = () => act(chain.CLUB, "EnterClub", [], (a, b) => b.member);

async function appeal() {
  const { address, form, place } = state;
  state.problem = null;
  state.busy = "Checking your paperwork…";
  render();
  try {
    const answer = await chain.previewAppeal(address, form, place);
    if (answer.startsWith("ERROR")) {
      explain(answer);
      state.busy = "";
      return render();
    }
  } catch {
    // The check is optional: the contract makes the same one.
  }
  await act(chain.BUREAU, "Appeal", ["grass", form, place, "POOL"], newNotice);
  $("desk").scrollIntoView({ block: "start" });
}

async function offer() {
  const before = state.file.pool;
  const reply = await act(chain.BUREAU, "OfferPoolWitness", ["grass", "5"], (a, b) => b.pool > a.pool);
  if (!state.problem && (state.file.pool > before || reply.startsWith("OFFERED"))) {
    state.problem = { title: "Thank you", text: "Your offers are in the pool. The next players can use them." };
    render();
  }
}

// Network: the switch in the header, and every link that points at gno.land.
function showNetwork() {
  const net = chain.NETWORK;
  document.documentElement.dataset.network = net.id;
  const picker = $("network");
  for (const n of Object.values(chain.NETWORKS)) {
    picker.append(h("option", { value: n.id, selected: n.id === net.id }, n.short));
  }
  picker.addEventListener("change", () => chain.switchNetwork(picker.value));
  for (const a of document.querySelectorAll("a[data-web]")) a.href = chain.WEB + a.dataset.web;
  $("net-fine").textContent = net.free
    ? "You are on the Onyx test network: free test coins, no value. The judged version runs on gno.land mainnet."
    : "You are on gno.land mainnet. Moves cost a little GNOT. Prefer it free? Switch to Onyx at the top.";
}

$("connect").addEventListener("click", () => {
  $("play").scrollIntoView();
  if (!state.address && !state.busy) connect();
});

showNetwork();
render();
showRegister();
wallet.findWallet().then((found) => {
  if (!found) return;
  wallet.onAccountChange((address) => {
    if (!state.address || !chain.isAddress(address)) return;
    Object.assign(state, { address, file: null, problem: null, hints: 0, form: "", place: "" });
    render();
    refresh();
  });
  if (sessionStorage.getItem("bureau404-connected")) connect();
});
