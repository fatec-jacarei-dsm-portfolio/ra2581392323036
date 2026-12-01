const toggle = document.getElementById("darkModeToggle");
function applyTheme(dark) {
  document.body.classList.toggle("dark-mode", dark);
  toggle.setAttribute("aria-pressed", String(dark));
  toggle.setAttribute("aria-label", dark ? "Ativar modo claro" : "Ativar modo escuro");
}
let dark = window.matchMedia("(prefers-color-scheme: dark)").matches;
try {
  const saved = localStorage.getItem("portfolio-theme");
  if (saved !== null) dark = saved === "dark";
} catch { /* O tema também funciona sem armazenamento. */ }
applyTheme(dark);
toggle.addEventListener("click", () => {
  dark = !document.body.classList.contains("dark-mode");
  applyTheme(dark);
  try { localStorage.setItem("portfolio-theme", dark ? "dark" : "light"); } catch {}
});
