Shiny.addCustomMessageHandler("atlas-page-view", function (message) {
  window.dataLayer = window.dataLayer || [];
  window.dataLayer.push({
    event: "virtual_page_view",
    load_type: message.load_type,
    page_path: "/" + message.tab,
    pageTitle: "FDP Data Atlas - " + message.tab,
    hostname: window.location.hostname,
    content_language: "EN"
  });
});
