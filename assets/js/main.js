(function () {
  "use strict";

  const STORAGE_KEY = "yt-theme";
  const root = document.documentElement;
  const body = document.body;
  const header = document.getElementById("site-header");
  const nav = document.getElementById("site-nav");
  const navToggle = document.getElementById("nav-toggle");
  const themeToggle = document.getElementById("theme-toggle");
  const desktopQuery = window.matchMedia("(min-width: 860px)");

  const currentTheme = () => (root.dataset.theme === "light" ? "light" : "dark");

  const syncThemeControl = () => {
    if (!themeToggle) return;
    const next = currentTheme() === "dark" ? "light" : "dark";
    themeToggle.setAttribute("title", `Switch to ${next} theme`);
    themeToggle.setAttribute("aria-pressed", String(currentTheme() === "light"));
  };

  const setTheme = (theme) => {
    root.classList.add("theme-transition");
    root.dataset.theme = theme;
    try {
      localStorage.setItem(STORAGE_KEY, theme);
    } catch (error) {
      // Storage can be blocked; the theme still applies for this visit.
    }
    syncThemeControl();
    window.setTimeout(() => root.classList.remove("theme-transition"), 300);
  };

  const setNavOpen = (open) => {
    if (!navToggle || !nav) return;
    body.classList.toggle("nav-open", open);
    navToggle.setAttribute("aria-expanded", String(open));
    navToggle.setAttribute("aria-label", open ? "Close navigation" : "Open navigation");
  };

  const syncHeader = () => {
    header?.classList.toggle("is-scrolled", window.scrollY > 8);
  };

  syncThemeControl();
  syncHeader();

  themeToggle?.addEventListener("click", () => {
    setTheme(currentTheme() === "dark" ? "light" : "dark");
  });

  navToggle?.addEventListener("click", () => {
    setNavOpen(navToggle.getAttribute("aria-expanded") !== "true");
  });

  nav?.querySelectorAll("a").forEach((link) => {
    link.addEventListener("click", () => setNavOpen(false));
  });

  document.addEventListener("keydown", (event) => {
    if (event.key === "Escape") setNavOpen(false);
  });

  document.addEventListener("click", (event) => {
    if (!body.classList.contains("nav-open") || !nav || !navToggle) return;
    if (nav.contains(event.target) || navToggle.contains(event.target)) return;
    setNavOpen(false);
  });

  desktopQuery.addEventListener("change", (event) => {
    if (event.matches) setNavOpen(false);
  });

  window.addEventListener("scroll", syncHeader, { passive: true });
})();
