{{flutter_js}}
{{flutter_build_config}}

// Flutter no longer supplies an offline worker. The release build generates
// our own at this URL, also replacing legacy Flutter worker registrations.
if ('serviceWorker' in navigator && window.isSecureContext) {
  window.addEventListener('load', async () => {
    try {
      const registration = await navigator.serviceWorker.register(
        new URL('flutter_service_worker.js', document.baseURI),
        { scope: new URL('./', document.baseURI).href, updateViaCache: 'none' }
      );
      let dismissedWorker = null;
      function offerUpdate() {
        if (!registration.waiting || registration.waiting === dismissedWorker ||
            !navigator.serviceWorker.controller ||
            document.getElementById('iridescent-update')) return;
        const banner = document.createElement('div');
        banner.id = 'iridescent-update';
        banner.setAttribute('role', 'status');
        banner.style.cssText = 'position:fixed;bottom:16px;left:16px;right:16px;z-index:999997;max-width:480px;padding:14px;border:1px solid #8d6abd;border-radius:12px;background:#17111f;color:#f2eafa;font:14px system-ui;box-shadow:0 4px 18px #0006';
        banner.textContent = 'An Iridescent update is ready. Save your work, close every Iridescent tab or app window, then reopen to apply it.';
        const dismiss = document.createElement('button');
        dismiss.textContent = 'Dismiss';
        dismiss.style.cssText = 'display:block;margin-top:10px;padding:6px 12px;border-radius:6px;border:0;background:#c9a4f0;color:#17111f;cursor:pointer';
        dismiss.onclick = () => { dismissedWorker = registration.waiting; banner.remove(); };
        banner.appendChild(dismiss);
        document.body.appendChild(banner);
      }
      registration.addEventListener('updatefound', () => {
        registration.installing?.addEventListener('statechange', offerUpdate);
      });
      const check = () => {
        registration.update().then(offerUpdate).catch(() => {});
      };
      offerUpdate();
      check();
      window.addEventListener('focus', check);
      window.setInterval(check, 120000);
    } catch (error) {
      console.warn('Offline cache registration failed:', error);
    }
  });
}

_flutter.loader.load({
  onEntrypointLoaded: async function(engineInitializer) {
    const appRunner = await engineInitializer.initializeEngine();

    await appRunner.runApp();
    window.setTimeout(function () {
      removeSplashFromWeb();
    }, 200);
  }
});
