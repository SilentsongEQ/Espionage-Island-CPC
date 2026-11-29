"use strict";

const { rows, symbols, start, size, spans, xrefs } = window.disassembly;
const end = start + size - 1;
const byId = (id) => document.getElementById(id);
const hex = (address) => address.toString(16).toUpperCase().padStart(4, "0");
const addressText = (address) => "$" + hex(address);
const kindNames = { routine: "Routine", block: "Code block", data: "Data", firmware: "CPC firmware", address: "Address" };
const categoryNames = {
  traced_instruction: "Traced code", residual_instruction: "Residual code",
  pointer_table: "Pointer table", structured_record: "Structured data", text: "Text",
  captured_or_mutable_workspace: "Captured workspace", identified_zero_fill: "Zero fill",
  unassigned_zero: "Unassigned zero bytes",
};
const categories = {
  traced_instruction: "code", residual_instruction: "code", pointer_table: "data",
  structured_record: "data", text: "text", captured_or_mutable_workspace: "other",
  identified_zero_fill: "other", unassigned_zero: "other",
};
const nameIndex = new Map(symbols.map((symbol) => [symbol.name, symbol]));
const addressIndex = new Map(symbols.map((symbol) => [symbol.address, symbol]));
const lineIndex = new Map(symbols.filter((symbol) => symbol.line !== null).map((symbol) => [symbol.line, symbol]));
const imageLines = new Uint16Array(size);
const imageSpans = new Uint16Array(size);
const inbound = new Map();
const outbound = new Map();
const owners = [];
const codeScroll = byId("code-scroll");
const search = byId("search");
const pageSize = 150;
const explorer = byId("symbol-results");
let filter = "routine";
let selection;
let fullListing = false;
let listingPage = 0;
let requestedMobileScroll = false;
let firstSearchResult;

function element(tag, className, content) {
  const node = document.createElement(tag);
  if (className) node.className = className;
  if (content !== undefined) node.textContent = content;
  return node;
}

function link(target, content, className) {
  const node = element("a", className, content);
  node.href = "#" + target;
  return node;
}

function splitAssembly(source) {
  const comment = source.search(/^(?:[^";]|"[^"]*")*?;/);
  if (comment < 0) return [source, ""];
  const before = source.match(/^(?:[^";]|"[^"]*")*?(?=;)/)[0];
  return [before, source.slice(before.length)];
}

function tokenize(source) {
  return source.match(/"[^"]*"|\$[0-9A-Fa-f]+|[A-Za-z_][A-Za-z_0-9]*|[^"$A-Za-z_]+|["$]/g) ?? [];
}

function tokenTarget(token, operation, index) {
  const name = nameIndex.get(token);
  if (name) return name.name;
  if (index < 1 || !/^\$[0-9A-Fa-f]{4}$/.test(token) || !/^(CALL|JP|JR|DJNZ|DW|LD)$/.test(operation)) {
    return null;
  }
  const address = Number.parseInt(token.slice(1), 16);
  const symbol = addressIndex.get(address);
  if (symbol) return symbol.name;
  return address >= start && address <= end && operation !== "LD" ? hex(address) : null;
}

function addReference(from, target, operation) {
  if (from < start || from > end) return;
  const line = imageLines[from - start];
  const owner = owners[line];
  const reference = { from, target, operation, owner };
  if (!inbound.has(target)) inbound.set(target, new Map());
  const address = nameIndex.get(target)?.address ?? Number.parseInt(target, 16);
  if (address === from) return;
  inbound.get(target).set(from, reference);
  if (!outbound.has(line)) outbound.set(line, new Map());
  outbound.get(line).set(target, reference);
}

function setupIndex() {
  spans.forEach((span, index) => {
    imageSpans.fill(index, parseInt(span.start, 16) - start, parseInt(span.end_exclusive, 16) - start);
  });
  let lastLabel = null;
  let lastCodeLabel = null;
  rows.forEach(([, address, bytes], index) => {
    const symbol = lineIndex.get(index);
    if (symbol) {
      lastLabel = symbol.name;
      if (symbol.kind !== "data") lastCodeLabel = symbol.name;
    }
    const isCode = bytes && /instruction$/.test(categoryAt(address) ?? "");
    owners[index] = isCode ? lastCodeLabel : lastLabel;
    if (bytes) imageLines.fill(index, address - start, address - start + bytes.length / 2);
  });
  rows.forEach(([line, address, bytes]) => {
    if (!bytes) return;
    const [code] = splitAssembly(line);
    const tokens = tokenize(code.trimStart());
    tokens.forEach((token, index) => {
      const target = tokenTarget(token, tokens[0], index);
      if (target) addReference(address, target, code.trim());
    });
  });
  xrefs.forEach(({ from, to, operation }) => {
    const address = parseInt(to, 16);
    const target = addressIndex.get(address)?.name ?? (address >= start && address <= end ? to : null);
    if (target) addReference(parseInt(from, 16), target, operation);
  });
}

function categoryAt(address) {
  return address >= start && address <= end ? spans[imageSpans[address - start]].category : null;
}

function kindColor(item) {
  if (item.kind === "routine" || item.kind === "block" || item.kind === "firmware") return "code";
  return categories[categoryAt(item.address)] ?? "data";
}

function parseAddress(value) {
  const text = value.trim();
  if (/^(?:\$|0x)?[0-9a-f]{4}$/i.test(text)) return parseInt(text.replace(/^(\$|0x)/i, ""), 16);
  return null;
}

function addressItem(address) {
  if (address < start || address > end) return addressIndex.get(address) ?? null;
  return {
    name: null, kind: "address", address, line: imageLines[address - start],
    description: categoryNames[categoryAt(address)], owner: owners[imageLines[address - start]],
  };
}

function targetOf(item) {
  return item.name ?? hex(item.address);
}

function navigate(target) {
  if (location.hash.slice(1) === target) {
    readLocation();
  } else {
    location.hash = target;
  }
}

function readLocation() {
  let target;
  try {
    target = decodeURIComponent(location.hash.slice(1)).toUpperCase();
  } catch {
    target = "";
  }
  const address = parseAddress(target);
  selection = nameIndex.get(target) ?? (address !== null && addressItem(address)) ?? nameIndex.get("INIT");
  if (!selection) selection = nameIndex.get("INIT");
  if (selection.line !== null) listingPage = Math.floor(selection.line / pageSize);
  if (!search.value.trim() && selection.name && filter !== "all" && selection.kind !== filter) {
    filter = selection.kind === "data" ? "data" : "all";
  }
  renderExplorer();
  renderListing(true);
  renderInspector();
  updateMap(selection.address);
  if (requestedMobileScroll && matchMedia("(max-width: 550px)").matches) {
    codeScroll.closest(".source").scrollIntoView({ block: "start" });
  }
  requestedMobileScroll = false;
}

function renderExplorer() {
  const value = search.value.trim().toUpperCase();
  const words = value.split(/\s+/);
  const address = parseAddress(value);
  const matches = (value
    ? symbols.filter((symbol) => words.every((word) => symbol.name.includes(word) || hex(symbol.address).includes(word.replace(/^\$/, ""))))
    : symbols.filter((symbol) => filter === "all" || symbol.kind === filter));
  if (value) matches.sort((a, b) => Number(b.name.startsWith(value)) - Number(a.name.startsWith(value)) || a.address - b.address);
  if (address !== null && addressItem(address)) {
    const exact = addressIndex.get(address);
    const index = exact ? matches.indexOf(exact) : -1;
    if (index !== -1) matches.splice(index, 1);
    matches.unshift(exact ?? addressItem(address));
  }
  byId("symbol-count").textContent = matches.length.toLocaleString();
  byId("filters").querySelectorAll("button").forEach((button) => {
    button.setAttribute("aria-pressed", String(button.dataset.filter === filter));
  });
  const items = document.createDocumentFragment();
  matches.forEach((symbol) => {
    const item = link(targetOf(symbol), undefined, "symbol-item");
    if (targetOf(selection) === targetOf(symbol)) item.setAttribute("aria-current", "location");
    item.append(element("i", "swatch " + kindColor(symbol)), element("span", "label", symbol.name ?? "Go to address"),
      element("span", "address", addressText(symbol.address)));
    items.append(item);
  });
  if (!matches.length) items.append(element("p", "empty", "No symbols match. Try a name or four-digit hex address."));
  const previousScroll = explorer.scrollTop;
  explorer.replaceChildren(items);
  explorer.scrollTop = previousScroll;
  firstSearchResult = matches[0];
}

function sectionFor(item, showFullListing = fullListing) {
  const first = item.line;
  if (showFullListing) return [listingPage * pageSize, Math.min(rows.length, (listingPage + 1) * pageSize)];
  if (first === null) return [0, 0];
  if (item.kind === "address") return [Math.max(0, first - 7), Math.min(rows.length, first + 28)];
  if (item.kind === "routine") {
    let lastInstruction = first;
    for (let row = first + 1; row < rows.length; row += 1) {
      if (lineIndex.get(row)?.kind === "routine") break;
      const [, address, bytes] = rows[row];
      if (bytes && categoryAt(address) === "traced_instruction") lastInstruction = row;
    }
    if (lastInstruction > first) return [first, lastInstruction + 1];
  }
  let last = first + 1;
  while (last < rows.length) {
    if (lineIndex.has(last)) break;
    last += 1;
  }
  while (last > first + 1 && (!rows[last - 1][0].trim() || rows[last - 1][0].trimStart().startsWith(";"))) last -= 1;
  return [first, last];
}

function renderLine(index) {
  const [raw, address, bytes] = rows[index];
  const line = element("div", "line");
  if (index === selection.line) line.classList.add("is-active");
  line.title = "Source line " + (index + 1);
  const addressCell = element("span", "line-address");
  if (address !== null) addressCell.append(link(hex(address), addressText(address)));
  const formattedBytes = bytes.match(/../g)?.join(" ") ?? "";
  const bytesCell = element("span", "line-bytes", formattedBytes);
  if (bytes) bytesCell.title = formattedBytes;
  const codeCell = element("span", "line-text");
  const label = lineIndex.get(index);
  if (label) {
    codeCell.append(link(label.name, raw.trim(), "label"));
  } else {
    const [code, comment] = splitAssembly(raw);
    const content = code.trimStart();
    const tokens = tokenize(content);
    if (content && code !== content) codeCell.append("  ");
    tokens.forEach((token, position) => {
      const reference = tokenTarget(token, tokens[0], position);
      if (reference) codeCell.append(link(reference, token));
      else if (position === 0 && bytes) codeCell.append(element("span", /^(DB|DW|DS)$/.test(token) ? "opcode data-op" : "opcode", token));
      else if (token.startsWith('"')) codeCell.append(element("span", "string", token));
      else if (/^\$[0-9a-f]+$/i.test(token)) codeCell.append(element("span", "number", token));
      else codeCell.append(token);
    });
    if (comment) codeCell.append(element("span", "comment", comment));
  }
  line.append(addressCell, bytesCell, codeCell);
  return line;
}

function renderListing(scrollToSelected) {
  const [first, last] = sectionFor(selection);
  const container = byId("code");
  const range = document.createDocumentFragment();
  for (let index = first; index < last; index += 1) range.append(renderLine(index));
  if (first === last) range.append(element("p", "empty", "This firmware entry is outside the captured game image. Select an incoming reference to see a game instruction that uses it."));
  container.replaceChildren(range);
  if (scrollToSelected) codeScroll.scrollTop = Math.max(0, (container.querySelector(".is-active")?.offsetTop ?? codeScroll.offsetTop) - codeScroll.offsetTop - 18);
  byId("source-path").textContent = selection.name ? "/ " + selection.name : "/ " + addressText(selection.address);
  byId("source-status").textContent = last ? ("Lines " + (first + 1).toLocaleString() + "–" + last.toLocaleString() + " / " + rows.length.toLocaleString()) : "Firmware";
  byId("source-mode").textContent = fullListing ? "Focused view" : "Full listing";
  byId("source-mode").setAttribute("aria-pressed", String(fullListing));
  const position = symbols.indexOf(selection);
  byId("previous").disabled = fullListing ? listingPage === 0 : position === 0;
  byId("next").disabled = fullListing ? (listingPage + 1) * pageSize >= rows.length : position === symbols.length - 1;
}

function changePage(direction) {
  if (fullListing) {
    listingPage += direction;
    renderListing(false);
    codeScroll.scrollTop = 0;
    return;
  }
  const index = symbols.indexOf(selection);
  let next = index !== -1 ? symbols[index + direction] : null;
  if (!next && index === -1) {
    const candidates = direction === 1 ? symbols : [...symbols].reverse();
    next = candidates.find((symbol) => (symbol.address - selection.address) * direction > 0);
  }
  if (next) navigate(next.name);
}

function referenceSection(title, references, incoming) {
  const section = element("section", "reference-section");
  const heading = element("h3", "", title);
  heading.append(element("span", "", references.length.toLocaleString()));
  section.append(heading);
  if (!references.length) {
    section.append(element("p", "", incoming ? "No indexed references to this location." : "No linked operands in this selection."));
    return section;
  }
  const list = element("ul", "reference-list");
  const append = (reference) => {
    const item = element("li");
    const label = incoming ? addressText(reference.from) + (reference.owner ? " · " + reference.owner : "") : reference.target;
    const itemLink = link(incoming ? hex(reference.from) : reference.target, label);
    itemLink.append(element("small", "", reference.operation));
    item.append(itemLink);
    list.append(item);
  };
  references.slice(0, 6).forEach(append);
  section.append(list);
  if (references.length > 6) {
    const button = element("button", "button more-references", "Show all " + references.length);
    button.type = "button";
    button.addEventListener("click", () => {
      references.slice(6).forEach(append);
      button.remove();
    });
    section.append(button);
  }
  return section;
}

function renderInspector() {
  const inspector = byId("inspector");
  const item = selection;
  const badge = element("div", "type-tag");
  badge.append(element("i", "swatch " + kindColor(item)), element("span", "", kindNames[item.kind]));
  const title = element("h3", "symbol-title", item.name ?? addressText(item.address));
  const loc = element("p", "symbol-location", addressText(item.address));
  const purpose = element("p", "symbol-purpose", item.purpose || item.description);
  if (item.kind === "address" && item.owner) {
    purpose.append(document.createElement("br"), link(item.owner, item.owner, "mono"));
  }
  const fields = element("dl", "detail-fields");
  const details = [["input", "Input"], ["result", "Result"], ["preserves", "Preserves"], ["notes", "Notes"]];
  for (const [field, label] of details) {
    if (item[field]) fields.append(element("dt", "", label), element("dd", "", item[field]));
  }
  if (item.kind === "address") {
    const [, rowAddress, bytes] = rows[item.line];
    const offset = (item.address - rowAddress) * 2;
    fields.append(element("dt", "", "Byte at address"), element("dd", "mono", "$" + bytes.slice(offset, offset + 2)));
  }
  const target = targetOf(item);
  const alias = addressIndex.get(item.address)?.name;
  const incoming = new Map([...(inbound.get(alias) ?? []), ...(inbound.get(target) ?? [])]);
  const [first, last] = item.kind === "address" ? [item.line, item.line + 1] : sectionFor(item, false);
  const visibleOutgoing = [];
  for (let row = first; row < last; row += 1) visibleOutgoing.push(...(outbound.get(row)?.values() ?? []));
  inspector.replaceChildren(badge, title, loc, purpose, fields,
    referenceSection("Referenced by", [...incoming.values()].sort((a, b) => a.from - b.from), true),
    referenceSection("Links to", visibleOutgoing, false));
  inspector.scrollTop = 0;
}

function updateMap(address) {
  const inImage = address >= start && address <= end;
  const marker = byId("map-marker");
  marker.hidden = !inImage;
  if (inImage) {
    marker.style.left = ((address - start) * 100 / (size - 1)) + "%";
    byId("memory-slider").value = address;
    byId("memory-slider").setAttribute("aria-valuetext", addressText(address));
  }
}

function initializeMap() {
  const segments = byId("map-segments");
  for (const span of spans) {
    const segment = element("span", categories[span.category]);
    segment.style.flex = span.bytes + " 1 0";
    segments.append(segment);
  }
  const axis = byId("map-axis");
  [start, 0x7000, 0x8000, 0x9000, end].forEach((address) => {
    const tick = element("span", "", addressText(address));
    tick.style.left = ((address - start) * 100 / (size - 1)) + "%";
    axis.append(tick);
  });
  byId("range-stat").textContent = addressText(start) + "–" + addressText(end);
  byId("size-stat").textContent = size.toLocaleString() + " bytes";
  byId("about-bytes").textContent = size.toLocaleString();
  const credit = rows.find(([text]) => text.startsWith("; Disassembly by "))?.[0];
  byId("about-source").textContent = (credit ? credit.slice(2) + " " : "") + "Based on the running Amstrad CPC snapshot.";
  const slider = byId("memory-slider");
  slider.min = start;
  slider.max = end;
  slider.addEventListener("input", () => updateMap(Number(slider.value)));
  slider.addEventListener("change", () => navigate(hex(Number(slider.value))));
  const track = byId("map-track");
  const tooltip = byId("map-tooltip");
  track.addEventListener("pointermove", (event) => {
    if (event.pointerType === "touch") return;
    const bounds = track.getBoundingClientRect();
    const part = Math.min(1, Math.max(0, (event.clientX - bounds.left) / bounds.width));
    const address = start + Math.round((size - 1) * part);
    tooltip.textContent = addressText(address) + " · " + categoryNames[categoryAt(address)];
    tooltip.style.left = Math.min(88, Math.max(12, part * 100)) + "%";
    tooltip.hidden = false;
  });
  track.addEventListener("pointerleave", () => { tooltip.hidden = true; });
}

function setupShortcuts() {
  const shortcuts = byId("shortcut-links");
  const entries = [
    ["GAME_VARIABLES", "Game variables"], ["ROOM_POINTERS", "Room descriptions"],
    ["OBJECT_POINTERS", "Object descriptions"], ["MESSAGE_POINTERS", "Message table"],
    ["DICTIONARY", "Dictionary"], ["AUTO_RULES", "Automatic rules"],
    ["INITIAL_ITEM_ROOMS", "Initial object locations"],
  ];
  for (const [name, label] of entries) {
    if (nameIndex.has(name)) shortcuts.append(link(name, label));
  }
}

function focusSearch() {
  search.focus();
  search.select();
}

setupIndex();
initializeMap();
setupShortcuts();
readLocation();

window.addEventListener("hashchange", readLocation);
byId("focus-search").addEventListener("click", focusSearch);
byId("about-button").addEventListener("click", () => byId("about").showModal());
document.addEventListener("keydown", (event) => {
  if ((event.ctrlKey || event.metaKey) && event.key.toLowerCase() === "k") {
    if (byId("about").open) return;
    event.preventDefault();
    focusSearch();
  }
});
search.addEventListener("input", () => { explorer.scrollTop = 0; renderExplorer(); });
search.addEventListener("keydown", (event) => {
  if (event.key === "Enter" && firstSearchResult) {
    requestedMobileScroll = true;
    navigate(targetOf(firstSearchResult));
  }
  if (event.key === "Escape") { search.value = ""; renderExplorer(); }
});
byId("filters").addEventListener("click", (event) => {
  const button = event.target.closest("button[data-filter]");
  if (!button) return;
  filter = button.dataset.filter;
  search.value = "";
  explorer.scrollTop = 0;
  renderExplorer();
});
document.querySelector(".navigator").addEventListener("click", (event) => {
  const item = event.target.closest('a[href^="#"]');
  if (item && !event.ctrlKey && !event.metaKey && !event.shiftKey && event.button === 0) {
    event.preventDefault();
    requestedMobileScroll = true;
    navigate(item.hash.slice(1));
  }
});
byId("source-mode").addEventListener("click", () => {
  fullListing = !fullListing;
  if (selection.line !== null) listingPage = Math.floor(selection.line / pageSize);
  renderListing(true);
});
byId("bytes-toggle").addEventListener("click", (event) => {
  const hidden = event.currentTarget.closest(".source").classList.toggle("hide-bytes");
  event.currentTarget.setAttribute("aria-pressed", String(!hidden));
});
byId("previous").addEventListener("click", () => changePage(-1));
byId("next").addEventListener("click", () => changePage(1));
byId("copy-link").addEventListener("click", async (event) => {
  const button = event.currentTarget;
  const url = new URL(location.href);
  url.hash = targetOf(selection);
  try {
    await navigator.clipboard.writeText(url.href);
  } catch {
    const field = element("textarea");
    field.value = url.href;
    field.className = "sr-only";
    document.body.append(field);
    field.select();
    const copied = document.execCommand("copy");
    field.remove();
    if (!copied) {
      window.prompt("Copy this link", url.href);
      return;
    }
  }
  button.textContent = "Copied";
  byId("announcement").textContent = "Link copied";
  setTimeout(() => { button.textContent = "Copy link"; }, 1500);
});
