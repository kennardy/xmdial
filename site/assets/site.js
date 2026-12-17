"use strict";

// Переходы, все тексты, снимки и раскрывающиеся блоки работают и без JS.
const menus = [...document.querySelectorAll(".menu")];
for (const menu of menus) {
  menu.addEventListener("toggle", () => {
    if (menu.open) for (const other of menus) if (other !== menu) other.open = false;
  });
}
document.addEventListener("click", event => {
  for (const menu of menus) {
    if (!menu.contains(event.target) || event.target.closest("a")) menu.open = false;
  }
});
document.addEventListener("keydown", event => {
  if (event.key !== "Escape") return;
  for (const menu of menus) {
    if (!menu.open) continue;
    menu.open = false;
    menu.querySelector("summary").focus();
  }
});

// Визуальный пример. Не обращаемся к аудиоустройствам, Bluetooth или медиасессии.
function initDemo(demo) {
  const touch = demo.querySelector(".touch");
  const toggle = demo.querySelector(".controls [data-command=tap]");
  const status = demo.querySelector("[role=status]");
  let reset, start;
  function send(command) {
    clearTimeout(reset);
    const paused = command === "tap" ? demo.classList.toggle("paused") : demo.classList.contains("paused");
    touch.dataset.state = command === "tap" ? (paused ? "pause" : "play") : command;
    toggle.setAttribute("aria-label", paused ? toggle.dataset.play : toggle.dataset.pause);
    status.textContent = status.dataset[command];
    reset = setTimeout(() => delete touch.dataset.state, 1000);
  }
  demo.addEventListener("click", event => {
    const button = event.target.closest("button");
    if (!button || event.detail > 1) return;
    let command = button.dataset.command;
    if (button === touch && start != null && event.detail === 1) {
      const distance = event.clientX - start;
      if (Math.abs(distance) > 25) command = distance > 0 ? "forward" : "back";
    }
    start = null;
    send(command);
  });
  touch.addEventListener("pointerdown", event => {
    start = event.clientX;
    touch.setPointerCapture(event.pointerId);
  });
  touch.addEventListener("pointercancel", () => { start = null; });
  demo.hidden = false;
}
const demo = document.querySelector(".demo");
if (demo) initDemo(demo);

// На телефоне выбранная панель появляется под нажатой строкой.
function initGallery(preview) {
  const choices = [...document.querySelectorAll(".feature")];
  const narrow = window.matchMedia("(max-width: 767px)");
  let selected = choices[0];
  function selectPanel(link) {
    selected = link;
    for (const option of choices) {
      const active = option === selected;
      const panel = document.getElementById("panel-" + option.dataset.panel);
      panel.hidden = !active;
      if (active) option.setAttribute("aria-current", "true");
      else option.removeAttribute("aria-current");
    }
    if (narrow.matches) link.after(preview);
    else document.getElementById("features").append(preview);
  }
  for (const link of choices) {
    link.addEventListener("click", event => {
      if (event.ctrlKey || event.metaKey || event.altKey || event.shiftKey || event.button !== 0) return;
      event.preventDefault();
      selectPanel(link);
      if (narrow.matches) link.scrollIntoView({block: "start"});
    });
  }
  selectPanel(selected);
  narrow.addEventListener("change", () => selectPanel(selected));
}
const preview = document.querySelector(".preview");
if (preview) initGallery(preview);

const copy = document.querySelector(".terminal button");
if (copy && navigator.clipboard?.writeText) {
  copy.hidden = false;
  const feedback = copy.nextElementSibling;
  let reset;
  copy.addEventListener("click", async () => {
    clearTimeout(reset);
    try {
      await navigator.clipboard.writeText(copy.previousElementSibling.textContent);
      copy.dataset.done = "true";
      feedback.textContent = copy.dataset.ok;
    } catch {
      feedback.textContent = copy.dataset.fail;
    }
    reset = setTimeout(() => {
      delete copy.dataset.done;
      feedback.textContent = "";
    }, 2500);
  });
}
