{{flutter_js}}
{{flutter_build_config}}

_flutter.loader.load({
  serviceWorkerSettings: {
    serviceWorkerVersion: {{flutter_service_worker_version}}
  },
  onEntrypointLoaded: async function (engineInitializer) {
    window.__trUpdateLoadingStatus?.('正在初始化应用…');
    const appRunner = await engineInitializer.initializeEngine();
    window.__trUpdateLoadingStatus?.('正在呈现页面…');
    await appRunner.runApp();
  }
});
