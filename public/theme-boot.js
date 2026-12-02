try {
  var stored = localStorage.getItem("hivemos-theme");
  var theme = stored === "light" || stored === "dark" || stored === "system" ? stored : "light";
  document.documentElement.setAttribute("data-theme", theme);
} catch (error) {
  document.documentElement.setAttribute("data-theme", "light");
}
